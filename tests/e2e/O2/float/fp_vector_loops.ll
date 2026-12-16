; @source: tests/e2e/src/float/fp_vector_loops.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/fp_vector_loops.c'
source_filename = "tests/e2e/src/float/fp_vector_loops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@u32 = internal unnamed_addr global [64 x i32] zeroinitializer, align 16
@u64 = internal unnamed_addr global [64 x i64] zeroinitializer, align 16
@s64 = internal unnamed_addr global [64 x i64] zeroinitializer, align 16
@d = internal unnamed_addr global [64 x double] zeroinitializer, align 16
@f = internal unnamed_addr global [64 x float] zeroinitializer, align 16
@e = internal unnamed_addr global [64 x double] zeroinitializer, align 16
@g = internal unnamed_addr global [64 x float] zeroinitializer, align 16
@.str = private unnamed_addr constant [28 x i8] c"%.17g %.17g %.9g %llu %lld\0A\00", align 1
@.str.1 = private unnamed_addr constant [21 x i8] c"%d %a %a %a %u %lld\0A\00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  br label %1

1:                                                ; preds = %1, %0
  %2 = phi i64 [ 0, %0 ], [ %21, %1 ]
  %3 = phi <2 x i64> [ <i64 0, i64 1>, %0 ], [ %22, %1 ]
  %4 = phi <2 x i32> [ <i32 0, i32 1>, %0 ], [ %23, %1 ]
  %5 = phi <2 x i32> [ <i32 0, i32 1>, %0 ], [ %24, %1 ]
  %6 = mul <2 x i32> %4, splat (i32 -1640531527)
  %7 = getelementptr inbounds nuw [4 x i8], ptr @u32, i64 %2
  store <2 x i32> %6, ptr %7, align 8, !tbaa !9
  %8 = mul <2 x i64> %3, splat (i64 -7046029254386353131)
  %9 = getelementptr inbounds nuw [8 x i8], ptr @u64, i64 %2
  store <2 x i64> %8, ptr %9, align 16, !tbaa !10
  %10 = mul <2 x i64> %3, splat (i64 1234567890123)
  %11 = add <2 x i64> %10, splat (i64 -39506172483936)
  %12 = getelementptr inbounds nuw [8 x i8], ptr @s64, i64 %2
  store <2 x i64> %11, ptr %12, align 16, !tbaa !10
  %13 = uitofp nneg <2 x i32> %4 to <2 x double>
  %14 = fadd nnan <2 x double> %13, splat (double -3.150000e+01)
  %15 = fmul nnan <2 x double> %14, splat (double 1.370000e+00)
  %16 = getelementptr inbounds nuw [8 x i8], ptr @d, i64 %2
  store <2 x double> %15, ptr %16, align 16, !tbaa !12
  %17 = add <2 x i32> %5, splat (i32 -20)
  %18 = sitofp <2 x i32> %17 to <2 x float>
  %19 = fmul nnan <2 x float> %18, splat (float 6.100000e-01)
  %20 = getelementptr inbounds nuw [4 x i8], ptr @f, i64 %2
  store <2 x float> %19, ptr %20, align 8, !tbaa !14
  %21 = add nuw i64 %2, 2
  %22 = add nuw nsw <2 x i64> %3, splat (i64 2)
  %23 = add <2 x i32> %4, splat (i32 2)
  %24 = add <2 x i32> %5, splat (i32 2)
  %25 = icmp eq i64 %21, 64
  br i1 %25, label %26, label %1, !llvm.loop !16

26:                                               ; preds = %1
  %27 = load <4 x i32>, ptr @u32, align 16, !tbaa !9
  %28 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 16), align 16, !tbaa !9
  %29 = uitofp <4 x i32> %27 to <4 x float>
  %30 = uitofp <4 x i32> %28 to <4 x float>
  %31 = load <4 x float>, ptr @f, align 16, !tbaa !14
  %32 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 16), align 16, !tbaa !14
  %33 = fadd <4 x float> %31, %29
  %34 = fadd <4 x float> %32, %30
  store <4 x float> %33, ptr @f, align 16, !tbaa !14
  store <4 x float> %34, ptr getelementptr inbounds nuw (i8, ptr @f, i64 16), align 16, !tbaa !14
  %35 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 32), align 16, !tbaa !9
  %36 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 48), align 16, !tbaa !9
  %37 = uitofp <4 x i32> %35 to <4 x float>
  %38 = uitofp <4 x i32> %36 to <4 x float>
  %39 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 32), align 16, !tbaa !14
  %40 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 48), align 16, !tbaa !14
  %41 = fadd <4 x float> %39, %37
  %42 = fadd <4 x float> %40, %38
  store <4 x float> %41, ptr getelementptr inbounds nuw (i8, ptr @f, i64 32), align 16, !tbaa !14
  store <4 x float> %42, ptr getelementptr inbounds nuw (i8, ptr @f, i64 48), align 16, !tbaa !14
  %43 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 64), align 16, !tbaa !9
  %44 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 80), align 16, !tbaa !9
  %45 = uitofp <4 x i32> %43 to <4 x float>
  %46 = uitofp <4 x i32> %44 to <4 x float>
  %47 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 64), align 16, !tbaa !14
  %48 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 80), align 16, !tbaa !14
  %49 = fadd <4 x float> %47, %45
  %50 = fadd <4 x float> %48, %46
  store <4 x float> %49, ptr getelementptr inbounds nuw (i8, ptr @f, i64 64), align 16, !tbaa !14
  store <4 x float> %50, ptr getelementptr inbounds nuw (i8, ptr @f, i64 80), align 16, !tbaa !14
  %51 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 96), align 16, !tbaa !9
  %52 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 112), align 16, !tbaa !9
  %53 = uitofp <4 x i32> %51 to <4 x float>
  %54 = uitofp <4 x i32> %52 to <4 x float>
  %55 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 96), align 16, !tbaa !14
  %56 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 112), align 16, !tbaa !14
  %57 = fadd <4 x float> %55, %53
  %58 = fadd <4 x float> %56, %54
  store <4 x float> %57, ptr getelementptr inbounds nuw (i8, ptr @f, i64 96), align 16, !tbaa !14
  store <4 x float> %58, ptr getelementptr inbounds nuw (i8, ptr @f, i64 112), align 16, !tbaa !14
  %59 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 128), align 16, !tbaa !9
  %60 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 144), align 16, !tbaa !9
  %61 = uitofp <4 x i32> %59 to <4 x float>
  %62 = uitofp <4 x i32> %60 to <4 x float>
  %63 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 128), align 16, !tbaa !14
  %64 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 144), align 16, !tbaa !14
  %65 = fadd <4 x float> %63, %61
  %66 = fadd <4 x float> %64, %62
  store <4 x float> %65, ptr getelementptr inbounds nuw (i8, ptr @f, i64 128), align 16, !tbaa !14
  store <4 x float> %66, ptr getelementptr inbounds nuw (i8, ptr @f, i64 144), align 16, !tbaa !14
  %67 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 160), align 16, !tbaa !9
  %68 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 176), align 16, !tbaa !9
  %69 = uitofp <4 x i32> %67 to <4 x float>
  %70 = uitofp <4 x i32> %68 to <4 x float>
  %71 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 160), align 16, !tbaa !14
  %72 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 176), align 16, !tbaa !14
  %73 = fadd <4 x float> %71, %69
  %74 = fadd <4 x float> %72, %70
  store <4 x float> %73, ptr getelementptr inbounds nuw (i8, ptr @f, i64 160), align 16, !tbaa !14
  store <4 x float> %74, ptr getelementptr inbounds nuw (i8, ptr @f, i64 176), align 16, !tbaa !14
  %75 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 192), align 16, !tbaa !9
  %76 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 208), align 16, !tbaa !9
  %77 = uitofp <4 x i32> %75 to <4 x float>
  %78 = uitofp <4 x i32> %76 to <4 x float>
  %79 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 192), align 16, !tbaa !14
  %80 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 208), align 16, !tbaa !14
  %81 = fadd <4 x float> %79, %77
  %82 = fadd <4 x float> %80, %78
  store <4 x float> %81, ptr getelementptr inbounds nuw (i8, ptr @f, i64 192), align 16, !tbaa !14
  store <4 x float> %82, ptr getelementptr inbounds nuw (i8, ptr @f, i64 208), align 16, !tbaa !14
  %83 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 224), align 16, !tbaa !9
  %84 = load <4 x i32>, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 240), align 16, !tbaa !9
  %85 = uitofp <4 x i32> %83 to <4 x float>
  %86 = uitofp <4 x i32> %84 to <4 x float>
  %87 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 224), align 16, !tbaa !14
  %88 = load <4 x float>, ptr getelementptr inbounds nuw (i8, ptr @f, i64 240), align 16, !tbaa !14
  %89 = fadd <4 x float> %87, %85
  %90 = fadd <4 x float> %88, %86
  store <4 x float> %89, ptr getelementptr inbounds nuw (i8, ptr @f, i64 224), align 16, !tbaa !14
  store <4 x float> %90, ptr getelementptr inbounds nuw (i8, ptr @f, i64 240), align 16, !tbaa !14
  br label %91

91:                                               ; preds = %91, %26
  %92 = phi i64 [ 0, %26 ], [ %110, %91 ]
  %93 = getelementptr inbounds nuw [8 x i8], ptr @u64, i64 %92
  %94 = load <2 x i64>, ptr %93, align 16, !tbaa !10
  %95 = uitofp <2 x i64> %94 to <2 x double>
  %96 = getelementptr inbounds nuw [8 x i8], ptr @s64, i64 %92
  %97 = load <2 x i64>, ptr %96, align 16, !tbaa !10
  %98 = sitofp <2 x i64> %97 to <2 x double>
  %99 = fadd <2 x double> %95, %98
  %100 = getelementptr inbounds nuw [8 x i8], ptr @e, i64 %92
  store <2 x double> %99, ptr %100, align 16, !tbaa !12
  %101 = or disjoint i64 %92, 2
  %102 = getelementptr inbounds nuw [8 x i8], ptr @u64, i64 %101
  %103 = load <2 x i64>, ptr %102, align 16, !tbaa !10
  %104 = uitofp <2 x i64> %103 to <2 x double>
  %105 = getelementptr inbounds nuw [8 x i8], ptr @s64, i64 %101
  %106 = load <2 x i64>, ptr %105, align 16, !tbaa !10
  %107 = sitofp <2 x i64> %106 to <2 x double>
  %108 = fadd <2 x double> %104, %107
  %109 = getelementptr inbounds nuw [8 x i8], ptr @e, i64 %101
  store <2 x double> %108, ptr %109, align 16, !tbaa !12
  %110 = add nuw nsw i64 %92, 4
  %111 = icmp eq i64 %110, 64
  br i1 %111, label %112, label %91, !llvm.loop !20

112:                                              ; preds = %91, %112
  %113 = phi i64 [ %125, %112 ], [ 0, %91 ]
  %114 = getelementptr inbounds nuw [8 x i8], ptr @d, i64 %113
  %115 = load double, ptr %114, align 16, !tbaa !12
  %116 = fptosi double %115 to i64
  %117 = mul nsw i64 %116, 3
  %118 = getelementptr inbounds nuw [8 x i8], ptr @s64, i64 %113
  store i64 %117, ptr %118, align 16, !tbaa !10
  %119 = or disjoint i64 %113, 1
  %120 = getelementptr inbounds nuw [8 x i8], ptr @d, i64 %119
  %121 = load double, ptr %120, align 8, !tbaa !12
  %122 = fptosi double %121 to i64
  %123 = mul nsw i64 %122, 3
  %124 = getelementptr inbounds nuw [8 x i8], ptr @s64, i64 %119
  store i64 %123, ptr %124, align 8, !tbaa !10
  %125 = add nuw nsw i64 %113, 2
  %126 = icmp eq i64 %125, 64
  br i1 %126, label %127, label %112, !llvm.loop !21

127:                                              ; preds = %112, %127
  %128 = phi i64 [ %141, %127 ], [ 0, %112 ]
  %129 = getelementptr inbounds nuw [8 x i8], ptr @d, i64 %128
  %130 = getelementptr inbounds nuw i8, ptr %129, i64 16
  %131 = load <2 x double>, ptr %129, align 16, !tbaa !12
  %132 = load <2 x double>, ptr %130, align 16, !tbaa !12
  %133 = tail call <2 x double> @llvm.fabs.v2f64(<2 x double> %131)
  %134 = tail call <2 x double> @llvm.fabs.v2f64(<2 x double> %132)
  %135 = fmul <2 x double> %133, splat (double 1.000000e+03)
  %136 = fmul <2 x double> %134, splat (double 1.000000e+03)
  %137 = fptoui <2 x double> %135 to <2 x i32>
  %138 = fptoui <2 x double> %136 to <2 x i32>
  %139 = getelementptr inbounds nuw [4 x i8], ptr @u32, i64 %128
  %140 = getelementptr inbounds nuw i8, ptr %139, i64 8
  store <2 x i32> %137, ptr %139, align 16, !tbaa !9
  store <2 x i32> %138, ptr %140, align 8, !tbaa !9
  %141 = add nuw i64 %128, 4
  %142 = icmp eq i64 %141, 64
  br i1 %142, label %143, label %127, !llvm.loop !22

143:                                              ; preds = %127, %143
  %144 = phi i64 [ %153, %143 ], [ 0, %127 ]
  %145 = getelementptr inbounds nuw [4 x i8], ptr @f, i64 %144
  %146 = load <4 x float>, ptr %145, align 16, !tbaa !14
  %147 = fmul <4 x float> %146, splat (float 1.000000e-03)
  %148 = tail call <4 x float> @llvm.floor.v4f32(<4 x float> %147)
  %149 = tail call <4 x float> @llvm.fabs.v4f32(<4 x float> %146)
  %150 = tail call <4 x float> @llvm.sqrt.v4f32(<4 x float> %149)
  %151 = fadd <4 x float> %148, %150
  %152 = getelementptr inbounds nuw [4 x i8], ptr @g, i64 %144
  store <4 x float> %151, ptr %152, align 16, !tbaa !14
  %153 = add nuw i64 %144, 4
  %154 = icmp eq i64 %153, 64
  br i1 %154, label %155, label %143, !llvm.loop !23

155:                                              ; preds = %143, %155
  %156 = phi i64 [ %167, %155 ], [ 0, %143 ]
  %157 = getelementptr inbounds nuw [8 x i8], ptr @d, i64 %156
  %158 = load <2 x double>, ptr %157, align 16, !tbaa !12
  %159 = fmul <2 x double> %158, splat (double 2.500000e+00)
  %160 = tail call <2 x double> @llvm.floor.v2f64(<2 x double> %159)
  %161 = fneg <2 x double> %158
  %162 = tail call <2 x double> @llvm.copysign.v2f64(<2 x double> %160, <2 x double> %161)
  %163 = getelementptr inbounds nuw [8 x i8], ptr @e, i64 %156
  %164 = load <2 x double>, ptr %163, align 16, !tbaa !12
  %165 = fmul <2 x double> %158, %164
  %166 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %165, <2 x double> splat (double f0x3BC79CA10C924223), <2 x double> %162)
  store <2 x double> %166, ptr %157, align 16, !tbaa !12
  %167 = add nuw i64 %156, 2
  %168 = icmp eq i64 %167, 64
  br i1 %168, label %169, label %155, !llvm.loop !24

169:                                              ; preds = %155, %189
  %170 = phi i64 [ %192, %189 ], [ 0, %155 ]
  %171 = getelementptr inbounds nuw [8 x i8], ptr @d, i64 %170
  %172 = load double, ptr %171, align 16, !tbaa !12
  %173 = fcmp ogt double %172, 1.000000e+00
  br i1 %173, label %178, label %174

174:                                              ; preds = %169
  %175 = fcmp olt double %172, -3.000000e+00
  br i1 %175, label %176, label %178

176:                                              ; preds = %174
  %177 = fneg double %172
  br label %178

178:                                              ; preds = %169, %176, %174
  %179 = phi double [ 5.000000e-01, %174 ], [ %177, %176 ], [ %172, %169 ]
  %180 = getelementptr inbounds nuw [8 x i8], ptr @e, i64 %170
  store double %179, ptr %180, align 16, !tbaa !12
  %181 = or disjoint i64 %170, 1
  %182 = getelementptr inbounds nuw [8 x i8], ptr @d, i64 %181
  %183 = load double, ptr %182, align 8, !tbaa !12
  %184 = fcmp ogt double %183, 1.000000e+00
  br i1 %184, label %189, label %185

185:                                              ; preds = %178
  %186 = fcmp olt double %183, -3.000000e+00
  br i1 %186, label %187, label %189

187:                                              ; preds = %185
  %188 = fneg double %183
  br label %189

189:                                              ; preds = %187, %185, %178
  %190 = phi double [ 5.000000e-01, %185 ], [ %188, %187 ], [ %183, %178 ]
  %191 = getelementptr inbounds nuw [8 x i8], ptr @e, i64 %181
  store double %190, ptr %191, align 8, !tbaa !12
  %192 = add nuw nsw i64 %170, 2
  %193 = icmp eq i64 %192, 64
  br i1 %193, label %266, label %169, !llvm.loop !25

194:                                              ; preds = %266
  %195 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, double noundef %275, double noundef %278, double noundef %282, i64 noundef %286, i64 noundef %289)
  %196 = load double, ptr @d, align 16, !tbaa !12
  %197 = load double, ptr @e, align 16, !tbaa !12
  %198 = load float, ptr @g, align 16, !tbaa !14
  %199 = fpext float %198 to double
  %200 = load i32, ptr @u32, align 16, !tbaa !9
  %201 = load i64, ptr @s64, align 16, !tbaa !10
  %202 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef 0, double noundef %196, double noundef %197, double noundef %199, i32 noundef %200, i64 noundef %201)
  %203 = load double, ptr getelementptr inbounds nuw (i8, ptr @d, i64 56), align 8, !tbaa !12
  %204 = load double, ptr getelementptr inbounds nuw (i8, ptr @e, i64 56), align 8, !tbaa !12
  %205 = load float, ptr getelementptr inbounds nuw (i8, ptr @g, i64 28), align 4, !tbaa !14
  %206 = fpext float %205 to double
  %207 = load i32, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 28), align 4, !tbaa !9
  %208 = load i64, ptr getelementptr inbounds nuw (i8, ptr @s64, i64 56), align 8, !tbaa !10
  %209 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef 7, double noundef %203, double noundef %204, double noundef %206, i32 noundef %207, i64 noundef %208)
  %210 = load double, ptr getelementptr inbounds nuw (i8, ptr @d, i64 112), align 16, !tbaa !12
  %211 = load double, ptr getelementptr inbounds nuw (i8, ptr @e, i64 112), align 16, !tbaa !12
  %212 = load float, ptr getelementptr inbounds nuw (i8, ptr @g, i64 56), align 8, !tbaa !14
  %213 = fpext float %212 to double
  %214 = load i32, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 56), align 8, !tbaa !9
  %215 = load i64, ptr getelementptr inbounds nuw (i8, ptr @s64, i64 112), align 16, !tbaa !10
  %216 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef 14, double noundef %210, double noundef %211, double noundef %213, i32 noundef %214, i64 noundef %215)
  %217 = load double, ptr getelementptr inbounds nuw (i8, ptr @d, i64 168), align 8, !tbaa !12
  %218 = load double, ptr getelementptr inbounds nuw (i8, ptr @e, i64 168), align 8, !tbaa !12
  %219 = load float, ptr getelementptr inbounds nuw (i8, ptr @g, i64 84), align 4, !tbaa !14
  %220 = fpext float %219 to double
  %221 = load i32, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 84), align 4, !tbaa !9
  %222 = load i64, ptr getelementptr inbounds nuw (i8, ptr @s64, i64 168), align 8, !tbaa !10
  %223 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef 21, double noundef %217, double noundef %218, double noundef %220, i32 noundef %221, i64 noundef %222)
  %224 = load double, ptr getelementptr inbounds nuw (i8, ptr @d, i64 224), align 16, !tbaa !12
  %225 = load double, ptr getelementptr inbounds nuw (i8, ptr @e, i64 224), align 16, !tbaa !12
  %226 = load float, ptr getelementptr inbounds nuw (i8, ptr @g, i64 112), align 16, !tbaa !14
  %227 = fpext float %226 to double
  %228 = load i32, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 112), align 16, !tbaa !9
  %229 = load i64, ptr getelementptr inbounds nuw (i8, ptr @s64, i64 224), align 16, !tbaa !10
  %230 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef 28, double noundef %224, double noundef %225, double noundef %227, i32 noundef %228, i64 noundef %229)
  %231 = load double, ptr getelementptr inbounds nuw (i8, ptr @d, i64 280), align 8, !tbaa !12
  %232 = load double, ptr getelementptr inbounds nuw (i8, ptr @e, i64 280), align 8, !tbaa !12
  %233 = load float, ptr getelementptr inbounds nuw (i8, ptr @g, i64 140), align 4, !tbaa !14
  %234 = fpext float %233 to double
  %235 = load i32, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 140), align 4, !tbaa !9
  %236 = load i64, ptr getelementptr inbounds nuw (i8, ptr @s64, i64 280), align 8, !tbaa !10
  %237 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef 35, double noundef %231, double noundef %232, double noundef %234, i32 noundef %235, i64 noundef %236)
  %238 = load double, ptr getelementptr inbounds nuw (i8, ptr @d, i64 336), align 16, !tbaa !12
  %239 = load double, ptr getelementptr inbounds nuw (i8, ptr @e, i64 336), align 16, !tbaa !12
  %240 = load float, ptr getelementptr inbounds nuw (i8, ptr @g, i64 168), align 8, !tbaa !14
  %241 = fpext float %240 to double
  %242 = load i32, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 168), align 8, !tbaa !9
  %243 = load i64, ptr getelementptr inbounds nuw (i8, ptr @s64, i64 336), align 16, !tbaa !10
  %244 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef 42, double noundef %238, double noundef %239, double noundef %241, i32 noundef %242, i64 noundef %243)
  %245 = load double, ptr getelementptr inbounds nuw (i8, ptr @d, i64 392), align 8, !tbaa !12
  %246 = load double, ptr getelementptr inbounds nuw (i8, ptr @e, i64 392), align 8, !tbaa !12
  %247 = load float, ptr getelementptr inbounds nuw (i8, ptr @g, i64 196), align 4, !tbaa !14
  %248 = fpext float %247 to double
  %249 = load i32, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 196), align 4, !tbaa !9
  %250 = load i64, ptr getelementptr inbounds nuw (i8, ptr @s64, i64 392), align 8, !tbaa !10
  %251 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef 49, double noundef %245, double noundef %246, double noundef %248, i32 noundef %249, i64 noundef %250)
  %252 = load double, ptr getelementptr inbounds nuw (i8, ptr @d, i64 448), align 16, !tbaa !12
  %253 = load double, ptr getelementptr inbounds nuw (i8, ptr @e, i64 448), align 16, !tbaa !12
  %254 = load float, ptr getelementptr inbounds nuw (i8, ptr @g, i64 224), align 16, !tbaa !14
  %255 = fpext float %254 to double
  %256 = load i32, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 224), align 16, !tbaa !9
  %257 = load i64, ptr getelementptr inbounds nuw (i8, ptr @s64, i64 448), align 16, !tbaa !10
  %258 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef 56, double noundef %252, double noundef %253, double noundef %255, i32 noundef %256, i64 noundef %257)
  %259 = load double, ptr getelementptr inbounds nuw (i8, ptr @d, i64 504), align 8, !tbaa !12
  %260 = load double, ptr getelementptr inbounds nuw (i8, ptr @e, i64 504), align 8, !tbaa !12
  %261 = load float, ptr getelementptr inbounds nuw (i8, ptr @g, i64 252), align 4, !tbaa !14
  %262 = fpext float %261 to double
  %263 = load i32, ptr getelementptr inbounds nuw (i8, ptr @u32, i64 252), align 4, !tbaa !9
  %264 = load i64, ptr getelementptr inbounds nuw (i8, ptr @s64, i64 504), align 8, !tbaa !10
  %265 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef 63, double noundef %259, double noundef %260, double noundef %262, i32 noundef %263, i64 noundef %264)
  ret i32 0

266:                                              ; preds = %189, %266
  %267 = phi i64 [ %290, %266 ], [ 0, %189 ]
  %268 = phi i64 [ %289, %266 ], [ 0, %189 ]
  %269 = phi i64 [ %286, %266 ], [ 0, %189 ]
  %270 = phi double [ %282, %266 ], [ 0.000000e+00, %189 ]
  %271 = phi double [ %278, %266 ], [ 0.000000e+00, %189 ]
  %272 = phi double [ %275, %266 ], [ 0.000000e+00, %189 ]
  %273 = getelementptr inbounds nuw [8 x i8], ptr @d, i64 %267
  %274 = load double, ptr %273, align 8, !tbaa !12
  %275 = fadd double %272, %274
  %276 = getelementptr inbounds nuw [8 x i8], ptr @e, i64 %267
  %277 = load double, ptr %276, align 8, !tbaa !12
  %278 = fadd double %271, %277
  %279 = getelementptr inbounds nuw [4 x i8], ptr @g, i64 %267
  %280 = load float, ptr %279, align 4, !tbaa !14
  %281 = fpext float %280 to double
  %282 = fadd double %270, %281
  %283 = getelementptr inbounds nuw [4 x i8], ptr @u32, i64 %267
  %284 = load i32, ptr %283, align 4, !tbaa !9
  %285 = zext i32 %284 to i64
  %286 = add i64 %269, %285
  %287 = getelementptr inbounds nuw [8 x i8], ptr @s64, i64 %267
  %288 = load i64, ptr %287, align 8, !tbaa !10
  %289 = add nsw i64 %288, %268
  %290 = add nuw nsw i64 %267, 1
  %291 = icmp eq i64 %290, 64
  br i1 %291, label %194, label %266, !llvm.loop !26
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.fabs.v2f64(<2 x double>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x float> @llvm.floor.v4f32(<4 x float>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x float> @llvm.fabs.v4f32(<4 x float>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.floor.v2f64(<2 x double>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.copysign.v2f64(<2 x double>, <2 x double>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.fmuladd.v2f64(<2 x double>, <2 x double>, <2 x double>) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <4 x float> @llvm.sqrt.v4f32(<4 x float>) #2

attributes #0 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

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
!16 = distinct !{!16, !17, !18, !19}
!17 = !{!"llvm.loop.mustprogress"}
!18 = !{!"llvm.loop.isvectorized", i32 1}
!19 = !{!"llvm.loop.unroll.runtime.disable"}
!20 = distinct !{!20, !17, !18, !19}
!21 = distinct !{!21, !17}
!22 = distinct !{!22, !17, !18, !19}
!23 = distinct !{!23, !17, !18, !19}
!24 = distinct !{!24, !17, !18, !19}
!25 = distinct !{!25, !17}
!26 = distinct !{!26, !17}
