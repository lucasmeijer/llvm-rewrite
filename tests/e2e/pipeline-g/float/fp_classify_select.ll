; @source: tests/e2e/src/float/fp_classify_select.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !62 {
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
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !89
    #dbg_declare(ptr %2, !67, !DIExpression(), !90)
  store i32 10, ptr %2, align 4, !dbg !91, !tbaa !92
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !93
    #dbg_declare(ptr %3, !68, !DIExpression(), !94)
  store i32 0, ptr %3, align 4, !dbg !95, !tbaa !92
  br label %15, !dbg !93

15:                                               ; preds = %144, %0
  %16 = load i32, ptr %3, align 4, !dbg !96, !tbaa !92
  %17 = load i32, ptr %2, align 4, !dbg !97, !tbaa !92
  %18 = icmp slt i32 %16, %17, !dbg !98
  br i1 %18, label %20, label %19, !dbg !99

19:                                               ; preds = %15
  store i32 2, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !100
  br label %147

20:                                               ; preds = %15
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !101
    #dbg_declare(ptr %5, !70, !DIExpression(), !102)
  %21 = load i32, ptr %3, align 4, !dbg !103, !tbaa !92
  %22 = sext i32 %21 to i64, !dbg !104
  %23 = getelementptr inbounds [10 x double], ptr @vals, i64 0, i64 %22, !dbg !104
  %24 = load volatile double, ptr %23, align 8, !dbg !105, !tbaa !106
  store double %24, ptr %5, align 8, !dbg !108, !tbaa !106
  %25 = load i32, ptr %3, align 4, !dbg !109, !tbaa !92
  %26 = load double, ptr %5, align 8, !dbg !110, !tbaa !106
  %27 = call i1 @llvm.is.fpclass.f64(double %26, /* (nan) */ i32 3), !dbg !111
  %28 = zext i1 %27 to i32, !dbg !111
  %29 = icmp ne i32 %28, 0, !dbg !112
  %30 = zext i1 %29 to i32, !dbg !112
  %31 = load double, ptr %5, align 8, !dbg !113, !tbaa !106
  %32 = call double @llvm.fabs.f64(double %31) #5, !dbg !114
  %33 = fcmp oeq double %32, +inf, !dbg !114
  %34 = bitcast double %31 to i64, !dbg !114
  %35 = icmp slt i64 %34, 0, !dbg !114
  %36 = select i1 %35, i32 -1, i32 1, !dbg !114
  %37 = select i1 %33, i32 %36, i32 0, !dbg !114
  %38 = icmp ne i32 %37, 0, !dbg !115
  %39 = zext i1 %38 to i32, !dbg !115
  %40 = load double, ptr %5, align 8, !dbg !116, !tbaa !106
  %41 = call i1 @llvm.is.fpclass.f64(double %40, /* (zero sub norm) */ i32 504), !dbg !117
  %42 = zext i1 %41 to i32, !dbg !117
  %43 = icmp ne i32 %42, 0, !dbg !118
  %44 = zext i1 %43 to i32, !dbg !118
  %45 = load double, ptr %5, align 8, !dbg !119, !tbaa !106
  %46 = call i1 @llvm.is.fpclass.f64(double %45, /* (norm) */ i32 264), !dbg !120
  %47 = zext i1 %46 to i32, !dbg !120
  %48 = icmp ne i32 %47, 0, !dbg !121
  %49 = zext i1 %48 to i32, !dbg !121
  %50 = load double, ptr %5, align 8, !dbg !122, !tbaa !106
  %51 = bitcast double %50 to i64, !dbg !123
  %52 = icmp slt i64 %51, 0, !dbg !123
  %53 = zext i1 %52 to i32, !dbg !123
  %54 = icmp ne i32 %53, 0, !dbg !124
  %55 = zext i1 %54 to i32, !dbg !124
  %56 = load double, ptr %5, align 8, !dbg !125, !tbaa !106
  %57 = fcmp oeq double %56, 0.000000e+00, !dbg !126
  br i1 %57, label %58, label %72, !dbg !126

58:                                               ; preds = %77, %74, %72, %20
  %59 = phi i32 [ 2, %20 ], [ 0, %72 ], [ 1, %74 ], [ %79, %77 ], !dbg !126
  %60 = load double, ptr %5, align 8, !dbg !127, !tbaa !106
  %61 = call double @llvm.fabs.f64(double %60), !dbg !128
  %62 = load double, ptr %5, align 8, !dbg !129, !tbaa !106
  %63 = call double @llvm.copysign.f64(double 3.000000e+00, double %62), !dbg !130
  %64 = load double, ptr %5, align 8, !dbg !131, !tbaa !106
  %65 = call double @llvm.copysign.f64(double %64, double -1.000000e+00), !dbg !132
  %66 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %25, i32 noundef %30, i32 noundef %39, i32 noundef %44, i32 noundef %49, i32 noundef %55, i32 noundef %59, double noundef %61, double noundef %63, double noundef %65), !dbg !133
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !134
    #dbg_declare(ptr %6, !73, !DIExpression(), !135)
  store i32 0, ptr %6, align 4, !dbg !136, !tbaa !92
  br label %67, !dbg !134

67:                                               ; preds = %139, %58
  %68 = load i32, ptr %6, align 4, !dbg !137, !tbaa !92
  %69 = load i32, ptr %2, align 4, !dbg !138, !tbaa !92
  %70 = icmp slt i32 %68, %69, !dbg !139
  br i1 %70, label %80, label %71, !dbg !140

71:                                               ; preds = %67
  store i32 5, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !141
  br label %142

72:                                               ; preds = %20
  %73 = fcmp uno double %56, %56, !dbg !126
  br i1 %73, label %58, label %74, !dbg !126

74:                                               ; preds = %72
  %75 = call double @llvm.fabs.f64(double %56) #5, !dbg !126
  %76 = fcmp oeq double %75, +inf, !dbg !126
  br i1 %76, label %58, label %77, !dbg !126

77:                                               ; preds = %74
  %78 = fcmp uge double %75, f0x0010000000000000, !dbg !126
  %79 = select i1 %78, i32 4, i32 3, !dbg !126
  br label %58, !dbg !126

80:                                               ; preds = %67
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !142
    #dbg_declare(ptr %7, !75, !DIExpression(), !143)
  %81 = load i32, ptr %6, align 4, !dbg !144, !tbaa !92
  %82 = sext i32 %81 to i64, !dbg !145
  %83 = getelementptr inbounds [10 x double], ptr @vals, i64 0, i64 %82, !dbg !145
  %84 = load volatile double, ptr %83, align 8, !dbg !146, !tbaa !106
  store double %84, ptr %7, align 8, !dbg !147, !tbaa !106
  %85 = load double, ptr %5, align 8, !dbg !148, !tbaa !106
  %86 = load double, ptr %7, align 8, !dbg !149, !tbaa !106
  %87 = fcmp olt double %85, %86, !dbg !150
  %88 = zext i1 %87 to i32, !dbg !150
  %89 = load double, ptr %5, align 8, !dbg !151, !tbaa !106
  %90 = load double, ptr %7, align 8, !dbg !152, !tbaa !106
  %91 = fcmp ole double %89, %90, !dbg !153
  %92 = zext i1 %91 to i32, !dbg !153
  %93 = load double, ptr %5, align 8, !dbg !154, !tbaa !106
  %94 = load double, ptr %7, align 8, !dbg !155, !tbaa !106
  %95 = fcmp ogt double %93, %94, !dbg !156
  %96 = zext i1 %95 to i32, !dbg !156
  %97 = load double, ptr %5, align 8, !dbg !157, !tbaa !106
  %98 = load double, ptr %7, align 8, !dbg !158, !tbaa !106
  %99 = fcmp oge double %97, %98, !dbg !159
  %100 = zext i1 %99 to i32, !dbg !159
  %101 = load double, ptr %5, align 8, !dbg !160, !tbaa !106
  %102 = load double, ptr %7, align 8, !dbg !161, !tbaa !106
  %103 = fcmp oeq double %101, %102, !dbg !162
  %104 = zext i1 %103 to i32, !dbg !162
  %105 = load double, ptr %5, align 8, !dbg !163, !tbaa !106
  %106 = load double, ptr %7, align 8, !dbg !164, !tbaa !106
  %107 = fcmp une double %105, %106, !dbg !165
  %108 = zext i1 %107 to i32, !dbg !165
  %109 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %88, i32 noundef %92, i32 noundef %96, i32 noundef %100, i32 noundef %104, i32 noundef %108), !dbg !166
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !167
    #dbg_declare(ptr %8, !78, !DIExpression(), !167)
  %110 = load double, ptr %5, align 8, !dbg !168, !tbaa !106
  store double %110, ptr %8, align 8, !dbg !169, !tbaa !106
  call void @llvm.lifetime.start.p0(ptr %9) #4, !dbg !167
    #dbg_declare(ptr %9, !80, !DIExpression(), !167)
  %111 = load double, ptr %7, align 8, !dbg !170, !tbaa !106
  store double %111, ptr %9, align 8, !dbg !171, !tbaa !106
  %112 = load double, ptr %8, align 8, !dbg !167, !tbaa !106
  %113 = load double, ptr %9, align 8, !dbg !167, !tbaa !106
  %114 = fcmp une double %112, %113, !dbg !172
  br i1 %114, label %115, label %125, !dbg !173

115:                                              ; preds = %80
  %116 = load double, ptr %8, align 8, !dbg !167, !tbaa !106
  %117 = load double, ptr %8, align 8, !dbg !167, !tbaa !106
  %118 = fcmp une double %116, %117, !dbg !174
  br i1 %118, label %123, label %119, !dbg !175

119:                                              ; preds = %115
  %120 = load double, ptr %9, align 8, !dbg !167, !tbaa !106
  %121 = load double, ptr %9, align 8, !dbg !167, !tbaa !106
  %122 = fcmp une double %120, %121, !dbg !167
  br label %123, !dbg !167

123:                                              ; preds = %119, %115
  %124 = phi i1 [ true, %115 ], [ %122, %119 ]
  br label %125

125:                                              ; preds = %123, %80
  %126 = phi i1 [ false, %80 ], [ %124, %123 ], !dbg !176
  %127 = zext i1 %126 to i32, !dbg !167
  store i32 %127, ptr %10, align 4, !dbg !167, !tbaa !92
  call void @llvm.lifetime.end.p0(ptr %9) #4, !dbg !177
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !177
  %128 = load i32, ptr %10, align 4, !dbg !167, !tbaa !92
  %129 = icmp ne i32 %128, 0, !dbg !178
  %130 = zext i1 %129 to i32, !dbg !178
  %131 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %130), !dbg !179
  %132 = load double, ptr %5, align 8, !dbg !180, !tbaa !106
  %133 = load double, ptr %7, align 8, !dbg !181, !tbaa !106
  %134 = call double @pick(double noundef %132, double noundef %133), !dbg !182
  %135 = load double, ptr %5, align 8, !dbg !183, !tbaa !106
  %136 = load double, ptr %7, align 8, !dbg !184, !tbaa !106
  %137 = call double @pick2(double noundef %135, double noundef %136), !dbg !185
  %138 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %134, double noundef %137), !dbg !186
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !187
  br label %139, !dbg !188

139:                                              ; preds = %125
  %140 = load i32, ptr %6, align 4, !dbg !189, !tbaa !92
  %141 = add nsw i32 %140, 1, !dbg !190
  store i32 %141, ptr %6, align 4, !dbg !191, !tbaa !92
  br label %67, !dbg !141, !llvm.loop !192

142:                                              ; preds = %71
  %143 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !196
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !197
  br label %144, !dbg !198

144:                                              ; preds = %142
  %145 = load i32, ptr %3, align 4, !dbg !199, !tbaa !92
  %146 = add nsw i32 %145, 1, !dbg !200
  store i32 %146, ptr %3, align 4, !dbg !201, !tbaa !92
  br label %15, !dbg !100, !llvm.loop !202

147:                                              ; preds = %19
  call void @llvm.lifetime.start.p0(ptr %11) #4, !dbg !205
    #dbg_declare(ptr %11, !81, !DIExpression(), !206)
  store i32 9, ptr %11, align 4, !dbg !207, !tbaa !92
  call void @llvm.lifetime.start.p0(ptr %12) #4, !dbg !208
    #dbg_declare(ptr %12, !82, !DIExpression(), !209)
  store i32 0, ptr %12, align 4, !dbg !210, !tbaa !92
  br label %148, !dbg !208

148:                                              ; preds = %229, %147
  %149 = load i32, ptr %12, align 4, !dbg !211, !tbaa !92
  %150 = load i32, ptr %11, align 4, !dbg !212, !tbaa !92
  %151 = icmp slt i32 %149, %150, !dbg !213
  br i1 %151, label %153, label %152, !dbg !214

152:                                              ; preds = %148
  store i32 8, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %12) #4, !dbg !215
  br label %232

153:                                              ; preds = %148
  call void @llvm.lifetime.start.p0(ptr %13) #4, !dbg !216
    #dbg_declare(ptr %13, !84, !DIExpression(), !217)
  %154 = load i32, ptr %12, align 4, !dbg !218, !tbaa !92
  %155 = sext i32 %154 to i64, !dbg !219
  %156 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %155, !dbg !219
  %157 = load volatile float, ptr %156, align 4, !dbg !220, !tbaa !221
  store float %157, ptr %13, align 4, !dbg !223, !tbaa !221
  %158 = load i32, ptr %12, align 4, !dbg !224, !tbaa !92
  %159 = load float, ptr %13, align 4, !dbg !225, !tbaa !221
  %160 = call i1 @llvm.is.fpclass.f32(float %159, /* (nan) */ i32 3), !dbg !226
  %161 = zext i1 %160 to i32, !dbg !226
  %162 = icmp ne i32 %161, 0, !dbg !227
  %163 = zext i1 %162 to i32, !dbg !227
  %164 = load float, ptr %13, align 4, !dbg !228, !tbaa !221
  %165 = call float @llvm.fabs.f32(float %164) #5, !dbg !229
  %166 = fcmp oeq float %165, +inf, !dbg !229
  %167 = bitcast float %164 to i32, !dbg !229
  %168 = icmp slt i32 %167, 0, !dbg !229
  %169 = select i1 %168, i32 -1, i32 1, !dbg !229
  %170 = select i1 %166, i32 %169, i32 0, !dbg !229
  %171 = icmp ne i32 %170, 0, !dbg !230
  %172 = zext i1 %171 to i32, !dbg !230
  %173 = load float, ptr %13, align 4, !dbg !231, !tbaa !221
  %174 = call i1 @llvm.is.fpclass.f32(float %173, /* (zero sub norm) */ i32 504), !dbg !232
  %175 = zext i1 %174 to i32, !dbg !232
  %176 = icmp ne i32 %175, 0, !dbg !233
  %177 = zext i1 %176 to i32, !dbg !233
  %178 = load float, ptr %13, align 4, !dbg !234, !tbaa !221
  %179 = call i1 @llvm.is.fpclass.f32(float %178, /* (norm) */ i32 264), !dbg !235
  %180 = zext i1 %179 to i32, !dbg !235
  %181 = icmp ne i32 %180, 0, !dbg !236
  %182 = zext i1 %181 to i32, !dbg !236
  %183 = load float, ptr %13, align 4, !dbg !237, !tbaa !221
  %184 = bitcast float %183 to i32, !dbg !238
  %185 = icmp slt i32 %184, 0, !dbg !238
  %186 = zext i1 %185 to i32, !dbg !238
  %187 = icmp ne i32 %186, 0, !dbg !239
  %188 = zext i1 %187 to i32, !dbg !239
  %189 = load float, ptr %13, align 4, !dbg !240, !tbaa !221
  %190 = call float @llvm.fabs.f32(float %189), !dbg !241
  %191 = fpext float %190 to double, !dbg !242
  %192 = load float, ptr %13, align 4, !dbg !243, !tbaa !221
  %193 = call float @llvm.copysign.f32(float 2.000000e+00, float %192), !dbg !244
  %194 = fpext float %193 to double, !dbg !245
  %195 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %158, i32 noundef %163, i32 noundef %172, i32 noundef %177, i32 noundef %182, i32 noundef %188, double noundef %191, double noundef %194), !dbg !246
  call void @llvm.lifetime.start.p0(ptr %14) #4, !dbg !247
    #dbg_declare(ptr %14, !87, !DIExpression(), !248)
  store i32 0, ptr %14, align 4, !dbg !249, !tbaa !92
  br label %196, !dbg !247

196:                                              ; preds = %224, %153
  %197 = load i32, ptr %14, align 4, !dbg !250, !tbaa !92
  %198 = load i32, ptr %11, align 4, !dbg !252, !tbaa !92
  %199 = icmp slt i32 %197, %198, !dbg !253
  br i1 %199, label %201, label %200, !dbg !254

200:                                              ; preds = %196
  store i32 11, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %14) #4, !dbg !255
  br label %227

201:                                              ; preds = %196
  %202 = load float, ptr %13, align 4, !dbg !256, !tbaa !221
  %203 = load i32, ptr %14, align 4, !dbg !257, !tbaa !92
  %204 = sext i32 %203 to i64, !dbg !258
  %205 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %204, !dbg !258
  %206 = load volatile float, ptr %205, align 4, !dbg !258, !tbaa !221
  %207 = fcmp olt float %202, %206, !dbg !259
  %208 = zext i1 %207 to i32, !dbg !259
  %209 = load float, ptr %13, align 4, !dbg !260, !tbaa !221
  %210 = load i32, ptr %14, align 4, !dbg !261, !tbaa !92
  %211 = sext i32 %210 to i64, !dbg !262
  %212 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %211, !dbg !262
  %213 = load volatile float, ptr %212, align 4, !dbg !262, !tbaa !221
  %214 = fcmp oeq float %209, %213, !dbg !263
  %215 = zext i1 %214 to i32, !dbg !263
  %216 = load float, ptr %13, align 4, !dbg !264, !tbaa !221
  %217 = load i32, ptr %14, align 4, !dbg !265, !tbaa !92
  %218 = sext i32 %217 to i64, !dbg !266
  %219 = getelementptr inbounds [9 x float], ptr @fvals, i64 0, i64 %218, !dbg !266
  %220 = load volatile float, ptr %219, align 4, !dbg !266, !tbaa !221
  %221 = call float @pickf(float noundef %216, float noundef %220), !dbg !267
  %222 = fpext float %221 to double, !dbg !268
  %223 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %208, i32 noundef %215, double noundef %222), !dbg !269
  br label %224, !dbg !270

224:                                              ; preds = %201
  %225 = load i32, ptr %14, align 4, !dbg !271, !tbaa !92
  %226 = add nsw i32 %225, 1, !dbg !272
  store i32 %226, ptr %14, align 4, !dbg !273, !tbaa !92
  br label %196, !dbg !255, !llvm.loop !274

227:                                              ; preds = %200
  %228 = call i32 (ptr, ...) @printf(ptr noundef @.str.4), !dbg !277
  call void @llvm.lifetime.end.p0(ptr %13) #4, !dbg !278
  br label %229, !dbg !279

229:                                              ; preds = %227
  %230 = load i32, ptr %12, align 4, !dbg !280, !tbaa !92
  %231 = add nsw i32 %230, 1, !dbg !281
  store i32 %231, ptr %12, align 4, !dbg !282, !tbaa !92
  br label %148, !dbg !215, !llvm.loop !283

232:                                              ; preds = %152
  store i32 0, ptr %1, align 4, !dbg !286
  store i32 1, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %11) #4, !dbg !287
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !287
  %233 = load i32, ptr %1, align 4, !dbg !288
  ret i32 %233, !dbg !289
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !290 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f64(double, i32 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.copysign.f64(double, double) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal double @pick(double noundef %0, double noundef %1) #0 !dbg !297 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8, !tbaa !106
    #dbg_declare(ptr %3, !301, !DIExpression(), !303)
  store double %1, ptr %4, align 8, !tbaa !106
    #dbg_declare(ptr %4, !302, !DIExpression(), !304)
  %5 = load double, ptr %3, align 8, !dbg !305, !tbaa !106
  %6 = load double, ptr %4, align 8, !dbg !306, !tbaa !106
  %7 = fcmp olt double %5, %6, !dbg !307
  br i1 %7, label %8, label %10, !dbg !308

8:                                                ; preds = %2
  %9 = load double, ptr %3, align 8, !dbg !309, !tbaa !106
  br label %12, !dbg !305

10:                                               ; preds = %2
  %11 = load double, ptr %4, align 8, !dbg !310, !tbaa !106
  br label %12, !dbg !305

12:                                               ; preds = %10, %8
  %13 = phi double [ %9, %8 ], [ %11, %10 ], !dbg !311
  ret double %13, !dbg !312
}

; Function Attrs: nounwind uwtable
define internal double @pick2(double noundef %0, double noundef %1) #0 !dbg !313 {
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  store double %0, ptr %3, align 8, !tbaa !106
    #dbg_declare(ptr %3, !315, !DIExpression(), !317)
  store double %1, ptr %4, align 8, !tbaa !106
    #dbg_declare(ptr %4, !316, !DIExpression(), !318)
  %5 = load double, ptr %3, align 8, !dbg !319, !tbaa !106
  %6 = load double, ptr %4, align 8, !dbg !320, !tbaa !106
  %7 = fcmp oge double %5, %6, !dbg !321
  br i1 %7, label %8, label %11, !dbg !322

8:                                                ; preds = %2
  %9 = load double, ptr %3, align 8, !dbg !323, !tbaa !106
  %10 = fmul double %9, 2.000000e+00, !dbg !324
  br label %14, !dbg !319

11:                                               ; preds = %2
  %12 = load double, ptr %4, align 8, !dbg !325, !tbaa !106
  %13 = fsub double %12, 1.000000e+00, !dbg !326
  br label %14, !dbg !319

14:                                               ; preds = %11, %8
  %15 = phi double [ %10, %8 ], [ %13, %11 ], !dbg !327
  ret double %15, !dbg !328
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i1 @llvm.is.fpclass.f32(float, i32 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fabs.f32(float) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.copysign.f32(float, float) #3

; Function Attrs: nounwind uwtable
define internal float @pickf(float noundef %0, float noundef %1) #0 !dbg !329 {
  %3 = alloca float, align 4
  %4 = alloca float, align 4
  store float %0, ptr %3, align 4, !tbaa !221
    #dbg_declare(ptr %3, !333, !DIExpression(), !335)
  store float %1, ptr %4, align 4, !tbaa !221
    #dbg_declare(ptr %4, !334, !DIExpression(), !336)
  %5 = load float, ptr %3, align 4, !dbg !337, !tbaa !221
  %6 = load float, ptr %4, align 4, !dbg !338, !tbaa !221
  %7 = fcmp une float %5, %6, !dbg !339
  br i1 %7, label %8, label %10, !dbg !340

8:                                                ; preds = %2
  %9 = load float, ptr %3, align 4, !dbg !341, !tbaa !221
  br label %13, !dbg !337

10:                                               ; preds = %2
  %11 = load float, ptr %4, align 4, !dbg !342, !tbaa !221
  %12 = fneg float %11, !dbg !343
  br label %13, !dbg !337

13:                                               ; preds = %10, %8
  %14 = phi float [ %9, %8 ], [ %12, %10 ], !dbg !344
  ret float %14, !dbg !345
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }
attributes #5 = { memory(none) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!51, !52, !53, !54, !55}
!llvm.ident = !{!56}
!llvm.errno.tbaa = !{!57}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "vals", scope: !2, file: !3, line: 6, type: !47, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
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
!56 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!57 = !{!58, !59, i64 0}
!58 = !{!"__libc_errno", !59, i64 0}
!59 = !{!"int", !60, i64 0}
!60 = !{!"omnipotent char", !61, i64 0}
!61 = !{!"Simple C/C++ TBAA"}
!62 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 13, type: !63, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !66, keyInstructions: true)
!63 = !DISubroutineType(types: !64)
!64 = !{!65}
!65 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!66 = !{!67, !68, !70, !73, !75, !78, !80, !81, !82, !84, !87}
!67 = !DILocalVariable(name: "n", scope: !62, file: !3, line: 14, type: !65)
!68 = !DILocalVariable(name: "i", scope: !69, file: !3, line: 15, type: !65)
!69 = distinct !DILexicalBlock(scope: !62, file: !3, line: 15, column: 5)
!70 = !DILocalVariable(name: "x", scope: !71, file: !3, line: 16, type: !5)
!71 = distinct !DILexicalBlock(scope: !72, file: !3, line: 15, column: 33)
!72 = distinct !DILexicalBlock(scope: !69, file: !3, line: 15, column: 5)
!73 = !DILocalVariable(name: "j", scope: !74, file: !3, line: 20, type: !65)
!74 = distinct !DILexicalBlock(scope: !71, file: !3, line: 20, column: 9)
!75 = !DILocalVariable(name: "y", scope: !76, file: !3, line: 21, type: !5)
!76 = distinct !DILexicalBlock(scope: !77, file: !3, line: 20, column: 37)
!77 = distinct !DILexicalBlock(scope: !74, file: !3, line: 20, column: 9)
!78 = !DILocalVariable(name: "__u", scope: !79, file: !3, line: 23, type: !5)
!79 = distinct !DILexicalBlock(scope: !76, file: !3, line: 23, column: 26)
!80 = !DILocalVariable(name: "__v", scope: !79, file: !3, line: 23, type: !5)
!81 = !DILocalVariable(name: "m", scope: !62, file: !3, line: 28, type: !65)
!82 = !DILocalVariable(name: "i", scope: !83, file: !3, line: 29, type: !65)
!83 = distinct !DILexicalBlock(scope: !62, file: !3, line: 29, column: 5)
!84 = !DILocalVariable(name: "x", scope: !85, file: !3, line: 30, type: !44)
!85 = distinct !DILexicalBlock(scope: !86, file: !3, line: 29, column: 33)
!86 = distinct !DILexicalBlock(scope: !83, file: !3, line: 29, column: 5)
!87 = !DILocalVariable(name: "j", scope: !88, file: !3, line: 33, type: !65)
!88 = distinct !DILexicalBlock(scope: !85, file: !3, line: 33, column: 9)
!89 = !DILocation(line: 14, column: 5, scope: !62)
!90 = !DILocation(line: 14, column: 9, scope: !62)
!91 = !DILocation(line: 14, column: 9, scope: !62, atomGroup: 1, atomRank: 1)
!92 = !{!59, !59, i64 0}
!93 = !DILocation(line: 15, column: 10, scope: !69)
!94 = !DILocation(line: 15, column: 14, scope: !69)
!95 = !DILocation(line: 15, column: 14, scope: !69, atomGroup: 2, atomRank: 1)
!96 = !DILocation(line: 15, column: 21, scope: !72)
!97 = !DILocation(line: 15, column: 25, scope: !72)
!98 = !DILocation(line: 15, column: 23, scope: !72, atomGroup: 3, atomRank: 1)
!99 = !DILocation(line: 15, column: 5, scope: !69, atomGroup: 4, atomRank: 1)
!100 = !DILocation(line: 15, column: 5, scope: !72)
!101 = !DILocation(line: 16, column: 9, scope: !71)
!102 = !DILocation(line: 16, column: 16, scope: !71)
!103 = !DILocation(line: 16, column: 25, scope: !71)
!104 = !DILocation(line: 16, column: 20, scope: !71)
!105 = !DILocation(line: 16, column: 20, scope: !71, atomGroup: 5, atomRank: 2)
!106 = !{!107, !107, i64 0}
!107 = !{!"double", !60, i64 0}
!108 = !DILocation(line: 16, column: 16, scope: !71, atomGroup: 5, atomRank: 1)
!109 = !DILocation(line: 17, column: 88, scope: !71)
!110 = !DILocation(line: 17, column: 97, scope: !71)
!111 = !DILocation(line: 17, column: 91, scope: !71)
!112 = !DILocation(line: 17, column: 100, scope: !71)
!113 = !DILocation(line: 17, column: 112, scope: !71)
!114 = !DILocation(line: 17, column: 106, scope: !71)
!115 = !DILocation(line: 17, column: 115, scope: !71)
!116 = !DILocation(line: 18, column: 25, scope: !71)
!117 = !DILocation(line: 18, column: 16, scope: !71)
!118 = !DILocation(line: 18, column: 28, scope: !71)
!119 = !DILocation(line: 18, column: 43, scope: !71)
!120 = !DILocation(line: 18, column: 34, scope: !71)
!121 = !DILocation(line: 18, column: 46, scope: !71)
!122 = !DILocation(line: 18, column: 60, scope: !71)
!123 = !DILocation(line: 18, column: 52, scope: !71)
!124 = !DILocation(line: 18, column: 63, scope: !71)
!125 = !DILocation(line: 18, column: 80, scope: !71)
!126 = !DILocation(line: 18, column: 69, scope: !71)
!127 = !DILocation(line: 18, column: 89, scope: !71)
!128 = !DILocation(line: 18, column: 84, scope: !71)
!129 = !DILocation(line: 18, column: 107, scope: !71)
!130 = !DILocation(line: 18, column: 93, scope: !71)
!131 = !DILocation(line: 19, column: 25, scope: !71)
!132 = !DILocation(line: 19, column: 16, scope: !71)
!133 = !DILocation(line: 17, column: 9, scope: !71)
!134 = !DILocation(line: 20, column: 14, scope: !74)
!135 = !DILocation(line: 20, column: 18, scope: !74)
!136 = !DILocation(line: 20, column: 18, scope: !74, atomGroup: 6, atomRank: 1)
!137 = !DILocation(line: 20, column: 25, scope: !77)
!138 = !DILocation(line: 20, column: 29, scope: !77)
!139 = !DILocation(line: 20, column: 27, scope: !77, atomGroup: 7, atomRank: 1)
!140 = !DILocation(line: 20, column: 9, scope: !74, atomGroup: 8, atomRank: 1)
!141 = !DILocation(line: 20, column: 9, scope: !77)
!142 = !DILocation(line: 21, column: 13, scope: !76)
!143 = !DILocation(line: 21, column: 20, scope: !76)
!144 = !DILocation(line: 21, column: 29, scope: !76)
!145 = !DILocation(line: 21, column: 24, scope: !76)
!146 = !DILocation(line: 21, column: 24, scope: !76, atomGroup: 9, atomRank: 2)
!147 = !DILocation(line: 21, column: 20, scope: !76, atomGroup: 9, atomRank: 1)
!148 = !DILocation(line: 22, column: 37, scope: !76)
!149 = !DILocation(line: 22, column: 41, scope: !76)
!150 = !DILocation(line: 22, column: 39, scope: !76)
!151 = !DILocation(line: 22, column: 44, scope: !76)
!152 = !DILocation(line: 22, column: 49, scope: !76)
!153 = !DILocation(line: 22, column: 46, scope: !76)
!154 = !DILocation(line: 22, column: 52, scope: !76)
!155 = !DILocation(line: 22, column: 56, scope: !76)
!156 = !DILocation(line: 22, column: 54, scope: !76)
!157 = !DILocation(line: 22, column: 59, scope: !76)
!158 = !DILocation(line: 22, column: 64, scope: !76)
!159 = !DILocation(line: 22, column: 61, scope: !76)
!160 = !DILocation(line: 22, column: 67, scope: !76)
!161 = !DILocation(line: 22, column: 72, scope: !76)
!162 = !DILocation(line: 22, column: 69, scope: !76)
!163 = !DILocation(line: 22, column: 75, scope: !76)
!164 = !DILocation(line: 22, column: 80, scope: !76)
!165 = !DILocation(line: 22, column: 77, scope: !76)
!166 = !DILocation(line: 22, column: 13, scope: !76)
!167 = !DILocation(line: 23, column: 26, scope: !79)
!168 = !DILocation(line: 23, column: 38, scope: !79, atomGroup: 10, atomRank: 2)
!169 = !DILocation(line: 23, column: 26, scope: !79, atomGroup: 10, atomRank: 1)
!170 = !DILocation(line: 23, column: 41, scope: !79, atomGroup: 11, atomRank: 2)
!171 = !DILocation(line: 23, column: 26, scope: !79, atomGroup: 11, atomRank: 1)
!172 = !DILocation(line: 23, column: 26, scope: !79, atomGroup: 12, atomRank: 2)
!173 = !DILocation(line: 23, column: 26, scope: !79, atomGroup: 12, atomRank: 1)
!174 = !DILocation(line: 23, column: 26, scope: !79, atomGroup: 13, atomRank: 2)
!175 = !DILocation(line: 23, column: 26, scope: !79, atomGroup: 13, atomRank: 1)
!176 = !DILocation(line: 0, scope: !79)
!177 = !DILocation(line: 23, column: 26, scope: !76)
!178 = !DILocation(line: 23, column: 44, scope: !76)
!179 = !DILocation(line: 23, column: 13, scope: !76)
!180 = !DILocation(line: 24, column: 36, scope: !76)
!181 = !DILocation(line: 24, column: 39, scope: !76)
!182 = !DILocation(line: 24, column: 31, scope: !76)
!183 = !DILocation(line: 24, column: 49, scope: !76)
!184 = !DILocation(line: 24, column: 52, scope: !76)
!185 = !DILocation(line: 24, column: 43, scope: !76)
!186 = !DILocation(line: 24, column: 13, scope: !76)
!187 = !DILocation(line: 25, column: 9, scope: !77)
!188 = !DILocation(line: 25, column: 9, scope: !76, atomGroup: 15, atomRank: 1)
!189 = !DILocation(line: 20, column: 33, scope: !77)
!190 = !DILocation(line: 20, column: 33, scope: !77, atomGroup: 14, atomRank: 2)
!191 = !DILocation(line: 20, column: 33, scope: !77, atomGroup: 14, atomRank: 1)
!192 = distinct !{!192, !193, !194, !195}
!193 = !DILocation(line: 20, column: 9, scope: !74)
!194 = !DILocation(line: 25, column: 9, scope: !74)
!195 = !{!"llvm.loop.mustprogress"}
!196 = !DILocation(line: 26, column: 9, scope: !71)
!197 = !DILocation(line: 27, column: 5, scope: !72)
!198 = !DILocation(line: 27, column: 5, scope: !71, atomGroup: 17, atomRank: 1)
!199 = !DILocation(line: 15, column: 29, scope: !72)
!200 = !DILocation(line: 15, column: 29, scope: !72, atomGroup: 16, atomRank: 2)
!201 = !DILocation(line: 15, column: 29, scope: !72, atomGroup: 16, atomRank: 1)
!202 = distinct !{!202, !203, !204, !195}
!203 = !DILocation(line: 15, column: 5, scope: !69)
!204 = !DILocation(line: 27, column: 5, scope: !69)
!205 = !DILocation(line: 28, column: 5, scope: !62)
!206 = !DILocation(line: 28, column: 9, scope: !62)
!207 = !DILocation(line: 28, column: 9, scope: !62, atomGroup: 18, atomRank: 1)
!208 = !DILocation(line: 29, column: 10, scope: !83)
!209 = !DILocation(line: 29, column: 14, scope: !83)
!210 = !DILocation(line: 29, column: 14, scope: !83, atomGroup: 19, atomRank: 1)
!211 = !DILocation(line: 29, column: 21, scope: !86)
!212 = !DILocation(line: 29, column: 25, scope: !86)
!213 = !DILocation(line: 29, column: 23, scope: !86, atomGroup: 20, atomRank: 1)
!214 = !DILocation(line: 29, column: 5, scope: !83, atomGroup: 21, atomRank: 1)
!215 = !DILocation(line: 29, column: 5, scope: !86)
!216 = !DILocation(line: 30, column: 9, scope: !85)
!217 = !DILocation(line: 30, column: 15, scope: !85)
!218 = !DILocation(line: 30, column: 25, scope: !85)
!219 = !DILocation(line: 30, column: 19, scope: !85)
!220 = !DILocation(line: 30, column: 19, scope: !85, atomGroup: 22, atomRank: 2)
!221 = !{!222, !222, i64 0}
!222 = !{!"float", !60, i64 0}
!223 = !DILocation(line: 30, column: 15, scope: !85, atomGroup: 22, atomRank: 1)
!224 = !DILocation(line: 31, column: 75, scope: !85)
!225 = !DILocation(line: 31, column: 84, scope: !85)
!226 = !DILocation(line: 31, column: 78, scope: !85)
!227 = !DILocation(line: 31, column: 87, scope: !85)
!228 = !DILocation(line: 31, column: 99, scope: !85)
!229 = !DILocation(line: 31, column: 93, scope: !85)
!230 = !DILocation(line: 31, column: 102, scope: !85)
!231 = !DILocation(line: 32, column: 25, scope: !85)
!232 = !DILocation(line: 32, column: 16, scope: !85)
!233 = !DILocation(line: 32, column: 28, scope: !85)
!234 = !DILocation(line: 32, column: 43, scope: !85)
!235 = !DILocation(line: 32, column: 34, scope: !85)
!236 = !DILocation(line: 32, column: 46, scope: !85)
!237 = !DILocation(line: 32, column: 60, scope: !85)
!238 = !DILocation(line: 32, column: 52, scope: !85)
!239 = !DILocation(line: 32, column: 63, scope: !85)
!240 = !DILocation(line: 32, column: 83, scope: !85)
!241 = !DILocation(line: 32, column: 77, scope: !85)
!242 = !DILocation(line: 32, column: 69, scope: !85)
!243 = !DILocation(line: 32, column: 111, scope: !85)
!244 = !DILocation(line: 32, column: 95, scope: !85)
!245 = !DILocation(line: 32, column: 87, scope: !85)
!246 = !DILocation(line: 31, column: 9, scope: !85)
!247 = !DILocation(line: 33, column: 14, scope: !88)
!248 = !DILocation(line: 33, column: 18, scope: !88)
!249 = !DILocation(line: 33, column: 18, scope: !88, atomGroup: 23, atomRank: 1)
!250 = !DILocation(line: 33, column: 25, scope: !251)
!251 = distinct !DILexicalBlock(scope: !88, file: !3, line: 33, column: 9)
!252 = !DILocation(line: 33, column: 29, scope: !251)
!253 = !DILocation(line: 33, column: 27, scope: !251, atomGroup: 24, atomRank: 1)
!254 = !DILocation(line: 33, column: 9, scope: !88, atomGroup: 25, atomRank: 1)
!255 = !DILocation(line: 33, column: 9, scope: !251)
!256 = !DILocation(line: 33, column: 55, scope: !251)
!257 = !DILocation(line: 33, column: 65, scope: !251)
!258 = !DILocation(line: 33, column: 59, scope: !251)
!259 = !DILocation(line: 33, column: 57, scope: !251)
!260 = !DILocation(line: 33, column: 69, scope: !251)
!261 = !DILocation(line: 33, column: 80, scope: !251)
!262 = !DILocation(line: 33, column: 74, scope: !251)
!263 = !DILocation(line: 33, column: 71, scope: !251)
!264 = !DILocation(line: 33, column: 98, scope: !251)
!265 = !DILocation(line: 33, column: 107, scope: !251)
!266 = !DILocation(line: 33, column: 101, scope: !251)
!267 = !DILocation(line: 33, column: 92, scope: !251)
!268 = !DILocation(line: 33, column: 84, scope: !251)
!269 = !DILocation(line: 33, column: 37, scope: !251)
!270 = !DILocation(line: 33, column: 37, scope: !251, atomGroup: 27, atomRank: 1)
!271 = !DILocation(line: 33, column: 33, scope: !251)
!272 = !DILocation(line: 33, column: 33, scope: !251, atomGroup: 26, atomRank: 2)
!273 = !DILocation(line: 33, column: 33, scope: !251, atomGroup: 26, atomRank: 1)
!274 = distinct !{!274, !275, !276, !195}
!275 = !DILocation(line: 33, column: 9, scope: !88)
!276 = !DILocation(line: 33, column: 110, scope: !88)
!277 = !DILocation(line: 34, column: 9, scope: !85)
!278 = !DILocation(line: 35, column: 5, scope: !86)
!279 = !DILocation(line: 35, column: 5, scope: !85, atomGroup: 29, atomRank: 1)
!280 = !DILocation(line: 29, column: 29, scope: !86)
!281 = !DILocation(line: 29, column: 29, scope: !86, atomGroup: 28, atomRank: 2)
!282 = !DILocation(line: 29, column: 29, scope: !86, atomGroup: 28, atomRank: 1)
!283 = distinct !{!283, !284, !285, !195}
!284 = !DILocation(line: 29, column: 5, scope: !83)
!285 = !DILocation(line: 35, column: 5, scope: !83)
!286 = !DILocation(line: 36, column: 5, scope: !62, atomGroup: 30, atomRank: 1)
!287 = !DILocation(line: 37, column: 1, scope: !62)
!288 = !DILocation(line: 37, column: 1, scope: !62, atomGroup: 31, atomRank: 2)
!289 = !DILocation(line: 37, column: 1, scope: !62, atomGroup: 31, atomRank: 1)
!290 = !DISubprogram(name: "printf", scope: !291, file: !291, line: 370, type: !292, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!291 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!292 = !DISubroutineType(types: !293)
!293 = !{!65, !294, null}
!294 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !295)
!295 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !296, size: 64)
!296 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !10)
!297 = distinct !DISubprogram(name: "pick", scope: !3, file: !3, line: 9, type: !298, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !300, keyInstructions: true)
!298 = !DISubroutineType(types: !299)
!299 = !{!5, !5, !5}
!300 = !{!301, !302}
!301 = !DILocalVariable(name: "a", arg: 1, scope: !297, file: !3, line: 9, type: !5)
!302 = !DILocalVariable(name: "b", arg: 2, scope: !297, file: !3, line: 9, type: !5)
!303 = !DILocation(line: 9, column: 27, scope: !297)
!304 = !DILocation(line: 9, column: 37, scope: !297)
!305 = !DILocation(line: 9, column: 49, scope: !297)
!306 = !DILocation(line: 9, column: 53, scope: !297)
!307 = !DILocation(line: 9, column: 51, scope: !297, atomGroup: 2, atomRank: 2)
!308 = !DILocation(line: 9, column: 49, scope: !297, atomGroup: 2, atomRank: 1)
!309 = !DILocation(line: 9, column: 57, scope: !297)
!310 = !DILocation(line: 9, column: 61, scope: !297)
!311 = !DILocation(line: 9, column: 49, scope: !297, atomGroup: 1, atomRank: 2)
!312 = !DILocation(line: 9, column: 42, scope: !297, atomGroup: 1, atomRank: 1)
!313 = distinct !DISubprogram(name: "pick2", scope: !3, file: !3, line: 10, type: !298, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !314, keyInstructions: true)
!314 = !{!315, !316}
!315 = !DILocalVariable(name: "a", arg: 1, scope: !313, file: !3, line: 10, type: !5)
!316 = !DILocalVariable(name: "b", arg: 2, scope: !313, file: !3, line: 10, type: !5)
!317 = !DILocation(line: 10, column: 28, scope: !313)
!318 = !DILocation(line: 10, column: 38, scope: !313)
!319 = !DILocation(line: 10, column: 50, scope: !313)
!320 = !DILocation(line: 10, column: 55, scope: !313)
!321 = !DILocation(line: 10, column: 52, scope: !313, atomGroup: 2, atomRank: 2)
!322 = !DILocation(line: 10, column: 50, scope: !313, atomGroup: 2, atomRank: 1)
!323 = !DILocation(line: 10, column: 59, scope: !313)
!324 = !DILocation(line: 10, column: 61, scope: !313)
!325 = !DILocation(line: 10, column: 69, scope: !313)
!326 = !DILocation(line: 10, column: 71, scope: !313)
!327 = !DILocation(line: 10, column: 50, scope: !313, atomGroup: 1, atomRank: 2)
!328 = !DILocation(line: 10, column: 43, scope: !313, atomGroup: 1, atomRank: 1)
!329 = distinct !DISubprogram(name: "pickf", scope: !3, file: !3, line: 11, type: !330, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !332, keyInstructions: true)
!330 = !DISubroutineType(types: !331)
!331 = !{!44, !44, !44}
!332 = !{!333, !334}
!333 = !DILocalVariable(name: "a", arg: 1, scope: !329, file: !3, line: 11, type: !44)
!334 = !DILocalVariable(name: "b", arg: 2, scope: !329, file: !3, line: 11, type: !44)
!335 = !DILocation(line: 11, column: 26, scope: !329)
!336 = !DILocation(line: 11, column: 35, scope: !329)
!337 = !DILocation(line: 11, column: 47, scope: !329)
!338 = !DILocation(line: 11, column: 52, scope: !329)
!339 = !DILocation(line: 11, column: 49, scope: !329, atomGroup: 2, atomRank: 2)
!340 = !DILocation(line: 11, column: 47, scope: !329, atomGroup: 2, atomRank: 1)
!341 = !DILocation(line: 11, column: 56, scope: !329)
!342 = !DILocation(line: 11, column: 61, scope: !329)
!343 = !DILocation(line: 11, column: 60, scope: !329)
!344 = !DILocation(line: 11, column: 47, scope: !329, atomGroup: 1, atomRank: 2)
!345 = !DILocation(line: 11, column: 40, scope: !329, atomGroup: 1, atomRank: 1)
