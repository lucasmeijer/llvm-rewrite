; @source: tests/e2e/src/float/long_double_ops.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/long_double_ops.c'
source_filename = "tests/e2e/src/float/long_double_ops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@vals = internal global [10 x x86_fp80] [x86_fp80 0.000000e+00, x86_fp80 -0.000000e+00, x86_fp80 1.000000e+00, x86_fp80 -1.500000e+00, x86_fp80 f0x4000C90FDAA22168C233, x86_fp80 1.000000e+20, x86_fp80 f0xC03DFFFFFFFFFFFFFFF0, x86_fp80 f0x403EFFFFFFFFFFFFFFFF, x86_fp80 f0x3FFDAAAAAAAAAAAAAAAB, x86_fp80 1.000000e-4000], align 16
@.str = private unnamed_addr constant [12 x i8] c"sum %.21Lg\0A\00", align 1
@.str.1 = private unnamed_addr constant [33 x i8] c"%d: %.21Lg %.21Lg %.21Lg %.21Lg\0A\00", align 1
@.str.2 = private unnamed_addr constant [18 x i8] c"   d %.17g f %.9g\00", align 1
@.str.3 = private unnamed_addr constant [10 x i8] c" s64 %lld\00", align 1
@.str.4 = private unnamed_addr constant [10 x i8] c" u64 %llu\00", align 1
@.str.5 = private unnamed_addr constant [14 x i8] c" s32 %d u8 %u\00", align 1
@.str.6 = private unnamed_addr constant [8 x i8] c" u32 %u\00", align 1
@.str.7 = private unnamed_addr constant [39 x i8] c" fabs %.21Lg floor %.21Lg sqrt %.21Lg\0A\00", align 1
@.str.8 = private unnamed_addr constant [8 x i8] c"%d%d%d \00", align 1
@.str.9 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@__const.main.us = private unnamed_addr constant [4 x i64] [i64 0, i64 1, i64 -9223372036854775808, i64 -1], align 16
@.str.10 = private unnamed_addr constant [16 x i8] c"u64->ld %.21Lg\0A\00", align 1
@__const.main.ss = private unnamed_addr constant [4 x i64] [i64 0, i64 -1, i64 -9223372036854775808, i64 123456789012345], align 16
@.str.11 = private unnamed_addr constant [16 x i8] c"s64->ld %.21Lg\0A\00", align 1
@.str.12 = private unnamed_addr constant [21 x i8] c"i->ld %.21Lg %.21Lg\0A\00", align 1
@.str.13 = private unnamed_addr constant [25 x i8] c"ldexp %.21Lg pow %.21Lg\0A\00", align 1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca [10 x x86_fp80], align 16
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca x86_fp80, align 16
  %8 = alloca i32, align 4
  %9 = alloca [4 x i64], align 16
  %10 = alloca i32, align 4
  %11 = alloca [4 x i64], align 16
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5
  store i32 10, ptr %2, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %3) #5
  call void @llvm.lifetime.start.p0(ptr %4) #5
  store i32 0, ptr %4, align 4, !tbaa !9
  br label %14

14:                                               ; preds = %27, %0
  %15 = load i32, ptr %4, align 4, !tbaa !9
  %16 = load i32, ptr %2, align 4, !tbaa !9
  %17 = icmp slt i32 %15, %16
  br i1 %17, label %19, label %18

18:                                               ; preds = %14
  call void @llvm.lifetime.end.p0(ptr %4) #5
  br label %30

19:                                               ; preds = %14
  %20 = load i32, ptr %4, align 4, !tbaa !9
  %21 = sext i32 %20 to i64
  %22 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %21
  %23 = load volatile x86_fp80, ptr %22, align 16, !tbaa !10
  %24 = load i32, ptr %4, align 4, !tbaa !9
  %25 = sext i32 %24 to i64
  %26 = getelementptr inbounds [10 x x86_fp80], ptr %3, i64 0, i64 %25
  store x86_fp80 %23, ptr %26, align 16, !tbaa !10
  br label %27

27:                                               ; preds = %19
  %28 = load i32, ptr %4, align 4, !tbaa !9
  %29 = add nsw i32 %28, 1
  store i32 %29, ptr %4, align 4, !tbaa !9
  br label %14, !llvm.loop !12

30:                                               ; preds = %18
  %31 = load i32, ptr %2, align 4, !tbaa !9
  %32 = getelementptr inbounds [10 x x86_fp80], ptr %3, i64 0, i64 0
  %33 = call x86_fp80 @sum(i32 noundef %31, ptr noundef %32)
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str, x86_fp80 noundef %33)
  call void @llvm.lifetime.start.p0(ptr %5) #5
  store i32 0, ptr %5, align 4, !tbaa !9
  br label %35

35:                                               ; preds = %157, %30
  %36 = load i32, ptr %5, align 4, !tbaa !9
  %37 = load i32, ptr %2, align 4, !tbaa !9
  %38 = icmp slt i32 %36, %37
  br i1 %38, label %40, label %39

39:                                               ; preds = %35
  store i32 5, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #5
  br label %160

40:                                               ; preds = %35
  call void @llvm.lifetime.start.p0(ptr %7) #5
  %41 = load i32, ptr %5, align 4, !tbaa !9
  %42 = sext i32 %41 to i64
  %43 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %42
  %44 = load volatile x86_fp80, ptr %43, align 16, !tbaa !10
  store x86_fp80 %44, ptr %7, align 16, !tbaa !10
  %45 = load i32, ptr %5, align 4, !tbaa !9
  %46 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %47 = fmul x86_fp80 %46, 3.000000e+00
  %48 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %49 = fdiv x86_fp80 %48, 7.000000e+00
  %50 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %51 = fsub x86_fp80 %50, 1.000000e-01
  %52 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %53 = call x86_fp80 @scale(x86_fp80 noundef %52, i32 noundef -3, double noundef 2.500000e-01)
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %45, x86_fp80 noundef %47, x86_fp80 noundef %49, x86_fp80 noundef %51, x86_fp80 noundef %53)
  %55 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %56 = fptrunc x86_fp80 %55 to double
  %57 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %58 = fptrunc x86_fp80 %57 to float
  %59 = fpext float %58 to double
  %60 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %56, double noundef %59)
  %61 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %62 = fcmp ogt x86_fp80 %61, -9.300000e+18
  br i1 %62, label %63, label %74

63:                                               ; preds = %40
  %64 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %65 = fcmp olt x86_fp80 %64, 9.300000e+18
  br i1 %65, label %66, label %74

66:                                               ; preds = %63
  %67 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %68 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 96), align 16, !tbaa !10
  %69 = fcmp une x86_fp80 %67, %68
  br i1 %69, label %70, label %74

70:                                               ; preds = %66
  %71 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %72 = fptosi x86_fp80 %71 to i64
  %73 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %72)
  br label %74

74:                                               ; preds = %70, %66, %63, %40
  %75 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %76 = fcmp oge x86_fp80 %75, 0.000000e+00
  br i1 %76, label %77, label %84

77:                                               ; preds = %74
  %78 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %79 = fcmp olt x86_fp80 %78, 1.800000e+19
  br i1 %79, label %80, label %84

80:                                               ; preds = %77
  %81 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %82 = fptoui x86_fp80 %81 to i64
  %83 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %82)
  br label %84

84:                                               ; preds = %80, %77, %74
  %85 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %86 = fcmp ogt x86_fp80 %85, f0xC01E8000000100000000
  br i1 %86, label %87, label %98

87:                                               ; preds = %84
  %88 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %89 = fcmp olt x86_fp80 %88, f0x401E8000000000000000
  br i1 %89, label %90, label %98

90:                                               ; preds = %87
  %91 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %92 = fptosi x86_fp80 %91 to i32
  %93 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %94 = fptosi x86_fp80 %93 to i32
  %95 = trunc i32 %94 to i8
  %96 = zext i8 %95 to i32
  %97 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %92, i32 noundef %96)
  br label %98

98:                                               ; preds = %90, %87, %84
  %99 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %100 = fcmp oge x86_fp80 %99, 0.000000e+00
  br i1 %100, label %101, label %108

101:                                              ; preds = %98
  %102 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %103 = fcmp olt x86_fp80 %102, f0x401F8000000000000000
  br i1 %103, label %104, label %108

104:                                              ; preds = %101
  %105 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %106 = fptoui x86_fp80 %105 to i32
  %107 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %106)
  br label %108

108:                                              ; preds = %104, %101, %98
  %109 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %110 = call x86_fp80 @llvm.fabs.f80(x86_fp80 %109)
  %111 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %112 = call x86_fp80 @llvm.floor.f80(x86_fp80 %111)
  %113 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %114 = fcmp oge x86_fp80 %113, 0.000000e+00
  br i1 %114, label %115, label %118

115:                                              ; preds = %108
  %116 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %117 = call x86_fp80 @sqrtl(x86_fp80 noundef %116) #5
  br label %119

118:                                              ; preds = %108
  br label %119

119:                                              ; preds = %118, %115
  %120 = phi x86_fp80 [ %117, %115 ], [ -1.000000e+00, %118 ]
  %121 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, x86_fp80 noundef %110, x86_fp80 noundef %112, x86_fp80 noundef %120)
  call void @llvm.lifetime.start.p0(ptr %8) #5
  store i32 0, ptr %8, align 4, !tbaa !9
  br label %122

122:                                              ; preds = %152, %119
  %123 = load i32, ptr %8, align 4, !tbaa !9
  %124 = load i32, ptr %2, align 4, !tbaa !9
  %125 = icmp slt i32 %123, %124
  br i1 %125, label %127, label %126

126:                                              ; preds = %122
  store i32 8, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #5
  br label %155

127:                                              ; preds = %122
  %128 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %129 = load i32, ptr %8, align 4, !tbaa !9
  %130 = sext i32 %129 to i64
  %131 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %130
  %132 = load volatile x86_fp80, ptr %131, align 16, !tbaa !10
  %133 = fcmp olt x86_fp80 %128, %132
  %134 = zext i1 %133 to i32
  %135 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %136 = load i32, ptr %8, align 4, !tbaa !9
  %137 = sext i32 %136 to i64
  %138 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %137
  %139 = load volatile x86_fp80, ptr %138, align 16, !tbaa !10
  %140 = fcmp oeq x86_fp80 %135, %139
  %141 = zext i1 %140 to i32
  %142 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %143 = load i32, ptr %8, align 4, !tbaa !9
  %144 = sext i32 %143 to i64
  %145 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %144
  %146 = load volatile x86_fp80, ptr %145, align 16, !tbaa !10
  %147 = call x86_fp80 @pick(x86_fp80 noundef %142, x86_fp80 noundef %146)
  %148 = load x86_fp80, ptr %7, align 16, !tbaa !10
  %149 = fcmp oeq x86_fp80 %147, %148
  %150 = zext i1 %149 to i32
  %151 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %134, i32 noundef %141, i32 noundef %150)
  br label %152

152:                                              ; preds = %127
  %153 = load i32, ptr %8, align 4, !tbaa !9
  %154 = add nsw i32 %153, 1
  store i32 %154, ptr %8, align 4, !tbaa !9
  br label %122, !llvm.loop !14

155:                                              ; preds = %126
  %156 = call i32 (ptr, ...) @printf(ptr noundef @.str.9)
  call void @llvm.lifetime.end.p0(ptr %7) #5
  br label %157

157:                                              ; preds = %155
  %158 = load i32, ptr %5, align 4, !tbaa !9
  %159 = add nsw i32 %158, 1
  store i32 %159, ptr %5, align 4, !tbaa !9
  br label %35, !llvm.loop !15

160:                                              ; preds = %39
  call void @llvm.lifetime.start.p0(ptr %9) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %9, ptr align 16 @__const.main.us, i64 32, i1 false)
  call void @llvm.lifetime.start.p0(ptr %10) #5
  store i32 0, ptr %10, align 4, !tbaa !9
  br label %161

161:                                              ; preds = %172, %160
  %162 = load i32, ptr %10, align 4, !tbaa !9
  %163 = icmp slt i32 %162, 4
  br i1 %163, label %165, label %164

164:                                              ; preds = %161
  store i32 11, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %10) #5
  br label %175

165:                                              ; preds = %161
  %166 = load i32, ptr %10, align 4, !tbaa !9
  %167 = sext i32 %166 to i64
  %168 = getelementptr inbounds [4 x i64], ptr %9, i64 0, i64 %167
  %169 = load i64, ptr %168, align 8, !tbaa !16
  %170 = uitofp i64 %169 to x86_fp80
  %171 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, x86_fp80 noundef %170)
  br label %172

172:                                              ; preds = %165
  %173 = load i32, ptr %10, align 4, !tbaa !9
  %174 = add nsw i32 %173, 1
  store i32 %174, ptr %10, align 4, !tbaa !9
  br label %161, !llvm.loop !18

175:                                              ; preds = %164
  call void @llvm.lifetime.start.p0(ptr %11) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %11, ptr align 16 @__const.main.ss, i64 32, i1 false)
  call void @llvm.lifetime.start.p0(ptr %12) #5
  store i32 0, ptr %12, align 4, !tbaa !9
  br label %176

176:                                              ; preds = %187, %175
  %177 = load i32, ptr %12, align 4, !tbaa !9
  %178 = icmp slt i32 %177, 4
  br i1 %178, label %180, label %179

179:                                              ; preds = %176
  store i32 14, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %12) #5
  br label %190

180:                                              ; preds = %176
  %181 = load i32, ptr %12, align 4, !tbaa !9
  %182 = sext i32 %181 to i64
  %183 = getelementptr inbounds [4 x i64], ptr %11, i64 0, i64 %182
  %184 = load i64, ptr %183, align 8, !tbaa !16
  %185 = sitofp i64 %184 to x86_fp80
  %186 = call i32 (ptr, ...) @printf(ptr noundef @.str.11, x86_fp80 noundef %185)
  br label %187

187:                                              ; preds = %180
  %188 = load i32, ptr %12, align 4, !tbaa !9
  %189 = add nsw i32 %188, 1
  store i32 %189, ptr %12, align 4, !tbaa !9
  br label %176, !llvm.loop !19

190:                                              ; preds = %179
  call void @llvm.lifetime.start.p0(ptr %13) #5
  store i32 -2, ptr %13, align 4, !tbaa !9
  br label %191

191:                                              ; preds = %204, %190
  %192 = load i32, ptr %13, align 4, !tbaa !9
  %193 = icmp sle i32 %192, 2
  br i1 %193, label %195, label %194

194:                                              ; preds = %191
  store i32 17, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %13) #5
  br label %207

195:                                              ; preds = %191
  %196 = load i32, ptr %13, align 4, !tbaa !9
  %197 = mul nsw i32 %196, 1000
  %198 = trunc i32 %197 to i16
  %199 = sitofp i16 %198 to x86_fp80
  %200 = load i32, ptr %13, align 4, !tbaa !9
  %201 = mul nsw i32 %200, 7
  %202 = uitofp i32 %201 to x86_fp80
  %203 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, x86_fp80 noundef %199, x86_fp80 noundef %202)
  br label %204

204:                                              ; preds = %195
  %205 = load i32, ptr %13, align 4, !tbaa !9
  %206 = add nsw i32 %205, 1
  store i32 %206, ptr %13, align 4, !tbaa !9
  br label %191, !llvm.loop !20

207:                                              ; preds = %194
  %208 = call x86_fp80 @ldexpl(x86_fp80 noundef 1.250000e+00, i32 noundef 40) #5
  %209 = call x86_fp80 @powl(x86_fp80 noundef 2.000000e+00, x86_fp80 noundef 5.000000e-01) #5
  %210 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, x86_fp80 noundef %208, x86_fp80 noundef %209)
  store i32 0, ptr %1, align 4
  store i32 1, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %11) #5
  call void @llvm.lifetime.end.p0(ptr %9) #5
  call void @llvm.lifetime.end.p0(ptr %3) #5
  call void @llvm.lifetime.end.p0(ptr %2) #5
  %211 = load i32, ptr %1, align 4
  ret i32 %211
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal x86_fp80 @sum(i32 noundef %0, ptr noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca x86_fp80, align 16
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !9
  store ptr %1, ptr %4, align 8, !tbaa !21
  call void @llvm.lifetime.start.p0(ptr %5) #5
  store x86_fp80 0.000000e+00, ptr %5, align 16, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %6) #5
  store i32 0, ptr %6, align 4, !tbaa !9
  br label %7

7:                                                ; preds = %20, %2
  %8 = load i32, ptr %6, align 4, !tbaa !9
  %9 = load i32, ptr %3, align 4, !tbaa !9
  %10 = icmp slt i32 %8, %9
  br i1 %10, label %12, label %11

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %6) #5
  br label %23

12:                                               ; preds = %7
  %13 = load ptr, ptr %4, align 8, !tbaa !21
  %14 = load i32, ptr %6, align 4, !tbaa !9
  %15 = sext i32 %14 to i64
  %16 = getelementptr inbounds x86_fp80, ptr %13, i64 %15
  %17 = load x86_fp80, ptr %16, align 16, !tbaa !10
  %18 = load x86_fp80, ptr %5, align 16, !tbaa !10
  %19 = fadd x86_fp80 %18, %17
  store x86_fp80 %19, ptr %5, align 16, !tbaa !10
  br label %20

20:                                               ; preds = %12
  %21 = load i32, ptr %6, align 4, !tbaa !9
  %22 = add nsw i32 %21, 1
  store i32 %22, ptr %6, align 4, !tbaa !9
  br label %7, !llvm.loop !24

23:                                               ; preds = %11
  %24 = load x86_fp80, ptr %5, align 16, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr %5) #5
  ret x86_fp80 %24
}

; Function Attrs: nounwind uwtable
define internal x86_fp80 @scale(x86_fp80 noundef %0, i32 noundef %1, double noundef %2) #0 {
  %4 = alloca x86_fp80, align 16
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  store x86_fp80 %0, ptr %4, align 16, !tbaa !10
  store i32 %1, ptr %5, align 4, !tbaa !9
  store double %2, ptr %6, align 8, !tbaa !25
  %7 = load x86_fp80, ptr %4, align 16, !tbaa !10
  %8 = load i32, ptr %5, align 4, !tbaa !9
  %9 = sitofp i32 %8 to x86_fp80
  %10 = load double, ptr %6, align 8, !tbaa !25
  %11 = fpext double %10 to x86_fp80
  %12 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %7, x86_fp80 %9, x86_fp80 %11)
  ret x86_fp80 %12
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fabs.f80(x86_fp80) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.floor.f80(x86_fp80) #3

; Function Attrs: nounwind
declare x86_fp80 @sqrtl(x86_fp80 noundef) #4

; Function Attrs: nounwind uwtable
define internal x86_fp80 @pick(x86_fp80 noundef %0, x86_fp80 noundef %1) #0 {
  %3 = alloca x86_fp80, align 16
  %4 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %3, align 16, !tbaa !10
  store x86_fp80 %1, ptr %4, align 16, !tbaa !10
  %5 = load x86_fp80, ptr %3, align 16, !tbaa !10
  %6 = load x86_fp80, ptr %4, align 16, !tbaa !10
  %7 = fcmp ogt x86_fp80 %5, %6
  br i1 %7, label %8, label %10

8:                                                ; preds = %2
  %9 = load x86_fp80, ptr %3, align 16, !tbaa !10
  br label %12

10:                                               ; preds = %2
  %11 = load x86_fp80, ptr %4, align 16, !tbaa !10
  br label %12

12:                                               ; preds = %10, %8
  %13 = phi x86_fp80 [ %9, %8 ], [ %11, %10 ]
  ret x86_fp80 %13
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nounwind
declare x86_fp80 @ldexpl(x86_fp80 noundef, i32 noundef) #4

; Function Attrs: nounwind
declare x86_fp80 @powl(x86_fp80 noundef, x86_fp80 noundef) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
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
!11 = !{!"long double", !7, i64 0}
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
!14 = distinct !{!14, !13}
!15 = distinct !{!15, !13}
!16 = !{!17, !17, i64 0}
!17 = !{!"long long", !7, i64 0}
!18 = distinct !{!18, !13}
!19 = distinct !{!19, !13}
!20 = distinct !{!20, !13}
!21 = !{!22, !22, i64 0}
!22 = !{!"p1 long double", !23, i64 0}
!23 = !{!"any pointer", !7, i64 0}
!24 = distinct !{!24, !13}
!25 = !{!26, !26, i64 0}
!26 = !{!"double", !7, i64 0}
