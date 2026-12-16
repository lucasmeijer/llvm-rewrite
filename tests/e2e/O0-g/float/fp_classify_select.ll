; @source: tests/e2e/src/float/fp_classify_select.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/fp_classify_select.c'
source_filename = "tests/e2e/src/float/fp_classify_select.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@vals = internal global [10 x double] [double 0.000000e+00, double -0.000000e+00, double 1.000000e+00, double -2.500000e+00, double 1.000000e-310, double -1.000000e-310, double 1.000000e+308, double +inf, double -inf, double +qnan], align 16, !dbg !0
@.str = private unnamed_addr constant [68 x i8] c"%d: nan %d inf %d fin %d norm %d sign %d class %d fabs %g cs %g %g\0A\00", align 1, !dbg !7
@.str.1 = private unnamed_addr constant [14 x i8] c" %d%d%d%d%d%d\00", align 1, !dbg !13
@.str.2 = private unnamed_addr constant [3 x i8] c"%d\00", align 1, !dbg !18
@.str.3 = private unnamed_addr constant [8 x i8] c"[%g %g]\00", align 1, !dbg !23
@.str.4 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !28
@fvals = internal global [9 x float] [float 0.000000e+00, float -0.000000e+00, float 1.000000e+00, float -2.500000e+00, float 9.999940e-41, float 3.000000e+38, float +inf, float -inf, float +qnan], align 16, !dbg !40
@.str.5 = private unnamed_addr constant [56 x i8] c"f%d: nan %d inf %d fin %d norm %d sign %d fabs %g cs %g\00", align 1, !dbg !33
@.str.6 = private unnamed_addr constant [8 x i8] c" %d%d%g\00", align 1, !dbg !38

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !58 {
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
    #dbg_declare(ptr %2, !63, !DIExpression(), !64)
  store i32 10, ptr %2, align 4, !dbg !64
    #dbg_declare(ptr %3, !65, !DIExpression(), !67)
  store i32 0, ptr %3, align 4, !dbg !67
  br label %14, !dbg !68

14:                                               ; preds = %141, %0
  %15 = load i32, ptr %3, align 4, !dbg !69
  %16 = load i32, ptr %2, align 4, !dbg !71
  %17 = icmp slt i32 %15, %16, !dbg !72
  br i1 %17, label %18, label %144, !dbg !73

18:                                               ; preds = %14
    #dbg_declare(ptr %4, !74, !DIExpression(), !76)
  %19 = load i32, ptr %3, align 4, !dbg !77
  %20 = sext i32 %19 to i64, !dbg !78
  %21 = getelementptr inbounds [10 x double], ptr @vals, i64 0, i64 %20, !dbg !78
  %22 = load volatile double, ptr %21, align 8, !dbg !78
  store double %22, ptr %4, align 8, !dbg !76
  %23 = load i32, ptr %3, align 4, !dbg !79
  %24 = load double, ptr %4, align 8, !dbg !80
  %25 = call i1 @llvm.is.fpclass.f64(double %24, /* (nan) */ i32 3), !dbg !81
  %26 = zext i1 %25 to i32, !dbg !81
  %27 = icmp ne i32 %26, 0, !dbg !82
  %28 = zext i1 %27 to i32, !dbg !82
  %29 = load double, ptr %4, align 8, !dbg !83
  %30 = call double @llvm.fabs.f64(double %29) #3, !dbg !84
  %31 = fcmp oeq double %30, +inf, !dbg !84
  %32 = bitcast double %29 to i64, !dbg !84
  %33 = icmp slt i64 %32, 0, !dbg !84
  %34 = select i1 %33, i32 -1, i32 1, !dbg !84
  %35 = select i1 %31, i32 %34, i32 0, !dbg !84
  %36 = icmp ne i32 %35, 0, !dbg !85
  %37 = zext i1 %36 to i32, !dbg !85
  %38 = load double, ptr %4, align 8, !dbg !86
  %39 = call i1 @llvm.is.fpclass.f64(double %38, /* (zero sub norm) */ i32 504), !dbg !87
  %40 = zext i1 %39 to i32, !dbg !87
  %41 = icmp ne i32 %40, 0, !dbg !88
  %42 = zext i1 %41 to i32, !dbg !88
  %43 = load double, ptr %4, align 8, !dbg !89
  %44 = call i1 @llvm.is.fpclass.f64(double %43, /* (norm) */ i32 264), !dbg !90
  %45 = zext i1 %44 to i32, !dbg !90
  %46 = icmp ne i32 %45, 0, !dbg !91
  %47 = zext i1 %46 to i32, !dbg !91
  %48 = load double, ptr %4, align 8, !dbg !92
  %49 = bitcast double %48 to i64, !dbg !93
  %50 = icmp slt i64 %49, 0, !dbg !93
  %51 = zext i1 %50 to i32, !dbg !93
  %52 = icmp ne i32 %51, 0, !dbg !94
  %53 = zext i1 %52 to i32, !dbg !94
  %54 = load double, ptr %4, align 8, !dbg !95
  %55 = fcmp oeq double %54, 0.000000e+00, !dbg !96
  br i1 %55, label %56, label %131, !dbg !96

56:                                               ; preds = %136, %133, %131, %18
  %57 = phi i32 [ 2, %18 ], [ 0, %131 ], [ 1, %133 ], [ %138, %136 ], !dbg !96
  %58 = load double, ptr %4, align 8, !dbg !97
  %59 = call double @llvm.fabs.f64(double %58), !dbg !98
  %60 = load double, ptr %4, align 8, !dbg !99
  %61 = call double @llvm.copysign.f64(double 3.000000e+00, double %60), !dbg !100
  %62 = load double, ptr %4, align 8, !dbg !101
  %63 = call double @llvm.copysign.f64(double %62, double -1.000000e+00), !dbg !102
  %64 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %23, i32 noundef %28, i32 noundef %37, i32 noundef %42, i32 noundef %47, i32 noundef %53, i32 noundef %57, double noundef %59, double noundef %61, double noundef %63), !dbg !103
    #dbg_declare(ptr %5, !104, !DIExpression(), !106)
  store i32 0, ptr %5, align 4, !dbg !106
  br label %65, !dbg !107

65:                                               ; preds = %128, %56
  %66 = load i32, ptr %5, align 4, !dbg !108
  %67 = load i32, ptr %2, align 4, !dbg !110
  %68 = icmp slt i32 %66, %67, !dbg !111
  br i1 %68, label %69, label %139, !dbg !112

69:                                               ; preds = %65
    #dbg_declare(ptr %6, !113, !DIExpression(), !115)
  %70 = load i32, ptr %5, align 4, !dbg !116
  %71 = sext i32 %70 to i64, !dbg !117
  %72 = getelementptr inbounds [10 x double], ptr @vals, i64 0, i64 %71, !dbg !117
  %73 = load volatile double, ptr %72, align 8, !dbg !117
  store double %73, ptr %6, align 8, !dbg !115
  %74 = load double, ptr %4, align 8, !dbg !118
  %75 = load double, ptr %6, align 8, !dbg !119
  %76 = fcmp olt double %74, %75, !dbg !120
  %77 = zext i1 %76 to i32, !dbg !120
  %78 = load double, ptr %4, align 8, !dbg !121
  %79 = load double, ptr %6, align 8, !dbg !122
  %80 = fcmp ole double %78, %79, !dbg !123
  %81 = zext i1 %80 to i32, !dbg !123
  %82 = load double, ptr %4, align 8, !dbg !124
  %83 = load double, ptr %6, align 8, !dbg !125
  %84 = fcmp ogt double %82, %83, !dbg !126
  %85 = zext i1 %84 to i32, !dbg !126
  %86 = load double, ptr %4, align 8, !dbg !127
  %87 = load double, ptr %6, align 8, !dbg !128
  %88 = fcmp oge double %86, %87, !dbg !129
  %89 = zext i1 %88 to i32, !dbg !129
  %90 = load double, ptr %4, align 8, !dbg !130
  %91 = load double, ptr %6, align 8, !dbg !131
  %92 = fcmp oeq double %90, %91, !dbg !132
  %93 = zext i1 %92 to i32, !dbg !132
  %94 = load double, ptr %4, align 8, !dbg !133
  %95 = load double, ptr %6, align 8, !dbg !134
  %96 = fcmp une double %94, %95, !dbg !135
  %97 = zext i1 %96 to i32, !dbg !135
  %98 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %77, i32 noundef %81, i32 noundef %85, i32 noundef %89, i32 noundef %93, i32 noundef %97), !dbg !136
    #dbg_declare(ptr %7, !137, !DIExpression(), !139)
  %99 = load double, ptr %4, align 8, !dbg !140
  store double %99, ptr %7, align 8, !dbg !139
    #dbg_declare(ptr %8, !141, !DIExpression(), !139)
  %100 = load double, ptr %6, align 8, !dbg !142
  store double %100, ptr %8, align 8, !dbg !139
  %101 = load double, ptr %7, align 8, !dbg !139
  %102 = load double, ptr %8, align 8, !dbg !139
  %103 = fcmp une double %101, %102, !dbg !139
  br i1 %103, label %104, label %114, !dbg !139

104:                                              ; preds = %69
  %105 = load double, ptr %7, align 8, !dbg !139
  %106 = load double, ptr %7, align 8, !dbg !139
  %107 = fcmp une double %105, %106, !dbg !139
  br i1 %107, label %112, label %108, !dbg !139

108:                                              ; preds = %104
  %109 = load double, ptr %8, align 8, !dbg !139
  %110 = load double, ptr %8, align 8, !dbg !139
  %111 = fcmp une double %109, %110, !dbg !139
  br label %112, !dbg !139

112:                                              ; preds = %108, %104
  %113 = phi i1 [ true, %104 ], [ %111, %108 ]
  br label %114

114:                                              ; preds = %112, %69
  %115 = phi i1 [ false, %69 ], [ %113, %112 ], !dbg !143
  %116 = zext i1 %115 to i32, !dbg !139
  store i32 %116, ptr %9, align 4, !dbg !139
  %117 = load i32, ptr %9, align 4, !dbg !139
  %118 = icmp ne i32 %117, 0, !dbg !144
  %119 = zext i1 %118 to i32, !dbg !144
  %120 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %119), !dbg !145
  %121 = load double, ptr %4, align 8, !dbg !146
  %122 = load double, ptr %6, align 8, !dbg !147
  %123 = call double @pick(double noundef %121, double noundef %122), !dbg !148
  %124 = load double, ptr %4, align 8, !dbg !149
  %125 = load double, ptr %6, align 8, !dbg !150
  %126 = call double @pick2(double noundef %124, double noundef %125), !dbg !151
  %127 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %123, double noundef %126), !dbg !152
  br label %128, !dbg !153

128:                                              ; preds = %114
  %129 = load i32, ptr %5, align 4, !dbg !154
  %130 = add nsw i32 %129, 1, !dbg !154
  store i32 %130, ptr %5, align 4, !dbg !154
  br label %65, !dbg !155, !llvm.loop !156

131:                                              ; preds = %18
  %132 = fcmp uno double %54, %54, !dbg !96
  br i1 %132, label %56, label %133, !dbg !96

133:                                              ; preds = %131
  %134 = call double @llvm.fabs.f64(double %54) #3, !dbg !96
  %135 = fcmp oeq double %134, +inf, !dbg !96
  br i1 %135, label %56, label %136, !dbg !96

136:                                              ; preds = %133
  %137 = fcmp uge double %134, f0x0010000000000000, !dbg !96
  %138 = select i1 %137, i32 4, i32 3, !dbg !96
  br label %56, !dbg !96

139:                                              ; preds = %65
  %140 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !159
  br label %141, !dbg !160

141:                                              ; preds = %139
  %142 = load i32, ptr %3, align 4, !dbg !161
  %143 = add nsw i32 %142, 1, !dbg !161
  store i32 %143, ptr %3, align 4, !dbg !161
  br label %14, !dbg !162, !llvm.loop !163

144:                                              ; preds = %14
    #dbg_declare(ptr %10, !165, !DIExpression(), !166)
  store i32 9, ptr %10, align 4, !dbg !166
    #dbg_declare(ptr %11, !167, !DIExpression(), !169)
  store i32 0, ptr %11, align 4, !dbg !169
  br label %145, !dbg !170

145:                                              ; preds = %224, %144
  %146 = load i32, ptr %11, align 4, !dbg !171
  %147 = load i32, ptr %10, align 4, !dbg !173
  %148 = icmp slt i32 %146, %147, !dbg !174
  br i1 %148, label %149, label %227, !dbg !175

149:                                              ; preds = %145
    #dbg_declare(ptr %12, !176, !DIExpression(), !178)
  %150 = load i32, ptr %11, align 4, !dbg !179
  %151 = sext i32 %150 to i64, !dbg !180
  %152 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %151, !dbg !180
  %153 = load volatile float, ptr %152, align 4, !dbg !180
  store float %153, ptr %12, align 4, !dbg !178
  %154 = load i32, ptr %11, align 4, !dbg !181
  %155 = load float, ptr %12, align 4, !dbg !182
  %156 = call i1 @llvm.is.fpclass.f32(float %155, /* (nan) */ i32 3), !dbg !183
  %157 = zext i1 %156 to i32, !dbg !183
  %158 = icmp ne i32 %157, 0, !dbg !184
  %159 = zext i1 %158 to i32, !dbg !184
  %160 = load float, ptr %12, align 4, !dbg !185
  %161 = call float @llvm.fabs.f32(float %160) #3, !dbg !186
  %162 = fcmp oeq float %161, +inf, !dbg !186
  %163 = bitcast float %160 to i32, !dbg !186
  %164 = icmp slt i32 %163, 0, !dbg !186
  %165 = select i1 %164, i32 -1, i32 1, !dbg !186
  %166 = select i1 %162, i32 %165, i32 0, !dbg !186
  %167 = icmp ne i32 %166, 0, !dbg !187
  %168 = zext i1 %167 to i32, !dbg !187
  %169 = load float, ptr %12, align 4, !dbg !188
  %170 = call i1 @llvm.is.fpclass.f32(float %169, /* (zero sub norm) */ i32 504), !dbg !189
  %171 = zext i1 %170 to i32, !dbg !189
  %172 = icmp ne i32 %171, 0, !dbg !190
  %173 = zext i1 %172 to i32, !dbg !190
  %174 = load float, ptr %12, align 4, !dbg !191
  %175 = call i1 @llvm.is.fpclass.f32(float %174, /* (norm) */ i32 264), !dbg !192
  %176 = zext i1 %175 to i32, !dbg !192
  %177 = icmp ne i32 %176, 0, !dbg !193
  %178 = zext i1 %177 to i32, !dbg !193
  %179 = load float, ptr %12, align 4, !dbg !194
  %180 = bitcast float %179 to i32, !dbg !195
  %181 = icmp slt i32 %180, 0, !dbg !195
  %182 = zext i1 %181 to i32, !dbg !195
  %183 = icmp ne i32 %182, 0, !dbg !196
  %184 = zext i1 %183 to i32, !dbg !196
  %185 = load float, ptr %12, align 4, !dbg !197
  %186 = call float @llvm.fabs.f32(float %185), !dbg !198
  %187 = fpext float %186 to double, !dbg !199
  %188 = load float, ptr %12, align 4, !dbg !200
  %189 = call float @llvm.copysign.f32(float 2.000000e+00, float %188), !dbg !201
  %190 = fpext float %189 to double, !dbg !202
  %191 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %154, i32 noundef %159, i32 noundef %168, i32 noundef %173, i32 noundef %178, i32 noundef %184, double noundef %187, double noundef %190), !dbg !203
    #dbg_declare(ptr %13, !204, !DIExpression(), !206)
  store i32 0, ptr %13, align 4, !dbg !206
  br label %192, !dbg !207

192:                                              ; preds = %219, %149
  %193 = load i32, ptr %13, align 4, !dbg !208
  %194 = load i32, ptr %10, align 4, !dbg !210
  %195 = icmp slt i32 %193, %194, !dbg !211
  br i1 %195, label %196, label %222, !dbg !212

196:                                              ; preds = %192
  %197 = load float, ptr %12, align 4, !dbg !213
  %198 = load i32, ptr %13, align 4, !dbg !214
  %199 = sext i32 %198 to i64, !dbg !215
  %200 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %199, !dbg !215
  %201 = load volatile float, ptr %200, align 4, !dbg !215
  %202 = fcmp olt float %197, %201, !dbg !216
  %203 = zext i1 %202 to i32, !dbg !216
  %204 = load float, ptr %12, align 4, !dbg !217
  %205 = load i32, ptr %13, align 4, !dbg !218
  %206 = sext i32 %205 to i64, !dbg !219
  %207 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %206, !dbg !219
  %208 = load volatile float, ptr %207, align 4, !dbg !219
  %209 = fcmp oeq float %204, %208, !dbg !220
  %210 = zext i1 %209 to i32, !dbg !220
  %211 = load float, ptr %12, align 4, !dbg !221
  %212 = load i32, ptr %13, align 4, !dbg !222
  %213 = sext i32 %212 to i64, !dbg !223
  %214 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %213, !dbg !223
  %215 = load volatile float, ptr %214, align 4, !dbg !223
  %216 = call float @pickf(float noundef %211, float noundef %215), !dbg !224
  %217 = fpext float %216 to double, !dbg !225
  %218 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %203, i32 noundef %210, double noundef %217), !dbg !226
  br label %219, !dbg !226

219:                                              ; preds = %196
  %220 = load i32, ptr %13, align 4, !dbg !227
  %221 = add nsw i32 %220, 1, !dbg !227
  store i32 %221, ptr %13, align 4, !dbg !227
  br label %192, !dbg !228, !llvm.loop !229

222:                                              ; preds = %192
  %223 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !231
  br label %224, !dbg !232

224:                                              ; preds = %222
  %225 = load i32, ptr %11, align 4, !dbg !233
  %226 = add nsw i32 %225, 1, !dbg !233
  store i32 %226, ptr %11, align 4, !dbg !233
  br label %145, !dbg !234, !llvm.loop !235

227:                                              ; preds = %145
  ret i32 0, !dbg !237
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f64(double, i32 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.copysign.f64(double, double) #2

; Function Attrs: noinline nounwind uwtable
define internal double @pick(double noundef %0, double noundef %1) #0 !dbg !238 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8
    #dbg_declare(ptr %3, !241, !DIExpression(), !242)
  store double %1, ptr %4, align 8
    #dbg_declare(ptr %4, !243, !DIExpression(), !244)
  %5 = load double, ptr %3, align 8, !dbg !245
  %6 = load double, ptr %4, align 8, !dbg !246
  %7 = fcmp olt double %5, %6, !dbg !247
  br i1 %7, label %8, label %10, !dbg !245

8:                                                ; preds = %2
  %9 = load double, ptr %3, align 8, !dbg !248
  br label %12, !dbg !245

10:                                               ; preds = %2
  %11 = load double, ptr %4, align 8, !dbg !249
  br label %12, !dbg !245

12:                                               ; preds = %10, %8
  %13 = phi double [ %9, %8 ], [ %11, %10 ], !dbg !245
  ret double %13, !dbg !250
}

; Function Attrs: noinline nounwind uwtable
define internal double @pick2(double noundef %0, double noundef %1) #0 !dbg !251 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8
    #dbg_declare(ptr %3, !252, !DIExpression(), !253)
  store double %1, ptr %4, align 8
    #dbg_declare(ptr %4, !254, !DIExpression(), !255)
  %5 = load double, ptr %3, align 8, !dbg !256
  %6 = load double, ptr %4, align 8, !dbg !257
  %7 = fcmp oge double %5, %6, !dbg !258
  br i1 %7, label %8, label %11, !dbg !256

8:                                                ; preds = %2
  %9 = load double, ptr %3, align 8, !dbg !259
  %10 = fmul double %9, 2.000000e+00, !dbg !260
  br label %14, !dbg !256

11:                                               ; preds = %2
  %12 = load double, ptr %4, align 8, !dbg !261
  %13 = fsub double %12, 1.000000e+00, !dbg !262
  br label %14, !dbg !256

14:                                               ; preds = %11, %8
  %15 = phi double [ %10, %8 ], [ %13, %11 ], !dbg !256
  ret double %15, !dbg !263
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f32(float, i32 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.copysign.f32(float, float) #2

; Function Attrs: noinline nounwind uwtable
define internal float @pickf(float noundef %0, float noundef %1) #0 !dbg !264 {
  %3 = alloca float, align 4
  %4 = alloca float, align 4
  store float %0, ptr %3, align 4
    #dbg_declare(ptr %3, !267, !DIExpression(), !268)
  store float %1, ptr %4, align 4
    #dbg_declare(ptr %4, !269, !DIExpression(), !270)
  %5 = load float, ptr %3, align 4, !dbg !271
  %6 = load float, ptr %4, align 4, !dbg !272
  %7 = fcmp une float %5, %6, !dbg !273
  br i1 %7, label %8, label %10, !dbg !271

8:                                                ; preds = %2
  %9 = load float, ptr %3, align 4, !dbg !274
  br label %13, !dbg !271

10:                                               ; preds = %2
  %11 = load float, ptr %4, align 4, !dbg !275
  %12 = fneg float %11, !dbg !276
  br label %13, !dbg !271

13:                                               ; preds = %10, %8
  %14 = phi float [ %9, %8 ], [ %12, %10 ], !dbg !271
  ret float %14, !dbg !277
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { memory(none) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!51, !52, !53, !54, !55, !56}
!llvm.ident = !{!57}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "vals", scope: !2, file: !3, line: 6, type: !47, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/float/fp_classify_select.c", directory: ".", checksumkind: CSK_MD5, checksum: "3adc8730d5d34b6fd57eb265fff706ba")
!4 = !{!5}
!5 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!6 = !{!7, !13, !18, !23, !28, !33, !38, !0, !40}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 17, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 544, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 68)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 22, type: !15, isLocal: true, isDefinition: true)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 112, elements: !16)
!16 = !{!17}
!17 = !DISubrange(count: 14)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(scope: null, file: !3, line: 23, type: !20, isLocal: true, isDefinition: true)
!20 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 24, elements: !21)
!21 = !{!22}
!22 = !DISubrange(count: 3)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(scope: null, file: !3, line: 24, type: !25, isLocal: true, isDefinition: true)
!25 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 64, elements: !26)
!26 = !{!27}
!27 = !DISubrange(count: 8)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(scope: null, file: !3, line: 26, type: !30, isLocal: true, isDefinition: true)
!30 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 16, elements: !31)
!31 = !{!32}
!32 = !DISubrange(count: 2)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(scope: null, file: !3, line: 31, type: !35, isLocal: true, isDefinition: true)
!35 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 448, elements: !36)
!36 = !{!37}
!37 = !DISubrange(count: 56)
!38 = !DIGlobalVariableExpression(var: !39, expr: !DIExpression())
!39 = distinct !DIGlobalVariable(scope: null, file: !3, line: 33, type: !25, isLocal: true, isDefinition: true)
!40 = !DIGlobalVariableExpression(var: !41, expr: !DIExpression())
!41 = distinct !DIGlobalVariable(name: "fvals", scope: !2, file: !3, line: 7, type: !42, isLocal: true, isDefinition: true)
!42 = !DICompositeType(tag: DW_TAG_array_type, baseType: !43, size: 288, elements: !45)
!43 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !44)
!44 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!45 = !{!46}
!46 = !DISubrange(count: 9)
!47 = !DICompositeType(tag: DW_TAG_array_type, baseType: !48, size: 640, elements: !49)
!48 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !5)
!49 = !{!50}
!50 = !DISubrange(count: 10)
!51 = !{i32 7, !"Dwarf Version", i32 5}
!52 = !{i32 2, !"Debug Info Version", i32 3}
!53 = !{i32 8, !"PIC Level", i32 2}
!54 = !{i32 7, !"PIE Level", i32 2}
!55 = !{i32 7, !"uwtable", i32 2}
!56 = !{i32 7, !"frame-pointer", i32 2}
!57 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!58 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 13, type: !59, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !62)
!59 = !DISubroutineType(types: !60)
!60 = !{!61}
!61 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!62 = !{}
!63 = !DILocalVariable(name: "n", scope: !58, file: !3, line: 14, type: !61)
!64 = !DILocation(line: 14, column: 9, scope: !58)
!65 = !DILocalVariable(name: "i", scope: !66, file: !3, line: 15, type: !61)
!66 = distinct !DILexicalBlock(scope: !58, file: !3, line: 15, column: 5)
!67 = !DILocation(line: 15, column: 14, scope: !66)
!68 = !DILocation(line: 15, column: 10, scope: !66)
!69 = !DILocation(line: 15, column: 21, scope: !70)
!70 = distinct !DILexicalBlock(scope: !66, file: !3, line: 15, column: 5)
!71 = !DILocation(line: 15, column: 25, scope: !70)
!72 = !DILocation(line: 15, column: 23, scope: !70)
!73 = !DILocation(line: 15, column: 5, scope: !66)
!74 = !DILocalVariable(name: "x", scope: !75, file: !3, line: 16, type: !5)
!75 = distinct !DILexicalBlock(scope: !70, file: !3, line: 15, column: 33)
!76 = !DILocation(line: 16, column: 16, scope: !75)
!77 = !DILocation(line: 16, column: 25, scope: !75)
!78 = !DILocation(line: 16, column: 20, scope: !75)
!79 = !DILocation(line: 17, column: 88, scope: !75)
!80 = !DILocation(line: 17, column: 97, scope: !75)
!81 = !DILocation(line: 17, column: 91, scope: !75)
!82 = !DILocation(line: 17, column: 100, scope: !75)
!83 = !DILocation(line: 17, column: 112, scope: !75)
!84 = !DILocation(line: 17, column: 106, scope: !75)
!85 = !DILocation(line: 17, column: 115, scope: !75)
!86 = !DILocation(line: 18, column: 25, scope: !75)
!87 = !DILocation(line: 18, column: 16, scope: !75)
!88 = !DILocation(line: 18, column: 28, scope: !75)
!89 = !DILocation(line: 18, column: 43, scope: !75)
!90 = !DILocation(line: 18, column: 34, scope: !75)
!91 = !DILocation(line: 18, column: 46, scope: !75)
!92 = !DILocation(line: 18, column: 60, scope: !75)
!93 = !DILocation(line: 18, column: 52, scope: !75)
!94 = !DILocation(line: 18, column: 63, scope: !75)
!95 = !DILocation(line: 18, column: 80, scope: !75)
!96 = !DILocation(line: 18, column: 69, scope: !75)
!97 = !DILocation(line: 18, column: 89, scope: !75)
!98 = !DILocation(line: 18, column: 84, scope: !75)
!99 = !DILocation(line: 18, column: 107, scope: !75)
!100 = !DILocation(line: 18, column: 93, scope: !75)
!101 = !DILocation(line: 19, column: 25, scope: !75)
!102 = !DILocation(line: 19, column: 16, scope: !75)
!103 = !DILocation(line: 17, column: 9, scope: !75)
!104 = !DILocalVariable(name: "j", scope: !105, file: !3, line: 20, type: !61)
!105 = distinct !DILexicalBlock(scope: !75, file: !3, line: 20, column: 9)
!106 = !DILocation(line: 20, column: 18, scope: !105)
!107 = !DILocation(line: 20, column: 14, scope: !105)
!108 = !DILocation(line: 20, column: 25, scope: !109)
!109 = distinct !DILexicalBlock(scope: !105, file: !3, line: 20, column: 9)
!110 = !DILocation(line: 20, column: 29, scope: !109)
!111 = !DILocation(line: 20, column: 27, scope: !109)
!112 = !DILocation(line: 20, column: 9, scope: !105)
!113 = !DILocalVariable(name: "y", scope: !114, file: !3, line: 21, type: !5)
!114 = distinct !DILexicalBlock(scope: !109, file: !3, line: 20, column: 37)
!115 = !DILocation(line: 21, column: 20, scope: !114)
!116 = !DILocation(line: 21, column: 29, scope: !114)
!117 = !DILocation(line: 21, column: 24, scope: !114)
!118 = !DILocation(line: 22, column: 37, scope: !114)
!119 = !DILocation(line: 22, column: 41, scope: !114)
!120 = !DILocation(line: 22, column: 39, scope: !114)
!121 = !DILocation(line: 22, column: 44, scope: !114)
!122 = !DILocation(line: 22, column: 49, scope: !114)
!123 = !DILocation(line: 22, column: 46, scope: !114)
!124 = !DILocation(line: 22, column: 52, scope: !114)
!125 = !DILocation(line: 22, column: 56, scope: !114)
!126 = !DILocation(line: 22, column: 54, scope: !114)
!127 = !DILocation(line: 22, column: 59, scope: !114)
!128 = !DILocation(line: 22, column: 64, scope: !114)
!129 = !DILocation(line: 22, column: 61, scope: !114)
!130 = !DILocation(line: 22, column: 67, scope: !114)
!131 = !DILocation(line: 22, column: 72, scope: !114)
!132 = !DILocation(line: 22, column: 69, scope: !114)
!133 = !DILocation(line: 22, column: 75, scope: !114)
!134 = !DILocation(line: 22, column: 80, scope: !114)
!135 = !DILocation(line: 22, column: 77, scope: !114)
!136 = !DILocation(line: 22, column: 13, scope: !114)
!137 = !DILocalVariable(name: "__u", scope: !138, file: !3, line: 23, type: !5)
!138 = distinct !DILexicalBlock(scope: !114, file: !3, line: 23, column: 26)
!139 = !DILocation(line: 23, column: 26, scope: !138)
!140 = !DILocation(line: 23, column: 38, scope: !138)
!141 = !DILocalVariable(name: "__v", scope: !138, file: !3, line: 23, type: !5)
!142 = !DILocation(line: 23, column: 41, scope: !138)
!143 = !DILocation(line: 0, scope: !138)
!144 = !DILocation(line: 23, column: 44, scope: !114)
!145 = !DILocation(line: 23, column: 13, scope: !114)
!146 = !DILocation(line: 24, column: 36, scope: !114)
!147 = !DILocation(line: 24, column: 39, scope: !114)
!148 = !DILocation(line: 24, column: 31, scope: !114)
!149 = !DILocation(line: 24, column: 49, scope: !114)
!150 = !DILocation(line: 24, column: 52, scope: !114)
!151 = !DILocation(line: 24, column: 43, scope: !114)
!152 = !DILocation(line: 24, column: 13, scope: !114)
!153 = !DILocation(line: 25, column: 9, scope: !114)
!154 = !DILocation(line: 20, column: 33, scope: !109)
!155 = !DILocation(line: 20, column: 9, scope: !109)
!156 = distinct !{!156, !112, !157, !158}
!157 = !DILocation(line: 25, column: 9, scope: !105)
!158 = !{!"llvm.loop.mustprogress"}
!159 = !DILocation(line: 26, column: 9, scope: !75)
!160 = !DILocation(line: 27, column: 5, scope: !75)
!161 = !DILocation(line: 15, column: 29, scope: !70)
!162 = !DILocation(line: 15, column: 5, scope: !70)
!163 = distinct !{!163, !73, !164, !158}
!164 = !DILocation(line: 27, column: 5, scope: !66)
!165 = !DILocalVariable(name: "m", scope: !58, file: !3, line: 28, type: !61)
!166 = !DILocation(line: 28, column: 9, scope: !58)
!167 = !DILocalVariable(name: "i", scope: !168, file: !3, line: 29, type: !61)
!168 = distinct !DILexicalBlock(scope: !58, file: !3, line: 29, column: 5)
!169 = !DILocation(line: 29, column: 14, scope: !168)
!170 = !DILocation(line: 29, column: 10, scope: !168)
!171 = !DILocation(line: 29, column: 21, scope: !172)
!172 = distinct !DILexicalBlock(scope: !168, file: !3, line: 29, column: 5)
!173 = !DILocation(line: 29, column: 25, scope: !172)
!174 = !DILocation(line: 29, column: 23, scope: !172)
!175 = !DILocation(line: 29, column: 5, scope: !168)
!176 = !DILocalVariable(name: "x", scope: !177, file: !3, line: 30, type: !44)
!177 = distinct !DILexicalBlock(scope: !172, file: !3, line: 29, column: 33)
!178 = !DILocation(line: 30, column: 15, scope: !177)
!179 = !DILocation(line: 30, column: 25, scope: !177)
!180 = !DILocation(line: 30, column: 19, scope: !177)
!181 = !DILocation(line: 31, column: 75, scope: !177)
!182 = !DILocation(line: 31, column: 84, scope: !177)
!183 = !DILocation(line: 31, column: 78, scope: !177)
!184 = !DILocation(line: 31, column: 87, scope: !177)
!185 = !DILocation(line: 31, column: 99, scope: !177)
!186 = !DILocation(line: 31, column: 93, scope: !177)
!187 = !DILocation(line: 31, column: 102, scope: !177)
!188 = !DILocation(line: 32, column: 25, scope: !177)
!189 = !DILocation(line: 32, column: 16, scope: !177)
!190 = !DILocation(line: 32, column: 28, scope: !177)
!191 = !DILocation(line: 32, column: 43, scope: !177)
!192 = !DILocation(line: 32, column: 34, scope: !177)
!193 = !DILocation(line: 32, column: 46, scope: !177)
!194 = !DILocation(line: 32, column: 60, scope: !177)
!195 = !DILocation(line: 32, column: 52, scope: !177)
!196 = !DILocation(line: 32, column: 63, scope: !177)
!197 = !DILocation(line: 32, column: 83, scope: !177)
!198 = !DILocation(line: 32, column: 77, scope: !177)
!199 = !DILocation(line: 32, column: 69, scope: !177)
!200 = !DILocation(line: 32, column: 111, scope: !177)
!201 = !DILocation(line: 32, column: 95, scope: !177)
!202 = !DILocation(line: 32, column: 87, scope: !177)
!203 = !DILocation(line: 31, column: 9, scope: !177)
!204 = !DILocalVariable(name: "j", scope: !205, file: !3, line: 33, type: !61)
!205 = distinct !DILexicalBlock(scope: !177, file: !3, line: 33, column: 9)
!206 = !DILocation(line: 33, column: 18, scope: !205)
!207 = !DILocation(line: 33, column: 14, scope: !205)
!208 = !DILocation(line: 33, column: 25, scope: !209)
!209 = distinct !DILexicalBlock(scope: !205, file: !3, line: 33, column: 9)
!210 = !DILocation(line: 33, column: 29, scope: !209)
!211 = !DILocation(line: 33, column: 27, scope: !209)
!212 = !DILocation(line: 33, column: 9, scope: !205)
!213 = !DILocation(line: 33, column: 55, scope: !209)
!214 = !DILocation(line: 33, column: 65, scope: !209)
!215 = !DILocation(line: 33, column: 59, scope: !209)
!216 = !DILocation(line: 33, column: 57, scope: !209)
!217 = !DILocation(line: 33, column: 69, scope: !209)
!218 = !DILocation(line: 33, column: 80, scope: !209)
!219 = !DILocation(line: 33, column: 74, scope: !209)
!220 = !DILocation(line: 33, column: 71, scope: !209)
!221 = !DILocation(line: 33, column: 98, scope: !209)
!222 = !DILocation(line: 33, column: 107, scope: !209)
!223 = !DILocation(line: 33, column: 101, scope: !209)
!224 = !DILocation(line: 33, column: 92, scope: !209)
!225 = !DILocation(line: 33, column: 84, scope: !209)
!226 = !DILocation(line: 33, column: 37, scope: !209)
!227 = !DILocation(line: 33, column: 33, scope: !209)
!228 = !DILocation(line: 33, column: 9, scope: !209)
!229 = distinct !{!229, !212, !230, !158}
!230 = !DILocation(line: 33, column: 110, scope: !205)
!231 = !DILocation(line: 34, column: 9, scope: !177)
!232 = !DILocation(line: 35, column: 5, scope: !177)
!233 = !DILocation(line: 29, column: 29, scope: !172)
!234 = !DILocation(line: 29, column: 5, scope: !172)
!235 = distinct !{!235, !175, !236, !158}
!236 = !DILocation(line: 35, column: 5, scope: !168)
!237 = !DILocation(line: 36, column: 5, scope: !58)
!238 = distinct !DISubprogram(name: "pick", scope: !3, file: !3, line: 9, type: !239, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !62)
!239 = !DISubroutineType(types: !240)
!240 = !{!5, !5, !5}
!241 = !DILocalVariable(name: "a", arg: 1, scope: !238, file: !3, line: 9, type: !5)
!242 = !DILocation(line: 9, column: 27, scope: !238)
!243 = !DILocalVariable(name: "b", arg: 2, scope: !238, file: !3, line: 9, type: !5)
!244 = !DILocation(line: 9, column: 37, scope: !238)
!245 = !DILocation(line: 9, column: 49, scope: !238)
!246 = !DILocation(line: 9, column: 53, scope: !238)
!247 = !DILocation(line: 9, column: 51, scope: !238)
!248 = !DILocation(line: 9, column: 57, scope: !238)
!249 = !DILocation(line: 9, column: 61, scope: !238)
!250 = !DILocation(line: 9, column: 42, scope: !238)
!251 = distinct !DISubprogram(name: "pick2", scope: !3, file: !3, line: 10, type: !239, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !62)
!252 = !DILocalVariable(name: "a", arg: 1, scope: !251, file: !3, line: 10, type: !5)
!253 = !DILocation(line: 10, column: 28, scope: !251)
!254 = !DILocalVariable(name: "b", arg: 2, scope: !251, file: !3, line: 10, type: !5)
!255 = !DILocation(line: 10, column: 38, scope: !251)
!256 = !DILocation(line: 10, column: 50, scope: !251)
!257 = !DILocation(line: 10, column: 55, scope: !251)
!258 = !DILocation(line: 10, column: 52, scope: !251)
!259 = !DILocation(line: 10, column: 59, scope: !251)
!260 = !DILocation(line: 10, column: 61, scope: !251)
!261 = !DILocation(line: 10, column: 69, scope: !251)
!262 = !DILocation(line: 10, column: 71, scope: !251)
!263 = !DILocation(line: 10, column: 43, scope: !251)
!264 = distinct !DISubprogram(name: "pickf", scope: !3, file: !3, line: 11, type: !265, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !62)
!265 = !DISubroutineType(types: !266)
!266 = !{!44, !44, !44}
!267 = !DILocalVariable(name: "a", arg: 1, scope: !264, file: !3, line: 11, type: !44)
!268 = !DILocation(line: 11, column: 26, scope: !264)
!269 = !DILocalVariable(name: "b", arg: 2, scope: !264, file: !3, line: 11, type: !44)
!270 = !DILocation(line: 11, column: 35, scope: !264)
!271 = !DILocation(line: 11, column: 47, scope: !264)
!272 = !DILocation(line: 11, column: 52, scope: !264)
!273 = !DILocation(line: 11, column: 49, scope: !264)
!274 = !DILocation(line: 11, column: 56, scope: !264)
!275 = !DILocation(line: 11, column: 61, scope: !264)
!276 = !DILocation(line: 11, column: 60, scope: !264)
!277 = !DILocation(line: 11, column: 40, scope: !264)
