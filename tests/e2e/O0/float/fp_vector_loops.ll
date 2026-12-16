; @source: tests/e2e/src/float/fp_vector_loops.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/fp_vector_loops.c'
source_filename = "tests/e2e/src/float/fp_vector_loops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@u32 = internal global [64 x i32] zeroinitializer, align 16
@u64 = internal global [64 x i64] zeroinitializer, align 16
@s64 = internal global [64 x i64] zeroinitializer, align 16
@d = internal global [64 x double] zeroinitializer, align 16
@f = internal global [64 x float] zeroinitializer, align 16
@e = internal global [64 x double] zeroinitializer, align 16
@g = internal global [64 x float] zeroinitializer, align 16
@.str = private unnamed_addr constant [28 x i8] c"%.17g %.17g %.9g %llu %lld\0A\00", align 1
@.str.1 = private unnamed_addr constant [21 x i8] c"%d %a %a %a %u %lld\0A\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca double, align 8
  %11 = alloca double, align 8
  %12 = alloca double, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  store i32 0, ptr %2, align 4
  br label %17

17:                                               ; preds = %53, %0
  %18 = load i32, ptr %2, align 4
  %19 = icmp slt i32 %18, 64
  br i1 %19, label %20, label %56

20:                                               ; preds = %17
  %21 = load i32, ptr %2, align 4
  %22 = mul i32 %21, -1640531527
  %23 = load i32, ptr %2, align 4
  %24 = sext i32 %23 to i64
  %25 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %24
  store i32 %22, ptr %25, align 4
  %26 = load i32, ptr %2, align 4
  %27 = sext i32 %26 to i64
  %28 = mul i64 %27, -7046029254386353131
  %29 = load i32, ptr %2, align 4
  %30 = sext i32 %29 to i64
  %31 = getelementptr inbounds [64 x i64], ptr @u64, i64 0, i64 %30
  store i64 %28, ptr %31, align 8
  %32 = load i32, ptr %2, align 4
  %33 = sub nsw i32 %32, 32
  %34 = sext i32 %33 to i64
  %35 = mul nsw i64 %34, 1234567890123
  %36 = load i32, ptr %2, align 4
  %37 = sext i32 %36 to i64
  %38 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %37
  store i64 %35, ptr %38, align 8
  %39 = load i32, ptr %2, align 4
  %40 = sitofp i32 %39 to double
  %41 = fsub double %40, 3.150000e+01
  %42 = fmul double %41, 1.370000e+00
  %43 = load i32, ptr %2, align 4
  %44 = sext i32 %43 to i64
  %45 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %44
  store double %42, ptr %45, align 8
  %46 = load i32, ptr %2, align 4
  %47 = sub nsw i32 %46, 20
  %48 = sitofp i32 %47 to float
  %49 = fmul float %48, 6.100000e-01
  %50 = load i32, ptr %2, align 4
  %51 = sext i32 %50 to i64
  %52 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %51
  store float %49, ptr %52, align 4
  br label %53

53:                                               ; preds = %20
  %54 = load i32, ptr %2, align 4
  %55 = add nsw i32 %54, 1
  store i32 %55, ptr %2, align 4
  br label %17, !llvm.loop !5

56:                                               ; preds = %17
  store i32 0, ptr %3, align 4
  br label %57

57:                                               ; preds = %71, %56
  %58 = load i32, ptr %3, align 4
  %59 = icmp slt i32 %58, 64
  br i1 %59, label %60, label %74

60:                                               ; preds = %57
  %61 = load i32, ptr %3, align 4
  %62 = sext i32 %61 to i64
  %63 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %62
  %64 = load i32, ptr %63, align 4
  %65 = uitofp i32 %64 to float
  %66 = load i32, ptr %3, align 4
  %67 = sext i32 %66 to i64
  %68 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %67
  %69 = load float, ptr %68, align 4
  %70 = fadd float %69, %65
  store float %70, ptr %68, align 4
  br label %71

71:                                               ; preds = %60
  %72 = load i32, ptr %3, align 4
  %73 = add nsw i32 %72, 1
  store i32 %73, ptr %3, align 4
  br label %57, !llvm.loop !7

74:                                               ; preds = %57
  store i32 0, ptr %4, align 4
  br label %75

75:                                               ; preds = %93, %74
  %76 = load i32, ptr %4, align 4
  %77 = icmp slt i32 %76, 64
  br i1 %77, label %78, label %96

78:                                               ; preds = %75
  %79 = load i32, ptr %4, align 4
  %80 = sext i32 %79 to i64
  %81 = getelementptr inbounds [64 x i64], ptr @u64, i64 0, i64 %80
  %82 = load i64, ptr %81, align 8
  %83 = uitofp i64 %82 to double
  %84 = load i32, ptr %4, align 4
  %85 = sext i32 %84 to i64
  %86 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %85
  %87 = load i64, ptr %86, align 8
  %88 = sitofp i64 %87 to double
  %89 = fadd double %83, %88
  %90 = load i32, ptr %4, align 4
  %91 = sext i32 %90 to i64
  %92 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %91
  store double %89, ptr %92, align 8
  br label %93

93:                                               ; preds = %78
  %94 = load i32, ptr %4, align 4
  %95 = add nsw i32 %94, 1
  store i32 %95, ptr %4, align 4
  br label %75, !llvm.loop !8

96:                                               ; preds = %75
  store i32 0, ptr %5, align 4
  br label %97

97:                                               ; preds = %110, %96
  %98 = load i32, ptr %5, align 4
  %99 = icmp slt i32 %98, 64
  br i1 %99, label %100, label %113

100:                                              ; preds = %97
  %101 = load i32, ptr %5, align 4
  %102 = sext i32 %101 to i64
  %103 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %102
  %104 = load double, ptr %103, align 8
  %105 = fptosi double %104 to i64
  %106 = mul nsw i64 %105, 3
  %107 = load i32, ptr %5, align 4
  %108 = sext i32 %107 to i64
  %109 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %108
  store i64 %106, ptr %109, align 8
  br label %110

110:                                              ; preds = %100
  %111 = load i32, ptr %5, align 4
  %112 = add nsw i32 %111, 1
  store i32 %112, ptr %5, align 4
  br label %97, !llvm.loop !9

113:                                              ; preds = %97
  store i32 0, ptr %6, align 4
  br label %114

114:                                              ; preds = %128, %113
  %115 = load i32, ptr %6, align 4
  %116 = icmp slt i32 %115, 64
  br i1 %116, label %117, label %131

117:                                              ; preds = %114
  %118 = load i32, ptr %6, align 4
  %119 = sext i32 %118 to i64
  %120 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %119
  %121 = load double, ptr %120, align 8
  %122 = call double @llvm.fabs.f64(double %121)
  %123 = fmul double %122, 1.000000e+03
  %124 = fptoui double %123 to i32
  %125 = load i32, ptr %6, align 4
  %126 = sext i32 %125 to i64
  %127 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %126
  store i32 %124, ptr %127, align 4
  br label %128

128:                                              ; preds = %117
  %129 = load i32, ptr %6, align 4
  %130 = add nsw i32 %129, 1
  store i32 %130, ptr %6, align 4
  br label %114, !llvm.loop !10

131:                                              ; preds = %114
  store i32 0, ptr %7, align 4
  br label %132

132:                                              ; preds = %152, %131
  %133 = load i32, ptr %7, align 4
  %134 = icmp slt i32 %133, 64
  br i1 %134, label %135, label %155

135:                                              ; preds = %132
  %136 = load i32, ptr %7, align 4
  %137 = sext i32 %136 to i64
  %138 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %137
  %139 = load float, ptr %138, align 4
  %140 = fmul float %139, 1.000000e-03
  %141 = call float @llvm.floor.f32(float %140)
  %142 = load i32, ptr %7, align 4
  %143 = sext i32 %142 to i64
  %144 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %143
  %145 = load float, ptr %144, align 4
  %146 = call float @llvm.fabs.f32(float %145)
  %147 = call float @sqrtf(float noundef %146) #4
  %148 = fadd float %141, %147
  %149 = load i32, ptr %7, align 4
  %150 = sext i32 %149 to i64
  %151 = getelementptr inbounds [64 x float], ptr @g, i64 0, i64 %150
  store float %148, ptr %151, align 4
  br label %152

152:                                              ; preds = %135
  %153 = load i32, ptr %7, align 4
  %154 = add nsw i32 %153, 1
  store i32 %154, ptr %7, align 4
  br label %132, !llvm.loop !11

155:                                              ; preds = %132
  store i32 0, ptr %8, align 4
  br label %156

156:                                              ; preds = %185, %155
  %157 = load i32, ptr %8, align 4
  %158 = icmp slt i32 %157, 64
  br i1 %158, label %159, label %188

159:                                              ; preds = %156
  %160 = load i32, ptr %8, align 4
  %161 = sext i32 %160 to i64
  %162 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %161
  %163 = load double, ptr %162, align 8
  %164 = fmul double %163, 2.500000e+00
  %165 = call double @llvm.floor.f64(double %164)
  %166 = load i32, ptr %8, align 4
  %167 = sext i32 %166 to i64
  %168 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %167
  %169 = load double, ptr %168, align 8
  %170 = fneg double %169
  %171 = call double @llvm.copysign.f64(double %165, double %170)
  %172 = load i32, ptr %8, align 4
  %173 = sext i32 %172 to i64
  %174 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %173
  %175 = load double, ptr %174, align 8
  %176 = load i32, ptr %8, align 4
  %177 = sext i32 %176 to i64
  %178 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %177
  %179 = load double, ptr %178, align 8
  %180 = fmul double %175, %179
  %181 = call double @llvm.fmuladd.f64(double %180, double f0x3BC79CA10C924223, double %171)
  %182 = load i32, ptr %8, align 4
  %183 = sext i32 %182 to i64
  %184 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %183
  store double %181, ptr %184, align 8
  br label %185

185:                                              ; preds = %159
  %186 = load i32, ptr %8, align 4
  %187 = add nsw i32 %186, 1
  store i32 %187, ptr %8, align 4
  br label %156, !llvm.loop !12

188:                                              ; preds = %156
  store i32 0, ptr %9, align 4
  br label %189

189:                                              ; preds = %223, %188
  %190 = load i32, ptr %9, align 4
  %191 = icmp slt i32 %190, 64
  br i1 %191, label %192, label %226

192:                                              ; preds = %189
  %193 = load i32, ptr %9, align 4
  %194 = sext i32 %193 to i64
  %195 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %194
  %196 = load double, ptr %195, align 8
  %197 = fcmp ogt double %196, 1.000000e+00
  br i1 %197, label %198, label %203

198:                                              ; preds = %192
  %199 = load i32, ptr %9, align 4
  %200 = sext i32 %199 to i64
  %201 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %200
  %202 = load double, ptr %201, align 8
  br label %218

203:                                              ; preds = %192
  %204 = load i32, ptr %9, align 4
  %205 = sext i32 %204 to i64
  %206 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %205
  %207 = load double, ptr %206, align 8
  %208 = fcmp olt double %207, -3.000000e+00
  br i1 %208, label %209, label %215

209:                                              ; preds = %203
  %210 = load i32, ptr %9, align 4
  %211 = sext i32 %210 to i64
  %212 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %211
  %213 = load double, ptr %212, align 8
  %214 = fneg double %213
  br label %216

215:                                              ; preds = %203
  br label %216

216:                                              ; preds = %215, %209
  %217 = phi double [ %214, %209 ], [ 5.000000e-01, %215 ]
  br label %218

218:                                              ; preds = %216, %198
  %219 = phi double [ %202, %198 ], [ %217, %216 ]
  %220 = load i32, ptr %9, align 4
  %221 = sext i32 %220 to i64
  %222 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %221
  store double %219, ptr %222, align 8
  br label %223

223:                                              ; preds = %218
  %224 = load i32, ptr %9, align 4
  %225 = add nsw i32 %224, 1
  store i32 %225, ptr %9, align 4
  br label %189, !llvm.loop !13

226:                                              ; preds = %189
  store double 0.000000e+00, ptr %10, align 8
  store double 0.000000e+00, ptr %11, align 8
  store double 0.000000e+00, ptr %12, align 8
  store i64 0, ptr %13, align 8
  store i64 0, ptr %14, align 8
  store i32 0, ptr %15, align 4
  br label %227

227:                                              ; preds = %263, %226
  %228 = load i32, ptr %15, align 4
  %229 = icmp slt i32 %228, 64
  br i1 %229, label %230, label %266

230:                                              ; preds = %227
  %231 = load i32, ptr %15, align 4
  %232 = sext i32 %231 to i64
  %233 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %232
  %234 = load double, ptr %233, align 8
  %235 = load double, ptr %10, align 8
  %236 = fadd double %235, %234
  store double %236, ptr %10, align 8
  %237 = load i32, ptr %15, align 4
  %238 = sext i32 %237 to i64
  %239 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %238
  %240 = load double, ptr %239, align 8
  %241 = load double, ptr %11, align 8
  %242 = fadd double %241, %240
  store double %242, ptr %11, align 8
  %243 = load i32, ptr %15, align 4
  %244 = sext i32 %243 to i64
  %245 = getelementptr inbounds [64 x float], ptr @g, i64 0, i64 %244
  %246 = load float, ptr %245, align 4
  %247 = fpext float %246 to double
  %248 = load double, ptr %12, align 8
  %249 = fadd double %248, %247
  store double %249, ptr %12, align 8
  %250 = load i32, ptr %15, align 4
  %251 = sext i32 %250 to i64
  %252 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %251
  %253 = load i32, ptr %252, align 4
  %254 = zext i32 %253 to i64
  %255 = load i64, ptr %13, align 8
  %256 = add i64 %255, %254
  store i64 %256, ptr %13, align 8
  %257 = load i32, ptr %15, align 4
  %258 = sext i32 %257 to i64
  %259 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %258
  %260 = load i64, ptr %259, align 8
  %261 = load i64, ptr %14, align 8
  %262 = add nsw i64 %261, %260
  store i64 %262, ptr %14, align 8
  br label %263

263:                                              ; preds = %230
  %264 = load i32, ptr %15, align 4
  %265 = add nsw i32 %264, 1
  store i32 %265, ptr %15, align 4
  br label %227, !llvm.loop !14

266:                                              ; preds = %227
  %267 = load double, ptr %10, align 8
  %268 = load double, ptr %11, align 8
  %269 = load double, ptr %12, align 8
  %270 = load i64, ptr %13, align 8
  %271 = load i64, ptr %14, align 8
  %272 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %267, double noundef %268, double noundef %269, i64 noundef %270, i64 noundef %271)
  store i32 0, ptr %16, align 4
  br label %273

273:                                              ; preds = %300, %266
  %274 = load i32, ptr %16, align 4
  %275 = icmp slt i32 %274, 64
  br i1 %275, label %276, label %303

276:                                              ; preds = %273
  %277 = load i32, ptr %16, align 4
  %278 = load i32, ptr %16, align 4
  %279 = sext i32 %278 to i64
  %280 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %279
  %281 = load double, ptr %280, align 8
  %282 = load i32, ptr %16, align 4
  %283 = sext i32 %282 to i64
  %284 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %283
  %285 = load double, ptr %284, align 8
  %286 = load i32, ptr %16, align 4
  %287 = sext i32 %286 to i64
  %288 = getelementptr inbounds [64 x float], ptr @g, i64 0, i64 %287
  %289 = load float, ptr %288, align 4
  %290 = fpext float %289 to double
  %291 = load i32, ptr %16, align 4
  %292 = sext i32 %291 to i64
  %293 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %292
  %294 = load i32, ptr %293, align 4
  %295 = load i32, ptr %16, align 4
  %296 = sext i32 %295 to i64
  %297 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %296
  %298 = load i64, ptr %297, align 8
  %299 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %277, double noundef %281, double noundef %285, double noundef %290, i32 noundef %294, i64 noundef %298)
  br label %300

300:                                              ; preds = %276
  %301 = load i32, ptr %16, align 4
  %302 = add nsw i32 %301, 7
  store i32 %302, ptr %16, align 4
  br label %273, !llvm.loop !15

303:                                              ; preds = %273
  ret i32 0
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.floor.f32(float) #1

; Function Attrs: nounwind
declare float @sqrtf(float noundef) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.floor.f64(double) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.copysign.f64(double, double) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

declare i32 @printf(ptr noundef, ...) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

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
!10 = distinct !{!10, !6}
!11 = distinct !{!11, !6}
!12 = distinct !{!12, !6}
!13 = distinct !{!13, !6}
!14 = distinct !{!14, !6}
!15 = distinct !{!15, !6}
