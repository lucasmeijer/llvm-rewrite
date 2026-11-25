; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/fbench.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !183 {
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
  store i32 %0, ptr %4, align 4, !tbaa !196
    #dbg_declare(ptr %4, !188, !DIExpression(), !197)
  store ptr %1, ptr %5, align 8, !tbaa !198
    #dbg_declare(ptr %5, !189, !DIExpression(), !202)
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !203
    #dbg_declare(ptr %6, !190, !DIExpression(), !204)
  call void @llvm.lifetime.start.p0(ptr %7) #6, !dbg !203
    #dbg_declare(ptr %7, !191, !DIExpression(), !205)
  call void @llvm.lifetime.start.p0(ptr %8) #6, !dbg !203
    #dbg_declare(ptr %8, !192, !DIExpression(), !206)
  call void @llvm.lifetime.start.p0(ptr %9) #6, !dbg !203
    #dbg_declare(ptr %9, !193, !DIExpression(), !207)
  call void @llvm.lifetime.start.p0(ptr %10) #6, !dbg !208
    #dbg_declare(ptr %10, !194, !DIExpression(), !209)
  call void @llvm.lifetime.start.p0(ptr %11) #6, !dbg !208
    #dbg_declare(ptr %11, !195, !DIExpression(), !210)
  store double 7.621000e+03, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 8), align 8, !dbg !211, !tbaa !212
  store double f0x40BAD5F47AE147AE, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 16), align 16, !dbg !214, !tbaa !212
  store double f0x40B9A2D0E5604189, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 24), align 8, !dbg !215, !tbaa !212
  store double f0x40B707F1A9FBE76D, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 32), align 16, !dbg !216, !tbaa !212
  store double f0x40B4958E978D4FDF, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 40), align 8, !dbg !217, !tbaa !212
  store double f0x40B2FD5810624DD3, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 48), align 16, !dbg !218, !tbaa !212
  store double f0x40B0F47A1CAC0831, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 56), align 8, !dbg !219, !tbaa !212
  store double f0x40AF00FCED916873, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 64), align 16, !dbg !220, !tbaa !212
  store i32 1000000, ptr @niter, align 4, !dbg !221, !tbaa !196
  store double 4.000000e+00, ptr @clear_aperture, align 8, !dbg !222, !tbaa !212
  store i16 4, ptr @current_surfaces, align 2, !dbg !223, !tbaa !224
  store i32 0, ptr %6, align 4, !dbg !226, !tbaa !196
  br label %12, !dbg !228

12:                                               ; preds = %41, %2
  %13 = load i32, ptr %6, align 4, !dbg !229, !tbaa !196
  %14 = load i16, ptr @current_surfaces, align 2, !dbg !231, !tbaa !224
  %15 = sext i16 %14 to i32, !dbg !231
  %16 = icmp slt i32 %13, %15, !dbg !232
  br i1 %16, label %17, label %44, !dbg !233

17:                                               ; preds = %12
  store i32 0, ptr %7, align 4, !dbg !234, !tbaa !196
  br label %18, !dbg !236

18:                                               ; preds = %37, %17
  %19 = load i32, ptr %7, align 4, !dbg !237, !tbaa !196
  %20 = icmp slt i32 %19, 4, !dbg !239
  br i1 %20, label %21, label %40, !dbg !240

21:                                               ; preds = %18
  %22 = load i32, ptr %6, align 4, !dbg !241, !tbaa !196
  %23 = sext i32 %22 to i64, !dbg !242
  %24 = getelementptr inbounds [4 x [4 x double]], ptr @testcase, i64 0, i64 %23, !dbg !242
  %25 = load i32, ptr %7, align 4, !dbg !243, !tbaa !196
  %26 = sext i32 %25 to i64, !dbg !242
  %27 = getelementptr inbounds [4 x double], ptr %24, i64 0, i64 %26, !dbg !242
  %28 = load double, ptr %27, align 8, !dbg !244, !tbaa !212
  %29 = load i32, ptr %6, align 4, !dbg !245, !tbaa !196
  %30 = add nsw i32 %29, 1, !dbg !246
  %31 = sext i32 %30 to i64, !dbg !247
  %32 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %31, !dbg !247
  %33 = load i32, ptr %7, align 4, !dbg !248, !tbaa !196
  %34 = add nsw i32 %33, 1, !dbg !249
  %35 = sext i32 %34 to i64, !dbg !247
  %36 = getelementptr inbounds [5 x double], ptr %32, i64 0, i64 %35, !dbg !247
  store double %28, ptr %36, align 8, !dbg !250, !tbaa !212
  br label %37, !dbg !251

37:                                               ; preds = %21
  %38 = load i32, ptr %7, align 4, !dbg !252, !tbaa !196
  %39 = add nsw i32 %38, 1, !dbg !253
  store i32 %39, ptr %7, align 4, !dbg !254, !tbaa !196
  br label %18, !dbg !255, !llvm.loop !256

40:                                               ; preds = %18
  br label %41, !dbg !260

41:                                               ; preds = %40
  %42 = load i32, ptr %6, align 4, !dbg !261, !tbaa !196
  %43 = add nsw i32 %42, 1, !dbg !262
  store i32 %43, ptr %6, align 4, !dbg !263, !tbaa !196
  br label %12, !dbg !264, !llvm.loop !265

44:                                               ; preds = %12
  %45 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !268
  %46 = load i32, ptr @niter, align 4, !dbg !269, !tbaa !196
  %47 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %46), !dbg !270
  %48 = load i32, ptr @niter, align 4, !dbg !271, !tbaa !196
  %49 = sitofp i32 %48 to double, !dbg !271
  %50 = fdiv double %49, 1.000000e+03, !dbg !272
  %51 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %50), !dbg !273
  %52 = call i32 (ptr, ...) @printf(ptr noundef @.str.3), !dbg !274
  %53 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !275
  store i32 0, ptr @itercount, align 4, !dbg !276, !tbaa !196
  br label %54, !dbg !278

54:                                               ; preds = %111, %44
  %55 = load i32, ptr @itercount, align 4, !dbg !279, !tbaa !196
  %56 = load i32, ptr @niter, align 4, !dbg !281, !tbaa !196
  %57 = icmp slt i32 %55, %56, !dbg !282
  br i1 %57, label %58, label %114, !dbg !283

58:                                               ; preds = %54
  store i16 0, ptr @paraxial, align 2, !dbg !284, !tbaa !224
  br label %59, !dbg !287

59:                                               ; preds = %77, %58
  %60 = load i16, ptr @paraxial, align 2, !dbg !288, !tbaa !224
  %61 = sext i16 %60 to i32, !dbg !288
  %62 = icmp sle i32 %61, 1, !dbg !290
  br i1 %62, label %63, label %80, !dbg !291

63:                                               ; preds = %59
  %64 = load double, ptr @clear_aperture, align 8, !dbg !292, !tbaa !212
  %65 = fdiv double %64, 2.000000e+00, !dbg !294
  %66 = call i32 @trace_line(i32 noundef 4, double noundef %65), !dbg !295
  %67 = load double, ptr @object_distance, align 8, !dbg !296, !tbaa !212
  %68 = load i16, ptr @paraxial, align 2, !dbg !297, !tbaa !224
  %69 = sext i16 %68 to i64, !dbg !298
  %70 = getelementptr inbounds [2 x [2 x double]], ptr @od_sa, i64 0, i64 %69, !dbg !298
  %71 = getelementptr inbounds [2 x double], ptr %70, i64 0, i64 0, !dbg !298
  store double %67, ptr %71, align 16, !dbg !299, !tbaa !212
  %72 = load double, ptr @axis_slope_angle, align 8, !dbg !300, !tbaa !212
  %73 = load i16, ptr @paraxial, align 2, !dbg !301, !tbaa !224
  %74 = sext i16 %73 to i64, !dbg !302
  %75 = getelementptr inbounds [2 x [2 x double]], ptr @od_sa, i64 0, i64 %74, !dbg !302
  %76 = getelementptr inbounds [2 x double], ptr %75, i64 0, i64 1, !dbg !302
  store double %72, ptr %76, align 8, !dbg !303, !tbaa !212
  br label %77, !dbg !304

77:                                               ; preds = %63
  %78 = load i16, ptr @paraxial, align 2, !dbg !305, !tbaa !224
  %79 = add i16 %78, 1, !dbg !306
  store i16 %79, ptr @paraxial, align 2, !dbg !307, !tbaa !224
  br label %59, !dbg !308, !llvm.loop !309

80:                                               ; preds = %59
  store i16 0, ptr @paraxial, align 2, !dbg !312, !tbaa !224
  %81 = load double, ptr @clear_aperture, align 8, !dbg !313, !tbaa !212
  %82 = fdiv double %81, 2.000000e+00, !dbg !314
  %83 = call i32 @trace_line(i32 noundef 3, double noundef %82), !dbg !315
  %84 = load double, ptr @object_distance, align 8, !dbg !316, !tbaa !212
  store double %84, ptr %11, align 8, !dbg !317, !tbaa !212
  %85 = load double, ptr @clear_aperture, align 8, !dbg !318, !tbaa !212
  %86 = fdiv double %85, 2.000000e+00, !dbg !319
  %87 = call i32 @trace_line(i32 noundef 6, double noundef %86), !dbg !320
  %88 = load double, ptr @object_distance, align 8, !dbg !321, !tbaa !212
  store double %88, ptr %10, align 8, !dbg !322, !tbaa !212
  %89 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 16), align 16, !dbg !323, !tbaa !212
  %90 = load double, ptr @od_sa, align 16, !dbg !324, !tbaa !212
  %91 = fsub double %89, %90, !dbg !325
  store double %91, ptr @aberr_lspher, align 8, !dbg !326, !tbaa !212
  %92 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 16), align 16, !dbg !327, !tbaa !212
  %93 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 24), align 8, !dbg !328, !tbaa !212
  %94 = fmul double %92, %93, !dbg !329
  %95 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 8), align 8, !dbg !330, !tbaa !212
  %96 = call double @sin(double noundef %95) #6, !dbg !331
  %97 = load double, ptr @od_sa, align 16, !dbg !332, !tbaa !212
  %98 = fmul double %96, %97, !dbg !333
  %99 = fdiv double %94, %98, !dbg !334
  %100 = fsub double 1.000000e+00, %99, !dbg !335
  store double %100, ptr @aberr_osc, align 8, !dbg !336, !tbaa !212
  %101 = load double, ptr %10, align 8, !dbg !337, !tbaa !212
  %102 = load double, ptr %11, align 8, !dbg !338, !tbaa !212
  %103 = fsub double %101, %102, !dbg !339
  store double %103, ptr @aberr_lchrom, align 8, !dbg !340, !tbaa !212
  %104 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 8), align 8, !dbg !341, !tbaa !212
  %105 = call double @sin(double noundef %104) #6, !dbg !342
  store double %105, ptr @max_lspher, align 8, !dbg !343, !tbaa !212
  %106 = load double, ptr @max_lspher, align 8, !dbg !344, !tbaa !212
  %107 = load double, ptr @max_lspher, align 8, !dbg !345, !tbaa !212
  %108 = fmul double %106, %107, !dbg !346
  %109 = fdiv double 9.260000e-05, %108, !dbg !347
  store double %109, ptr @max_lspher, align 8, !dbg !348, !tbaa !212
  store double 2.500000e-03, ptr @max_osc, align 8, !dbg !349, !tbaa !212
  %110 = load double, ptr @max_lspher, align 8, !dbg !350, !tbaa !212
  store double %110, ptr @max_lchrom, align 8, !dbg !351, !tbaa !212
  br label %111, !dbg !352

111:                                              ; preds = %80
  %112 = load i32, ptr @itercount, align 4, !dbg !353, !tbaa !196
  %113 = add nsw i32 %112, 1, !dbg !354
  store i32 %113, ptr @itercount, align 4, !dbg !355, !tbaa !196
  br label %54, !dbg !356, !llvm.loop !357

114:                                              ; preds = %54
  %115 = load double, ptr @od_sa, align 16, !dbg !360, !tbaa !212
  %116 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 8), align 8, !dbg !361, !tbaa !212
  %117 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef @outarr, ptr noundef @.str.5, ptr noundef @.str.6, double noundef %115, double noundef %116) #6, !dbg !362
  %118 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 16), align 16, !dbg !363, !tbaa !212
  %119 = load double, ptr getelementptr inbounds nuw (i8, ptr @od_sa, i64 24), align 8, !dbg !364, !tbaa !212
  %120 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 80), ptr noundef @.str.5, ptr noundef @.str.7, double noundef %118, double noundef %119) #6, !dbg !365
  %121 = load double, ptr @aberr_lspher, align 8, !dbg !366, !tbaa !212
  %122 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 160), ptr noundef @.str.8, double noundef %121) #6, !dbg !367
  %123 = load double, ptr @max_lspher, align 8, !dbg !368, !tbaa !212
  %124 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 240), ptr noundef @.str.9, double noundef %123) #6, !dbg !369
  %125 = load double, ptr @aberr_osc, align 8, !dbg !370, !tbaa !212
  %126 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 320), ptr noundef @.str.10, double noundef %125) #6, !dbg !371
  %127 = load double, ptr @max_osc, align 8, !dbg !372, !tbaa !212
  %128 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 400), ptr noundef @.str.9, double noundef %127) #6, !dbg !373
  %129 = load double, ptr @aberr_lchrom, align 8, !dbg !374, !tbaa !212
  %130 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 480), ptr noundef @.str.11, double noundef %129) #6, !dbg !375
  %131 = load double, ptr @max_lchrom, align 8, !dbg !376, !tbaa !212
  %132 = call i32 (ptr, ptr, ...) @sprintf(ptr noundef getelementptr inbounds nuw (i8, ptr @outarr, i64 560), ptr noundef @.str.9, double noundef %131) #6, !dbg !377
  store i32 0, ptr %9, align 4, !dbg !378, !tbaa !196
  store i32 0, ptr %6, align 4, !dbg !379, !tbaa !196
  br label %133, !dbg !381

133:                                              ; preds = %222, %114
  %134 = load i32, ptr %6, align 4, !dbg !382, !tbaa !196
  %135 = icmp slt i32 %134, 8, !dbg !384
  br i1 %135, label %136, label %225, !dbg !385

136:                                              ; preds = %133
  %137 = load i32, ptr %6, align 4, !dbg !386, !tbaa !196
  %138 = sext i32 %137 to i64, !dbg !389
  %139 = getelementptr inbounds [8 x [80 x i8]], ptr @outarr, i64 0, i64 %138, !dbg !389
  %140 = getelementptr inbounds [80 x i8], ptr %139, i64 0, i64 0, !dbg !389
  %141 = load i32, ptr %6, align 4, !dbg !390, !tbaa !196
  %142 = sext i32 %141 to i64, !dbg !391
  %143 = getelementptr inbounds [8 x ptr], ptr @refarr, i64 0, i64 %142, !dbg !391
  %144 = load ptr, ptr %143, align 8, !dbg !391, !tbaa !392
  %145 = call i32 @strcmp(ptr noundef %140, ptr noundef %144) #7, !dbg !394
  %146 = icmp ne i32 %145, 0, !dbg !395
  br i1 %146, label %147, label %221, !dbg !396

147:                                              ; preds = %136
  %148 = load i32, ptr %6, align 4, !dbg !397, !tbaa !196
  %149 = add nsw i32 %148, 1, !dbg !399
  %150 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, i32 noundef %149), !dbg !400
  %151 = load i32, ptr %6, align 4, !dbg !401, !tbaa !196
  %152 = sext i32 %151 to i64, !dbg !402
  %153 = getelementptr inbounds [8 x ptr], ptr @refarr, i64 0, i64 %152, !dbg !402
  %154 = load ptr, ptr %153, align 8, !dbg !402, !tbaa !392
  %155 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, ptr noundef %154), !dbg !403
  %156 = load i32, ptr %6, align 4, !dbg !404, !tbaa !196
  %157 = sext i32 %156 to i64, !dbg !405
  %158 = getelementptr inbounds [8 x [80 x i8]], ptr @outarr, i64 0, i64 %157, !dbg !405
  %159 = getelementptr inbounds [80 x i8], ptr %158, i64 0, i64 0, !dbg !405
  %160 = call i32 (ptr, ...) @printf(ptr noundef @.str.14, ptr noundef %159), !dbg !406
  %161 = call i32 (ptr, ...) @printf(ptr noundef @.str.15), !dbg !407
  %162 = load i32, ptr %6, align 4, !dbg !408, !tbaa !196
  %163 = sext i32 %162 to i64, !dbg !409
  %164 = getelementptr inbounds [8 x ptr], ptr @refarr, i64 0, i64 %163, !dbg !409
  %165 = load ptr, ptr %164, align 8, !dbg !409, !tbaa !392
  %166 = call i64 @strlen(ptr noundef %165) #7, !dbg !410
  %167 = trunc i64 %166 to i32, !dbg !411
  store i32 %167, ptr %8, align 4, !dbg !412, !tbaa !196
  store i32 0, ptr %7, align 4, !dbg !413, !tbaa !196
  br label %168, !dbg !415

168:                                              ; preds = %216, %147
  %169 = load i32, ptr %7, align 4, !dbg !416, !tbaa !196
  %170 = load i32, ptr %8, align 4, !dbg !418, !tbaa !196
  %171 = icmp slt i32 %169, %170, !dbg !419
  br i1 %171, label %172, label %219, !dbg !420

172:                                              ; preds = %168
  %173 = load i32, ptr %6, align 4, !dbg !421, !tbaa !196
  %174 = sext i32 %173 to i64, !dbg !423
  %175 = getelementptr inbounds [8 x ptr], ptr @refarr, i64 0, i64 %174, !dbg !423
  %176 = load ptr, ptr %175, align 8, !dbg !423, !tbaa !392
  %177 = load i32, ptr %7, align 4, !dbg !424, !tbaa !196
  %178 = sext i32 %177 to i64, !dbg !423
  %179 = getelementptr inbounds i8, ptr %176, i64 %178, !dbg !423
  %180 = load i8, ptr %179, align 1, !dbg !423, !tbaa !425
  %181 = sext i8 %180 to i32, !dbg !423
  %182 = load i32, ptr %6, align 4, !dbg !426, !tbaa !196
  %183 = sext i32 %182 to i64, !dbg !427
  %184 = getelementptr inbounds [8 x [80 x i8]], ptr @outarr, i64 0, i64 %183, !dbg !427
  %185 = load i32, ptr %7, align 4, !dbg !428, !tbaa !196
  %186 = sext i32 %185 to i64, !dbg !427
  %187 = getelementptr inbounds [80 x i8], ptr %184, i64 0, i64 %186, !dbg !427
  %188 = load i8, ptr %187, align 1, !dbg !427, !tbaa !425
  %189 = sext i8 %188 to i32, !dbg !427
  %190 = icmp eq i32 %181, %189, !dbg !429
  %191 = zext i1 %190 to i64, !dbg !423
  %192 = select i1 %190, i32 32, i32 94, !dbg !423
  %193 = call i32 (ptr, ...) @printf(ptr noundef @.str.16, i32 noundef %192), !dbg !430
  %194 = load i32, ptr %6, align 4, !dbg !431, !tbaa !196
  %195 = sext i32 %194 to i64, !dbg !433
  %196 = getelementptr inbounds [8 x ptr], ptr @refarr, i64 0, i64 %195, !dbg !433
  %197 = load ptr, ptr %196, align 8, !dbg !433, !tbaa !392
  %198 = load i32, ptr %7, align 4, !dbg !434, !tbaa !196
  %199 = sext i32 %198 to i64, !dbg !433
  %200 = getelementptr inbounds i8, ptr %197, i64 %199, !dbg !433
  %201 = load i8, ptr %200, align 1, !dbg !433, !tbaa !425
  %202 = sext i8 %201 to i32, !dbg !433
  %203 = load i32, ptr %6, align 4, !dbg !435, !tbaa !196
  %204 = sext i32 %203 to i64, !dbg !436
  %205 = getelementptr inbounds [8 x [80 x i8]], ptr @outarr, i64 0, i64 %204, !dbg !436
  %206 = load i32, ptr %7, align 4, !dbg !437, !tbaa !196
  %207 = sext i32 %206 to i64, !dbg !436
  %208 = getelementptr inbounds [80 x i8], ptr %205, i64 0, i64 %207, !dbg !436
  %209 = load i8, ptr %208, align 1, !dbg !436, !tbaa !425
  %210 = sext i8 %209 to i32, !dbg !436
  %211 = icmp ne i32 %202, %210, !dbg !438
  br i1 %211, label %212, label %215, !dbg !439

212:                                              ; preds = %172
  %213 = load i32, ptr %9, align 4, !dbg !440, !tbaa !196
  %214 = add nsw i32 %213, 1, !dbg !441
  store i32 %214, ptr %9, align 4, !dbg !442, !tbaa !196
  br label %215, !dbg !443

215:                                              ; preds = %212, %172
  br label %216, !dbg !444

216:                                              ; preds = %215
  %217 = load i32, ptr %7, align 4, !dbg !445, !tbaa !196
  %218 = add nsw i32 %217, 1, !dbg !446
  store i32 %218, ptr %7, align 4, !dbg !447, !tbaa !196
  br label %168, !dbg !448, !llvm.loop !449

219:                                              ; preds = %168
  %220 = call i32 (ptr, ...) @printf(ptr noundef @.str.17), !dbg !452
  br label %221, !dbg !453

221:                                              ; preds = %219, %136
  br label %222, !dbg !454

222:                                              ; preds = %221
  %223 = load i32, ptr %6, align 4, !dbg !455, !tbaa !196
  %224 = add nsw i32 %223, 1, !dbg !456
  store i32 %224, ptr %6, align 4, !dbg !457, !tbaa !196
  br label %133, !dbg !458, !llvm.loop !459

225:                                              ; preds = %133
  %226 = load i32, ptr %9, align 4, !dbg !462, !tbaa !196
  %227 = icmp sgt i32 %226, 0, !dbg !464
  br i1 %227, label %228, label %235, !dbg !465

228:                                              ; preds = %225
  %229 = load i32, ptr %9, align 4, !dbg !466, !tbaa !196
  %230 = load i32, ptr %9, align 4, !dbg !468, !tbaa !196
  %231 = icmp sgt i32 %230, 1, !dbg !469
  %232 = zext i1 %231 to i64, !dbg !468
  %233 = select i1 %231, ptr @.str.19, ptr @.str.20, !dbg !468
  %234 = call i32 (ptr, ...) @printf(ptr noundef @.str.18, i32 noundef %229, ptr noundef %233), !dbg !470
  br label %237, !dbg !471

235:                                              ; preds = %225
  %236 = call i32 (ptr, ...) @printf(ptr noundef @.str.21), !dbg !472
  br label %237

237:                                              ; preds = %235, %228
  call void @llvm.lifetime.end.p0(ptr %11) #6, !dbg !473
  call void @llvm.lifetime.end.p0(ptr %10) #6, !dbg !473
  call void @llvm.lifetime.end.p0(ptr %9) #6, !dbg !473
  call void @llvm.lifetime.end.p0(ptr %8) #6, !dbg !473
  call void @llvm.lifetime.end.p0(ptr %7) #6, !dbg !473
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !473
  ret i32 0, !dbg !474
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !475 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal i32 @trace_line(i32 noundef %0, double noundef %1) #0 !dbg !482 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca double, align 8
  %6 = alloca i32, align 4
  store i32 %0, ptr %4, align 4, !tbaa !196
    #dbg_declare(ptr %4, !486, !DIExpression(), !489)
  store double %1, ptr %5, align 8, !tbaa !212
    #dbg_declare(ptr %5, !487, !DIExpression(), !490)
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !491
    #dbg_declare(ptr %6, !488, !DIExpression(), !492)
  store double 0.000000e+00, ptr @object_distance, align 8, !dbg !493, !tbaa !212
  %7 = load double, ptr %5, align 8, !dbg !494, !tbaa !212
  store double %7, ptr @ray_height, align 8, !dbg !495, !tbaa !212
  store double 1.000000e+00, ptr @from_index, align 8, !dbg !496, !tbaa !212
  store i32 1, ptr %6, align 4, !dbg !497, !tbaa !196
  br label %8, !dbg !499

8:                                                ; preds = %66, %2
  %9 = load i32, ptr %6, align 4, !dbg !500, !tbaa !196
  %10 = load i16, ptr @current_surfaces, align 2, !dbg !502, !tbaa !224
  %11 = sext i16 %10 to i32, !dbg !502
  %12 = icmp sle i32 %9, %11, !dbg !503
  br i1 %12, label %13, label %69, !dbg !504

13:                                               ; preds = %8
  %14 = load i32, ptr %6, align 4, !dbg !505, !tbaa !196
  %15 = sext i32 %14 to i64, !dbg !507
  %16 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %15, !dbg !507
  %17 = getelementptr inbounds [5 x double], ptr %16, i64 0, i64 1, !dbg !507
  %18 = load double, ptr %17, align 8, !dbg !508, !tbaa !212
  store double %18, ptr @radius_of_curvature, align 8, !dbg !509, !tbaa !212
  %19 = load i32, ptr %6, align 4, !dbg !510, !tbaa !196
  %20 = sext i32 %19 to i64, !dbg !511
  %21 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %20, !dbg !511
  %22 = getelementptr inbounds [5 x double], ptr %21, i64 0, i64 2, !dbg !511
  %23 = load double, ptr %22, align 8, !dbg !512, !tbaa !212
  store double %23, ptr @to_index, align 8, !dbg !513, !tbaa !212
  %24 = load double, ptr @to_index, align 8, !dbg !514, !tbaa !212
  %25 = fcmp ogt double %24, 1.000000e+00, !dbg !516
  br i1 %25, label %26, label %51, !dbg !517

26:                                               ; preds = %13
  %27 = load double, ptr @to_index, align 8, !dbg !518, !tbaa !212
  %28 = load double, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 32), align 16, !dbg !519, !tbaa !212
  %29 = load i32, ptr %4, align 4, !dbg !520, !tbaa !196
  %30 = sext i32 %29 to i64, !dbg !521
  %31 = getelementptr inbounds [9 x double], ptr @spectral_line, i64 0, i64 %30, !dbg !521
  %32 = load double, ptr %31, align 8, !dbg !521, !tbaa !212
  %33 = fsub double %28, %32, !dbg !522
  %34 = load double, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 24), align 8, !dbg !523, !tbaa !212
  %35 = load double, ptr getelementptr inbounds nuw (i8, ptr @spectral_line, i64 48), align 16, !dbg !524, !tbaa !212
  %36 = fsub double %34, %35, !dbg !525
  %37 = fdiv double %33, %36, !dbg !526
  %38 = load i32, ptr %6, align 4, !dbg !527, !tbaa !196
  %39 = sext i32 %38 to i64, !dbg !528
  %40 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %39, !dbg !528
  %41 = getelementptr inbounds [5 x double], ptr %40, i64 0, i64 2, !dbg !528
  %42 = load double, ptr %41, align 8, !dbg !528, !tbaa !212
  %43 = fsub double %42, 1.000000e+00, !dbg !529
  %44 = load i32, ptr %6, align 4, !dbg !530, !tbaa !196
  %45 = sext i32 %44 to i64, !dbg !531
  %46 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %45, !dbg !531
  %47 = getelementptr inbounds [5 x double], ptr %46, i64 0, i64 3, !dbg !531
  %48 = load double, ptr %47, align 8, !dbg !531, !tbaa !212
  %49 = fdiv double %43, %48, !dbg !532
  %50 = call double @llvm.fmuladd.f64(double %37, double %49, double %27), !dbg !533
  store double %50, ptr @to_index, align 8, !dbg !534, !tbaa !212
  br label %51, !dbg !535

51:                                               ; preds = %26, %13
  call void @transit_surface(), !dbg !536
  %52 = load double, ptr @to_index, align 8, !dbg !537, !tbaa !212
  store double %52, ptr @from_index, align 8, !dbg !538, !tbaa !212
  %53 = load i32, ptr %6, align 4, !dbg !539, !tbaa !196
  %54 = load i16, ptr @current_surfaces, align 2, !dbg !541, !tbaa !224
  %55 = sext i16 %54 to i32, !dbg !541
  %56 = icmp slt i32 %53, %55, !dbg !542
  br i1 %56, label %57, label %65, !dbg !543

57:                                               ; preds = %51
  %58 = load double, ptr @object_distance, align 8, !dbg !544, !tbaa !212
  %59 = load i32, ptr %6, align 4, !dbg !545, !tbaa !196
  %60 = sext i32 %59 to i64, !dbg !546
  %61 = getelementptr inbounds [10 x [5 x double]], ptr @s, i64 0, i64 %60, !dbg !546
  %62 = getelementptr inbounds [5 x double], ptr %61, i64 0, i64 4, !dbg !546
  %63 = load double, ptr %62, align 8, !dbg !546, !tbaa !212
  %64 = fsub double %58, %63, !dbg !547
  store double %64, ptr @object_distance, align 8, !dbg !548, !tbaa !212
  br label %65, !dbg !549

65:                                               ; preds = %57, %51
  br label %66, !dbg !550

66:                                               ; preds = %65
  %67 = load i32, ptr %6, align 4, !dbg !551, !tbaa !196
  %68 = add nsw i32 %67, 1, !dbg !552
  store i32 %68, ptr %6, align 4, !dbg !553, !tbaa !196
  br label %8, !dbg !554, !llvm.loop !555

69:                                               ; preds = %8
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !558
  %70 = load i32, ptr %3, align 4, !dbg !559
  ret i32 %70, !dbg !560
}

; Function Attrs: nounwind
declare !dbg !561 double @sin(double noundef) #3

; Function Attrs: nounwind
declare !dbg !565 i32 @sprintf(ptr noundef, ptr noundef, ...) #3

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !569 i32 @strcmp(ptr noundef, ptr noundef) #4

; Function Attrs: nounwind willreturn memory(read)
declare !dbg !573 i64 @strlen(ptr noundef) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #5

; Function Attrs: nounwind uwtable
define internal void @transit_surface() #0 !dbg !577 {
  %1 = alloca double, align 8
  %2 = alloca double, align 8
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  %7 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %1) #6, !dbg !587
    #dbg_declare(ptr %1, !581, !DIExpression(), !588)
  call void @llvm.lifetime.start.p0(ptr %2) #6, !dbg !587
    #dbg_declare(ptr %2, !582, !DIExpression(), !589)
  call void @llvm.lifetime.start.p0(ptr %3) #6, !dbg !587
    #dbg_declare(ptr %3, !583, !DIExpression(), !590)
  call void @llvm.lifetime.start.p0(ptr %4) #6, !dbg !587
    #dbg_declare(ptr %4, !584, !DIExpression(), !591)
  call void @llvm.lifetime.start.p0(ptr %5) #6, !dbg !587
    #dbg_declare(ptr %5, !585, !DIExpression(), !592)
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !587
    #dbg_declare(ptr %6, !586, !DIExpression(), !593)
  %8 = load i16, ptr @paraxial, align 2, !dbg !594, !tbaa !224
  %9 = icmp ne i16 %8, 0, !dbg !596
  br i1 %9, label %10, label %61, !dbg !597

10:                                               ; preds = %0
  %11 = load double, ptr @radius_of_curvature, align 8, !dbg !598, !tbaa !212
  %12 = fcmp une double %11, 0.000000e+00, !dbg !601
  br i1 %12, label %13, label %50, !dbg !602

13:                                               ; preds = %10
  %14 = load double, ptr @object_distance, align 8, !dbg !603, !tbaa !212
  %15 = fcmp oeq double %14, 0.000000e+00, !dbg !606
  br i1 %15, label %16, label %20, !dbg !607

16:                                               ; preds = %13
  store double 0.000000e+00, ptr @axis_slope_angle, align 8, !dbg !608, !tbaa !212
  %17 = load double, ptr @ray_height, align 8, !dbg !610, !tbaa !212
  %18 = load double, ptr @radius_of_curvature, align 8, !dbg !611, !tbaa !212
  %19 = fdiv double %17, %18, !dbg !612
  store double %19, ptr %3, align 8, !dbg !613, !tbaa !212
  br label %28, !dbg !614

20:                                               ; preds = %13
  %21 = load double, ptr @object_distance, align 8, !dbg !615, !tbaa !212
  %22 = load double, ptr @radius_of_curvature, align 8, !dbg !616, !tbaa !212
  %23 = fsub double %21, %22, !dbg !617
  %24 = load double, ptr @radius_of_curvature, align 8, !dbg !618, !tbaa !212
  %25 = fdiv double %23, %24, !dbg !619
  %26 = load double, ptr @axis_slope_angle, align 8, !dbg !620, !tbaa !212
  %27 = fmul double %25, %26, !dbg !621
  store double %27, ptr %3, align 8, !dbg !622, !tbaa !212
  br label %28

28:                                               ; preds = %20, %16
  %29 = load double, ptr @from_index, align 8, !dbg !623, !tbaa !212
  %30 = load double, ptr @to_index, align 8, !dbg !624, !tbaa !212
  %31 = fdiv double %29, %30, !dbg !625
  %32 = load double, ptr %3, align 8, !dbg !626, !tbaa !212
  %33 = fmul double %31, %32, !dbg !627
  store double %33, ptr %4, align 8, !dbg !628, !tbaa !212
  %34 = load double, ptr @axis_slope_angle, align 8, !dbg !629, !tbaa !212
  store double %34, ptr %5, align 8, !dbg !630, !tbaa !212
  %35 = load double, ptr @axis_slope_angle, align 8, !dbg !631, !tbaa !212
  %36 = load double, ptr %3, align 8, !dbg !632, !tbaa !212
  %37 = fadd double %35, %36, !dbg !633
  %38 = load double, ptr %4, align 8, !dbg !634, !tbaa !212
  %39 = fsub double %37, %38, !dbg !635
  store double %39, ptr @axis_slope_angle, align 8, !dbg !636, !tbaa !212
  %40 = load double, ptr @object_distance, align 8, !dbg !637, !tbaa !212
  %41 = fcmp une double %40, 0.000000e+00, !dbg !639
  br i1 %41, label %42, label %46, !dbg !640

42:                                               ; preds = %28
  %43 = load double, ptr @object_distance, align 8, !dbg !641, !tbaa !212
  %44 = load double, ptr %5, align 8, !dbg !642, !tbaa !212
  %45 = fmul double %43, %44, !dbg !643
  store double %45, ptr @ray_height, align 8, !dbg !644, !tbaa !212
  br label %46, !dbg !645

46:                                               ; preds = %42, %28
  %47 = load double, ptr @ray_height, align 8, !dbg !646, !tbaa !212
  %48 = load double, ptr @axis_slope_angle, align 8, !dbg !647, !tbaa !212
  %49 = fdiv double %47, %48, !dbg !648
  store double %49, ptr @object_distance, align 8, !dbg !649, !tbaa !212
  store i32 1, ptr %7, align 4
  br label %140, !dbg !650

50:                                               ; preds = %10
  %51 = load double, ptr @object_distance, align 8, !dbg !651, !tbaa !212
  %52 = load double, ptr @to_index, align 8, !dbg !652, !tbaa !212
  %53 = load double, ptr @from_index, align 8, !dbg !653, !tbaa !212
  %54 = fdiv double %52, %53, !dbg !654
  %55 = fmul double %51, %54, !dbg !655
  store double %55, ptr @object_distance, align 8, !dbg !656, !tbaa !212
  %56 = load double, ptr @axis_slope_angle, align 8, !dbg !657, !tbaa !212
  %57 = load double, ptr @from_index, align 8, !dbg !658, !tbaa !212
  %58 = load double, ptr @to_index, align 8, !dbg !659, !tbaa !212
  %59 = fdiv double %57, %58, !dbg !660
  %60 = fmul double %56, %59, !dbg !661
  store double %60, ptr @axis_slope_angle, align 8, !dbg !662, !tbaa !212
  store i32 1, ptr %7, align 4
  br label %140, !dbg !663

61:                                               ; preds = %0
  %62 = load double, ptr @radius_of_curvature, align 8, !dbg !664, !tbaa !212
  %63 = fcmp une double %62, 0.000000e+00, !dbg !666
  br i1 %63, label %64, label %117, !dbg !667

64:                                               ; preds = %61
  %65 = load double, ptr @object_distance, align 8, !dbg !668, !tbaa !212
  %66 = fcmp oeq double %65, 0.000000e+00, !dbg !671
  br i1 %66, label %67, label %71, !dbg !672

67:                                               ; preds = %64
  store double 0.000000e+00, ptr @axis_slope_angle, align 8, !dbg !673, !tbaa !212
  %68 = load double, ptr @ray_height, align 8, !dbg !675, !tbaa !212
  %69 = load double, ptr @radius_of_curvature, align 8, !dbg !676, !tbaa !212
  %70 = fdiv double %68, %69, !dbg !677
  store double %70, ptr %3, align 8, !dbg !678, !tbaa !212
  br label %80, !dbg !679

71:                                               ; preds = %64
  %72 = load double, ptr @object_distance, align 8, !dbg !680, !tbaa !212
  %73 = load double, ptr @radius_of_curvature, align 8, !dbg !682, !tbaa !212
  %74 = fsub double %72, %73, !dbg !683
  %75 = load double, ptr @radius_of_curvature, align 8, !dbg !684, !tbaa !212
  %76 = fdiv double %74, %75, !dbg !685
  %77 = load double, ptr @axis_slope_angle, align 8, !dbg !686, !tbaa !212
  %78 = call double @sin(double noundef %77) #6, !dbg !687
  %79 = fmul double %76, %78, !dbg !688
  store double %79, ptr %3, align 8, !dbg !689, !tbaa !212
  br label %80

80:                                               ; preds = %71, %67
  %81 = load double, ptr %3, align 8, !dbg !690, !tbaa !212
  %82 = call double @asin(double noundef %81) #6, !dbg !691
  store double %82, ptr %1, align 8, !dbg !692, !tbaa !212
  %83 = load double, ptr @from_index, align 8, !dbg !693, !tbaa !212
  %84 = load double, ptr @to_index, align 8, !dbg !694, !tbaa !212
  %85 = fdiv double %83, %84, !dbg !695
  %86 = load double, ptr %3, align 8, !dbg !696, !tbaa !212
  %87 = fmul double %85, %86, !dbg !697
  store double %87, ptr %4, align 8, !dbg !698, !tbaa !212
  %88 = load double, ptr @axis_slope_angle, align 8, !dbg !699, !tbaa !212
  store double %88, ptr %5, align 8, !dbg !700, !tbaa !212
  %89 = load double, ptr @axis_slope_angle, align 8, !dbg !701, !tbaa !212
  %90 = load double, ptr %1, align 8, !dbg !702, !tbaa !212
  %91 = fadd double %89, %90, !dbg !703
  %92 = load double, ptr %4, align 8, !dbg !704, !tbaa !212
  %93 = call double @asin(double noundef %92) #6, !dbg !705
  %94 = fsub double %91, %93, !dbg !706
  store double %94, ptr @axis_slope_angle, align 8, !dbg !707, !tbaa !212
  %95 = load double, ptr %5, align 8, !dbg !708, !tbaa !212
  %96 = load double, ptr %1, align 8, !dbg !709, !tbaa !212
  %97 = fadd double %95, %96, !dbg !710
  %98 = fdiv double %97, 2.000000e+00, !dbg !711
  %99 = call double @sin(double noundef %98) #6, !dbg !712
  store double %99, ptr %6, align 8, !dbg !713, !tbaa !212
  %100 = load double, ptr @radius_of_curvature, align 8, !dbg !714, !tbaa !212
  %101 = fmul double 2.000000e+00, %100, !dbg !715
  %102 = load double, ptr %6, align 8, !dbg !716, !tbaa !212
  %103 = fmul double %101, %102, !dbg !717
  %104 = load double, ptr %6, align 8, !dbg !718, !tbaa !212
  %105 = fmul double %103, %104, !dbg !719
  store double %105, ptr %6, align 8, !dbg !720, !tbaa !212
  %106 = load double, ptr @radius_of_curvature, align 8, !dbg !721, !tbaa !212
  %107 = load double, ptr %5, align 8, !dbg !722, !tbaa !212
  %108 = load double, ptr %1, align 8, !dbg !723, !tbaa !212
  %109 = fadd double %107, %108, !dbg !724
  %110 = call double @sin(double noundef %109) #6, !dbg !725
  %111 = fmul double %106, %110, !dbg !726
  %112 = load double, ptr @axis_slope_angle, align 8, !dbg !727, !tbaa !212
  %113 = call double @tan(double noundef %112) #6, !dbg !728
  %114 = fdiv double 1.000000e+00, %113, !dbg !728
  %115 = load double, ptr %6, align 8, !dbg !729, !tbaa !212
  %116 = call double @llvm.fmuladd.f64(double %111, double %114, double %115), !dbg !730
  store double %116, ptr @object_distance, align 8, !dbg !731, !tbaa !212
  store i32 1, ptr %7, align 4
  br label %140, !dbg !732

117:                                              ; preds = %61
  %118 = load double, ptr @from_index, align 8, !dbg !733, !tbaa !212
  %119 = load double, ptr @to_index, align 8, !dbg !734, !tbaa !212
  %120 = fdiv double %118, %119, !dbg !735
  %121 = load double, ptr @axis_slope_angle, align 8, !dbg !736, !tbaa !212
  %122 = call double @sin(double noundef %121) #6, !dbg !737
  %123 = fmul double %120, %122, !dbg !738
  %124 = call double @asin(double noundef %123) #6, !dbg !739
  %125 = fneg double %124, !dbg !740
  store double %125, ptr %2, align 8, !dbg !741, !tbaa !212
  %126 = load double, ptr @object_distance, align 8, !dbg !742, !tbaa !212
  %127 = load double, ptr @to_index, align 8, !dbg !743, !tbaa !212
  %128 = load double, ptr %2, align 8, !dbg !744, !tbaa !212
  %129 = fneg double %128, !dbg !745
  %130 = call double @cos(double noundef %129) #6, !dbg !746
  %131 = fmul double %127, %130, !dbg !747
  %132 = load double, ptr @from_index, align 8, !dbg !748, !tbaa !212
  %133 = load double, ptr @axis_slope_angle, align 8, !dbg !749, !tbaa !212
  %134 = call double @cos(double noundef %133) #6, !dbg !750
  %135 = fmul double %132, %134, !dbg !751
  %136 = fdiv double %131, %135, !dbg !752
  %137 = fmul double %126, %136, !dbg !753
  store double %137, ptr @object_distance, align 8, !dbg !754, !tbaa !212
  %138 = load double, ptr %2, align 8, !dbg !755, !tbaa !212
  %139 = fneg double %138, !dbg !756
  store double %139, ptr @axis_slope_angle, align 8, !dbg !757, !tbaa !212
  store i32 0, ptr %7, align 4, !dbg !758
  br label %140, !dbg !758

140:                                              ; preds = %117, %80, %50, %46
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !758
  call void @llvm.lifetime.end.p0(ptr %5) #6, !dbg !758
  call void @llvm.lifetime.end.p0(ptr %4) #6, !dbg !758
  call void @llvm.lifetime.end.p0(ptr %3) #6, !dbg !758
  call void @llvm.lifetime.end.p0(ptr %2) #6, !dbg !758
  call void @llvm.lifetime.end.p0(ptr %1) #6, !dbg !758
  %141 = load i32, ptr %7, align 4
  switch i32 %141, label %143 [
    i32 0, label %142
    i32 1, label %142
  ]

142:                                              ; preds = %140, %140
  ret void, !dbg !759

143:                                              ; preds = %140
  unreachable
}

; Function Attrs: nounwind
declare !dbg !760 double @asin(double noundef) #3

; Function Attrs: nounwind
declare !dbg !761 double @tan(double noundef) #3

; Function Attrs: nounwind
declare !dbg !762 double @cos(double noundef) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind willreturn memory(read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nounwind }
attributes #7 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!172, !173, !174, !175, !176}
!llvm.ident = !{!177}
!llvm.errno.tbaa = !{!178}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "niter", scope: !2, file: !3, line: 283, type: !136, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!177 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!178 = !{!179, !180, i64 0}
!179 = !{!"__libc_errno", !180, i64 0}
!180 = !{!"int", !181, i64 0}
!181 = !{!"omnipotent char", !182, i64 0}
!182 = !{!"Simple C/C++ TBAA"}
!183 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 679, type: !184, scopeLine: 682, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !187, keyInstructions: true)
!184 = !DISubroutineType(types: !185)
!185 = !{!136, !136, !186}
!186 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !170, size: 64)
!187 = !{!188, !189, !190, !191, !192, !193, !194, !195}
!188 = !DILocalVariable(name: "argc", arg: 1, scope: !183, file: !3, line: 680, type: !136)
!189 = !DILocalVariable(name: "argv", arg: 2, scope: !183, file: !3, line: 681, type: !186)
!190 = !DILocalVariable(name: "i", scope: !183, file: !3, line: 683, type: !136)
!191 = !DILocalVariable(name: "j", scope: !183, file: !3, line: 683, type: !136)
!192 = !DILocalVariable(name: "k", scope: !183, file: !3, line: 683, type: !136)
!193 = !DILocalVariable(name: "errors", scope: !183, file: !3, line: 683, type: !136)
!194 = !DILocalVariable(name: "od_fline", scope: !183, file: !3, line: 684, type: !96)
!195 = !DILocalVariable(name: "od_cline", scope: !183, file: !3, line: 684, type: !96)
!196 = !{!180, !180, i64 0}
!197 = !DILocation(line: 680, column: 5, scope: !183)
!198 = !{!199, !199, i64 0}
!199 = !{!"p2 omnipotent char", !200, i64 0}
!200 = !{!"any p2 pointer", !201, i64 0}
!201 = !{!"any pointer", !181, i64 0}
!202 = !DILocation(line: 681, column: 7, scope: !183)
!203 = !DILocation(line: 683, column: 2, scope: !183)
!204 = !DILocation(line: 683, column: 6, scope: !183)
!205 = !DILocation(line: 683, column: 9, scope: !183)
!206 = !DILocation(line: 683, column: 12, scope: !183)
!207 = !DILocation(line: 683, column: 15, scope: !183)
!208 = !DILocation(line: 684, column: 2, scope: !183)
!209 = !DILocation(line: 684, column: 9, scope: !183)
!210 = !DILocation(line: 684, column: 19, scope: !183)
!211 = !DILocation(line: 689, column: 19, scope: !183, atomGroup: 1, atomRank: 1)
!212 = !{!213, !213, i64 0}
!213 = !{!"double", !181, i64 0}
!214 = !DILocation(line: 690, column: 19, scope: !183, atomGroup: 2, atomRank: 1)
!215 = !DILocation(line: 691, column: 19, scope: !183, atomGroup: 3, atomRank: 1)
!216 = !DILocation(line: 692, column: 19, scope: !183, atomGroup: 4, atomRank: 1)
!217 = !DILocation(line: 693, column: 19, scope: !183, atomGroup: 5, atomRank: 1)
!218 = !DILocation(line: 694, column: 19, scope: !183, atomGroup: 6, atomRank: 1)
!219 = !DILocation(line: 695, column: 26, scope: !183, atomGroup: 7, atomRank: 1)
!220 = !DILocation(line: 696, column: 19, scope: !183, atomGroup: 8, atomRank: 1)
!221 = !DILocation(line: 700, column: 9, scope: !183, atomGroup: 9, atomRank: 1)
!222 = !DILocation(line: 704, column: 17, scope: !183, atomGroup: 10, atomRank: 1)
!223 = !DILocation(line: 705, column: 19, scope: !183, atomGroup: 11, atomRank: 1)
!224 = !{!225, !225, i64 0}
!225 = !{!"short", !181, i64 0}
!226 = !DILocation(line: 706, column: 9, scope: !227, atomGroup: 12, atomRank: 1)
!227 = distinct !DILexicalBlock(scope: !183, file: !3, line: 706, column: 2)
!228 = !DILocation(line: 706, column: 7, scope: !227)
!229 = !DILocation(line: 706, column: 14, scope: !230)
!230 = distinct !DILexicalBlock(scope: !227, file: !3, line: 706, column: 2)
!231 = !DILocation(line: 706, column: 18, scope: !230)
!232 = !DILocation(line: 706, column: 16, scope: !230, atomGroup: 13, atomRank: 1)
!233 = !DILocation(line: 706, column: 2, scope: !227, atomGroup: 14, atomRank: 1)
!234 = !DILocation(line: 707, column: 12, scope: !235, atomGroup: 15, atomRank: 1)
!235 = distinct !DILexicalBlock(scope: !230, file: !3, line: 707, column: 5)
!236 = !DILocation(line: 707, column: 10, scope: !235)
!237 = !DILocation(line: 707, column: 17, scope: !238)
!238 = distinct !DILexicalBlock(scope: !235, file: !3, line: 707, column: 5)
!239 = !DILocation(line: 707, column: 19, scope: !238, atomGroup: 16, atomRank: 1)
!240 = !DILocation(line: 707, column: 5, scope: !235, atomGroup: 17, atomRank: 1)
!241 = !DILocation(line: 708, column: 35, scope: !238)
!242 = !DILocation(line: 708, column: 26, scope: !238)
!243 = !DILocation(line: 708, column: 38, scope: !238)
!244 = !DILocation(line: 708, column: 26, scope: !238, atomGroup: 18, atomRank: 2)
!245 = !DILocation(line: 708, column: 10, scope: !238)
!246 = !DILocation(line: 708, column: 12, scope: !238)
!247 = !DILocation(line: 708, column: 8, scope: !238)
!248 = !DILocation(line: 708, column: 17, scope: !238)
!249 = !DILocation(line: 708, column: 19, scope: !238)
!250 = !DILocation(line: 708, column: 24, scope: !238, atomGroup: 18, atomRank: 1)
!251 = !DILocation(line: 708, column: 8, scope: !238, atomGroup: 20, atomRank: 1)
!252 = !DILocation(line: 707, column: 25, scope: !238)
!253 = !DILocation(line: 707, column: 25, scope: !238, atomGroup: 19, atomRank: 2)
!254 = !DILocation(line: 707, column: 25, scope: !238, atomGroup: 19, atomRank: 1)
!255 = !DILocation(line: 707, column: 5, scope: !238)
!256 = distinct !{!256, !257, !258, !259}
!257 = !DILocation(line: 707, column: 5, scope: !235)
!258 = !DILocation(line: 708, column: 39, scope: !235)
!259 = !{!"llvm.loop.mustprogress"}
!260 = !DILocation(line: 708, column: 39, scope: !235, atomGroup: 22, atomRank: 1)
!261 = !DILocation(line: 706, column: 37, scope: !230)
!262 = !DILocation(line: 706, column: 37, scope: !230, atomGroup: 21, atomRank: 2)
!263 = !DILocation(line: 706, column: 37, scope: !230, atomGroup: 21, atomRank: 1)
!264 = !DILocation(line: 706, column: 2, scope: !230)
!265 = distinct !{!265, !266, !267, !259}
!266 = !DILocation(line: 706, column: 2, scope: !227)
!267 = !DILocation(line: 708, column: 39, scope: !227)
!268 = !DILocation(line: 714, column: 9, scope: !183)
!269 = !DILocation(line: 716, column: 5, scope: !183)
!270 = !DILocation(line: 715, column: 9, scope: !183)
!271 = !DILocation(line: 718, column: 77, scope: !183)
!272 = !DILocation(line: 718, column: 83, scope: !183)
!273 = !DILocation(line: 718, column: 9, scope: !183)
!274 = !DILocation(line: 719, column: 9, scope: !183)
!275 = !DILocation(line: 720, column: 9, scope: !183)
!276 = !DILocation(line: 732, column: 17, scope: !277, atomGroup: 23, atomRank: 1)
!277 = distinct !DILexicalBlock(scope: !183, file: !3, line: 732, column: 2)
!278 = !DILocation(line: 732, column: 7, scope: !277)
!279 = !DILocation(line: 732, column: 22, scope: !280)
!280 = distinct !DILexicalBlock(scope: !277, file: !3, line: 732, column: 2)
!281 = !DILocation(line: 732, column: 34, scope: !280)
!282 = !DILocation(line: 732, column: 32, scope: !280, atomGroup: 24, atomRank: 1)
!283 = !DILocation(line: 732, column: 2, scope: !277, atomGroup: 25, atomRank: 1)
!284 = !DILocation(line: 735, column: 19, scope: !285, atomGroup: 26, atomRank: 1)
!285 = distinct !DILexicalBlock(scope: !286, file: !3, line: 735, column: 5)
!286 = distinct !DILexicalBlock(scope: !280, file: !3, line: 732, column: 54)
!287 = !DILocation(line: 735, column: 10, scope: !285)
!288 = !DILocation(line: 735, column: 24, scope: !289)
!289 = distinct !DILexicalBlock(scope: !285, file: !3, line: 735, column: 5)
!290 = !DILocation(line: 735, column: 33, scope: !289, atomGroup: 27, atomRank: 1)
!291 = !DILocation(line: 735, column: 5, scope: !285, atomGroup: 28, atomRank: 1)
!292 = !DILocation(line: 739, column: 22, scope: !293)
!293 = distinct !DILexicalBlock(scope: !289, file: !3, line: 735, column: 51)
!294 = !DILocation(line: 739, column: 37, scope: !293)
!295 = !DILocation(line: 739, column: 8, scope: !293)
!296 = !DILocation(line: 740, column: 29, scope: !293, atomGroup: 29, atomRank: 2)
!297 = !DILocation(line: 740, column: 14, scope: !293)
!298 = !DILocation(line: 740, column: 8, scope: !293)
!299 = !DILocation(line: 740, column: 27, scope: !293, atomGroup: 29, atomRank: 1)
!300 = !DILocation(line: 741, column: 29, scope: !293, atomGroup: 30, atomRank: 2)
!301 = !DILocation(line: 741, column: 14, scope: !293)
!302 = !DILocation(line: 741, column: 8, scope: !293)
!303 = !DILocation(line: 741, column: 27, scope: !293, atomGroup: 30, atomRank: 1)
!304 = !DILocation(line: 742, column: 5, scope: !293, atomGroup: 32, atomRank: 1)
!305 = !DILocation(line: 735, column: 47, scope: !289)
!306 = !DILocation(line: 735, column: 47, scope: !289, atomGroup: 31, atomRank: 2)
!307 = !DILocation(line: 735, column: 47, scope: !289, atomGroup: 31, atomRank: 1)
!308 = !DILocation(line: 735, column: 5, scope: !289)
!309 = distinct !{!309, !310, !311, !259}
!310 = !DILocation(line: 735, column: 5, scope: !285)
!311 = !DILocation(line: 742, column: 5, scope: !285)
!312 = !DILocation(line: 743, column: 14, scope: !286, atomGroup: 33, atomRank: 1)
!313 = !DILocation(line: 747, column: 19, scope: !286)
!314 = !DILocation(line: 747, column: 34, scope: !286)
!315 = !DILocation(line: 747, column: 5, scope: !286)
!316 = !DILocation(line: 748, column: 16, scope: !286, atomGroup: 34, atomRank: 2)
!317 = !DILocation(line: 748, column: 14, scope: !286, atomGroup: 34, atomRank: 1)
!318 = !DILocation(line: 752, column: 19, scope: !286)
!319 = !DILocation(line: 752, column: 34, scope: !286)
!320 = !DILocation(line: 752, column: 5, scope: !286)
!321 = !DILocation(line: 753, column: 16, scope: !286, atomGroup: 35, atomRank: 2)
!322 = !DILocation(line: 753, column: 14, scope: !286, atomGroup: 35, atomRank: 1)
!323 = !DILocation(line: 755, column: 20, scope: !286)
!324 = !DILocation(line: 755, column: 34, scope: !286)
!325 = !DILocation(line: 755, column: 32, scope: !286, atomGroup: 36, atomRank: 2)
!326 = !DILocation(line: 755, column: 18, scope: !286, atomGroup: 36, atomRank: 1)
!327 = !DILocation(line: 756, column: 24, scope: !286)
!328 = !DILocation(line: 756, column: 38, scope: !286)
!329 = !DILocation(line: 756, column: 36, scope: !286)
!330 = !DILocation(line: 757, column: 13, scope: !286)
!331 = !DILocation(line: 757, column: 9, scope: !286)
!332 = !DILocation(line: 757, column: 28, scope: !286)
!333 = !DILocation(line: 757, column: 26, scope: !286)
!334 = !DILocation(line: 756, column: 51, scope: !286)
!335 = !DILocation(line: 756, column: 21, scope: !286, atomGroup: 37, atomRank: 2)
!336 = !DILocation(line: 756, column: 15, scope: !286, atomGroup: 37, atomRank: 1)
!337 = !DILocation(line: 758, column: 20, scope: !286)
!338 = !DILocation(line: 758, column: 31, scope: !286)
!339 = !DILocation(line: 758, column: 29, scope: !286, atomGroup: 38, atomRank: 2)
!340 = !DILocation(line: 758, column: 18, scope: !286, atomGroup: 38, atomRank: 1)
!341 = !DILocation(line: 759, column: 22, scope: !286)
!342 = !DILocation(line: 759, column: 18, scope: !286, atomGroup: 39, atomRank: 2)
!343 = !DILocation(line: 759, column: 16, scope: !286, atomGroup: 39, atomRank: 1)
!344 = !DILocation(line: 763, column: 31, scope: !286)
!345 = !DILocation(line: 763, column: 44, scope: !286)
!346 = !DILocation(line: 763, column: 42, scope: !286)
!347 = !DILocation(line: 763, column: 28, scope: !286, atomGroup: 40, atomRank: 2)
!348 = !DILocation(line: 763, column: 16, scope: !286, atomGroup: 40, atomRank: 1)
!349 = !DILocation(line: 764, column: 13, scope: !286, atomGroup: 41, atomRank: 1)
!350 = !DILocation(line: 765, column: 18, scope: !286, atomGroup: 42, atomRank: 2)
!351 = !DILocation(line: 765, column: 16, scope: !286, atomGroup: 42, atomRank: 1)
!352 = !DILocation(line: 767, column: 2, scope: !286, atomGroup: 44, atomRank: 1)
!353 = !DILocation(line: 732, column: 50, scope: !280)
!354 = !DILocation(line: 732, column: 50, scope: !280, atomGroup: 43, atomRank: 2)
!355 = !DILocation(line: 732, column: 50, scope: !280, atomGroup: 43, atomRank: 1)
!356 = !DILocation(line: 732, column: 2, scope: !280)
!357 = distinct !{!357, !358, !359, !259}
!358 = !DILocation(line: 732, column: 2, scope: !277)
!359 = !DILocation(line: 767, column: 2, scope: !277)
!360 = !DILocation(line: 773, column: 28, scope: !183)
!361 = !DILocation(line: 773, column: 41, scope: !183)
!362 = !DILocation(line: 772, column: 9, scope: !183)
!363 = !DILocation(line: 775, column: 28, scope: !183)
!364 = !DILocation(line: 775, column: 41, scope: !183)
!365 = !DILocation(line: 774, column: 9, scope: !183)
!366 = !DILocation(line: 778, column: 5, scope: !183)
!367 = !DILocation(line: 776, column: 2, scope: !183)
!368 = !DILocation(line: 781, column: 5, scope: !183)
!369 = !DILocation(line: 779, column: 2, scope: !183)
!370 = !DILocation(line: 784, column: 5, scope: !183)
!371 = !DILocation(line: 782, column: 2, scope: !183)
!372 = !DILocation(line: 787, column: 5, scope: !183)
!373 = !DILocation(line: 785, column: 2, scope: !183)
!374 = !DILocation(line: 790, column: 5, scope: !183)
!375 = !DILocation(line: 788, column: 2, scope: !183)
!376 = !DILocation(line: 793, column: 5, scope: !183)
!377 = !DILocation(line: 791, column: 2, scope: !183)
!378 = !DILocation(line: 798, column: 9, scope: !183, atomGroup: 45, atomRank: 1)
!379 = !DILocation(line: 799, column: 9, scope: !380, atomGroup: 46, atomRank: 1)
!380 = distinct !DILexicalBlock(scope: !183, file: !3, line: 799, column: 2)
!381 = !DILocation(line: 799, column: 7, scope: !380)
!382 = !DILocation(line: 799, column: 14, scope: !383)
!383 = distinct !DILexicalBlock(scope: !380, file: !3, line: 799, column: 2)
!384 = !DILocation(line: 799, column: 16, scope: !383, atomGroup: 47, atomRank: 1)
!385 = !DILocation(line: 799, column: 2, scope: !380, atomGroup: 48, atomRank: 1)
!386 = !DILocation(line: 800, column: 23, scope: !387)
!387 = distinct !DILexicalBlock(scope: !388, file: !3, line: 800, column: 9)
!388 = distinct !DILexicalBlock(scope: !383, file: !3, line: 799, column: 26)
!389 = !DILocation(line: 800, column: 16, scope: !387)
!390 = !DILocation(line: 800, column: 34, scope: !387)
!391 = !DILocation(line: 800, column: 27, scope: !387)
!392 = !{!393, !393, i64 0}
!393 = !{!"p1 omnipotent char", !201, i64 0}
!394 = !DILocation(line: 800, column: 9, scope: !387)
!395 = !DILocation(line: 800, column: 38, scope: !387, atomGroup: 49, atomRank: 2)
!396 = !DILocation(line: 800, column: 38, scope: !387, atomGroup: 49, atomRank: 1)
!397 = !DILocation(line: 805, column: 60, scope: !398)
!398 = distinct !DILexicalBlock(scope: !387, file: !3, line: 800, column: 44)
!399 = !DILocation(line: 805, column: 62, scope: !398)
!400 = !DILocation(line: 805, column: 15, scope: !398)
!401 = !DILocation(line: 807, column: 52, scope: !398)
!402 = !DILocation(line: 807, column: 45, scope: !398)
!403 = !DILocation(line: 807, column: 15, scope: !398)
!404 = !DILocation(line: 808, column: 52, scope: !398)
!405 = !DILocation(line: 808, column: 45, scope: !398)
!406 = !DILocation(line: 808, column: 15, scope: !398)
!407 = !DILocation(line: 809, column: 15, scope: !398)
!408 = !DILocation(line: 810, column: 26, scope: !398)
!409 = !DILocation(line: 810, column: 19, scope: !398)
!410 = !DILocation(line: 810, column: 12, scope: !398, atomGroup: 50, atomRank: 3)
!411 = !DILocation(line: 810, column: 12, scope: !398, atomGroup: 50, atomRank: 2)
!412 = !DILocation(line: 810, column: 10, scope: !398, atomGroup: 50, atomRank: 1)
!413 = !DILocation(line: 811, column: 15, scope: !414, atomGroup: 51, atomRank: 1)
!414 = distinct !DILexicalBlock(scope: !398, file: !3, line: 811, column: 8)
!415 = !DILocation(line: 811, column: 13, scope: !414)
!416 = !DILocation(line: 811, column: 20, scope: !417)
!417 = distinct !DILexicalBlock(scope: !414, file: !3, line: 811, column: 8)
!418 = !DILocation(line: 811, column: 24, scope: !417)
!419 = !DILocation(line: 811, column: 22, scope: !417, atomGroup: 52, atomRank: 1)
!420 = !DILocation(line: 811, column: 8, scope: !414, atomGroup: 53, atomRank: 1)
!421 = !DILocation(line: 812, column: 38, scope: !422)
!422 = distinct !DILexicalBlock(scope: !417, file: !3, line: 811, column: 32)
!423 = !DILocation(line: 812, column: 31, scope: !422)
!424 = !DILocation(line: 812, column: 41, scope: !422)
!425 = !{!181, !181, i64 0}
!426 = !DILocation(line: 812, column: 54, scope: !422)
!427 = !DILocation(line: 812, column: 47, scope: !422)
!428 = !DILocation(line: 812, column: 57, scope: !422)
!429 = !DILocation(line: 812, column: 44, scope: !422)
!430 = !DILocation(line: 812, column: 18, scope: !422)
!431 = !DILocation(line: 813, column: 15, scope: !432)
!432 = distinct !DILexicalBlock(scope: !422, file: !3, line: 813, column: 8)
!433 = !DILocation(line: 813, column: 8, scope: !432)
!434 = !DILocation(line: 813, column: 18, scope: !432)
!435 = !DILocation(line: 813, column: 31, scope: !432)
!436 = !DILocation(line: 813, column: 24, scope: !432)
!437 = !DILocation(line: 813, column: 34, scope: !432)
!438 = !DILocation(line: 813, column: 21, scope: !432, atomGroup: 54, atomRank: 2)
!439 = !DILocation(line: 813, column: 21, scope: !432, atomGroup: 54, atomRank: 1)
!440 = !DILocation(line: 814, column: 13, scope: !432)
!441 = !DILocation(line: 814, column: 13, scope: !432, atomGroup: 55, atomRank: 2)
!442 = !DILocation(line: 814, column: 13, scope: !432, atomGroup: 55, atomRank: 1)
!443 = !DILocation(line: 814, column: 7, scope: !432)
!444 = !DILocation(line: 815, column: 8, scope: !422, atomGroup: 57, atomRank: 1)
!445 = !DILocation(line: 811, column: 28, scope: !417)
!446 = !DILocation(line: 811, column: 28, scope: !417, atomGroup: 56, atomRank: 2)
!447 = !DILocation(line: 811, column: 28, scope: !417, atomGroup: 56, atomRank: 1)
!448 = !DILocation(line: 811, column: 8, scope: !417)
!449 = distinct !{!449, !450, !451, !259}
!450 = !DILocation(line: 811, column: 8, scope: !414)
!451 = !DILocation(line: 815, column: 8, scope: !414)
!452 = !DILocation(line: 816, column: 15, scope: !398)
!453 = !DILocation(line: 817, column: 5, scope: !398)
!454 = !DILocation(line: 818, column: 2, scope: !388, atomGroup: 59, atomRank: 1)
!455 = !DILocation(line: 799, column: 22, scope: !383)
!456 = !DILocation(line: 799, column: 22, scope: !383, atomGroup: 58, atomRank: 2)
!457 = !DILocation(line: 799, column: 22, scope: !383, atomGroup: 58, atomRank: 1)
!458 = !DILocation(line: 799, column: 2, scope: !383)
!459 = distinct !{!459, !460, !461, !259}
!460 = !DILocation(line: 799, column: 2, scope: !380)
!461 = !DILocation(line: 818, column: 2, scope: !380)
!462 = !DILocation(line: 822, column: 6, scope: !463)
!463 = distinct !DILexicalBlock(scope: !183, file: !3, line: 822, column: 6)
!464 = !DILocation(line: 822, column: 13, scope: !463, atomGroup: 60, atomRank: 2)
!465 = !DILocation(line: 822, column: 13, scope: !463, atomGroup: 60, atomRank: 1)
!466 = !DILocation(line: 824, column: 15, scope: !467)
!467 = distinct !DILexicalBlock(scope: !463, file: !3, line: 822, column: 18)
!468 = !DILocation(line: 824, column: 23, scope: !467)
!469 = !DILocation(line: 824, column: 30, scope: !467)
!470 = !DILocation(line: 823, column: 12, scope: !467)
!471 = !DILocation(line: 825, column: 2, scope: !467)
!472 = !DILocation(line: 826, column: 12, scope: !463)
!473 = !DILocation(line: 829, column: 1, scope: !183)
!474 = !DILocation(line: 828, column: 2, scope: !183, atomGroup: 62, atomRank: 1)
!475 = !DISubprogram(name: "printf", scope: !476, file: !476, line: 370, type: !477, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!476 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!477 = !DISubroutineType(types: !478)
!478 = !{!136, !479, null}
!479 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !480)
!480 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !481, size: 64)
!481 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
!482 = distinct !DISubprogram(name: "trace_line", scope: !3, file: !3, line: 651, type: !483, scopeLine: 654, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !485, keyInstructions: true)
!483 = !DISubroutineType(types: !484)
!484 = !{!136, !136, !96}
!485 = !{!486, !487, !488}
!486 = !DILocalVariable(name: "line", arg: 1, scope: !482, file: !3, line: 652, type: !136)
!487 = !DILocalVariable(name: "ray_h", arg: 2, scope: !482, file: !3, line: 653, type: !96)
!488 = !DILocalVariable(name: "i", scope: !482, file: !3, line: 655, type: !136)
!489 = !DILocation(line: 652, column: 5, scope: !482)
!490 = !DILocation(line: 653, column: 8, scope: !482)
!491 = !DILocation(line: 655, column: 2, scope: !482)
!492 = !DILocation(line: 655, column: 6, scope: !482)
!493 = !DILocation(line: 657, column: 18, scope: !482, atomGroup: 1, atomRank: 1)
!494 = !DILocation(line: 658, column: 15, scope: !482, atomGroup: 2, atomRank: 2)
!495 = !DILocation(line: 658, column: 13, scope: !482, atomGroup: 2, atomRank: 1)
!496 = !DILocation(line: 659, column: 13, scope: !482, atomGroup: 3, atomRank: 1)
!497 = !DILocation(line: 661, column: 9, scope: !498, atomGroup: 4, atomRank: 1)
!498 = distinct !DILexicalBlock(scope: !482, file: !3, line: 661, column: 2)
!499 = !DILocation(line: 661, column: 7, scope: !498)
!500 = !DILocation(line: 661, column: 14, scope: !501)
!501 = distinct !DILexicalBlock(scope: !498, file: !3, line: 661, column: 2)
!502 = !DILocation(line: 661, column: 19, scope: !501)
!503 = !DILocation(line: 661, column: 16, scope: !501, atomGroup: 5, atomRank: 1)
!504 = !DILocation(line: 661, column: 2, scope: !498, atomGroup: 6, atomRank: 1)
!505 = !DILocation(line: 662, column: 29, scope: !506)
!506 = distinct !DILexicalBlock(scope: !501, file: !3, line: 661, column: 42)
!507 = !DILocation(line: 662, column: 27, scope: !506)
!508 = !DILocation(line: 662, column: 27, scope: !506, atomGroup: 7, atomRank: 2)
!509 = !DILocation(line: 662, column: 25, scope: !506, atomGroup: 7, atomRank: 1)
!510 = !DILocation(line: 663, column: 18, scope: !506)
!511 = !DILocation(line: 663, column: 16, scope: !506)
!512 = !DILocation(line: 663, column: 16, scope: !506, atomGroup: 8, atomRank: 2)
!513 = !DILocation(line: 663, column: 14, scope: !506, atomGroup: 8, atomRank: 1)
!514 = !DILocation(line: 664, column: 9, scope: !515)
!515 = distinct !DILexicalBlock(scope: !506, file: !3, line: 664, column: 9)
!516 = !DILocation(line: 664, column: 18, scope: !515, atomGroup: 9, atomRank: 2)
!517 = !DILocation(line: 664, column: 18, scope: !515, atomGroup: 9, atomRank: 1)
!518 = !DILocation(line: 665, column: 19, scope: !515)
!519 = !DILocation(line: 665, column: 32, scope: !515)
!520 = !DILocation(line: 666, column: 18, scope: !515)
!521 = !DILocation(line: 666, column: 4, scope: !515)
!522 = !DILocation(line: 665, column: 49, scope: !515)
!523 = !DILocation(line: 667, column: 5, scope: !515)
!524 = !DILocation(line: 667, column: 24, scope: !515)
!525 = !DILocation(line: 667, column: 22, scope: !515)
!526 = !DILocation(line: 666, column: 25, scope: !515)
!527 = !DILocation(line: 667, column: 49, scope: !515)
!528 = !DILocation(line: 667, column: 47, scope: !515)
!529 = !DILocation(line: 667, column: 55, scope: !515)
!530 = !DILocation(line: 668, column: 6, scope: !515)
!531 = !DILocation(line: 668, column: 4, scope: !515)
!532 = !DILocation(line: 667, column: 62, scope: !515)
!533 = !DILocation(line: 665, column: 28, scope: !515, atomGroup: 10, atomRank: 2)
!534 = !DILocation(line: 665, column: 17, scope: !515, atomGroup: 10, atomRank: 1)
!535 = !DILocation(line: 665, column: 8, scope: !515)
!536 = !DILocation(line: 669, column: 5, scope: !506)
!537 = !DILocation(line: 670, column: 18, scope: !506, atomGroup: 11, atomRank: 2)
!538 = !DILocation(line: 670, column: 16, scope: !506, atomGroup: 11, atomRank: 1)
!539 = !DILocation(line: 671, column: 9, scope: !540)
!540 = distinct !DILexicalBlock(scope: !506, file: !3, line: 671, column: 9)
!541 = !DILocation(line: 671, column: 13, scope: !540)
!542 = !DILocation(line: 671, column: 11, scope: !540, atomGroup: 12, atomRank: 2)
!543 = !DILocation(line: 671, column: 11, scope: !540, atomGroup: 12, atomRank: 1)
!544 = !DILocation(line: 672, column: 26, scope: !540)
!545 = !DILocation(line: 672, column: 46, scope: !540)
!546 = !DILocation(line: 672, column: 44, scope: !540)
!547 = !DILocation(line: 672, column: 42, scope: !540, atomGroup: 13, atomRank: 2)
!548 = !DILocation(line: 672, column: 24, scope: !540, atomGroup: 13, atomRank: 1)
!549 = !DILocation(line: 672, column: 8, scope: !540)
!550 = !DILocation(line: 673, column: 2, scope: !506, atomGroup: 15, atomRank: 1)
!551 = !DILocation(line: 661, column: 38, scope: !501)
!552 = !DILocation(line: 661, column: 38, scope: !501, atomGroup: 14, atomRank: 2)
!553 = !DILocation(line: 661, column: 38, scope: !501, atomGroup: 14, atomRank: 1)
!554 = !DILocation(line: 661, column: 2, scope: !501)
!555 = distinct !{!555, !556, !557, !259}
!556 = !DILocation(line: 661, column: 2, scope: !498)
!557 = !DILocation(line: 673, column: 2, scope: !498)
!558 = !DILocation(line: 674, column: 1, scope: !482)
!559 = !DILocation(line: 674, column: 1, scope: !482, atomGroup: 16, atomRank: 2)
!560 = !DILocation(line: 674, column: 1, scope: !482, atomGroup: 16, atomRank: 1)
!561 = !DISubprogram(name: "sin", scope: !562, file: !562, line: 64, type: !563, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!562 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/mathcalls.h", directory: "", checksumkind: CSK_MD5, checksum: "c7445dc6a6cd37d12b4fe7a1fc71c2cd")
!563 = !DISubroutineType(types: !564)
!564 = !{!96, !96}
!565 = !DISubprogram(name: "sprintf", scope: !476, file: !476, line: 372, type: !566, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!566 = !DISubroutineType(types: !567)
!567 = !{!136, !568, !479, null}
!568 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !170)
!569 = !DISubprogram(name: "strcmp", scope: !570, file: !570, line: 171, type: !571, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!570 = !DIFile(filename: "/usr/include/string.h", directory: "", checksumkind: CSK_MD5, checksum: "8e7f7b2630e2d1b8371fa02bb6c8e6f8")
!571 = !DISubroutineType(types: !572)
!572 = !{!136, !480, !480}
!573 = !DISubprogram(name: "strlen", scope: !570, file: !570, line: 439, type: !574, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!574 = !DISubroutineType(types: !575)
!575 = !{!576, !480}
!576 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!577 = distinct !DISubprogram(name: "transit_surface", scope: !3, file: !3, line: 586, type: !578, scopeLine: 586, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !580, keyInstructions: true)
!578 = !DISubroutineType(types: !579)
!579 = !{null}
!580 = !{!581, !582, !583, !584, !585, !586}
!581 = !DILocalVariable(name: "iang", scope: !577, file: !3, line: 587, type: !96)
!582 = !DILocalVariable(name: "rang", scope: !577, file: !3, line: 588, type: !96)
!583 = !DILocalVariable(name: "iang_sin", scope: !577, file: !3, line: 589, type: !96)
!584 = !DILocalVariable(name: "rang_sin", scope: !577, file: !3, line: 590, type: !96)
!585 = !DILocalVariable(name: "old_axis_slope_angle", scope: !577, file: !3, line: 591, type: !96)
!586 = !DILocalVariable(name: "sagitta", scope: !577, file: !3, line: 591, type: !96)
!587 = !DILocation(line: 587, column: 2, scope: !577)
!588 = !DILocation(line: 587, column: 9, scope: !577)
!589 = !DILocation(line: 588, column: 9, scope: !577)
!590 = !DILocation(line: 589, column: 9, scope: !577)
!591 = !DILocation(line: 590, column: 9, scope: !577)
!592 = !DILocation(line: 591, column: 9, scope: !577)
!593 = !DILocation(line: 591, column: 31, scope: !577)
!594 = !DILocation(line: 593, column: 6, scope: !595)
!595 = distinct !DILexicalBlock(scope: !577, file: !3, line: 593, column: 6)
!596 = !DILocation(line: 593, column: 6, scope: !595, atomGroup: 1, atomRank: 2)
!597 = !DILocation(line: 593, column: 6, scope: !595, atomGroup: 1, atomRank: 1)
!598 = !DILocation(line: 594, column: 9, scope: !599)
!599 = distinct !DILexicalBlock(scope: !600, file: !3, line: 594, column: 9)
!600 = distinct !DILexicalBlock(scope: !595, file: !3, line: 593, column: 16)
!601 = !DILocation(line: 594, column: 29, scope: !599, atomGroup: 2, atomRank: 2)
!602 = !DILocation(line: 594, column: 29, scope: !599, atomGroup: 2, atomRank: 1)
!603 = !DILocation(line: 595, column: 12, scope: !604)
!604 = distinct !DILexicalBlock(scope: !605, file: !3, line: 595, column: 12)
!605 = distinct !DILexicalBlock(scope: !599, file: !3, line: 594, column: 37)
!606 = !DILocation(line: 595, column: 28, scope: !604, atomGroup: 3, atomRank: 2)
!607 = !DILocation(line: 595, column: 28, scope: !604, atomGroup: 3, atomRank: 1)
!608 = !DILocation(line: 596, column: 21, scope: !609, atomGroup: 4, atomRank: 1)
!609 = distinct !DILexicalBlock(scope: !604, file: !3, line: 595, column: 36)
!610 = !DILocation(line: 597, column: 15, scope: !609)
!611 = !DILocation(line: 597, column: 28, scope: !609)
!612 = !DILocation(line: 597, column: 26, scope: !609, atomGroup: 5, atomRank: 2)
!613 = !DILocation(line: 597, column: 13, scope: !609, atomGroup: 5, atomRank: 1)
!614 = !DILocation(line: 598, column: 8, scope: !609)
!615 = !DILocation(line: 599, column: 17, scope: !604)
!616 = !DILocation(line: 600, column: 7, scope: !604)
!617 = !DILocation(line: 599, column: 33, scope: !604)
!618 = !DILocation(line: 600, column: 30, scope: !604)
!619 = !DILocation(line: 600, column: 28, scope: !604)
!620 = !DILocation(line: 601, column: 7, scope: !604)
!621 = !DILocation(line: 600, column: 51, scope: !604, atomGroup: 6, atomRank: 2)
!622 = !DILocation(line: 599, column: 13, scope: !604, atomGroup: 6, atomRank: 1)
!623 = !DILocation(line: 603, column: 20, scope: !605)
!624 = !DILocation(line: 603, column: 33, scope: !605)
!625 = !DILocation(line: 603, column: 31, scope: !605)
!626 = !DILocation(line: 604, column: 4, scope: !605)
!627 = !DILocation(line: 603, column: 43, scope: !605, atomGroup: 7, atomRank: 2)
!628 = !DILocation(line: 603, column: 17, scope: !605, atomGroup: 7, atomRank: 1)
!629 = !DILocation(line: 605, column: 31, scope: !605, atomGroup: 8, atomRank: 2)
!630 = !DILocation(line: 605, column: 29, scope: !605, atomGroup: 8, atomRank: 1)
!631 = !DILocation(line: 606, column: 27, scope: !605)
!632 = !DILocation(line: 607, column: 4, scope: !605)
!633 = !DILocation(line: 606, column: 44, scope: !605)
!634 = !DILocation(line: 607, column: 15, scope: !605)
!635 = !DILocation(line: 607, column: 13, scope: !605, atomGroup: 9, atomRank: 2)
!636 = !DILocation(line: 606, column: 25, scope: !605, atomGroup: 9, atomRank: 1)
!637 = !DILocation(line: 608, column: 12, scope: !638)
!638 = distinct !DILexicalBlock(scope: !605, file: !3, line: 608, column: 12)
!639 = !DILocation(line: 608, column: 28, scope: !638, atomGroup: 10, atomRank: 2)
!640 = !DILocation(line: 608, column: 28, scope: !638, atomGroup: 10, atomRank: 1)
!641 = !DILocation(line: 609, column: 17, scope: !638)
!642 = !DILocation(line: 609, column: 35, scope: !638)
!643 = !DILocation(line: 609, column: 33, scope: !638, atomGroup: 11, atomRank: 2)
!644 = !DILocation(line: 609, column: 15, scope: !638, atomGroup: 11, atomRank: 1)
!645 = !DILocation(line: 609, column: 4, scope: !638)
!646 = !DILocation(line: 610, column: 26, scope: !605)
!647 = !DILocation(line: 610, column: 39, scope: !605)
!648 = !DILocation(line: 610, column: 37, scope: !605, atomGroup: 12, atomRank: 2)
!649 = !DILocation(line: 610, column: 24, scope: !605, atomGroup: 12, atomRank: 1)
!650 = !DILocation(line: 611, column: 8, scope: !605, atomGroup: 13, atomRank: 1)
!651 = !DILocation(line: 613, column: 23, scope: !600)
!652 = !DILocation(line: 613, column: 42, scope: !600)
!653 = !DILocation(line: 613, column: 53, scope: !600)
!654 = !DILocation(line: 613, column: 51, scope: !600)
!655 = !DILocation(line: 613, column: 39, scope: !600, atomGroup: 14, atomRank: 2)
!656 = !DILocation(line: 613, column: 21, scope: !600, atomGroup: 14, atomRank: 1)
!657 = !DILocation(line: 614, column: 24, scope: !600)
!658 = !DILocation(line: 614, column: 44, scope: !600)
!659 = !DILocation(line: 614, column: 57, scope: !600)
!660 = !DILocation(line: 614, column: 55, scope: !600)
!661 = !DILocation(line: 614, column: 41, scope: !600, atomGroup: 15, atomRank: 2)
!662 = !DILocation(line: 614, column: 22, scope: !600, atomGroup: 15, atomRank: 1)
!663 = !DILocation(line: 615, column: 5, scope: !600, atomGroup: 16, atomRank: 1)
!664 = !DILocation(line: 618, column: 6, scope: !665)
!665 = distinct !DILexicalBlock(scope: !577, file: !3, line: 618, column: 6)
!666 = !DILocation(line: 618, column: 26, scope: !665, atomGroup: 17, atomRank: 2)
!667 = !DILocation(line: 618, column: 26, scope: !665, atomGroup: 17, atomRank: 1)
!668 = !DILocation(line: 619, column: 9, scope: !669)
!669 = distinct !DILexicalBlock(scope: !670, file: !3, line: 619, column: 9)
!670 = distinct !DILexicalBlock(scope: !665, file: !3, line: 618, column: 34)
!671 = !DILocation(line: 619, column: 25, scope: !669, atomGroup: 18, atomRank: 2)
!672 = !DILocation(line: 619, column: 25, scope: !669, atomGroup: 18, atomRank: 1)
!673 = !DILocation(line: 620, column: 25, scope: !674, atomGroup: 19, atomRank: 1)
!674 = distinct !DILexicalBlock(scope: !669, file: !3, line: 619, column: 33)
!675 = !DILocation(line: 621, column: 19, scope: !674)
!676 = !DILocation(line: 621, column: 32, scope: !674)
!677 = !DILocation(line: 621, column: 30, scope: !674, atomGroup: 20, atomRank: 2)
!678 = !DILocation(line: 621, column: 17, scope: !674, atomGroup: 20, atomRank: 1)
!679 = !DILocation(line: 622, column: 5, scope: !674)
!680 = !DILocation(line: 623, column: 21, scope: !681)
!681 = distinct !DILexicalBlock(scope: !669, file: !3, line: 622, column: 12)
!682 = !DILocation(line: 624, column: 4, scope: !681)
!683 = !DILocation(line: 623, column: 37, scope: !681)
!684 = !DILocation(line: 624, column: 27, scope: !681)
!685 = !DILocation(line: 624, column: 25, scope: !681)
!686 = !DILocation(line: 625, column: 8, scope: !681)
!687 = !DILocation(line: 625, column: 4, scope: !681)
!688 = !DILocation(line: 624, column: 48, scope: !681, atomGroup: 21, atomRank: 2)
!689 = !DILocation(line: 623, column: 17, scope: !681, atomGroup: 21, atomRank: 1)
!690 = !DILocation(line: 627, column: 17, scope: !670)
!691 = !DILocation(line: 627, column: 12, scope: !670, atomGroup: 22, atomRank: 2)
!692 = !DILocation(line: 627, column: 10, scope: !670, atomGroup: 22, atomRank: 1)
!693 = !DILocation(line: 628, column: 17, scope: !670)
!694 = !DILocation(line: 628, column: 30, scope: !670)
!695 = !DILocation(line: 628, column: 28, scope: !670)
!696 = !DILocation(line: 629, column: 8, scope: !670)
!697 = !DILocation(line: 628, column: 40, scope: !670, atomGroup: 23, atomRank: 2)
!698 = !DILocation(line: 628, column: 14, scope: !670, atomGroup: 23, atomRank: 1)
!699 = !DILocation(line: 630, column: 28, scope: !670, atomGroup: 24, atomRank: 2)
!700 = !DILocation(line: 630, column: 26, scope: !670, atomGroup: 24, atomRank: 1)
!701 = !DILocation(line: 631, column: 24, scope: !670)
!702 = !DILocation(line: 632, column: 8, scope: !670)
!703 = !DILocation(line: 631, column: 41, scope: !670)
!704 = !DILocation(line: 632, column: 20, scope: !670)
!705 = !DILocation(line: 632, column: 15, scope: !670)
!706 = !DILocation(line: 632, column: 13, scope: !670, atomGroup: 25, atomRank: 2)
!707 = !DILocation(line: 631, column: 22, scope: !670, atomGroup: 25, atomRank: 1)
!708 = !DILocation(line: 633, column: 20, scope: !670)
!709 = !DILocation(line: 633, column: 43, scope: !670)
!710 = !DILocation(line: 633, column: 41, scope: !670)
!711 = !DILocation(line: 633, column: 49, scope: !670)
!712 = !DILocation(line: 633, column: 15, scope: !670, atomGroup: 26, atomRank: 2)
!713 = !DILocation(line: 633, column: 13, scope: !670, atomGroup: 26, atomRank: 1)
!714 = !DILocation(line: 634, column: 21, scope: !670)
!715 = !DILocation(line: 634, column: 19, scope: !670)
!716 = !DILocation(line: 634, column: 41, scope: !670)
!717 = !DILocation(line: 634, column: 40, scope: !670)
!718 = !DILocation(line: 634, column: 49, scope: !670)
!719 = !DILocation(line: 634, column: 48, scope: !670, atomGroup: 27, atomRank: 2)
!720 = !DILocation(line: 634, column: 13, scope: !670, atomGroup: 27, atomRank: 1)
!721 = !DILocation(line: 635, column: 25, scope: !670)
!722 = !DILocation(line: 636, column: 8, scope: !670)
!723 = !DILocation(line: 636, column: 31, scope: !670)
!724 = !DILocation(line: 636, column: 29, scope: !670)
!725 = !DILocation(line: 635, column: 47, scope: !670)
!726 = !DILocation(line: 635, column: 45, scope: !670)
!727 = !DILocation(line: 637, column: 12, scope: !670)
!728 = !DILocation(line: 637, column: 8, scope: !670)
!729 = !DILocation(line: 637, column: 33, scope: !670)
!730 = !DILocation(line: 637, column: 31, scope: !670, atomGroup: 28, atomRank: 2)
!731 = !DILocation(line: 635, column: 21, scope: !670, atomGroup: 28, atomRank: 1)
!732 = !DILocation(line: 638, column: 5, scope: !670, atomGroup: 29, atomRank: 1)
!733 = !DILocation(line: 641, column: 16, scope: !577)
!734 = !DILocation(line: 641, column: 29, scope: !577)
!735 = !DILocation(line: 641, column: 27, scope: !577)
!736 = !DILocation(line: 642, column: 9, scope: !577)
!737 = !DILocation(line: 642, column: 5, scope: !577)
!738 = !DILocation(line: 641, column: 39, scope: !577)
!739 = !DILocation(line: 641, column: 10, scope: !577)
!740 = !DILocation(line: 641, column: 9, scope: !577, atomGroup: 30, atomRank: 2)
!741 = !DILocation(line: 641, column: 7, scope: !577, atomGroup: 30, atomRank: 1)
!742 = !DILocation(line: 643, column: 20, scope: !577)
!743 = !DILocation(line: 643, column: 40, scope: !577)
!744 = !DILocation(line: 644, column: 10, scope: !577)
!745 = !DILocation(line: 644, column: 9, scope: !577)
!746 = !DILocation(line: 644, column: 5, scope: !577)
!747 = !DILocation(line: 643, column: 49, scope: !577)
!748 = !DILocation(line: 644, column: 20, scope: !577)
!749 = !DILocation(line: 645, column: 9, scope: !577)
!750 = !DILocation(line: 645, column: 5, scope: !577)
!751 = !DILocation(line: 644, column: 31, scope: !577)
!752 = !DILocation(line: 644, column: 17, scope: !577)
!753 = !DILocation(line: 643, column: 36, scope: !577, atomGroup: 31, atomRank: 2)
!754 = !DILocation(line: 643, column: 18, scope: !577, atomGroup: 31, atomRank: 1)
!755 = !DILocation(line: 646, column: 22, scope: !577)
!756 = !DILocation(line: 646, column: 21, scope: !577, atomGroup: 32, atomRank: 2)
!757 = !DILocation(line: 646, column: 19, scope: !577, atomGroup: 32, atomRank: 1)
!758 = !DILocation(line: 647, column: 1, scope: !577)
!759 = !DILocation(line: 647, column: 1, scope: !577, atomGroup: 33, atomRank: 1)
!760 = !DISubprogram(name: "asin", scope: !562, file: !562, line: 55, type: !563, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!761 = !DISubprogram(name: "tan", scope: !562, file: !562, line: 66, type: !563, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!762 = !DISubprogram(name: "cos", scope: !562, file: !562, line: 62, type: !563, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
