; @source: tests/e2e/src/float/fp_vector_loops.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/fp_vector_loops.c'
source_filename = "tests/e2e/src/float/fp_vector_loops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@u32 = internal global [64 x i32] zeroinitializer, align 16, !dbg !0
@u64 = internal global [64 x i64] zeroinitializer, align 16, !dbg !22
@s64 = internal global [64 x i64] zeroinitializer, align 16, !dbg !27
@d = internal global [64 x double] zeroinitializer, align 16, !dbg !35
@f = internal global [64 x float] zeroinitializer, align 16, !dbg !30
@e = internal global [64 x double] zeroinitializer, align 16, !dbg !38
@g = internal global [64 x float] zeroinitializer, align 16, !dbg !33
@.str = private unnamed_addr constant [28 x i8] c"%.17g %.17g %.9g %llu %lld\0A\00", align 1, !dbg !11
@.str.1 = private unnamed_addr constant [21 x i8] c"%d %a %a %a %u %lld\0A\00", align 1, !dbg !17

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !52 {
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
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !82
    #dbg_declare(ptr %2, !57, !DIExpression(), !83)
  store i32 0, ptr %2, align 4, !dbg !84, !tbaa !85
  br label %17, !dbg !82

17:                                               ; preds = %54, %0
  %18 = load i32, ptr %2, align 4, !dbg !86, !tbaa !85
  %19 = icmp slt i32 %18, 64, !dbg !88
  br i1 %19, label %21, label %20, !dbg !89

20:                                               ; preds = %17
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !90
  br label %57

21:                                               ; preds = %17
  %22 = load i32, ptr %2, align 4, !dbg !91, !tbaa !85
  %23 = mul i32 %22, -1640531527, !dbg !93
  %24 = load i32, ptr %2, align 4, !dbg !94, !tbaa !85
  %25 = sext i32 %24 to i64, !dbg !95
  %26 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %25, !dbg !95
  store i32 %23, ptr %26, align 4, !dbg !96, !tbaa !85
  %27 = load i32, ptr %2, align 4, !dbg !97, !tbaa !85
  %28 = sext i32 %27 to i64, !dbg !98
  %29 = mul i64 %28, -7046029254386353131, !dbg !99
  %30 = load i32, ptr %2, align 4, !dbg !100, !tbaa !85
  %31 = sext i32 %30 to i64, !dbg !101
  %32 = getelementptr inbounds [64 x i64], ptr @u64, i64 0, i64 %31, !dbg !101
  store i64 %29, ptr %32, align 8, !dbg !102, !tbaa !103
  %33 = load i32, ptr %2, align 4, !dbg !105, !tbaa !85
  %34 = sub nsw i32 %33, 32, !dbg !106
  %35 = sext i32 %34 to i64, !dbg !107
  %36 = mul nsw i64 %35, 1234567890123, !dbg !108
  %37 = load i32, ptr %2, align 4, !dbg !109, !tbaa !85
  %38 = sext i32 %37 to i64, !dbg !110
  %39 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %38, !dbg !110
  store i64 %36, ptr %39, align 8, !dbg !111, !tbaa !103
  %40 = load i32, ptr %2, align 4, !dbg !112, !tbaa !85
  %41 = sitofp i32 %40 to double, !dbg !112
  %42 = fsub double %41, 3.150000e+01, !dbg !113
  %43 = fmul double %42, 1.370000e+00, !dbg !114
  %44 = load i32, ptr %2, align 4, !dbg !115, !tbaa !85
  %45 = sext i32 %44 to i64, !dbg !116
  %46 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %45, !dbg !116
  store double %43, ptr %46, align 8, !dbg !117, !tbaa !118
  %47 = load i32, ptr %2, align 4, !dbg !120, !tbaa !85
  %48 = sub nsw i32 %47, 20, !dbg !121
  %49 = sitofp i32 %48 to float, !dbg !122
  %50 = fmul float %49, 6.100000e-01, !dbg !123
  %51 = load i32, ptr %2, align 4, !dbg !124, !tbaa !85
  %52 = sext i32 %51 to i64, !dbg !125
  %53 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %52, !dbg !125
  store float %50, ptr %53, align 4, !dbg !126, !tbaa !127
  br label %54, !dbg !129

54:                                               ; preds = %21
  %55 = load i32, ptr %2, align 4, !dbg !130, !tbaa !85
  %56 = add nsw i32 %55, 1, !dbg !131
  store i32 %56, ptr %2, align 4, !dbg !132, !tbaa !85
  br label %17, !dbg !90, !llvm.loop !133

57:                                               ; preds = %20
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !137
    #dbg_declare(ptr %3, !59, !DIExpression(), !138)
  store i32 0, ptr %3, align 4, !dbg !139, !tbaa !85
  br label %58, !dbg !137

58:                                               ; preds = %73, %57
  %59 = load i32, ptr %3, align 4, !dbg !140, !tbaa !85
  %60 = icmp slt i32 %59, 64, !dbg !142
  br i1 %60, label %62, label %61, !dbg !143

61:                                               ; preds = %58
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !144
  br label %76

62:                                               ; preds = %58
  %63 = load i32, ptr %3, align 4, !dbg !145, !tbaa !85
  %64 = sext i32 %63 to i64, !dbg !146
  %65 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %64, !dbg !146
  %66 = load i32, ptr %65, align 4, !dbg !146, !tbaa !85
  %67 = uitofp i32 %66 to float, !dbg !147
  %68 = load i32, ptr %3, align 4, !dbg !148, !tbaa !85
  %69 = sext i32 %68 to i64, !dbg !149
  %70 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %69, !dbg !149
  %71 = load float, ptr %70, align 4, !dbg !150, !tbaa !127
  %72 = fadd float %71, %67, !dbg !151
  store float %72, ptr %70, align 4, !dbg !152, !tbaa !127
  br label %73, !dbg !153

73:                                               ; preds = %62
  %74 = load i32, ptr %3, align 4, !dbg !154, !tbaa !85
  %75 = add nsw i32 %74, 1, !dbg !155
  store i32 %75, ptr %3, align 4, !dbg !156, !tbaa !85
  br label %58, !dbg !144, !llvm.loop !157

76:                                               ; preds = %61
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !160
    #dbg_declare(ptr %4, !61, !DIExpression(), !161)
  store i32 0, ptr %4, align 4, !dbg !162, !tbaa !85
  br label %77, !dbg !160

77:                                               ; preds = %96, %76
  %78 = load i32, ptr %4, align 4, !dbg !163, !tbaa !85
  %79 = icmp slt i32 %78, 64, !dbg !165
  br i1 %79, label %81, label %80, !dbg !166

80:                                               ; preds = %77
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !167
  br label %99

81:                                               ; preds = %77
  %82 = load i32, ptr %4, align 4, !dbg !168, !tbaa !85
  %83 = sext i32 %82 to i64, !dbg !169
  %84 = getelementptr inbounds [64 x i64], ptr @u64, i64 0, i64 %83, !dbg !169
  %85 = load i64, ptr %84, align 8, !dbg !169, !tbaa !103
  %86 = uitofp i64 %85 to double, !dbg !170
  %87 = load i32, ptr %4, align 4, !dbg !171, !tbaa !85
  %88 = sext i32 %87 to i64, !dbg !172
  %89 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %88, !dbg !172
  %90 = load i64, ptr %89, align 8, !dbg !172, !tbaa !103
  %91 = sitofp i64 %90 to double, !dbg !173
  %92 = fadd double %86, %91, !dbg !174
  %93 = load i32, ptr %4, align 4, !dbg !175, !tbaa !85
  %94 = sext i32 %93 to i64, !dbg !176
  %95 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %94, !dbg !176
  store double %92, ptr %95, align 8, !dbg !177, !tbaa !118
  br label %96, !dbg !178

96:                                               ; preds = %81
  %97 = load i32, ptr %4, align 4, !dbg !179, !tbaa !85
  %98 = add nsw i32 %97, 1, !dbg !180
  store i32 %98, ptr %4, align 4, !dbg !181, !tbaa !85
  br label %77, !dbg !167, !llvm.loop !182

99:                                               ; preds = %80
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !185
    #dbg_declare(ptr %5, !63, !DIExpression(), !186)
  store i32 0, ptr %5, align 4, !dbg !187, !tbaa !85
  br label %100, !dbg !185

100:                                              ; preds = %114, %99
  %101 = load i32, ptr %5, align 4, !dbg !188, !tbaa !85
  %102 = icmp slt i32 %101, 64, !dbg !190
  br i1 %102, label %104, label %103, !dbg !191

103:                                              ; preds = %100
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !192
  br label %117

104:                                              ; preds = %100
  %105 = load i32, ptr %5, align 4, !dbg !193, !tbaa !85
  %106 = sext i32 %105 to i64, !dbg !194
  %107 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %106, !dbg !194
  %108 = load double, ptr %107, align 8, !dbg !194, !tbaa !118
  %109 = fptosi double %108 to i64, !dbg !195
  %110 = mul nsw i64 %109, 3, !dbg !196
  %111 = load i32, ptr %5, align 4, !dbg !197, !tbaa !85
  %112 = sext i32 %111 to i64, !dbg !198
  %113 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %112, !dbg !198
  store i64 %110, ptr %113, align 8, !dbg !199, !tbaa !103
  br label %114, !dbg !200

114:                                              ; preds = %104
  %115 = load i32, ptr %5, align 4, !dbg !201, !tbaa !85
  %116 = add nsw i32 %115, 1, !dbg !202
  store i32 %116, ptr %5, align 4, !dbg !203, !tbaa !85
  br label %100, !dbg !192, !llvm.loop !204

117:                                              ; preds = %103
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !207
    #dbg_declare(ptr %6, !65, !DIExpression(), !208)
  store i32 0, ptr %6, align 4, !dbg !209, !tbaa !85
  br label %118, !dbg !207

118:                                              ; preds = %133, %117
  %119 = load i32, ptr %6, align 4, !dbg !210, !tbaa !85
  %120 = icmp slt i32 %119, 64, !dbg !212
  br i1 %120, label %122, label %121, !dbg !213

121:                                              ; preds = %118
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !214
  br label %136

122:                                              ; preds = %118
  %123 = load i32, ptr %6, align 4, !dbg !215, !tbaa !85
  %124 = sext i32 %123 to i64, !dbg !216
  %125 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %124, !dbg !216
  %126 = load double, ptr %125, align 8, !dbg !216, !tbaa !118
  %127 = call double @llvm.fabs.f64(double %126), !dbg !217
  %128 = fmul double %127, 1.000000e+03, !dbg !218
  %129 = fptoui double %128 to i32, !dbg !219
  %130 = load i32, ptr %6, align 4, !dbg !220, !tbaa !85
  %131 = sext i32 %130 to i64, !dbg !221
  %132 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %131, !dbg !221
  store i32 %129, ptr %132, align 4, !dbg !222, !tbaa !85
  br label %133, !dbg !223

133:                                              ; preds = %122
  %134 = load i32, ptr %6, align 4, !dbg !224, !tbaa !85
  %135 = add nsw i32 %134, 1, !dbg !225
  store i32 %135, ptr %6, align 4, !dbg !226, !tbaa !85
  br label %118, !dbg !214, !llvm.loop !227

136:                                              ; preds = %121
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !230
    #dbg_declare(ptr %7, !67, !DIExpression(), !231)
  store i32 0, ptr %7, align 4, !dbg !232, !tbaa !85
  br label %137, !dbg !230

137:                                              ; preds = %158, %136
  %138 = load i32, ptr %7, align 4, !dbg !233, !tbaa !85
  %139 = icmp slt i32 %138, 64, !dbg !235
  br i1 %139, label %141, label %140, !dbg !236

140:                                              ; preds = %137
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !237
  br label %161

141:                                              ; preds = %137
  %142 = load i32, ptr %7, align 4, !dbg !238, !tbaa !85
  %143 = sext i32 %142 to i64, !dbg !239
  %144 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %143, !dbg !239
  %145 = load float, ptr %144, align 4, !dbg !239, !tbaa !127
  %146 = fmul float %145, 1.000000e-03, !dbg !240
  %147 = call float @llvm.floor.f32(float %146), !dbg !241
  %148 = load i32, ptr %7, align 4, !dbg !242, !tbaa !85
  %149 = sext i32 %148 to i64, !dbg !243
  %150 = getelementptr inbounds [64 x float], ptr @f, i64 0, i64 %149, !dbg !243
  %151 = load float, ptr %150, align 4, !dbg !243, !tbaa !127
  %152 = call float @llvm.fabs.f32(float %151), !dbg !244
  %153 = call float @sqrtf(float noundef %152) #5, !dbg !245
  %154 = fadd float %147, %153, !dbg !246
  %155 = load i32, ptr %7, align 4, !dbg !247, !tbaa !85
  %156 = sext i32 %155 to i64, !dbg !248
  %157 = getelementptr inbounds [64 x float], ptr @g, i64 0, i64 %156, !dbg !248
  store float %154, ptr %157, align 4, !dbg !249, !tbaa !127
  br label %158, !dbg !250

158:                                              ; preds = %141
  %159 = load i32, ptr %7, align 4, !dbg !251, !tbaa !85
  %160 = add nsw i32 %159, 1, !dbg !252
  store i32 %160, ptr %7, align 4, !dbg !253, !tbaa !85
  br label %137, !dbg !237, !llvm.loop !254

161:                                              ; preds = %140
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !257
    #dbg_declare(ptr %8, !69, !DIExpression(), !258)
  store i32 0, ptr %8, align 4, !dbg !259, !tbaa !85
  br label %162, !dbg !257

162:                                              ; preds = %192, %161
  %163 = load i32, ptr %8, align 4, !dbg !260, !tbaa !85
  %164 = icmp slt i32 %163, 64, !dbg !262
  br i1 %164, label %166, label %165, !dbg !263

165:                                              ; preds = %162
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !264
  br label %195

166:                                              ; preds = %162
  %167 = load i32, ptr %8, align 4, !dbg !265, !tbaa !85
  %168 = sext i32 %167 to i64, !dbg !266
  %169 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %168, !dbg !266
  %170 = load double, ptr %169, align 8, !dbg !266, !tbaa !118
  %171 = fmul double %170, 2.500000e+00, !dbg !267
  %172 = call double @llvm.floor.f64(double %171), !dbg !268
  %173 = load i32, ptr %8, align 4, !dbg !269, !tbaa !85
  %174 = sext i32 %173 to i64, !dbg !270
  %175 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %174, !dbg !270
  %176 = load double, ptr %175, align 8, !dbg !270, !tbaa !118
  %177 = fneg double %176, !dbg !271
  %178 = call double @llvm.copysign.f64(double %172, double %177), !dbg !272
  %179 = load i32, ptr %8, align 4, !dbg !273, !tbaa !85
  %180 = sext i32 %179 to i64, !dbg !274
  %181 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %180, !dbg !274
  %182 = load double, ptr %181, align 8, !dbg !274, !tbaa !118
  %183 = load i32, ptr %8, align 4, !dbg !275, !tbaa !85
  %184 = sext i32 %183 to i64, !dbg !276
  %185 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %184, !dbg !276
  %186 = load double, ptr %185, align 8, !dbg !276, !tbaa !118
  %187 = fmul double %182, %186, !dbg !277
  %188 = call double @llvm.fmuladd.f64(double %187, double f0x3BC79CA10C924223, double %178), !dbg !278
  %189 = load i32, ptr %8, align 4, !dbg !279, !tbaa !85
  %190 = sext i32 %189 to i64, !dbg !280
  %191 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %190, !dbg !280
  store double %188, ptr %191, align 8, !dbg !281, !tbaa !118
  br label %192, !dbg !282

192:                                              ; preds = %166
  %193 = load i32, ptr %8, align 4, !dbg !283, !tbaa !85
  %194 = add nsw i32 %193, 1, !dbg !284
  store i32 %194, ptr %8, align 4, !dbg !285, !tbaa !85
  br label %162, !dbg !264, !llvm.loop !286

195:                                              ; preds = %165
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !289
    #dbg_declare(ptr %9, !71, !DIExpression(), !290)
  store i32 0, ptr %9, align 4, !dbg !291, !tbaa !85
  br label %196, !dbg !289

196:                                              ; preds = %231, %195
  %197 = load i32, ptr %9, align 4, !dbg !292, !tbaa !85
  %198 = icmp slt i32 %197, 64, !dbg !294
  br i1 %198, label %200, label %199, !dbg !295

199:                                              ; preds = %196
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !296
  br label %234

200:                                              ; preds = %196
  %201 = load i32, ptr %9, align 4, !dbg !297, !tbaa !85
  %202 = sext i32 %201 to i64, !dbg !298
  %203 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %202, !dbg !298
  %204 = load double, ptr %203, align 8, !dbg !298, !tbaa !118
  %205 = fcmp ogt double %204, 1.000000e+00, !dbg !299
  br i1 %205, label %206, label %211, !dbg !300

206:                                              ; preds = %200
  %207 = load i32, ptr %9, align 4, !dbg !301, !tbaa !85
  %208 = sext i32 %207 to i64, !dbg !302
  %209 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %208, !dbg !302
  %210 = load double, ptr %209, align 8, !dbg !302, !tbaa !118
  br label %226, !dbg !298

211:                                              ; preds = %200
  %212 = load i32, ptr %9, align 4, !dbg !303, !tbaa !85
  %213 = sext i32 %212 to i64, !dbg !304
  %214 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %213, !dbg !304
  %215 = load double, ptr %214, align 8, !dbg !304, !tbaa !118
  %216 = fcmp olt double %215, -3.000000e+00, !dbg !305
  br i1 %216, label %217, label %223, !dbg !306

217:                                              ; preds = %211
  %218 = load i32, ptr %9, align 4, !dbg !307, !tbaa !85
  %219 = sext i32 %218 to i64, !dbg !308
  %220 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %219, !dbg !308
  %221 = load double, ptr %220, align 8, !dbg !308, !tbaa !118
  %222 = fneg double %221, !dbg !309
  br label %224, !dbg !304

223:                                              ; preds = %211
  br label %224, !dbg !304

224:                                              ; preds = %223, %217
  %225 = phi double [ %222, %217 ], [ 5.000000e-01, %223 ], !dbg !304
  br label %226, !dbg !298

226:                                              ; preds = %224, %206
  %227 = phi double [ %210, %206 ], [ %225, %224 ], !dbg !310
  %228 = load i32, ptr %9, align 4, !dbg !311, !tbaa !85
  %229 = sext i32 %228 to i64, !dbg !312
  %230 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %229, !dbg !312
  store double %227, ptr %230, align 8, !dbg !313, !tbaa !118
  br label %231, !dbg !314

231:                                              ; preds = %226
  %232 = load i32, ptr %9, align 4, !dbg !315, !tbaa !85
  %233 = add nsw i32 %232, 1, !dbg !316
  store i32 %233, ptr %9, align 4, !dbg !317, !tbaa !85
  br label %196, !dbg !296, !llvm.loop !318

234:                                              ; preds = %199
  call void @llvm.lifetime.start.p0(ptr %10) #5, !dbg !321
    #dbg_declare(ptr %10, !73, !DIExpression(), !322)
  store double 0.000000e+00, ptr %10, align 8, !dbg !323, !tbaa !118
  call void @llvm.lifetime.start.p0(ptr %11) #5, !dbg !321
    #dbg_declare(ptr %11, !74, !DIExpression(), !324)
  store double 0.000000e+00, ptr %11, align 8, !dbg !325, !tbaa !118
  call void @llvm.lifetime.start.p0(ptr %12) #5, !dbg !321
    #dbg_declare(ptr %12, !75, !DIExpression(), !326)
  store double 0.000000e+00, ptr %12, align 8, !dbg !327, !tbaa !118
  call void @llvm.lifetime.start.p0(ptr %13) #5, !dbg !328
    #dbg_declare(ptr %13, !76, !DIExpression(), !329)
  store i64 0, ptr %13, align 8, !dbg !330, !tbaa !103
  call void @llvm.lifetime.start.p0(ptr %14) #5, !dbg !331
    #dbg_declare(ptr %14, !77, !DIExpression(), !332)
  store i64 0, ptr %14, align 8, !dbg !333, !tbaa !103
  call void @llvm.lifetime.start.p0(ptr %15) #5, !dbg !334
    #dbg_declare(ptr %15, !78, !DIExpression(), !335)
  store i32 0, ptr %15, align 4, !dbg !336, !tbaa !85
  br label %235, !dbg !334

235:                                              ; preds = %272, %234
  %236 = load i32, ptr %15, align 4, !dbg !337, !tbaa !85
  %237 = icmp slt i32 %236, 64, !dbg !339
  br i1 %237, label %239, label %238, !dbg !340

238:                                              ; preds = %235
  call void @llvm.lifetime.end.p0(ptr %15) #5, !dbg !341
  br label %275

239:                                              ; preds = %235
  %240 = load i32, ptr %15, align 4, !dbg !342, !tbaa !85
  %241 = sext i32 %240 to i64, !dbg !344
  %242 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %241, !dbg !344
  %243 = load double, ptr %242, align 8, !dbg !344, !tbaa !118
  %244 = load double, ptr %10, align 8, !dbg !345, !tbaa !118
  %245 = fadd double %244, %243, !dbg !346
  store double %245, ptr %10, align 8, !dbg !347, !tbaa !118
  %246 = load i32, ptr %15, align 4, !dbg !348, !tbaa !85
  %247 = sext i32 %246 to i64, !dbg !349
  %248 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %247, !dbg !349
  %249 = load double, ptr %248, align 8, !dbg !349, !tbaa !118
  %250 = load double, ptr %11, align 8, !dbg !350, !tbaa !118
  %251 = fadd double %250, %249, !dbg !351
  store double %251, ptr %11, align 8, !dbg !352, !tbaa !118
  %252 = load i32, ptr %15, align 4, !dbg !353, !tbaa !85
  %253 = sext i32 %252 to i64, !dbg !354
  %254 = getelementptr inbounds [64 x float], ptr @g, i64 0, i64 %253, !dbg !354
  %255 = load float, ptr %254, align 4, !dbg !354, !tbaa !127
  %256 = fpext float %255 to double, !dbg !354
  %257 = load double, ptr %12, align 8, !dbg !355, !tbaa !118
  %258 = fadd double %257, %256, !dbg !356
  store double %258, ptr %12, align 8, !dbg !357, !tbaa !118
  %259 = load i32, ptr %15, align 4, !dbg !358, !tbaa !85
  %260 = sext i32 %259 to i64, !dbg !359
  %261 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %260, !dbg !359
  %262 = load i32, ptr %261, align 4, !dbg !359, !tbaa !85
  %263 = zext i32 %262 to i64, !dbg !359
  %264 = load i64, ptr %13, align 8, !dbg !360, !tbaa !103
  %265 = add i64 %264, %263, !dbg !361
  store i64 %265, ptr %13, align 8, !dbg !362, !tbaa !103
  %266 = load i32, ptr %15, align 4, !dbg !363, !tbaa !85
  %267 = sext i32 %266 to i64, !dbg !364
  %268 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %267, !dbg !364
  %269 = load i64, ptr %268, align 8, !dbg !364, !tbaa !103
  %270 = load i64, ptr %14, align 8, !dbg !365, !tbaa !103
  %271 = add nsw i64 %270, %269, !dbg !366
  store i64 %271, ptr %14, align 8, !dbg !367, !tbaa !103
  br label %272, !dbg !368

272:                                              ; preds = %239
  %273 = load i32, ptr %15, align 4, !dbg !369, !tbaa !85
  %274 = add nsw i32 %273, 1, !dbg !370
  store i32 %274, ptr %15, align 4, !dbg !371, !tbaa !85
  br label %235, !dbg !341, !llvm.loop !372

275:                                              ; preds = %238
  %276 = load double, ptr %10, align 8, !dbg !375, !tbaa !118
  %277 = load double, ptr %11, align 8, !dbg !376, !tbaa !118
  %278 = load double, ptr %12, align 8, !dbg !377, !tbaa !118
  %279 = load i64, ptr %13, align 8, !dbg !378, !tbaa !103
  %280 = load i64, ptr %14, align 8, !dbg !379, !tbaa !103
  %281 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %276, double noundef %277, double noundef %278, i64 noundef %279, i64 noundef %280), !dbg !380
  call void @llvm.lifetime.start.p0(ptr %16) #5, !dbg !381
    #dbg_declare(ptr %16, !80, !DIExpression(), !382)
  store i32 0, ptr %16, align 4, !dbg !383, !tbaa !85
  br label %282, !dbg !381

282:                                              ; preds = %310, %275
  %283 = load i32, ptr %16, align 4, !dbg !384, !tbaa !85
  %284 = icmp slt i32 %283, 64, !dbg !386
  br i1 %284, label %286, label %285, !dbg !387

285:                                              ; preds = %282
  call void @llvm.lifetime.end.p0(ptr %16) #5, !dbg !388
  br label %313

286:                                              ; preds = %282
  %287 = load i32, ptr %16, align 4, !dbg !389, !tbaa !85
  %288 = load i32, ptr %16, align 4, !dbg !390, !tbaa !85
  %289 = sext i32 %288 to i64, !dbg !391
  %290 = getelementptr inbounds [64 x double], ptr @d, i64 0, i64 %289, !dbg !391
  %291 = load double, ptr %290, align 8, !dbg !391, !tbaa !118
  %292 = load i32, ptr %16, align 4, !dbg !392, !tbaa !85
  %293 = sext i32 %292 to i64, !dbg !393
  %294 = getelementptr inbounds [64 x double], ptr @e, i64 0, i64 %293, !dbg !393
  %295 = load double, ptr %294, align 8, !dbg !393, !tbaa !118
  %296 = load i32, ptr %16, align 4, !dbg !394, !tbaa !85
  %297 = sext i32 %296 to i64, !dbg !395
  %298 = getelementptr inbounds [64 x float], ptr @g, i64 0, i64 %297, !dbg !395
  %299 = load float, ptr %298, align 4, !dbg !395, !tbaa !127
  %300 = fpext float %299 to double, !dbg !396
  %301 = load i32, ptr %16, align 4, !dbg !397, !tbaa !85
  %302 = sext i32 %301 to i64, !dbg !398
  %303 = getelementptr inbounds [64 x i32], ptr @u32, i64 0, i64 %302, !dbg !398
  %304 = load i32, ptr %303, align 4, !dbg !398, !tbaa !85
  %305 = load i32, ptr %16, align 4, !dbg !399, !tbaa !85
  %306 = sext i32 %305 to i64, !dbg !400
  %307 = getelementptr inbounds [64 x i64], ptr @s64, i64 0, i64 %306, !dbg !400
  %308 = load i64, ptr %307, align 8, !dbg !400, !tbaa !103
  %309 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %287, double noundef %291, double noundef %295, double noundef %300, i32 noundef %304, i64 noundef %308), !dbg !401
  br label %310, !dbg !402

310:                                              ; preds = %286
  %311 = load i32, ptr %16, align 4, !dbg !403, !tbaa !85
  %312 = add nsw i32 %311, 7, !dbg !404
  store i32 %312, ptr %16, align 4, !dbg !405, !tbaa !85
  br label %282, !dbg !388, !llvm.loop !406

313:                                              ; preds = %285
  call void @llvm.lifetime.end.p0(ptr %14) #5, !dbg !409
  call void @llvm.lifetime.end.p0(ptr %13) #5, !dbg !409
  call void @llvm.lifetime.end.p0(ptr %12) #5, !dbg !409
  call void @llvm.lifetime.end.p0(ptr %11) #5, !dbg !409
  call void @llvm.lifetime.end.p0(ptr %10) #5, !dbg !409
  ret i32 0, !dbg !410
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
declare !dbg !411 float @sqrtf(float noundef) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.floor.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.copysign.f64(double, double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #2

declare !dbg !415 i32 @printf(ptr noundef, ...) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!41, !42, !43, !44, !45}
!llvm.ident = !{!46}
!llvm.errno.tbaa = !{!47}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "u32", scope: !2, file: !3, line: 8, type: !40, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !10, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/float/fp_vector_loops.c", directory: ".", checksumkind: CSK_MD5, checksum: "bd04ec871b6da5906ad439c7c9a8a9bd")
!4 = !{!5, !6, !7, !8, !9}
!5 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!6 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!7 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!8 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!9 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!10 = !{!11, !17, !0, !22, !27, !30, !33, !35, !38}
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 33, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 224, elements: !15)
!14 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!15 = !{!16}
!16 = !DISubrange(count: 28)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !3, line: 34, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 168, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 21)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(name: "u64", scope: !2, file: !3, line: 9, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !6, size: 4096, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 64)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(name: "s64", scope: !2, file: !3, line: 10, type: !29, isLocal: true, isDefinition: true)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !7, size: 4096, elements: !25)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(name: "f", scope: !2, file: !3, line: 11, type: !32, isLocal: true, isDefinition: true)
!32 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 2048, elements: !25)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(name: "g", scope: !2, file: !3, line: 11, type: !32, isLocal: true, isDefinition: true)
!35 = !DIGlobalVariableExpression(var: !36, expr: !DIExpression())
!36 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 12, type: !37, isLocal: true, isDefinition: true)
!37 = !DICompositeType(tag: DW_TAG_array_type, baseType: !9, size: 4096, elements: !25)
!38 = !DIGlobalVariableExpression(var: !39, expr: !DIExpression())
!39 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 12, type: !37, isLocal: true, isDefinition: true)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 2048, elements: !25)
!41 = !{i32 7, !"Dwarf Version", i32 5}
!42 = !{i32 2, !"Debug Info Version", i32 3}
!43 = !{i32 8, !"PIC Level", i32 2}
!44 = !{i32 7, !"PIE Level", i32 2}
!45 = !{i32 7, !"uwtable", i32 2}
!46 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!47 = !{!48, !49, i64 0}
!48 = !{!"__libc_errno", !49, i64 0}
!49 = !{!"int", !50, i64 0}
!50 = !{!"omnipotent char", !51, i64 0}
!51 = !{!"Simple C/C++ TBAA"}
!52 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 14, type: !53, scopeLine: 14, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !56, keyInstructions: true)
!53 = !DISubroutineType(types: !54)
!54 = !{!55}
!55 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!56 = !{!57, !59, !61, !63, !65, !67, !69, !71, !73, !74, !75, !76, !77, !78, !80}
!57 = !DILocalVariable(name: "i", scope: !58, file: !3, line: 15, type: !55)
!58 = distinct !DILexicalBlock(scope: !52, file: !3, line: 15, column: 5)
!59 = !DILocalVariable(name: "i", scope: !60, file: !3, line: 22, type: !55)
!60 = distinct !DILexicalBlock(scope: !52, file: !3, line: 22, column: 5)
!61 = !DILocalVariable(name: "i", scope: !62, file: !3, line: 23, type: !55)
!62 = distinct !DILexicalBlock(scope: !52, file: !3, line: 23, column: 5)
!63 = !DILocalVariable(name: "i", scope: !64, file: !3, line: 24, type: !55)
!64 = distinct !DILexicalBlock(scope: !52, file: !3, line: 24, column: 5)
!65 = !DILocalVariable(name: "i", scope: !66, file: !3, line: 25, type: !55)
!66 = distinct !DILexicalBlock(scope: !52, file: !3, line: 25, column: 5)
!67 = !DILocalVariable(name: "i", scope: !68, file: !3, line: 26, type: !55)
!68 = distinct !DILexicalBlock(scope: !52, file: !3, line: 26, column: 5)
!69 = !DILocalVariable(name: "i", scope: !70, file: !3, line: 27, type: !55)
!70 = distinct !DILexicalBlock(scope: !52, file: !3, line: 27, column: 5)
!71 = !DILocalVariable(name: "i", scope: !72, file: !3, line: 28, type: !55)
!72 = distinct !DILexicalBlock(scope: !52, file: !3, line: 28, column: 5)
!73 = !DILocalVariable(name: "sd", scope: !52, file: !3, line: 29, type: !9)
!74 = !DILocalVariable(name: "se", scope: !52, file: !3, line: 29, type: !9)
!75 = !DILocalVariable(name: "sf", scope: !52, file: !3, line: 29, type: !9)
!76 = !DILocalVariable(name: "su", scope: !52, file: !3, line: 30, type: !6)
!77 = !DILocalVariable(name: "ss", scope: !52, file: !3, line: 31, type: !7)
!78 = !DILocalVariable(name: "i", scope: !79, file: !3, line: 32, type: !55)
!79 = distinct !DILexicalBlock(scope: !52, file: !3, line: 32, column: 5)
!80 = !DILocalVariable(name: "i", scope: !81, file: !3, line: 34, type: !55)
!81 = distinct !DILexicalBlock(scope: !52, file: !3, line: 34, column: 5)
!82 = !DILocation(line: 15, column: 10, scope: !58)
!83 = !DILocation(line: 15, column: 14, scope: !58)
!84 = !DILocation(line: 15, column: 14, scope: !58, atomGroup: 1, atomRank: 1)
!85 = !{!49, !49, i64 0}
!86 = !DILocation(line: 15, column: 21, scope: !87)
!87 = distinct !DILexicalBlock(scope: !58, file: !3, line: 15, column: 5)
!88 = !DILocation(line: 15, column: 23, scope: !87, atomGroup: 2, atomRank: 1)
!89 = !DILocation(line: 15, column: 5, scope: !58, atomGroup: 3, atomRank: 1)
!90 = !DILocation(line: 15, column: 5, scope: !87)
!91 = !DILocation(line: 16, column: 28, scope: !92)
!92 = distinct !DILexicalBlock(scope: !87, file: !3, line: 15, column: 33)
!93 = !DILocation(line: 16, column: 30, scope: !92, atomGroup: 4, atomRank: 2)
!94 = !DILocation(line: 16, column: 13, scope: !92)
!95 = !DILocation(line: 16, column: 9, scope: !92)
!96 = !DILocation(line: 16, column: 16, scope: !92, atomGroup: 4, atomRank: 1)
!97 = !DILocation(line: 17, column: 38, scope: !92)
!98 = !DILocation(line: 17, column: 18, scope: !92)
!99 = !DILocation(line: 17, column: 40, scope: !92, atomGroup: 5, atomRank: 2)
!100 = !DILocation(line: 17, column: 13, scope: !92)
!101 = !DILocation(line: 17, column: 9, scope: !92)
!102 = !DILocation(line: 17, column: 16, scope: !92, atomGroup: 5, atomRank: 1)
!103 = !{!104, !104, i64 0}
!104 = !{!"long long", !50, i64 0}
!105 = !DILocation(line: 18, column: 30, scope: !92)
!106 = !DILocation(line: 18, column: 32, scope: !92)
!107 = !DILocation(line: 18, column: 18, scope: !92)
!108 = !DILocation(line: 18, column: 38, scope: !92, atomGroup: 6, atomRank: 2)
!109 = !DILocation(line: 18, column: 13, scope: !92)
!110 = !DILocation(line: 18, column: 9, scope: !92)
!111 = !DILocation(line: 18, column: 16, scope: !92, atomGroup: 6, atomRank: 1)
!112 = !DILocation(line: 19, column: 17, scope: !92)
!113 = !DILocation(line: 19, column: 19, scope: !92)
!114 = !DILocation(line: 19, column: 27, scope: !92, atomGroup: 7, atomRank: 2)
!115 = !DILocation(line: 19, column: 11, scope: !92)
!116 = !DILocation(line: 19, column: 9, scope: !92)
!117 = !DILocation(line: 19, column: 14, scope: !92, atomGroup: 7, atomRank: 1)
!118 = !{!119, !119, i64 0}
!119 = !{!"double", !50, i64 0}
!120 = !DILocation(line: 20, column: 24, scope: !92)
!121 = !DILocation(line: 20, column: 26, scope: !92)
!122 = !DILocation(line: 20, column: 16, scope: !92)
!123 = !DILocation(line: 20, column: 32, scope: !92, atomGroup: 8, atomRank: 2)
!124 = !DILocation(line: 20, column: 11, scope: !92)
!125 = !DILocation(line: 20, column: 9, scope: !92)
!126 = !DILocation(line: 20, column: 14, scope: !92, atomGroup: 8, atomRank: 1)
!127 = !{!128, !128, i64 0}
!128 = !{!"float", !50, i64 0}
!129 = !DILocation(line: 21, column: 5, scope: !92, atomGroup: 10, atomRank: 1)
!130 = !DILocation(line: 15, column: 29, scope: !87)
!131 = !DILocation(line: 15, column: 29, scope: !87, atomGroup: 9, atomRank: 2)
!132 = !DILocation(line: 15, column: 29, scope: !87, atomGroup: 9, atomRank: 1)
!133 = distinct !{!133, !134, !135, !136}
!134 = !DILocation(line: 15, column: 5, scope: !58)
!135 = !DILocation(line: 21, column: 5, scope: !58)
!136 = !{!"llvm.loop.mustprogress"}
!137 = !DILocation(line: 22, column: 10, scope: !60)
!138 = !DILocation(line: 22, column: 14, scope: !60)
!139 = !DILocation(line: 22, column: 14, scope: !60, atomGroup: 11, atomRank: 1)
!140 = !DILocation(line: 22, column: 21, scope: !141)
!141 = distinct !DILexicalBlock(scope: !60, file: !3, line: 22, column: 5)
!142 = !DILocation(line: 22, column: 23, scope: !141, atomGroup: 12, atomRank: 1)
!143 = !DILocation(line: 22, column: 5, scope: !60, atomGroup: 13, atomRank: 1)
!144 = !DILocation(line: 22, column: 5, scope: !141)
!145 = !DILocation(line: 22, column: 52, scope: !141)
!146 = !DILocation(line: 22, column: 48, scope: !141)
!147 = !DILocation(line: 22, column: 41, scope: !141)
!148 = !DILocation(line: 22, column: 35, scope: !141)
!149 = !DILocation(line: 22, column: 33, scope: !141)
!150 = !DILocation(line: 22, column: 38, scope: !141)
!151 = !DILocation(line: 22, column: 38, scope: !141, atomGroup: 14, atomRank: 2)
!152 = !DILocation(line: 22, column: 38, scope: !141, atomGroup: 14, atomRank: 1)
!153 = !DILocation(line: 22, column: 33, scope: !141, atomGroup: 16, atomRank: 1)
!154 = !DILocation(line: 22, column: 29, scope: !141)
!155 = !DILocation(line: 22, column: 29, scope: !141, atomGroup: 15, atomRank: 2)
!156 = !DILocation(line: 22, column: 29, scope: !141, atomGroup: 15, atomRank: 1)
!157 = distinct !{!157, !158, !159, !136}
!158 = !DILocation(line: 22, column: 5, scope: !60)
!159 = !DILocation(line: 22, column: 53, scope: !60)
!160 = !DILocation(line: 23, column: 10, scope: !62)
!161 = !DILocation(line: 23, column: 14, scope: !62)
!162 = !DILocation(line: 23, column: 14, scope: !62, atomGroup: 17, atomRank: 1)
!163 = !DILocation(line: 23, column: 21, scope: !164)
!164 = distinct !DILexicalBlock(scope: !62, file: !3, line: 23, column: 5)
!165 = !DILocation(line: 23, column: 23, scope: !164, atomGroup: 18, atomRank: 1)
!166 = !DILocation(line: 23, column: 5, scope: !62, atomGroup: 19, atomRank: 1)
!167 = !DILocation(line: 23, column: 5, scope: !164)
!168 = !DILocation(line: 23, column: 52, scope: !164)
!169 = !DILocation(line: 23, column: 48, scope: !164)
!170 = !DILocation(line: 23, column: 40, scope: !164)
!171 = !DILocation(line: 23, column: 69, scope: !164)
!172 = !DILocation(line: 23, column: 65, scope: !164)
!173 = !DILocation(line: 23, column: 57, scope: !164)
!174 = !DILocation(line: 23, column: 55, scope: !164, atomGroup: 20, atomRank: 2)
!175 = !DILocation(line: 23, column: 35, scope: !164)
!176 = !DILocation(line: 23, column: 33, scope: !164)
!177 = !DILocation(line: 23, column: 38, scope: !164, atomGroup: 20, atomRank: 1)
!178 = !DILocation(line: 23, column: 33, scope: !164, atomGroup: 22, atomRank: 1)
!179 = !DILocation(line: 23, column: 29, scope: !164)
!180 = !DILocation(line: 23, column: 29, scope: !164, atomGroup: 21, atomRank: 2)
!181 = !DILocation(line: 23, column: 29, scope: !164, atomGroup: 21, atomRank: 1)
!182 = distinct !{!182, !183, !184, !136}
!183 = !DILocation(line: 23, column: 5, scope: !62)
!184 = !DILocation(line: 23, column: 70, scope: !62)
!185 = !DILocation(line: 24, column: 10, scope: !64)
!186 = !DILocation(line: 24, column: 14, scope: !64)
!187 = !DILocation(line: 24, column: 14, scope: !64, atomGroup: 23, atomRank: 1)
!188 = !DILocation(line: 24, column: 21, scope: !189)
!189 = distinct !DILexicalBlock(scope: !64, file: !3, line: 24, column: 5)
!190 = !DILocation(line: 24, column: 23, scope: !189, atomGroup: 24, atomRank: 1)
!191 = !DILocation(line: 24, column: 5, scope: !64, atomGroup: 25, atomRank: 1)
!192 = !DILocation(line: 24, column: 5, scope: !189)
!193 = !DILocation(line: 24, column: 55, scope: !189)
!194 = !DILocation(line: 24, column: 53, scope: !189)
!195 = !DILocation(line: 24, column: 42, scope: !189)
!196 = !DILocation(line: 24, column: 58, scope: !189, atomGroup: 26, atomRank: 2)
!197 = !DILocation(line: 24, column: 37, scope: !189)
!198 = !DILocation(line: 24, column: 33, scope: !189)
!199 = !DILocation(line: 24, column: 40, scope: !189, atomGroup: 26, atomRank: 1)
!200 = !DILocation(line: 24, column: 33, scope: !189, atomGroup: 28, atomRank: 1)
!201 = !DILocation(line: 24, column: 29, scope: !189)
!202 = !DILocation(line: 24, column: 29, scope: !189, atomGroup: 27, atomRank: 2)
!203 = !DILocation(line: 24, column: 29, scope: !189, atomGroup: 27, atomRank: 1)
!204 = distinct !{!204, !205, !206, !136}
!205 = !DILocation(line: 24, column: 5, scope: !64)
!206 = !DILocation(line: 24, column: 60, scope: !64)
!207 = !DILocation(line: 25, column: 10, scope: !66)
!208 = !DILocation(line: 25, column: 14, scope: !66)
!209 = !DILocation(line: 25, column: 14, scope: !66, atomGroup: 29, atomRank: 1)
!210 = !DILocation(line: 25, column: 21, scope: !211)
!211 = distinct !DILexicalBlock(scope: !66, file: !3, line: 25, column: 5)
!212 = !DILocation(line: 25, column: 23, scope: !211, atomGroup: 30, atomRank: 1)
!213 = !DILocation(line: 25, column: 5, scope: !66, atomGroup: 31, atomRank: 1)
!214 = !DILocation(line: 25, column: 5, scope: !211)
!215 = !DILocation(line: 25, column: 60, scope: !211)
!216 = !DILocation(line: 25, column: 58, scope: !211)
!217 = !DILocation(line: 25, column: 53, scope: !211)
!218 = !DILocation(line: 25, column: 64, scope: !211, atomGroup: 32, atomRank: 3)
!219 = !DILocation(line: 25, column: 42, scope: !211, atomGroup: 32, atomRank: 2)
!220 = !DILocation(line: 25, column: 37, scope: !211)
!221 = !DILocation(line: 25, column: 33, scope: !211)
!222 = !DILocation(line: 25, column: 40, scope: !211, atomGroup: 32, atomRank: 1)
!223 = !DILocation(line: 25, column: 33, scope: !211, atomGroup: 34, atomRank: 1)
!224 = !DILocation(line: 25, column: 29, scope: !211)
!225 = !DILocation(line: 25, column: 29, scope: !211, atomGroup: 33, atomRank: 2)
!226 = !DILocation(line: 25, column: 29, scope: !211, atomGroup: 33, atomRank: 1)
!227 = distinct !{!227, !228, !229, !136}
!228 = !DILocation(line: 25, column: 5, scope: !66)
!229 = !DILocation(line: 25, column: 72, scope: !66)
!230 = !DILocation(line: 26, column: 10, scope: !68)
!231 = !DILocation(line: 26, column: 14, scope: !68)
!232 = !DILocation(line: 26, column: 14, scope: !68, atomGroup: 35, atomRank: 1)
!233 = !DILocation(line: 26, column: 21, scope: !234)
!234 = distinct !DILexicalBlock(scope: !68, file: !3, line: 26, column: 5)
!235 = !DILocation(line: 26, column: 23, scope: !234, atomGroup: 36, atomRank: 1)
!236 = !DILocation(line: 26, column: 5, scope: !68, atomGroup: 37, atomRank: 1)
!237 = !DILocation(line: 26, column: 5, scope: !234)
!238 = !DILocation(line: 26, column: 49, scope: !234)
!239 = !DILocation(line: 26, column: 47, scope: !234)
!240 = !DILocation(line: 26, column: 52, scope: !234)
!241 = !DILocation(line: 26, column: 40, scope: !234)
!242 = !DILocation(line: 26, column: 78, scope: !234)
!243 = !DILocation(line: 26, column: 76, scope: !234)
!244 = !DILocation(line: 26, column: 70, scope: !234)
!245 = !DILocation(line: 26, column: 64, scope: !234)
!246 = !DILocation(line: 26, column: 62, scope: !234, atomGroup: 38, atomRank: 2)
!247 = !DILocation(line: 26, column: 35, scope: !234)
!248 = !DILocation(line: 26, column: 33, scope: !234)
!249 = !DILocation(line: 26, column: 38, scope: !234, atomGroup: 38, atomRank: 1)
!250 = !DILocation(line: 26, column: 33, scope: !234, atomGroup: 40, atomRank: 1)
!251 = !DILocation(line: 26, column: 29, scope: !234)
!252 = !DILocation(line: 26, column: 29, scope: !234, atomGroup: 39, atomRank: 2)
!253 = !DILocation(line: 26, column: 29, scope: !234, atomGroup: 39, atomRank: 1)
!254 = distinct !{!254, !255, !256, !136}
!255 = !DILocation(line: 26, column: 5, scope: !68)
!256 = !DILocation(line: 26, column: 81, scope: !68)
!257 = !DILocation(line: 27, column: 10, scope: !70)
!258 = !DILocation(line: 27, column: 14, scope: !70)
!259 = !DILocation(line: 27, column: 14, scope: !70, atomGroup: 41, atomRank: 1)
!260 = !DILocation(line: 27, column: 21, scope: !261)
!261 = distinct !DILexicalBlock(scope: !70, file: !3, line: 27, column: 5)
!262 = !DILocation(line: 27, column: 23, scope: !261, atomGroup: 42, atomRank: 1)
!263 = !DILocation(line: 27, column: 5, scope: !70, atomGroup: 43, atomRank: 1)
!264 = !DILocation(line: 27, column: 5, scope: !261)
!265 = !DILocation(line: 27, column: 57, scope: !261)
!266 = !DILocation(line: 27, column: 55, scope: !261)
!267 = !DILocation(line: 27, column: 60, scope: !261)
!268 = !DILocation(line: 27, column: 49, scope: !261)
!269 = !DILocation(line: 27, column: 71, scope: !261)
!270 = !DILocation(line: 27, column: 69, scope: !261)
!271 = !DILocation(line: 27, column: 68, scope: !261)
!272 = !DILocation(line: 27, column: 40, scope: !261)
!273 = !DILocation(line: 27, column: 79, scope: !261)
!274 = !DILocation(line: 27, column: 77, scope: !261)
!275 = !DILocation(line: 27, column: 86, scope: !261)
!276 = !DILocation(line: 27, column: 84, scope: !261)
!277 = !DILocation(line: 27, column: 82, scope: !261)
!278 = !DILocation(line: 27, column: 75, scope: !261, atomGroup: 44, atomRank: 2)
!279 = !DILocation(line: 27, column: 35, scope: !261)
!280 = !DILocation(line: 27, column: 33, scope: !261)
!281 = !DILocation(line: 27, column: 38, scope: !261, atomGroup: 44, atomRank: 1)
!282 = !DILocation(line: 27, column: 33, scope: !261, atomGroup: 46, atomRank: 1)
!283 = !DILocation(line: 27, column: 29, scope: !261)
!284 = !DILocation(line: 27, column: 29, scope: !261, atomGroup: 45, atomRank: 2)
!285 = !DILocation(line: 27, column: 29, scope: !261, atomGroup: 45, atomRank: 1)
!286 = distinct !{!286, !287, !288, !136}
!287 = !DILocation(line: 27, column: 5, scope: !70)
!288 = !DILocation(line: 27, column: 91, scope: !70)
!289 = !DILocation(line: 28, column: 10, scope: !72)
!290 = !DILocation(line: 28, column: 14, scope: !72)
!291 = !DILocation(line: 28, column: 14, scope: !72, atomGroup: 47, atomRank: 1)
!292 = !DILocation(line: 28, column: 21, scope: !293)
!293 = distinct !DILexicalBlock(scope: !72, file: !3, line: 28, column: 5)
!294 = !DILocation(line: 28, column: 23, scope: !293, atomGroup: 48, atomRank: 1)
!295 = !DILocation(line: 28, column: 5, scope: !72, atomGroup: 49, atomRank: 1)
!296 = !DILocation(line: 28, column: 5, scope: !293)
!297 = !DILocation(line: 28, column: 42, scope: !293)
!298 = !DILocation(line: 28, column: 40, scope: !293)
!299 = !DILocation(line: 28, column: 45, scope: !293, atomGroup: 51, atomRank: 2)
!300 = !DILocation(line: 28, column: 40, scope: !293, atomGroup: 51, atomRank: 1)
!301 = !DILocation(line: 28, column: 55, scope: !293)
!302 = !DILocation(line: 28, column: 53, scope: !293)
!303 = !DILocation(line: 28, column: 63, scope: !293)
!304 = !DILocation(line: 28, column: 61, scope: !293)
!305 = !DILocation(line: 28, column: 66, scope: !293, atomGroup: 52, atomRank: 2)
!306 = !DILocation(line: 28, column: 61, scope: !293, atomGroup: 52, atomRank: 1)
!307 = !DILocation(line: 28, column: 78, scope: !293)
!308 = !DILocation(line: 28, column: 76, scope: !293)
!309 = !DILocation(line: 28, column: 75, scope: !293)
!310 = !DILocation(line: 28, column: 40, scope: !293, atomGroup: 50, atomRank: 2)
!311 = !DILocation(line: 28, column: 35, scope: !293)
!312 = !DILocation(line: 28, column: 33, scope: !293)
!313 = !DILocation(line: 28, column: 38, scope: !293, atomGroup: 50, atomRank: 1)
!314 = !DILocation(line: 28, column: 33, scope: !293, atomGroup: 54, atomRank: 1)
!315 = !DILocation(line: 28, column: 29, scope: !293)
!316 = !DILocation(line: 28, column: 29, scope: !293, atomGroup: 53, atomRank: 2)
!317 = !DILocation(line: 28, column: 29, scope: !293, atomGroup: 53, atomRank: 1)
!318 = distinct !{!318, !319, !320, !136}
!319 = !DILocation(line: 28, column: 5, scope: !72)
!320 = !DILocation(line: 28, column: 86, scope: !72)
!321 = !DILocation(line: 29, column: 5, scope: !52)
!322 = !DILocation(line: 29, column: 12, scope: !52)
!323 = !DILocation(line: 29, column: 12, scope: !52, atomGroup: 55, atomRank: 1)
!324 = !DILocation(line: 29, column: 20, scope: !52)
!325 = !DILocation(line: 29, column: 20, scope: !52, atomGroup: 56, atomRank: 1)
!326 = !DILocation(line: 29, column: 28, scope: !52)
!327 = !DILocation(line: 29, column: 28, scope: !52, atomGroup: 57, atomRank: 1)
!328 = !DILocation(line: 30, column: 5, scope: !52)
!329 = !DILocation(line: 30, column: 24, scope: !52)
!330 = !DILocation(line: 30, column: 24, scope: !52, atomGroup: 58, atomRank: 1)
!331 = !DILocation(line: 31, column: 5, scope: !52)
!332 = !DILocation(line: 31, column: 15, scope: !52)
!333 = !DILocation(line: 31, column: 15, scope: !52, atomGroup: 59, atomRank: 1)
!334 = !DILocation(line: 32, column: 10, scope: !79)
!335 = !DILocation(line: 32, column: 14, scope: !79)
!336 = !DILocation(line: 32, column: 14, scope: !79, atomGroup: 60, atomRank: 1)
!337 = !DILocation(line: 32, column: 21, scope: !338)
!338 = distinct !DILexicalBlock(scope: !79, file: !3, line: 32, column: 5)
!339 = !DILocation(line: 32, column: 23, scope: !338, atomGroup: 61, atomRank: 1)
!340 = !DILocation(line: 32, column: 5, scope: !79, atomGroup: 62, atomRank: 1)
!341 = !DILocation(line: 32, column: 5, scope: !338)
!342 = !DILocation(line: 32, column: 43, scope: !343)
!343 = distinct !DILexicalBlock(scope: !338, file: !3, line: 32, column: 33)
!344 = !DILocation(line: 32, column: 41, scope: !343)
!345 = !DILocation(line: 32, column: 38, scope: !343)
!346 = !DILocation(line: 32, column: 38, scope: !343, atomGroup: 63, atomRank: 2)
!347 = !DILocation(line: 32, column: 38, scope: !343, atomGroup: 63, atomRank: 1)
!348 = !DILocation(line: 32, column: 55, scope: !343)
!349 = !DILocation(line: 32, column: 53, scope: !343)
!350 = !DILocation(line: 32, column: 50, scope: !343)
!351 = !DILocation(line: 32, column: 50, scope: !343, atomGroup: 64, atomRank: 2)
!352 = !DILocation(line: 32, column: 50, scope: !343, atomGroup: 64, atomRank: 1)
!353 = !DILocation(line: 32, column: 67, scope: !343)
!354 = !DILocation(line: 32, column: 65, scope: !343)
!355 = !DILocation(line: 32, column: 62, scope: !343)
!356 = !DILocation(line: 32, column: 62, scope: !343, atomGroup: 65, atomRank: 2)
!357 = !DILocation(line: 32, column: 62, scope: !343, atomGroup: 65, atomRank: 1)
!358 = !DILocation(line: 32, column: 81, scope: !343)
!359 = !DILocation(line: 32, column: 77, scope: !343)
!360 = !DILocation(line: 32, column: 74, scope: !343)
!361 = !DILocation(line: 32, column: 74, scope: !343, atomGroup: 66, atomRank: 2)
!362 = !DILocation(line: 32, column: 74, scope: !343, atomGroup: 66, atomRank: 1)
!363 = !DILocation(line: 32, column: 95, scope: !343)
!364 = !DILocation(line: 32, column: 91, scope: !343)
!365 = !DILocation(line: 32, column: 88, scope: !343)
!366 = !DILocation(line: 32, column: 88, scope: !343, atomGroup: 67, atomRank: 2)
!367 = !DILocation(line: 32, column: 88, scope: !343, atomGroup: 67, atomRank: 1)
!368 = !DILocation(line: 32, column: 99, scope: !343, atomGroup: 69, atomRank: 1)
!369 = !DILocation(line: 32, column: 29, scope: !338)
!370 = !DILocation(line: 32, column: 29, scope: !338, atomGroup: 68, atomRank: 2)
!371 = !DILocation(line: 32, column: 29, scope: !338, atomGroup: 68, atomRank: 1)
!372 = distinct !{!372, !373, !374, !136}
!373 = !DILocation(line: 32, column: 5, scope: !79)
!374 = !DILocation(line: 32, column: 99, scope: !79)
!375 = !DILocation(line: 33, column: 44, scope: !52)
!376 = !DILocation(line: 33, column: 48, scope: !52)
!377 = !DILocation(line: 33, column: 52, scope: !52)
!378 = !DILocation(line: 33, column: 56, scope: !52)
!379 = !DILocation(line: 33, column: 60, scope: !52)
!380 = !DILocation(line: 33, column: 5, scope: !52)
!381 = !DILocation(line: 34, column: 10, scope: !81)
!382 = !DILocation(line: 34, column: 14, scope: !81)
!383 = !DILocation(line: 34, column: 14, scope: !81, atomGroup: 70, atomRank: 1)
!384 = !DILocation(line: 34, column: 21, scope: !385)
!385 = distinct !DILexicalBlock(scope: !81, file: !3, line: 34, column: 5)
!386 = !DILocation(line: 34, column: 23, scope: !385, atomGroup: 71, atomRank: 1)
!387 = !DILocation(line: 34, column: 5, scope: !81, atomGroup: 72, atomRank: 1)
!388 = !DILocation(line: 34, column: 5, scope: !385)
!389 = !DILocation(line: 34, column: 68, scope: !385)
!390 = !DILocation(line: 34, column: 73, scope: !385)
!391 = !DILocation(line: 34, column: 71, scope: !385)
!392 = !DILocation(line: 34, column: 79, scope: !385)
!393 = !DILocation(line: 34, column: 77, scope: !385)
!394 = !DILocation(line: 34, column: 93, scope: !385)
!395 = !DILocation(line: 34, column: 91, scope: !385)
!396 = !DILocation(line: 34, column: 83, scope: !385)
!397 = !DILocation(line: 34, column: 101, scope: !385)
!398 = !DILocation(line: 34, column: 97, scope: !385)
!399 = !DILocation(line: 34, column: 109, scope: !385)
!400 = !DILocation(line: 34, column: 105, scope: !385)
!401 = !DILocation(line: 34, column: 36, scope: !385)
!402 = !DILocation(line: 34, column: 36, scope: !385, atomGroup: 74, atomRank: 1)
!403 = !DILocation(line: 34, column: 30, scope: !385)
!404 = !DILocation(line: 34, column: 30, scope: !385, atomGroup: 73, atomRank: 2)
!405 = !DILocation(line: 34, column: 30, scope: !385, atomGroup: 73, atomRank: 1)
!406 = distinct !{!406, !407, !408, !136}
!407 = !DILocation(line: 34, column: 5, scope: !81)
!408 = !DILocation(line: 34, column: 111, scope: !81)
!409 = !DILocation(line: 36, column: 1, scope: !52)
!410 = !DILocation(line: 35, column: 5, scope: !52, atomGroup: 76, atomRank: 1)
!411 = !DISubprogram(name: "sqrtf", scope: !412, file: !412, line: 180, type: !413, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!412 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/mathcalls.h", directory: "", checksumkind: CSK_MD5, checksum: "c7445dc6a6cd37d12b4fe7a1fc71c2cd")
!413 = !DISubroutineType(types: !414)
!414 = !{!8, !8}
!415 = !DISubprogram(name: "printf", scope: !416, file: !416, line: 370, type: !417, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!416 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!417 = !DISubroutineType(types: !418)
!418 = !{!55, !419, null}
!419 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !420)
!420 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !421, size: 64)
!421 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !14)
