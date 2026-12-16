; @source: tests/e2e/src/float/fp_classify_select.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/fp_classify_select.c'
source_filename = "tests/e2e/src/float/fp_classify_select.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@vals = internal global [10 x double] [double 0.000000e+00, double -0.000000e+00, double 1.000000e+00, double -2.500000e+00, double 1.000000e-310, double -1.000000e-310, double 1.000000e+308, double +inf, double -inf, double +qnan], align 16
@.str = private unnamed_addr constant [68 x i8] c"%d: nan %d inf %d fin %d norm %d sign %d class %d fabs %g cs %g %g\0A\00", align 1
@.str.1 = private unnamed_addr constant [14 x i8] c" %d%d%d%d%d%d\00", align 1
@.str.2 = private unnamed_addr constant [3 x i8] c"%d\00", align 1
@.str.3 = private unnamed_addr constant [8 x i8] c"[%g %g]\00", align 1
@.str.4 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@fvals = internal global [9 x float] [float 0.000000e+00, float -0.000000e+00, float 1.000000e+00, float -2.500000e+00, float 9.999940e-41, float 3.000000e+38, float +inf, float -inf, float +qnan], align 16
@.str.5 = private unnamed_addr constant [56 x i8] c"f%d: nan %d inf %d fin %d norm %d sign %d fabs %g cs %g\00", align 1
@.str.6 = private unnamed_addr constant [8 x i8] c" %d%d%g\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca double, align 8
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  %7 = alloca double, align 8
  %8 = alloca double, align 8
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca float, align 4
  %13 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  store i32 10, ptr %2, align 4
  store i32 0, ptr %3, align 4
  br label %14

14:                                               ; preds = %141, %0
  %15 = load i32, ptr %3, align 4
  %16 = load i32, ptr %2, align 4
  %17 = icmp slt i32 %15, %16
  br i1 %17, label %18, label %144

18:                                               ; preds = %14
  %19 = load i32, ptr %3, align 4
  %20 = sext i32 %19 to i64
  %21 = getelementptr inbounds [10 x double], ptr @vals, i64 0, i64 %20
  %22 = load volatile double, ptr %21, align 8
  store double %22, ptr %4, align 8
  %23 = load i32, ptr %3, align 4
  %24 = load double, ptr %4, align 8
  %25 = call i1 @llvm.is.fpclass.f64(double %24, /* (nan) */ i32 3)
  %26 = zext i1 %25 to i32
  %27 = icmp ne i32 %26, 0
  %28 = zext i1 %27 to i32
  %29 = load double, ptr %4, align 8
  %30 = call double @llvm.fabs.f64(double %29) #3
  %31 = fcmp oeq double %30, +inf
  %32 = bitcast double %29 to i64
  %33 = icmp slt i64 %32, 0
  %34 = select i1 %33, i32 -1, i32 1
  %35 = select i1 %31, i32 %34, i32 0
  %36 = icmp ne i32 %35, 0
  %37 = zext i1 %36 to i32
  %38 = load double, ptr %4, align 8
  %39 = call i1 @llvm.is.fpclass.f64(double %38, /* (zero sub norm) */ i32 504)
  %40 = zext i1 %39 to i32
  %41 = icmp ne i32 %40, 0
  %42 = zext i1 %41 to i32
  %43 = load double, ptr %4, align 8
  %44 = call i1 @llvm.is.fpclass.f64(double %43, /* (norm) */ i32 264)
  %45 = zext i1 %44 to i32
  %46 = icmp ne i32 %45, 0
  %47 = zext i1 %46 to i32
  %48 = load double, ptr %4, align 8
  %49 = bitcast double %48 to i64
  %50 = icmp slt i64 %49, 0
  %51 = zext i1 %50 to i32
  %52 = icmp ne i32 %51, 0
  %53 = zext i1 %52 to i32
  %54 = load double, ptr %4, align 8
  %55 = fcmp oeq double %54, 0.000000e+00
  br i1 %55, label %56, label %131

56:                                               ; preds = %136, %133, %131, %18
  %57 = phi i32 [ 2, %18 ], [ 0, %131 ], [ 1, %133 ], [ %138, %136 ]
  %58 = load double, ptr %4, align 8
  %59 = call double @llvm.fabs.f64(double %58)
  %60 = load double, ptr %4, align 8
  %61 = call double @llvm.copysign.f64(double 3.000000e+00, double %60)
  %62 = load double, ptr %4, align 8
  %63 = call double @llvm.copysign.f64(double %62, double -1.000000e+00)
  %64 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %23, i32 noundef %28, i32 noundef %37, i32 noundef %42, i32 noundef %47, i32 noundef %53, i32 noundef %57, double noundef %59, double noundef %61, double noundef %63)
  store i32 0, ptr %5, align 4
  br label %65

65:                                               ; preds = %128, %56
  %66 = load i32, ptr %5, align 4
  %67 = load i32, ptr %2, align 4
  %68 = icmp slt i32 %66, %67
  br i1 %68, label %69, label %139

69:                                               ; preds = %65
  %70 = load i32, ptr %5, align 4
  %71 = sext i32 %70 to i64
  %72 = getelementptr inbounds [10 x double], ptr @vals, i64 0, i64 %71
  %73 = load volatile double, ptr %72, align 8
  store double %73, ptr %6, align 8
  %74 = load double, ptr %4, align 8
  %75 = load double, ptr %6, align 8
  %76 = fcmp olt double %74, %75
  %77 = zext i1 %76 to i32
  %78 = load double, ptr %4, align 8
  %79 = load double, ptr %6, align 8
  %80 = fcmp ole double %78, %79
  %81 = zext i1 %80 to i32
  %82 = load double, ptr %4, align 8
  %83 = load double, ptr %6, align 8
  %84 = fcmp ogt double %82, %83
  %85 = zext i1 %84 to i32
  %86 = load double, ptr %4, align 8
  %87 = load double, ptr %6, align 8
  %88 = fcmp oge double %86, %87
  %89 = zext i1 %88 to i32
  %90 = load double, ptr %4, align 8
  %91 = load double, ptr %6, align 8
  %92 = fcmp oeq double %90, %91
  %93 = zext i1 %92 to i32
  %94 = load double, ptr %4, align 8
  %95 = load double, ptr %6, align 8
  %96 = fcmp une double %94, %95
  %97 = zext i1 %96 to i32
  %98 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %77, i32 noundef %81, i32 noundef %85, i32 noundef %89, i32 noundef %93, i32 noundef %97)
  %99 = load double, ptr %4, align 8
  store double %99, ptr %7, align 8
  %100 = load double, ptr %6, align 8
  store double %100, ptr %8, align 8
  %101 = load double, ptr %7, align 8
  %102 = load double, ptr %8, align 8
  %103 = fcmp une double %101, %102
  br i1 %103, label %104, label %114

104:                                              ; preds = %69
  %105 = load double, ptr %7, align 8
  %106 = load double, ptr %7, align 8
  %107 = fcmp une double %105, %106
  br i1 %107, label %112, label %108

108:                                              ; preds = %104
  %109 = load double, ptr %8, align 8
  %110 = load double, ptr %8, align 8
  %111 = fcmp une double %109, %110
  br label %112

112:                                              ; preds = %108, %104
  %113 = phi i1 [ true, %104 ], [ %111, %108 ]
  br label %114

114:                                              ; preds = %112, %69
  %115 = phi i1 [ false, %69 ], [ %113, %112 ]
  %116 = zext i1 %115 to i32
  store i32 %116, ptr %9, align 4
  %117 = load i32, ptr %9, align 4
  %118 = icmp ne i32 %117, 0
  %119 = zext i1 %118 to i32
  %120 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %119)
  %121 = load double, ptr %4, align 8
  %122 = load double, ptr %6, align 8
  %123 = call double @pick(double noundef %121, double noundef %122)
  %124 = load double, ptr %4, align 8
  %125 = load double, ptr %6, align 8
  %126 = call double @pick2(double noundef %124, double noundef %125)
  %127 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %123, double noundef %126)
  br label %128

128:                                              ; preds = %114
  %129 = load i32, ptr %5, align 4
  %130 = add nsw i32 %129, 1
  store i32 %130, ptr %5, align 4
  br label %65, !llvm.loop !5

131:                                              ; preds = %18
  %132 = fcmp uno double %54, %54
  br i1 %132, label %56, label %133

133:                                              ; preds = %131
  %134 = call double @llvm.fabs.f64(double %54) #3
  %135 = fcmp oeq double %134, +inf
  br i1 %135, label %56, label %136

136:                                              ; preds = %133
  %137 = fcmp uge double %134, f0x0010000000000000
  %138 = select i1 %137, i32 4, i32 3
  br label %56

139:                                              ; preds = %65
  %140 = call i32 (ptr, ...) @printf(ptr noundef @.str.4)
  br label %141

141:                                              ; preds = %139
  %142 = load i32, ptr %3, align 4
  %143 = add nsw i32 %142, 1
  store i32 %143, ptr %3, align 4
  br label %14, !llvm.loop !7

144:                                              ; preds = %14
  store i32 9, ptr %10, align 4
  store i32 0, ptr %11, align 4
  br label %145

145:                                              ; preds = %224, %144
  %146 = load i32, ptr %11, align 4
  %147 = load i32, ptr %10, align 4
  %148 = icmp slt i32 %146, %147
  br i1 %148, label %149, label %227

149:                                              ; preds = %145
  %150 = load i32, ptr %11, align 4
  %151 = sext i32 %150 to i64
  %152 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %151
  %153 = load volatile float, ptr %152, align 4
  store float %153, ptr %12, align 4
  %154 = load i32, ptr %11, align 4
  %155 = load float, ptr %12, align 4
  %156 = call i1 @llvm.is.fpclass.f32(float %155, /* (nan) */ i32 3)
  %157 = zext i1 %156 to i32
  %158 = icmp ne i32 %157, 0
  %159 = zext i1 %158 to i32
  %160 = load float, ptr %12, align 4
  %161 = call float @llvm.fabs.f32(float %160) #3
  %162 = fcmp oeq float %161, +inf
  %163 = bitcast float %160 to i32
  %164 = icmp slt i32 %163, 0
  %165 = select i1 %164, i32 -1, i32 1
  %166 = select i1 %162, i32 %165, i32 0
  %167 = icmp ne i32 %166, 0
  %168 = zext i1 %167 to i32
  %169 = load float, ptr %12, align 4
  %170 = call i1 @llvm.is.fpclass.f32(float %169, /* (zero sub norm) */ i32 504)
  %171 = zext i1 %170 to i32
  %172 = icmp ne i32 %171, 0
  %173 = zext i1 %172 to i32
  %174 = load float, ptr %12, align 4
  %175 = call i1 @llvm.is.fpclass.f32(float %174, /* (norm) */ i32 264)
  %176 = zext i1 %175 to i32
  %177 = icmp ne i32 %176, 0
  %178 = zext i1 %177 to i32
  %179 = load float, ptr %12, align 4
  %180 = bitcast float %179 to i32
  %181 = icmp slt i32 %180, 0
  %182 = zext i1 %181 to i32
  %183 = icmp ne i32 %182, 0
  %184 = zext i1 %183 to i32
  %185 = load float, ptr %12, align 4
  %186 = call float @llvm.fabs.f32(float %185)
  %187 = fpext float %186 to double
  %188 = load float, ptr %12, align 4
  %189 = call float @llvm.copysign.f32(float 2.000000e+00, float %188)
  %190 = fpext float %189 to double
  %191 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %154, i32 noundef %159, i32 noundef %168, i32 noundef %173, i32 noundef %178, i32 noundef %184, double noundef %187, double noundef %190)
  store i32 0, ptr %13, align 4
  br label %192

192:                                              ; preds = %219, %149
  %193 = load i32, ptr %13, align 4
  %194 = load i32, ptr %10, align 4
  %195 = icmp slt i32 %193, %194
  br i1 %195, label %196, label %222

196:                                              ; preds = %192
  %197 = load float, ptr %12, align 4
  %198 = load i32, ptr %13, align 4
  %199 = sext i32 %198 to i64
  %200 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %199
  %201 = load volatile float, ptr %200, align 4
  %202 = fcmp olt float %197, %201
  %203 = zext i1 %202 to i32
  %204 = load float, ptr %12, align 4
  %205 = load i32, ptr %13, align 4
  %206 = sext i32 %205 to i64
  %207 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %206
  %208 = load volatile float, ptr %207, align 4
  %209 = fcmp oeq float %204, %208
  %210 = zext i1 %209 to i32
  %211 = load float, ptr %12, align 4
  %212 = load i32, ptr %13, align 4
  %213 = sext i32 %212 to i64
  %214 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %213
  %215 = load volatile float, ptr %214, align 4
  %216 = call float @pickf(float noundef %211, float noundef %215)
  %217 = fpext float %216 to double
  %218 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %203, i32 noundef %210, double noundef %217)
  br label %219

219:                                              ; preds = %196
  %220 = load i32, ptr %13, align 4
  %221 = add nsw i32 %220, 1
  store i32 %221, ptr %13, align 4
  br label %192, !llvm.loop !8

222:                                              ; preds = %192
  %223 = call i32 (ptr, ...) @printf(ptr noundef @.str.4)
  br label %224

224:                                              ; preds = %222
  %225 = load i32, ptr %11, align 4
  %226 = add nsw i32 %225, 1
  store i32 %226, ptr %11, align 4
  br label %145, !llvm.loop !9

227:                                              ; preds = %145
  ret i32 0
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f64(double, i32 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.copysign.f64(double, double) #2

; Function Attrs: noinline nounwind uwtable
define internal double @pick(double noundef %0, double noundef %1) #0 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8
  store double %1, ptr %4, align 8
  %5 = load double, ptr %3, align 8
  %6 = load double, ptr %4, align 8
  %7 = fcmp olt double %5, %6
  br i1 %7, label %8, label %10

8:                                                ; preds = %2
  %9 = load double, ptr %3, align 8
  br label %12

10:                                               ; preds = %2
  %11 = load double, ptr %4, align 8
  br label %12

12:                                               ; preds = %10, %8
  %13 = phi double [ %9, %8 ], [ %11, %10 ]
  ret double %13
}

; Function Attrs: noinline nounwind uwtable
define internal double @pick2(double noundef %0, double noundef %1) #0 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8
  store double %1, ptr %4, align 8
  %5 = load double, ptr %3, align 8
  %6 = load double, ptr %4, align 8
  %7 = fcmp oge double %5, %6
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load double, ptr %3, align 8
  %10 = fmul double %9, 2.000000e+00
  br label %14

11:                                               ; preds = %2
  %12 = load double, ptr %4, align 8
  %13 = fsub double %12, 1.000000e+00
  br label %14

14:                                               ; preds = %11, %8
  %15 = phi double [ %10, %8 ], [ %13, %11 ]
  ret double %15
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f32(float, i32 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.copysign.f32(float, float) #2

; Function Attrs: noinline nounwind uwtable
define internal float @pickf(float noundef %0, float noundef %1) #0 {
  %3 = alloca float, align 4
  %4 = alloca float, align 4
  store float %0, ptr %3, align 4
  store float %1, ptr %4, align 4
  %5 = load float, ptr %3, align 4
  %6 = load float, ptr %4, align 4
  %7 = fcmp une float %5, %6
  br i1 %7, label %8, label %10

8:                                                ; preds = %2
  %9 = load float, ptr %3, align 4
  br label %13

10:                                               ; preds = %2
  %11 = load float, ptr %4, align 4
  %12 = fneg float %11
  br label %13

13:                                               ; preds = %10, %8
  %14 = phi float [ %9, %8 ], [ %12, %10 ]
  ret float %14
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{i32 7, !"frame-pointer", i32 2}
!4 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!5 = distinct !{!5, !6}
!6 = !{!"llvm.loop.mustprogress"}
!7 = distinct !{!7, !6}
!8 = distinct !{!8, !6}
!9 = distinct !{!9, !6}
