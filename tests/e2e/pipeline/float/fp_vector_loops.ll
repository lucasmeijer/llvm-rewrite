; @source: tests/e2e/src/float/fp_vector_loops.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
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
  call void @llvm.lifetime.start.p0(ptr %2) #5
  store i32 0, ptr %2, align 4, !tbaa !9
  br label %17

17:                                               ; preds = %54, %0
  %18 = load i32, ptr %2, align 4, !tbaa !9
  %19 = icmp slt i32 %18, 64
  br i1 %19, label %21, label %20

20:                                               ; preds = %17
  call void @llvm.lifetime.end.p0(ptr %2) #5
  br label %57

21:                                               ; preds = %17
  %22 = load i32, ptr %2, align 4, !tbaa !9
  %23 = mul i32 %22, -1640531527
  %24 = load i32, ptr %2, align 4, !tbaa !9
  %25 = sext i32 %24 to i64
  %26 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %25
  store i32 %23, ptr %26, align 4, !tbaa !9
  %27 = load i32, ptr %2, align 4, !tbaa !9
  %28 = sext i32 %27 to i64
  %29 = mul i64 %28, -7046029254386353131
  %30 = load i32, ptr %2, align 4, !tbaa !9
  %31 = sext i32 %30 to i64
  %32 = getelementptr inbounds [64 x i64], ptr @u64, i64 0, i64 %31
  store i64 %29, ptr %32, align 8, !tbaa !10
  %33 = load i32, ptr %2, align 4, !tbaa !9
  %34 = sub nsw i32 %33, 32
  %35 = sext i32 %34 to i64
  %36 = mul nsw i64 %35, 1234567890123
  %37 = load i32, ptr %2, align 4, !tbaa !9
  %38 = sext i32 %37 to i64
  %39 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %38
  store i64 %36, ptr %39, align 8, !tbaa !10
  %40 = load i32, ptr %2, align 4, !tbaa !9
  %41 = sitofp i32 %40 to double
  %42 = fsub double %41, 3.150000e+01
  %43 = fmul double %42, 1.370000e+00
  %44 = load i32, ptr %2, align 4, !tbaa !9
  %45 = sext i32 %44 to i64
  %46 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %45
  store double %43, ptr %46, align 8, !tbaa !12
  %47 = load i32, ptr %2, align 4, !tbaa !9
  %48 = sub nsw i32 %47, 20
  %49 = sitofp i32 %48 to float
  %50 = fmul float %49, 6.100000e-01
  %51 = load i32, ptr %2, align 4, !tbaa !9
  %52 = sext i32 %51 to i64
  %53 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %52
  store float %50, ptr %53, align 4, !tbaa !14
  br label %54

54:                                               ; preds = %21
  %55 = load i32, ptr %2, align 4, !tbaa !9
  %56 = add nsw i32 %55, 1
  store i32 %56, ptr %2, align 4, !tbaa !9
  br label %17, !llvm.loop !16

57:                                               ; preds = %20
  call void @llvm.lifetime.start.p0(ptr %3) #5
  store i32 0, ptr %3, align 4, !tbaa !9
  br label %58

58:                                               ; preds = %73, %57
  %59 = load i32, ptr %3, align 4, !tbaa !9
  %60 = icmp slt i32 %59, 64
  br i1 %60, label %62, label %61

61:                                               ; preds = %58
  call void @llvm.lifetime.end.p0(ptr %3) #5
  br label %76

62:                                               ; preds = %58
  %63 = load i32, ptr %3, align 4, !tbaa !9
  %64 = sext i32 %63 to i64
  %65 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %64
  %66 = load i32, ptr %65, align 4, !tbaa !9
  %67 = uitofp i32 %66 to float
  %68 = load i32, ptr %3, align 4, !tbaa !9
  %69 = sext i32 %68 to i64
  %70 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %69
  %71 = load float, ptr %70, align 4, !tbaa !14
  %72 = fadd float %71, %67
  store float %72, ptr %70, align 4, !tbaa !14
  br label %73

73:                                               ; preds = %62
  %74 = load i32, ptr %3, align 4, !tbaa !9
  %75 = add nsw i32 %74, 1
  store i32 %75, ptr %3, align 4, !tbaa !9
  br label %58, !llvm.loop !18

76:                                               ; preds = %61
  call void @llvm.lifetime.start.p0(ptr %4) #5
  store i32 0, ptr %4, align 4, !tbaa !9
  br label %77

77:                                               ; preds = %96, %76
  %78 = load i32, ptr %4, align 4, !tbaa !9
  %79 = icmp slt i32 %78, 64
  br i1 %79, label %81, label %80

80:                                               ; preds = %77
  call void @llvm.lifetime.end.p0(ptr %4) #5
  br label %99

81:                                               ; preds = %77
  %82 = load i32, ptr %4, align 4, !tbaa !9
  %83 = sext i32 %82 to i64
  %84 = getelementptr inbounds [64 x i64], ptr @u64, i64 0, i64 %83
  %85 = load i64, ptr %84, align 8, !tbaa !10
  %86 = uitofp i64 %85 to double
  %87 = load i32, ptr %4, align 4, !tbaa !9
  %88 = sext i32 %87 to i64
  %89 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %88
  %90 = load i64, ptr %89, align 8, !tbaa !10
  %91 = sitofp i64 %90 to double
  %92 = fadd double %86, %91
  %93 = load i32, ptr %4, align 4, !tbaa !9
  %94 = sext i32 %93 to i64
  %95 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %94
  store double %92, ptr %95, align 8, !tbaa !12
  br label %96

96:                                               ; preds = %81
  %97 = load i32, ptr %4, align 4, !tbaa !9
  %98 = add nsw i32 %97, 1
  store i32 %98, ptr %4, align 4, !tbaa !9
  br label %77, !llvm.loop !19

99:                                               ; preds = %80
  call void @llvm.lifetime.start.p0(ptr %5) #5
  store i32 0, ptr %5, align 4, !tbaa !9
  br label %100

100:                                              ; preds = %114, %99
  %101 = load i32, ptr %5, align 4, !tbaa !9
  %102 = icmp slt i32 %101, 64
  br i1 %102, label %104, label %103

103:                                              ; preds = %100
  call void @llvm.lifetime.end.p0(ptr %5) #5
  br label %117

104:                                              ; preds = %100
  %105 = load i32, ptr %5, align 4, !tbaa !9
  %106 = sext i32 %105 to i64
  %107 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %106
  %108 = load double, ptr %107, align 8, !tbaa !12
  %109 = fptosi double %108 to i64
  %110 = mul nsw i64 %109, 3
  %111 = load i32, ptr %5, align 4, !tbaa !9
  %112 = sext i32 %111 to i64
  %113 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %112
  store i64 %110, ptr %113, align 8, !tbaa !10
  br label %114

114:                                              ; preds = %104
  %115 = load i32, ptr %5, align 4, !tbaa !9
  %116 = add nsw i32 %115, 1
  store i32 %116, ptr %5, align 4, !tbaa !9
  br label %100, !llvm.loop !20

117:                                              ; preds = %103
  call void @llvm.lifetime.start.p0(ptr %6) #5
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %118

118:                                              ; preds = %133, %117
  %119 = load i32, ptr %6, align 4, !tbaa !9
  %120 = icmp slt i32 %119, 64
  br i1 %120, label %122, label %121

121:                                              ; preds = %118
  call void @llvm.lifetime.end.p0(ptr %6) #5
  br label %136

122:                                              ; preds = %118
  %123 = load i32, ptr %6, align 4, !tbaa !9
  %124 = sext i32 %123 to i64
  %125 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %124
  %126 = load double, ptr %125, align 8, !tbaa !12
  %127 = call double @llvm.fabs.f64(double %126)
  %128 = fmul double %127, 1.000000e+03
  %129 = fptoui double %128 to i32
  %130 = load i32, ptr %6, align 4, !tbaa !9
  %131 = sext i32 %130 to i64
  %132 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %131
  store i32 %129, ptr %132, align 4, !tbaa !9
  br label %133

133:                                              ; preds = %122
  %134 = load i32, ptr %6, align 4, !tbaa !9
  %135 = add nsw i32 %134, 1
  store i32 %135, ptr %6, align 4, !tbaa !9
  br label %118, !llvm.loop !21

136:                                              ; preds = %121
  call void @llvm.lifetime.start.p0(ptr %7) #5
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %137

137:                                              ; preds = %158, %136
  %138 = load i32, ptr %7, align 4, !tbaa !9
  %139 = icmp slt i32 %138, 64
  br i1 %139, label %141, label %140

140:                                              ; preds = %137
  call void @llvm.lifetime.end.p0(ptr %7) #5
  br label %161

141:                                              ; preds = %137
  %142 = load i32, ptr %7, align 4, !tbaa !9
  %143 = sext i32 %142 to i64
  %144 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %143
  %145 = load float, ptr %144, align 4, !tbaa !14
  %146 = fmul float %145, 1.000000e-03
  %147 = call float @llvm.floor.f32(float %146)
  %148 = load i32, ptr %7, align 4, !tbaa !9
  %149 = sext i32 %148 to i64
  %150 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %149
  %151 = load float, ptr %150, align 4, !tbaa !14
  %152 = call float @llvm.fabs.f32(float %151)
  %153 = call float @sqrtf(float noundef %152) #5
  %154 = fadd float %147, %153
  %155 = load i32, ptr %7, align 4, !tbaa !9
  %156 = sext i32 %155 to i64
  %157 = getelementptr inbounds [64 x float], ptr @g, i64 0, i64 %156
  store float %154, ptr %157, align 4, !tbaa !14
  br label %158

158:                                              ; preds = %141
  %159 = load i32, ptr %7, align 4, !tbaa !9
  %160 = add nsw i32 %159, 1
  store i32 %160, ptr %7, align 4, !tbaa !9
  br label %137, !llvm.loop !22

161:                                              ; preds = %140
  call void @llvm.lifetime.start.p0(ptr %8) #5
  store i32 0, ptr %8, align 4, !tbaa !9
  br label %162

162:                                              ; preds = %192, %161
  %163 = load i32, ptr %8, align 4, !tbaa !9
  %164 = icmp slt i32 %163, 64
  br i1 %164, label %166, label %165

165:                                              ; preds = %162
  call void @llvm.lifetime.end.p0(ptr %8) #5
  br label %195

166:                                              ; preds = %162
  %167 = load i32, ptr %8, align 4, !tbaa !9
  %168 = sext i32 %167 to i64
  %169 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %168
  %170 = load double, ptr %169, align 8, !tbaa !12
  %171 = fmul double %170, 2.500000e+00
  %172 = call double @llvm.floor.f64(double %171)
  %173 = load i32, ptr %8, align 4, !tbaa !9
  %174 = sext i32 %173 to i64
  %175 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %174
  %176 = load double, ptr %175, align 8, !tbaa !12
  %177 = fneg double %176
  %178 = call double @llvm.copysign.f64(double %172, double %177)
  %179 = load i32, ptr %8, align 4, !tbaa !9
  %180 = sext i32 %179 to i64
  %181 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %180
  %182 = load double, ptr %181, align 8, !tbaa !12
  %183 = load i32, ptr %8, align 4, !tbaa !9
  %184 = sext i32 %183 to i64
  %185 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %184
  %186 = load double, ptr %185, align 8, !tbaa !12
  %187 = fmul double %182, %186
  %188 = call double @llvm.fmuladd.f64(double %187, double f0x3BC79CA10C924223, double %178)
  %189 = load i32, ptr %8, align 4, !tbaa !9
  %190 = sext i32 %189 to i64
  %191 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %190
  store double %188, ptr %191, align 8, !tbaa !12
  br label %192

192:                                              ; preds = %166
  %193 = load i32, ptr %8, align 4, !tbaa !9
  %194 = add nsw i32 %193, 1
  store i32 %194, ptr %8, align 4, !tbaa !9
  br label %162, !llvm.loop !23

195:                                              ; preds = %165
  call void @llvm.lifetime.start.p0(ptr %9) #5
  store i32 0, ptr %9, align 4, !tbaa !9
  br label %196

196:                                              ; preds = %231, %195
  %197 = load i32, ptr %9, align 4, !tbaa !9
  %198 = icmp slt i32 %197, 64
  br i1 %198, label %200, label %199

199:                                              ; preds = %196
  call void @llvm.lifetime.end.p0(ptr %9) #5
  br label %234

200:                                              ; preds = %196
  %201 = load i32, ptr %9, align 4, !tbaa !9
  %202 = sext i32 %201 to i64
  %203 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %202
  %204 = load double, ptr %203, align 8, !tbaa !12
  %205 = fcmp ogt double %204, 1.000000e+00
  br i1 %205, label %206, label %211

206:                                              ; preds = %200
  %207 = load i32, ptr %9, align 4, !tbaa !9
  %208 = sext i32 %207 to i64
  %209 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %208
  %210 = load double, ptr %209, align 8, !tbaa !12
  br label %226

211:                                              ; preds = %200
  %212 = load i32, ptr %9, align 4, !tbaa !9
  %213 = sext i32 %212 to i64
  %214 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %213
  %215 = load double, ptr %214, align 8, !tbaa !12
  %216 = fcmp olt double %215, -3.000000e+00
  br i1 %216, label %217, label %223

217:                                              ; preds = %211
  %218 = load i32, ptr %9, align 4, !tbaa !9
  %219 = sext i32 %218 to i64
  %220 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %219
  %221 = load double, ptr %220, align 8, !tbaa !12
  %222 = fneg double %221
  br label %224

223:                                              ; preds = %211
  br label %224

224:                                              ; preds = %223, %217
  %225 = phi double [ %222, %217 ], [ 5.000000e-01, %223 ]
  br label %226

226:                                              ; preds = %224, %206
  %227 = phi double [ %210, %206 ], [ %225, %224 ]
  %228 = load i32, ptr %9, align 4, !tbaa !9
  %229 = sext i32 %228 to i64
  %230 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %229
  store double %227, ptr %230, align 8, !tbaa !12
  br label %231

231:                                              ; preds = %226
  %232 = load i32, ptr %9, align 4, !tbaa !9
  %233 = add nsw i32 %232, 1
  store i32 %233, ptr %9, align 4, !tbaa !9
  br label %196, !llvm.loop !24

234:                                              ; preds = %199
  call void @llvm.lifetime.start.p0(ptr %10) #5
  store double 0.000000e+00, ptr %10, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %11) #5
  store double 0.000000e+00, ptr %11, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %12) #5
  store double 0.000000e+00, ptr %12, align 8, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %13) #5
  store i64 0, ptr %13, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %14) #5
  store i64 0, ptr %14, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %15) #5
  store i32 0, ptr %15, align 4, !tbaa !9
  br label %235

235:                                              ; preds = %272, %234
  %236 = load i32, ptr %15, align 4, !tbaa !9
  %237 = icmp slt i32 %236, 64
  br i1 %237, label %239, label %238

238:                                              ; preds = %235
  call void @llvm.lifetime.end.p0(ptr %15) #5
  br label %275

239:                                              ; preds = %235
  %240 = load i32, ptr %15, align 4, !tbaa !9
  %241 = sext i32 %240 to i64
  %242 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %241
  %243 = load double, ptr %242, align 8, !tbaa !12
  %244 = load double, ptr %10, align 8, !tbaa !12
  %245 = fadd double %244, %243
  store double %245, ptr %10, align 8, !tbaa !12
  %246 = load i32, ptr %15, align 4, !tbaa !9
  %247 = sext i32 %246 to i64
  %248 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %247
  %249 = load double, ptr %248, align 8, !tbaa !12
  %250 = load double, ptr %11, align 8, !tbaa !12
  %251 = fadd double %250, %249
  store double %251, ptr %11, align 8, !tbaa !12
  %252 = load i32, ptr %15, align 4, !tbaa !9
  %253 = sext i32 %252 to i64
  %254 = getelementptr inbounds [64 x float], ptr @g, i64 0, i64 %253
  %255 = load float, ptr %254, align 4, !tbaa !14
  %256 = fpext float %255 to double
  %257 = load double, ptr %12, align 8, !tbaa !12
  %258 = fadd double %257, %256
  store double %258, ptr %12, align 8, !tbaa !12
  %259 = load i32, ptr %15, align 4, !tbaa !9
  %260 = sext i32 %259 to i64
  %261 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %260
  %262 = load i32, ptr %261, align 4, !tbaa !9
  %263 = zext i32 %262 to i64
  %264 = load i64, ptr %13, align 8, !tbaa !10
  %265 = add i64 %264, %263
  store i64 %265, ptr %13, align 8, !tbaa !10
  %266 = load i32, ptr %15, align 4, !tbaa !9
  %267 = sext i32 %266 to i64
  %268 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %267
  %269 = load i64, ptr %268, align 8, !tbaa !10
  %270 = load i64, ptr %14, align 8, !tbaa !10
  %271 = add nsw i64 %270, %269
  store i64 %271, ptr %14, align 8, !tbaa !10
  br label %272

272:                                              ; preds = %239
  %273 = load i32, ptr %15, align 4, !tbaa !9
  %274 = add nsw i32 %273, 1
  store i32 %274, ptr %15, align 4, !tbaa !9
  br label %235, !llvm.loop !25

275:                                              ; preds = %238
  %276 = load double, ptr %10, align 8, !tbaa !12
  %277 = load double, ptr %11, align 8, !tbaa !12
  %278 = load double, ptr %12, align 8, !tbaa !12
  %279 = load i64, ptr %13, align 8, !tbaa !10
  %280 = load i64, ptr %14, align 8, !tbaa !10
  %281 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %276, double noundef %277, double noundef %278, i64 noundef %279, i64 noundef %280)
  call void @llvm.lifetime.start.p0(ptr %16) #5
  store i32 0, ptr %16, align 4, !tbaa !9
  br label %282

282:                                              ; preds = %310, %275
  %283 = load i32, ptr %16, align 4, !tbaa !9
  %284 = icmp slt i32 %283, 64
  br i1 %284, label %286, label %285

285:                                              ; preds = %282
  call void @llvm.lifetime.end.p0(ptr %16) #5
  br label %313

286:                                              ; preds = %282
  %287 = load i32, ptr %16, align 4, !tbaa !9
  %288 = load i32, ptr %16, align 4, !tbaa !9
  %289 = sext i32 %288 to i64
  %290 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %289
  %291 = load double, ptr %290, align 8, !tbaa !12
  %292 = load i32, ptr %16, align 4, !tbaa !9
  %293 = sext i32 %292 to i64
  %294 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %293
  %295 = load double, ptr %294, align 8, !tbaa !12
  %296 = load i32, ptr %16, align 4, !tbaa !9
  %297 = sext i32 %296 to i64
  %298 = getelementptr inbounds [64 x float], ptr @g, i64 0, i64 %297
  %299 = load float, ptr %298, align 4, !tbaa !14
  %300 = fpext float %299 to double
  %301 = load i32, ptr %16, align 4, !tbaa !9
  %302 = sext i32 %301 to i64
  %303 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %302
  %304 = load i32, ptr %303, align 4, !tbaa !9
  %305 = load i32, ptr %16, align 4, !tbaa !9
  %306 = sext i32 %305 to i64
  %307 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %306
  %308 = load i64, ptr %307, align 8, !tbaa !10
  %309 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %287, double noundef %291, double noundef %295, double noundef %300, i32 noundef %304, i64 noundef %308)
  br label %310

310:                                              ; preds = %286
  %311 = load i32, ptr %16, align 4, !tbaa !9
  %312 = add nsw i32 %311, 7
  store i32 %312, ptr %16, align 4, !tbaa !9
  br label %282, !llvm.loop !26

313:                                              ; preds = %285
  call void @llvm.lifetime.end.p0(ptr %14) #5
  call void @llvm.lifetime.end.p0(ptr %13) #5
  call void @llvm.lifetime.end.p0(ptr %12) #5
  call void @llvm.lifetime.end.p0(ptr %11) #5
  call void @llvm.lifetime.end.p0(ptr %10) #5
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.floor.f32(float) #2

; Function Attrs: nounwind
declare float @sqrtf(float noundef) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.floor.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.copysign.f64(double, double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #2

declare i32 @printf(ptr noundef, ...) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }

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
!11 = !{!"long long", !7, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"double", !7, i64 0}
!14 = !{!15, !15, i64 0}
!15 = !{!"float", !7, i64 0}
!16 = distinct !{!16, !17}
!17 = !{!"llvm.loop.mustprogress"}
!18 = distinct !{!18, !17}
!19 = distinct !{!19, !17}
!20 = distinct !{!20, !17}
!21 = distinct !{!21, !17}
!22 = distinct !{!22, !17}
!23 = distinct !{!23, !17}
!24 = distinct !{!24, !17}
!25 = distinct !{!25, !17}
!26 = distinct !{!26, !17}
