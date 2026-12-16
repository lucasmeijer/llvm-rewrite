; @source: tests/e2e/src/float/fp_classify_select.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca double, align 8
  %6 = alloca i32, align 4
  %7 = alloca double, align 8
  %8 = alloca double, align 8
  %9 = alloca double, align 8
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca float, align 4
  %14 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4
  store i32 10, ptr %2, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %3) #4
  store i32 0, ptr %3, align 4, !tbaa !9
  br label %15

15:                                               ; preds = %144, %0
  %16 = load i32, ptr %3, align 4, !tbaa !9
  %17 = load i32, ptr %2, align 4, !tbaa !9
  %18 = icmp slt i32 %16, %17
  br i1 %18, label %20, label %19

19:                                               ; preds = %15
  store i32 2, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #4
  br label %147

20:                                               ; preds = %15
  call void @llvm.lifetime.start.p0(ptr %5) #4
  %21 = load i32, ptr %3, align 4, !tbaa !9
  %22 = sext i32 %21 to i64
  %23 = getelementptr inbounds [10 x double], ptr @vals, i64 0, i64 %22
  %24 = load volatile double, ptr %23, align 8, !tbaa !10
  store double %24, ptr %5, align 8, !tbaa !10
  %25 = load i32, ptr %3, align 4, !tbaa !9
  %26 = load double, ptr %5, align 8, !tbaa !10
  %27 = call i1 @llvm.is.fpclass.f64(double %26, /* (nan) */ i32 3)
  %28 = zext i1 %27 to i32
  %29 = icmp ne i32 %28, 0
  %30 = zext i1 %29 to i32
  %31 = load double, ptr %5, align 8, !tbaa !10
  %32 = call double @llvm.fabs.f64(double %31) #5
  %33 = fcmp oeq double %32, +inf
  %34 = bitcast double %31 to i64
  %35 = icmp slt i64 %34, 0
  %36 = select i1 %35, i32 -1, i32 1
  %37 = select i1 %33, i32 %36, i32 0
  %38 = icmp ne i32 %37, 0
  %39 = zext i1 %38 to i32
  %40 = load double, ptr %5, align 8, !tbaa !10
  %41 = call i1 @llvm.is.fpclass.f64(double %40, /* (zero sub norm) */ i32 504)
  %42 = zext i1 %41 to i32
  %43 = icmp ne i32 %42, 0
  %44 = zext i1 %43 to i32
  %45 = load double, ptr %5, align 8, !tbaa !10
  %46 = call i1 @llvm.is.fpclass.f64(double %45, /* (norm) */ i32 264)
  %47 = zext i1 %46 to i32
  %48 = icmp ne i32 %47, 0
  %49 = zext i1 %48 to i32
  %50 = load double, ptr %5, align 8, !tbaa !10
  %51 = bitcast double %50 to i64
  %52 = icmp slt i64 %51, 0
  %53 = zext i1 %52 to i32
  %54 = icmp ne i32 %53, 0
  %55 = zext i1 %54 to i32
  %56 = load double, ptr %5, align 8, !tbaa !10
  %57 = fcmp oeq double %56, 0.000000e+00
  br i1 %57, label %58, label %72

58:                                               ; preds = %77, %74, %72, %20
  %59 = phi i32 [ 2, %20 ], [ 0, %72 ], [ 1, %74 ], [ %79, %77 ]
  %60 = load double, ptr %5, align 8, !tbaa !10
  %61 = call double @llvm.fabs.f64(double %60)
  %62 = load double, ptr %5, align 8, !tbaa !10
  %63 = call double @llvm.copysign.f64(double 3.000000e+00, double %62)
  %64 = load double, ptr %5, align 8, !tbaa !10
  %65 = call double @llvm.copysign.f64(double %64, double -1.000000e+00)
  %66 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %25, i32 noundef %30, i32 noundef %39, i32 noundef %44, i32 noundef %49, i32 noundef %55, i32 noundef %59, double noundef %61, double noundef %63, double noundef %65)
  call void @llvm.lifetime.start.p0(ptr %6) #4
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %67

67:                                               ; preds = %139, %58
  %68 = load i32, ptr %6, align 4, !tbaa !9
  %69 = load i32, ptr %2, align 4, !tbaa !9
  %70 = icmp slt i32 %68, %69
  br i1 %70, label %80, label %71

71:                                               ; preds = %67
  store i32 5, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #4
  br label %142

72:                                               ; preds = %20
  %73 = fcmp uno double %56, %56
  br i1 %73, label %58, label %74

74:                                               ; preds = %72
  %75 = call double @llvm.fabs.f64(double %56) #5
  %76 = fcmp oeq double %75, +inf
  br i1 %76, label %58, label %77

77:                                               ; preds = %74
  %78 = fcmp uge double %75, f0x0010000000000000
  %79 = select i1 %78, i32 4, i32 3
  br label %58

80:                                               ; preds = %67
  call void @llvm.lifetime.start.p0(ptr %7) #4
  %81 = load i32, ptr %6, align 4, !tbaa !9
  %82 = sext i32 %81 to i64
  %83 = getelementptr inbounds [10 x double], ptr @vals, i64 0, i64 %82
  %84 = load volatile double, ptr %83, align 8, !tbaa !10
  store double %84, ptr %7, align 8, !tbaa !10
  %85 = load double, ptr %5, align 8, !tbaa !10
  %86 = load double, ptr %7, align 8, !tbaa !10
  %87 = fcmp olt double %85, %86
  %88 = zext i1 %87 to i32
  %89 = load double, ptr %5, align 8, !tbaa !10
  %90 = load double, ptr %7, align 8, !tbaa !10
  %91 = fcmp ole double %89, %90
  %92 = zext i1 %91 to i32
  %93 = load double, ptr %5, align 8, !tbaa !10
  %94 = load double, ptr %7, align 8, !tbaa !10
  %95 = fcmp ogt double %93, %94
  %96 = zext i1 %95 to i32
  %97 = load double, ptr %5, align 8, !tbaa !10
  %98 = load double, ptr %7, align 8, !tbaa !10
  %99 = fcmp oge double %97, %98
  %100 = zext i1 %99 to i32
  %101 = load double, ptr %5, align 8, !tbaa !10
  %102 = load double, ptr %7, align 8, !tbaa !10
  %103 = fcmp oeq double %101, %102
  %104 = zext i1 %103 to i32
  %105 = load double, ptr %5, align 8, !tbaa !10
  %106 = load double, ptr %7, align 8, !tbaa !10
  %107 = fcmp une double %105, %106
  %108 = zext i1 %107 to i32
  %109 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %88, i32 noundef %92, i32 noundef %96, i32 noundef %100, i32 noundef %104, i32 noundef %108)
  call void @llvm.lifetime.start.p0(ptr %8) #4
  %110 = load double, ptr %5, align 8, !tbaa !10
  store double %110, ptr %8, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %9) #4
  %111 = load double, ptr %7, align 8, !tbaa !10
  store double %111, ptr %9, align 8, !tbaa !10
  %112 = load double, ptr %8, align 8, !tbaa !10
  %113 = load double, ptr %9, align 8, !tbaa !10
  %114 = fcmp une double %112, %113
  br i1 %114, label %115, label %125

115:                                              ; preds = %80
  %116 = load double, ptr %8, align 8, !tbaa !10
  %117 = load double, ptr %8, align 8, !tbaa !10
  %118 = fcmp une double %116, %117
  br i1 %118, label %123, label %119

119:                                              ; preds = %115
  %120 = load double, ptr %9, align 8, !tbaa !10
  %121 = load double, ptr %9, align 8, !tbaa !10
  %122 = fcmp une double %120, %121
  br label %123

123:                                              ; preds = %119, %115
  %124 = phi i1 [ true, %115 ], [ %122, %119 ]
  br label %125

125:                                              ; preds = %123, %80
  %126 = phi i1 [ false, %80 ], [ %124, %123 ]
  %127 = zext i1 %126 to i32
  store i32 %127, ptr %10, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %9) #4
  call void @llvm.lifetime.end.p0(ptr %8) #4
  %128 = load i32, ptr %10, align 4, !tbaa !9
  %129 = icmp ne i32 %128, 0
  %130 = zext i1 %129 to i32
  %131 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %130)
  %132 = load double, ptr %5, align 8, !tbaa !10
  %133 = load double, ptr %7, align 8, !tbaa !10
  %134 = call double @pick(double noundef %132, double noundef %133)
  %135 = load double, ptr %5, align 8, !tbaa !10
  %136 = load double, ptr %7, align 8, !tbaa !10
  %137 = call double @pick2(double noundef %135, double noundef %136)
  %138 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %134, double noundef %137)
  call void @llvm.lifetime.end.p0(ptr %7) #4
  br label %139

139:                                              ; preds = %125
  %140 = load i32, ptr %6, align 4, !tbaa !9
  %141 = add nsw i32 %140, 1
  store i32 %141, ptr %6, align 4, !tbaa !9
  br label %67, !llvm.loop !12

142:                                              ; preds = %71
  %143 = call i32 (ptr, ...) @printf(ptr noundef @.str.4)
  call void @llvm.lifetime.end.p0(ptr %5) #4
  br label %144

144:                                              ; preds = %142
  %145 = load i32, ptr %3, align 4, !tbaa !9
  %146 = add nsw i32 %145, 1
  store i32 %146, ptr %3, align 4, !tbaa !9
  br label %15, !llvm.loop !14

147:                                              ; preds = %19
  call void @llvm.lifetime.start.p0(ptr %11) #4
  store i32 9, ptr %11, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %12) #4
  store i32 0, ptr %12, align 4, !tbaa !9
  br label %148

148:                                              ; preds = %229, %147
  %149 = load i32, ptr %12, align 4, !tbaa !9
  %150 = load i32, ptr %11, align 4, !tbaa !9
  %151 = icmp slt i32 %149, %150
  br i1 %151, label %153, label %152

152:                                              ; preds = %148
  store i32 8, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %12) #4
  br label %232

153:                                              ; preds = %148
  call void @llvm.lifetime.start.p0(ptr %13) #4
  %154 = load i32, ptr %12, align 4, !tbaa !9
  %155 = sext i32 %154 to i64
  %156 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %155
  %157 = load volatile float, ptr %156, align 4, !tbaa !15
  store float %157, ptr %13, align 4, !tbaa !15
  %158 = load i32, ptr %12, align 4, !tbaa !9
  %159 = load float, ptr %13, align 4, !tbaa !15
  %160 = call i1 @llvm.is.fpclass.f32(float %159, /* (nan) */ i32 3)
  %161 = zext i1 %160 to i32
  %162 = icmp ne i32 %161, 0
  %163 = zext i1 %162 to i32
  %164 = load float, ptr %13, align 4, !tbaa !15
  %165 = call float @llvm.fabs.f32(float %164) #5
  %166 = fcmp oeq float %165, +inf
  %167 = bitcast float %164 to i32
  %168 = icmp slt i32 %167, 0
  %169 = select i1 %168, i32 -1, i32 1
  %170 = select i1 %166, i32 %169, i32 0
  %171 = icmp ne i32 %170, 0
  %172 = zext i1 %171 to i32
  %173 = load float, ptr %13, align 4, !tbaa !15
  %174 = call i1 @llvm.is.fpclass.f32(float %173, /* (zero sub norm) */ i32 504)
  %175 = zext i1 %174 to i32
  %176 = icmp ne i32 %175, 0
  %177 = zext i1 %176 to i32
  %178 = load float, ptr %13, align 4, !tbaa !15
  %179 = call i1 @llvm.is.fpclass.f32(float %178, /* (norm) */ i32 264)
  %180 = zext i1 %179 to i32
  %181 = icmp ne i32 %180, 0
  %182 = zext i1 %181 to i32
  %183 = load float, ptr %13, align 4, !tbaa !15
  %184 = bitcast float %183 to i32
  %185 = icmp slt i32 %184, 0
  %186 = zext i1 %185 to i32
  %187 = icmp ne i32 %186, 0
  %188 = zext i1 %187 to i32
  %189 = load float, ptr %13, align 4, !tbaa !15
  %190 = call float @llvm.fabs.f32(float %189)
  %191 = fpext float %190 to double
  %192 = load float, ptr %13, align 4, !tbaa !15
  %193 = call float @llvm.copysign.f32(float 2.000000e+00, float %192)
  %194 = fpext float %193 to double
  %195 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %158, i32 noundef %163, i32 noundef %172, i32 noundef %177, i32 noundef %182, i32 noundef %188, double noundef %191, double noundef %194)
  call void @llvm.lifetime.start.p0(ptr %14) #4
  store i32 0, ptr %14, align 4, !tbaa !9
  br label %196

196:                                              ; preds = %224, %153
  %197 = load i32, ptr %14, align 4, !tbaa !9
  %198 = load i32, ptr %11, align 4, !tbaa !9
  %199 = icmp slt i32 %197, %198
  br i1 %199, label %201, label %200

200:                                              ; preds = %196
  store i32 11, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %14) #4
  br label %227

201:                                              ; preds = %196
  %202 = load float, ptr %13, align 4, !tbaa !15
  %203 = load i32, ptr %14, align 4, !tbaa !9
  %204 = sext i32 %203 to i64
  %205 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %204
  %206 = load volatile float, ptr %205, align 4, !tbaa !15
  %207 = fcmp olt float %202, %206
  %208 = zext i1 %207 to i32
  %209 = load float, ptr %13, align 4, !tbaa !15
  %210 = load i32, ptr %14, align 4, !tbaa !9
  %211 = sext i32 %210 to i64
  %212 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %211
  %213 = load volatile float, ptr %212, align 4, !tbaa !15
  %214 = fcmp oeq float %209, %213
  %215 = zext i1 %214 to i32
  %216 = load float, ptr %13, align 4, !tbaa !15
  %217 = load i32, ptr %14, align 4, !tbaa !9
  %218 = sext i32 %217 to i64
  %219 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %218
  %220 = load volatile float, ptr %219, align 4, !tbaa !15
  %221 = call float @pickf(float noundef %216, float noundef %220)
  %222 = fpext float %221 to double
  %223 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %208, i32 noundef %215, double noundef %222)
  br label %224

224:                                              ; preds = %201
  %225 = load i32, ptr %14, align 4, !tbaa !9
  %226 = add nsw i32 %225, 1
  store i32 %226, ptr %14, align 4, !tbaa !9
  br label %196, !llvm.loop !17

227:                                              ; preds = %200
  %228 = call i32 (ptr, ...) @printf(ptr noundef @.str.4)
  call void @llvm.lifetime.end.p0(ptr %13) #4
  br label %229

229:                                              ; preds = %227
  %230 = load i32, ptr %12, align 4, !tbaa !9
  %231 = add nsw i32 %230, 1
  store i32 %231, ptr %12, align 4, !tbaa !9
  br label %148, !llvm.loop !18

232:                                              ; preds = %152
  store i32 0, ptr %1, align 4
  store i32 1, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %11) #4
  call void @llvm.lifetime.end.p0(ptr %2) #4
  %233 = load i32, ptr %1, align 4
  ret i32 %233
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f64(double, i32 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.copysign.f64(double, double) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal double @pick(double noundef %0, double noundef %1) #0 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8, !tbaa !10
  store double %1, ptr %4, align 8, !tbaa !10
  %5 = load double, ptr %3, align 8, !tbaa !10
  %6 = load double, ptr %4, align 8, !tbaa !10
  %7 = fcmp olt double %5, %6
  br i1 %7, label %8, label %10

8:                                                ; preds = %2
  %9 = load double, ptr %3, align 8, !tbaa !10
  br label %12

10:                                               ; preds = %2
  %11 = load double, ptr %4, align 8, !tbaa !10
  br label %12

12:                                               ; preds = %10, %8
  %13 = phi double [ %9, %8 ], [ %11, %10 ]
  ret double %13
}

; Function Attrs: nounwind uwtable
define internal double @pick2(double noundef %0, double noundef %1) #0 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8, !tbaa !10
  store double %1, ptr %4, align 8, !tbaa !10
  %5 = load double, ptr %3, align 8, !tbaa !10
  %6 = load double, ptr %4, align 8, !tbaa !10
  %7 = fcmp oge double %5, %6
  br i1 %7, label %8, label %11

8:                                                ; preds = %2
  %9 = load double, ptr %3, align 8, !tbaa !10
  %10 = fmul double %9, 2.000000e+00
  br label %14

11:                                               ; preds = %2
  %12 = load double, ptr %4, align 8, !tbaa !10
  %13 = fsub double %12, 1.000000e+00
  br label %14

14:                                               ; preds = %11, %8
  %15 = phi double [ %10, %8 ], [ %13, %11 ]
  ret double %15
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f32(float, i32 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.copysign.f32(float, float) #3

; Function Attrs: nounwind uwtable
define internal float @pickf(float noundef %0, float noundef %1) #0 {
  %3 = alloca float, align 4
  %4 = alloca float, align 4
  store float %0, ptr %3, align 4, !tbaa !15
  store float %1, ptr %4, align 4, !tbaa !15
  %5 = load float, ptr %3, align 4, !tbaa !15
  %6 = load float, ptr %4, align 4, !tbaa !15
  %7 = fcmp une float %5, %6
  br i1 %7, label %8, label %10

8:                                                ; preds = %2
  %9 = load float, ptr %3, align 4, !tbaa !15
  br label %13

10:                                               ; preds = %2
  %11 = load float, ptr %4, align 4, !tbaa !15
  %12 = fneg float %11
  br label %13

13:                                               ; preds = %10, %8
  %14 = phi float [ %9, %8 ], [ %12, %10 ]
  ret float %14
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }
attributes #5 = { memory(none) }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}
!llvm.errno.tbaa = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!4 = !{!5, !6, i64 0}
!5 = !{!"__libc_errno", !6, i64 0}
!6 = !{!"int", !7, i64 0}
!7 = !{!"omnipotent char", !8, i64 0}
!8 = !{!"Simple C/C++ TBAA"}
!9 = !{!6, !6, i64 0}
!10 = !{!11, !11, i64 0}
!11 = !{!"double", !7, i64 0}
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
!14 = distinct !{!14, !13}
!15 = !{!16, !16, i64 0}
!16 = !{!"float", !7, i64 0}
!17 = distinct !{!17, !13}
!18 = distinct !{!18, !13}
