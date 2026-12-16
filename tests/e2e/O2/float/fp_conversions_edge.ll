; @source: tests/e2e/src/float/fp_conversions_edge.c
; @llc: -O2
; @generated: clang -O2 -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/fp_conversions_edge.c'
source_filename = "tests/e2e/src/float/fp_conversions_edge.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [19 x i8] c"u64 %llu -> %a %a\0A\00", align 1
@u64s = internal global [9 x i64] [i64 0, i64 1, i64 9223372036854775807, i64 -9223372036854775808, i64 -9223372036854775807, i64 -9223372036854773759, i64 -2048, i64 -1, i64 12345678901234567], align 16
@.str.1 = private unnamed_addr constant [19 x i8] c"s64 %lld -> %a %a\0A\00", align 1
@s64s = internal global [6 x i64] [i64 0, i64 -1, i64 1, i64 -9007199254740993, i64 9007199254740993, i64 -9223372036854775808], align 16
@.str.2 = private unnamed_addr constant [17 x i8] c"u32 %u -> %a %a\0A\00", align 1
@u32s = internal global [7 x i32] [i32 0, i32 1, i32 2147483647, i32 -2147483648, i32 -2147483647, i32 -1, i32 16777217], align 16
@ds = internal global [12 x double] [double 0.000000e+00, double 5.000000e-01, double 1.500000e+00, double -1.500000e+00, double 2.500000e+00, double 1.000000e+09, double f0x41EFFFFFFFE00000, double f0x43DFFFFFFFFFFFFF, double f0x43E0000000000000, double f0x43EFFFFFFFFFFFFF, double 1.000000e-300, double f0x400FFFFFFFDDA3E8], align 16
@.str.3 = private unnamed_addr constant [10 x i8] c"d %a f %a\00", align 1
@.str.4 = private unnamed_addr constant [10 x i8] c" u64 %llu\00", align 1
@.str.5 = private unnamed_addr constant [10 x i8] c" s64 %lld\00", align 1
@.str.6 = private unnamed_addr constant [8 x i8] c" u32 %u\00", align 1
@.str.7 = private unnamed_addr constant [8 x i8] c" s32 %d\00", align 1
@.str.8 = private unnamed_addr constant [7 x i8] c" u8 %u\00", align 1
@.str.9 = private unnamed_addr constant [8 x i8] c" s16 %d\00", align 1
@.str.10 = private unnamed_addr constant [11 x i8] c" fu64 %llu\00", align 1
@.str.12 = private unnamed_addr constant [20 x i8] c"narrow %a %a %a %a\0A\00", align 1

; Function Attrs: nofree nounwind uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = load volatile i64, ptr @u64s, align 16, !tbaa !9
  %2 = load volatile i64, ptr @u64s, align 16, !tbaa !9
  %3 = uitofp i64 %2 to double
  %4 = load volatile i64, ptr @u64s, align 16, !tbaa !9
  %5 = uitofp i64 %4 to float
  %6 = fpext float %5 to double
  %7 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %1, double noundef %3, double noundef %6)
  %8 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 8), align 8, !tbaa !9
  %9 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 8), align 8, !tbaa !9
  %10 = uitofp i64 %9 to double
  %11 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 8), align 8, !tbaa !9
  %12 = uitofp i64 %11 to float
  %13 = fpext float %12 to double
  %14 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %8, double noundef %10, double noundef %13)
  %15 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 16), align 16, !tbaa !9
  %16 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 16), align 16, !tbaa !9
  %17 = uitofp i64 %16 to double
  %18 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 16), align 16, !tbaa !9
  %19 = uitofp i64 %18 to float
  %20 = fpext float %19 to double
  %21 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %15, double noundef %17, double noundef %20)
  %22 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 24), align 8, !tbaa !9
  %23 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 24), align 8, !tbaa !9
  %24 = uitofp i64 %23 to double
  %25 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 24), align 8, !tbaa !9
  %26 = uitofp i64 %25 to float
  %27 = fpext float %26 to double
  %28 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %22, double noundef %24, double noundef %27)
  %29 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 32), align 16, !tbaa !9
  %30 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 32), align 16, !tbaa !9
  %31 = uitofp i64 %30 to double
  %32 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 32), align 16, !tbaa !9
  %33 = uitofp i64 %32 to float
  %34 = fpext float %33 to double
  %35 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %29, double noundef %31, double noundef %34)
  %36 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 40), align 8, !tbaa !9
  %37 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 40), align 8, !tbaa !9
  %38 = uitofp i64 %37 to double
  %39 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 40), align 8, !tbaa !9
  %40 = uitofp i64 %39 to float
  %41 = fpext float %40 to double
  %42 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %36, double noundef %38, double noundef %41)
  %43 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 48), align 16, !tbaa !9
  %44 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 48), align 16, !tbaa !9
  %45 = uitofp i64 %44 to double
  %46 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 48), align 16, !tbaa !9
  %47 = uitofp i64 %46 to float
  %48 = fpext float %47 to double
  %49 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %43, double noundef %45, double noundef %48)
  %50 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 56), align 8, !tbaa !9
  %51 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 56), align 8, !tbaa !9
  %52 = uitofp i64 %51 to double
  %53 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 56), align 8, !tbaa !9
  %54 = uitofp i64 %53 to float
  %55 = fpext float %54 to double
  %56 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %50, double noundef %52, double noundef %55)
  %57 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 64), align 16, !tbaa !9
  %58 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 64), align 16, !tbaa !9
  %59 = uitofp i64 %58 to double
  %60 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @u64s, i64 64), align 16, !tbaa !9
  %61 = uitofp i64 %60 to float
  %62 = fpext float %61 to double
  %63 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i64 noundef %57, double noundef %59, double noundef %62)
  %64 = load volatile i64, ptr @s64s, align 16, !tbaa !9
  %65 = load volatile i64, ptr @s64s, align 16, !tbaa !9
  %66 = sitofp i64 %65 to double
  %67 = load volatile i64, ptr @s64s, align 16, !tbaa !9
  %68 = sitofp i64 %67 to float
  %69 = fpext float %68 to double
  %70 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i64 noundef %64, double noundef %66, double noundef %69)
  %71 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 8), align 8, !tbaa !9
  %72 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 8), align 8, !tbaa !9
  %73 = sitofp i64 %72 to double
  %74 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 8), align 8, !tbaa !9
  %75 = sitofp i64 %74 to float
  %76 = fpext float %75 to double
  %77 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i64 noundef %71, double noundef %73, double noundef %76)
  %78 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 16), align 16, !tbaa !9
  %79 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 16), align 16, !tbaa !9
  %80 = sitofp i64 %79 to double
  %81 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 16), align 16, !tbaa !9
  %82 = sitofp i64 %81 to float
  %83 = fpext float %82 to double
  %84 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i64 noundef %78, double noundef %80, double noundef %83)
  %85 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 24), align 8, !tbaa !9
  %86 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 24), align 8, !tbaa !9
  %87 = sitofp i64 %86 to double
  %88 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 24), align 8, !tbaa !9
  %89 = sitofp i64 %88 to float
  %90 = fpext float %89 to double
  %91 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i64 noundef %85, double noundef %87, double noundef %90)
  %92 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 32), align 16, !tbaa !9
  %93 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 32), align 16, !tbaa !9
  %94 = sitofp i64 %93 to double
  %95 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 32), align 16, !tbaa !9
  %96 = sitofp i64 %95 to float
  %97 = fpext float %96 to double
  %98 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i64 noundef %92, double noundef %94, double noundef %97)
  %99 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 40), align 8, !tbaa !9
  %100 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 40), align 8, !tbaa !9
  %101 = sitofp i64 %100 to double
  %102 = load volatile i64, ptr getelementptr inbounds nuw (i8, ptr @s64s, i64 40), align 8, !tbaa !9
  %103 = sitofp i64 %102 to float
  %104 = fpext float %103 to double
  %105 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i64 noundef %99, double noundef %101, double noundef %104)
  %106 = load volatile i32, ptr @u32s, align 16, !tbaa !11
  %107 = load volatile i32, ptr @u32s, align 16, !tbaa !11
  %108 = uitofp i32 %107 to double
  %109 = load volatile i32, ptr @u32s, align 16, !tbaa !11
  %110 = uitofp i32 %109 to float
  %111 = fpext float %110 to double
  %112 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef %106, double noundef %108, double noundef %111)
  %113 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 4), align 4, !tbaa !11
  %114 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 4), align 4, !tbaa !11
  %115 = uitofp i32 %114 to double
  %116 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 4), align 4, !tbaa !11
  %117 = uitofp i32 %116 to float
  %118 = fpext float %117 to double
  %119 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef %113, double noundef %115, double noundef %118)
  %120 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 8), align 8, !tbaa !11
  %121 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 8), align 8, !tbaa !11
  %122 = uitofp i32 %121 to double
  %123 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 8), align 8, !tbaa !11
  %124 = uitofp i32 %123 to float
  %125 = fpext float %124 to double
  %126 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef %120, double noundef %122, double noundef %125)
  %127 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 12), align 4, !tbaa !11
  %128 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 12), align 4, !tbaa !11
  %129 = uitofp i32 %128 to double
  %130 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 12), align 4, !tbaa !11
  %131 = uitofp i32 %130 to float
  %132 = fpext float %131 to double
  %133 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef %127, double noundef %129, double noundef %132)
  %134 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 16), align 16, !tbaa !11
  %135 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 16), align 16, !tbaa !11
  %136 = uitofp i32 %135 to double
  %137 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 16), align 16, !tbaa !11
  %138 = uitofp i32 %137 to float
  %139 = fpext float %138 to double
  %140 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef %134, double noundef %136, double noundef %139)
  %141 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 20), align 4, !tbaa !11
  %142 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 20), align 4, !tbaa !11
  %143 = uitofp i32 %142 to double
  %144 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 20), align 4, !tbaa !11
  %145 = uitofp i32 %144 to float
  %146 = fpext float %145 to double
  %147 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef %141, double noundef %143, double noundef %146)
  %148 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 24), align 8, !tbaa !11
  %149 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 24), align 8, !tbaa !11
  %150 = uitofp i32 %149 to double
  %151 = load volatile i32, ptr getelementptr inbounds nuw (i8, ptr @u32s, i64 24), align 8, !tbaa !11
  %152 = uitofp i32 %151 to float
  %153 = fpext float %152 to double
  %154 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef %148, double noundef %150, double noundef %153)
  br label %155

155:                                              ; preds = %0, %209
  %156 = phi i64 [ 0, %0 ], [ %211, %209 ]
  %157 = getelementptr inbounds nuw [8 x i8], ptr @ds, i64 %156
  %158 = load volatile double, ptr %157, align 8, !tbaa !12
  %159 = fptrunc double %158 to float
  %160 = fpext float %159 to double
  %161 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, double noundef %158, double noundef %160)
  %162 = fcmp oge double %158, 0.000000e+00
  %163 = fcmp olt double %158, f0x43F0000000000000
  %164 = and i1 %162, %163
  br i1 %164, label %165, label %168

165:                                              ; preds = %155
  %166 = fptoui double %158 to i64
  %167 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.4, i64 noundef %166)
  br label %168

168:                                              ; preds = %165, %155
  %169 = tail call double @llvm.fabs.f64(double %158)
  %170 = fcmp olt double %169, f0x43E0000000000000
  br i1 %170, label %171, label %174

171:                                              ; preds = %168
  %172 = fptosi double %158 to i64
  %173 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i64 noundef %172)
  br label %174

174:                                              ; preds = %171, %168
  %175 = fcmp olt double %158, f0x41F0000000000000
  %176 = and i1 %162, %175
  br i1 %176, label %177, label %180

177:                                              ; preds = %174
  %178 = fptoui double %158 to i32
  %179 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, i32 noundef %178)
  br label %180

180:                                              ; preds = %177, %174
  %181 = fcmp ogt double %158, f0xC1E0000000200000
  %182 = fcmp olt double %158, f0x41E0000000000000
  %183 = and i1 %181, %182
  br i1 %183, label %184, label %187

184:                                              ; preds = %180
  %185 = fptosi double %158 to i32
  %186 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, i32 noundef %185)
  br label %187

187:                                              ; preds = %184, %180
  %188 = fcmp olt double %158, 2.560000e+02
  %189 = and i1 %162, %188
  br i1 %189, label %190, label %194

190:                                              ; preds = %187
  %191 = fptoui double %158 to i8
  %192 = zext i8 %191 to i32
  %193 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.8, i32 noundef %192)
  br label %194

194:                                              ; preds = %190, %187
  %195 = fcmp ogt double %158, -3.276900e+04
  %196 = fcmp olt double %158, 3.276800e+04
  %197 = and i1 %195, %196
  br i1 %197, label %198, label %202

198:                                              ; preds = %194
  %199 = fptosi double %158 to i16
  %200 = sext i16 %199 to i32
  %201 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.9, i32 noundef %200)
  br label %202

202:                                              ; preds = %198, %194
  %203 = fcmp oge double %158, f0xB690000000000000
  %204 = fcmp olt double %158, f0x43EFFFFFF0000000
  %205 = and i1 %203, %204
  br i1 %205, label %206, label %209

206:                                              ; preds = %202
  %207 = fptoui float %159 to i64
  %208 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.10, i64 noundef %207)
  br label %209

209:                                              ; preds = %206, %202
  %210 = tail call i32 @putchar(i32 10)
  %211 = add nuw nsw i64 %156, 1
  %212 = icmp eq i64 %211, 12
  br i1 %212, label %213, label %155, !llvm.loop !14

213:                                              ; preds = %209
  %214 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, double noundef -1.200000e+02, double noundef 4.600000e+01, double noundef -3.000000e+04, double noundef 5.536000e+03)
  %215 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, double noundef -8.000000e+01, double noundef 1.160000e+02, double noundef -2.000000e+04, double noundef 2.553600e+04)
  %216 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, double noundef -4.000000e+01, double noundef 1.860000e+02, double noundef -1.000000e+04, double noundef 4.553600e+04)
  %217 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, double noundef 0.000000e+00, double noundef 0.000000e+00, double noundef 0.000000e+00, double noundef 0.000000e+00)
  %218 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, double noundef 4.000000e+01, double noundef 7.000000e+01, double noundef 1.000000e+04, double noundef 2.000000e+04)
  %219 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, double noundef 8.000000e+01, double noundef 1.400000e+02, double noundef 2.000000e+04, double noundef 4.000000e+04)
  %220 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, double noundef 1.200000e+02, double noundef 2.100000e+02, double noundef 3.000000e+04, double noundef 6.000000e+04)
  ret i32 0
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: nofree nounwind
declare noundef i32 @putchar(i32 noundef) local_unnamed_addr #3

attributes #0 = { nofree nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nofree nounwind }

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
!9 = !{!10, !10, i64 0}
!10 = !{!"long long", !7, i64 0}
!11 = !{!6, !6, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"double", !7, i64 0}
!14 = distinct !{!14, !15}
!15 = !{!"llvm.loop.mustprogress"}
