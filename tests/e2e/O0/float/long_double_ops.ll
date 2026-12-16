; @source: tests/e2e/src/float/long_double_ops.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca [10 x x86_fp80], align 16
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca x86_fp80, align 16
  %7 = alloca i32, align 4
  %8 = alloca [4 x i64], align 16
  %9 = alloca i32, align 4
  %10 = alloca [4 x i64], align 16
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  store i32 10, ptr %2, align 4
  store i32 0, ptr %4, align 4
  br label %13

13:                                               ; preds = %25, %0
  %14 = load i32, ptr %4, align 4
  %15 = load i32, ptr %2, align 4
  %16 = icmp slt i32 %14, %15
  br i1 %16, label %17, label %28

17:                                               ; preds = %13
  %18 = load i32, ptr %4, align 4
  %19 = sext i32 %18 to i64
  %20 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %19
  %21 = load volatile x86_fp80, ptr %20, align 16
  %22 = load i32, ptr %4, align 4
  %23 = sext i32 %22 to i64
  %24 = getelementptr inbounds [10 x x86_fp80], ptr %3, i64 0, i64 %23
  store x86_fp80 %21, ptr %24, align 16
  br label %25

25:                                               ; preds = %17
  %26 = load i32, ptr %4, align 4
  %27 = add nsw i32 %26, 1
  store i32 %27, ptr %4, align 4
  br label %13, !llvm.loop !5

28:                                               ; preds = %13
  %29 = load i32, ptr %2, align 4
  %30 = getelementptr inbounds [10 x x86_fp80], ptr %3, i64 0, i64 0
  %31 = call x86_fp80 @sum(i32 noundef %29, ptr noundef %30)
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str, x86_fp80 noundef %31)
  store i32 0, ptr %5, align 4
  br label %33

33:                                               ; preds = %153, %28
  %34 = load i32, ptr %5, align 4
  %35 = load i32, ptr %2, align 4
  %36 = icmp slt i32 %34, %35
  br i1 %36, label %37, label %156

37:                                               ; preds = %33
  %38 = load i32, ptr %5, align 4
  %39 = sext i32 %38 to i64
  %40 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %39
  %41 = load volatile x86_fp80, ptr %40, align 16
  store x86_fp80 %41, ptr %6, align 16
  %42 = load i32, ptr %5, align 4
  %43 = load x86_fp80, ptr %6, align 16
  %44 = fmul x86_fp80 %43, 3.000000e+00
  %45 = load x86_fp80, ptr %6, align 16
  %46 = fdiv x86_fp80 %45, 7.000000e+00
  %47 = load x86_fp80, ptr %6, align 16
  %48 = fsub x86_fp80 %47, 1.000000e-01
  %49 = load x86_fp80, ptr %6, align 16
  %50 = call x86_fp80 @scale(x86_fp80 noundef %49, i32 noundef -3, double noundef 2.500000e-01)
  %51 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %42, x86_fp80 noundef %44, x86_fp80 noundef %46, x86_fp80 noundef %48, x86_fp80 noundef %50)
  %52 = load x86_fp80, ptr %6, align 16
  %53 = fptrunc x86_fp80 %52 to double
  %54 = load x86_fp80, ptr %6, align 16
  %55 = fptrunc x86_fp80 %54 to float
  %56 = fpext float %55 to double
  %57 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %53, double noundef %56)
  %58 = load x86_fp80, ptr %6, align 16
  %59 = fcmp ogt x86_fp80 %58, -9.300000e+18
  br i1 %59, label %60, label %71

60:                                               ; preds = %37
  %61 = load x86_fp80, ptr %6, align 16
  %62 = fcmp olt x86_fp80 %61, 9.300000e+18
  br i1 %62, label %63, label %71

63:                                               ; preds = %60
  %64 = load x86_fp80, ptr %6, align 16
  %65 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 96), align 16
  %66 = fcmp une x86_fp80 %64, %65
  br i1 %66, label %67, label %71

67:                                               ; preds = %63
  %68 = load x86_fp80, ptr %6, align 16
  %69 = fptosi x86_fp80 %68 to i64
  %70 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %69)
  br label %71

71:                                               ; preds = %67, %63, %60, %37
  %72 = load x86_fp80, ptr %6, align 16
  %73 = fcmp oge x86_fp80 %72, 0.000000e+00
  br i1 %73, label %74, label %81

74:                                               ; preds = %71
  %75 = load x86_fp80, ptr %6, align 16
  %76 = fcmp olt x86_fp80 %75, 1.800000e+19
  br i1 %76, label %77, label %81

77:                                               ; preds = %74
  %78 = load x86_fp80, ptr %6, align 16
  %79 = fptoui x86_fp80 %78 to i64
  %80 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %79)
  br label %81

81:                                               ; preds = %77, %74, %71
  %82 = load x86_fp80, ptr %6, align 16
  %83 = fcmp ogt x86_fp80 %82, f0xC01E8000000100000000
  br i1 %83, label %84, label %95

84:                                               ; preds = %81
  %85 = load x86_fp80, ptr %6, align 16
  %86 = fcmp olt x86_fp80 %85, f0x401E8000000000000000
  br i1 %86, label %87, label %95

87:                                               ; preds = %84
  %88 = load x86_fp80, ptr %6, align 16
  %89 = fptosi x86_fp80 %88 to i32
  %90 = load x86_fp80, ptr %6, align 16
  %91 = fptosi x86_fp80 %90 to i32
  %92 = trunc i32 %91 to i8
  %93 = zext i8 %92 to i32
  %94 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %89, i32 noundef %93)
  br label %95

95:                                               ; preds = %87, %84, %81
  %96 = load x86_fp80, ptr %6, align 16
  %97 = fcmp oge x86_fp80 %96, 0.000000e+00
  br i1 %97, label %98, label %105

98:                                               ; preds = %95
  %99 = load x86_fp80, ptr %6, align 16
  %100 = fcmp olt x86_fp80 %99, f0x401F8000000000000000
  br i1 %100, label %101, label %105

101:                                              ; preds = %98
  %102 = load x86_fp80, ptr %6, align 16
  %103 = fptoui x86_fp80 %102 to i32
  %104 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %103)
  br label %105

105:                                              ; preds = %101, %98, %95
  %106 = load x86_fp80, ptr %6, align 16
  %107 = call x86_fp80 @llvm.fabs.f80(x86_fp80 %106)
  %108 = load x86_fp80, ptr %6, align 16
  %109 = call x86_fp80 @llvm.floor.f80(x86_fp80 %108)
  %110 = load x86_fp80, ptr %6, align 16
  %111 = fcmp oge x86_fp80 %110, 0.000000e+00
  br i1 %111, label %112, label %115

112:                                              ; preds = %105
  %113 = load x86_fp80, ptr %6, align 16
  %114 = call x86_fp80 @sqrtl(x86_fp80 noundef %113) #5
  br label %116

115:                                              ; preds = %105
  br label %116

116:                                              ; preds = %115, %112
  %117 = phi x86_fp80 [ %114, %112 ], [ -1.000000e+00, %115 ]
  %118 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, x86_fp80 noundef %107, x86_fp80 noundef %109, x86_fp80 noundef %117)
  store i32 0, ptr %7, align 4
  br label %119

119:                                              ; preds = %148, %116
  %120 = load i32, ptr %7, align 4
  %121 = load i32, ptr %2, align 4
  %122 = icmp slt i32 %120, %121
  br i1 %122, label %123, label %151

123:                                              ; preds = %119
  %124 = load x86_fp80, ptr %6, align 16
  %125 = load i32, ptr %7, align 4
  %126 = sext i32 %125 to i64
  %127 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %126
  %128 = load volatile x86_fp80, ptr %127, align 16
  %129 = fcmp olt x86_fp80 %124, %128
  %130 = zext i1 %129 to i32
  %131 = load x86_fp80, ptr %6, align 16
  %132 = load i32, ptr %7, align 4
  %133 = sext i32 %132 to i64
  %134 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %133
  %135 = load volatile x86_fp80, ptr %134, align 16
  %136 = fcmp oeq x86_fp80 %131, %135
  %137 = zext i1 %136 to i32
  %138 = load x86_fp80, ptr %6, align 16
  %139 = load i32, ptr %7, align 4
  %140 = sext i32 %139 to i64
  %141 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %140
  %142 = load volatile x86_fp80, ptr %141, align 16
  %143 = call x86_fp80 @pick(x86_fp80 noundef %138, x86_fp80 noundef %142)
  %144 = load x86_fp80, ptr %6, align 16
  %145 = fcmp oeq x86_fp80 %143, %144
  %146 = zext i1 %145 to i32
  %147 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %130, i32 noundef %137, i32 noundef %146)
  br label %148

148:                                              ; preds = %123
  %149 = load i32, ptr %7, align 4
  %150 = add nsw i32 %149, 1
  store i32 %150, ptr %7, align 4
  br label %119, !llvm.loop !7

151:                                              ; preds = %119
  %152 = call i32 (ptr, ...) @printf(ptr noundef @.str.9)
  br label %153

153:                                              ; preds = %151
  %154 = load i32, ptr %5, align 4
  %155 = add nsw i32 %154, 1
  store i32 %155, ptr %5, align 4
  br label %33, !llvm.loop !8

156:                                              ; preds = %33
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %8, ptr align 16 @__const.main.us, i64 32, i1 false)
  store i32 0, ptr %9, align 4
  br label %157

157:                                              ; preds = %167, %156
  %158 = load i32, ptr %9, align 4
  %159 = icmp slt i32 %158, 4
  br i1 %159, label %160, label %170

160:                                              ; preds = %157
  %161 = load i32, ptr %9, align 4
  %162 = sext i32 %161 to i64
  %163 = getelementptr inbounds [4 x i64], ptr %8, i64 0, i64 %162
  %164 = load i64, ptr %163, align 8
  %165 = uitofp i64 %164 to x86_fp80
  %166 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, x86_fp80 noundef %165)
  br label %167

167:                                              ; preds = %160
  %168 = load i32, ptr %9, align 4
  %169 = add nsw i32 %168, 1
  store i32 %169, ptr %9, align 4
  br label %157, !llvm.loop !9

170:                                              ; preds = %157
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %10, ptr align 16 @__const.main.ss, i64 32, i1 false)
  store i32 0, ptr %11, align 4
  br label %171

171:                                              ; preds = %181, %170
  %172 = load i32, ptr %11, align 4
  %173 = icmp slt i32 %172, 4
  br i1 %173, label %174, label %184

174:                                              ; preds = %171
  %175 = load i32, ptr %11, align 4
  %176 = sext i32 %175 to i64
  %177 = getelementptr inbounds [4 x i64], ptr %10, i64 0, i64 %176
  %178 = load i64, ptr %177, align 8
  %179 = sitofp i64 %178 to x86_fp80
  %180 = call i32 (ptr, ...) @printf(ptr noundef @.str.11, x86_fp80 noundef %179)
  br label %181

181:                                              ; preds = %174
  %182 = load i32, ptr %11, align 4
  %183 = add nsw i32 %182, 1
  store i32 %183, ptr %11, align 4
  br label %171, !llvm.loop !10

184:                                              ; preds = %171
  store i32 -2, ptr %12, align 4
  br label %185

185:                                              ; preds = %197, %184
  %186 = load i32, ptr %12, align 4
  %187 = icmp sle i32 %186, 2
  br i1 %187, label %188, label %200

188:                                              ; preds = %185
  %189 = load i32, ptr %12, align 4
  %190 = mul nsw i32 %189, 1000
  %191 = trunc i32 %190 to i16
  %192 = sitofp i16 %191 to x86_fp80
  %193 = load i32, ptr %12, align 4
  %194 = mul nsw i32 %193, 7
  %195 = uitofp i32 %194 to x86_fp80
  %196 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, x86_fp80 noundef %192, x86_fp80 noundef %195)
  br label %197

197:                                              ; preds = %188
  %198 = load i32, ptr %12, align 4
  %199 = add nsw i32 %198, 1
  store i32 %199, ptr %12, align 4
  br label %185, !llvm.loop !11

200:                                              ; preds = %185
  %201 = call x86_fp80 @ldexpl(x86_fp80 noundef 1.250000e+00, i32 noundef 40) #5
  %202 = call x86_fp80 @powl(x86_fp80 noundef 2.000000e+00, x86_fp80 noundef 5.000000e-01) #5
  %203 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, x86_fp80 noundef %201, x86_fp80 noundef %202)
  ret i32 0
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal x86_fp80 @sum(i32 noundef %0, ptr noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca x86_fp80, align 16
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
  store ptr %1, ptr %4, align 8
  store x86_fp80 0.000000e+00, ptr %5, align 16
  store i32 0, ptr %6, align 4
  br label %7

7:                                                ; preds = %19, %2
  %8 = load i32, ptr %6, align 4
  %9 = load i32, ptr %3, align 4
  %10 = icmp slt i32 %8, %9
  br i1 %10, label %11, label %22

11:                                               ; preds = %7
  %12 = load ptr, ptr %4, align 8
  %13 = load i32, ptr %6, align 4
  %14 = sext i32 %13 to i64
  %15 = getelementptr inbounds x86_fp80, ptr %12, i64 %14
  %16 = load x86_fp80, ptr %15, align 16
  %17 = load x86_fp80, ptr %5, align 16
  %18 = fadd x86_fp80 %17, %16
  store x86_fp80 %18, ptr %5, align 16
  br label %19

19:                                               ; preds = %11
  %20 = load i32, ptr %6, align 4
  %21 = add nsw i32 %20, 1
  store i32 %21, ptr %6, align 4
  br label %7, !llvm.loop !12

22:                                               ; preds = %7
  %23 = load x86_fp80, ptr %5, align 16
  ret x86_fp80 %23
}

; Function Attrs: noinline nounwind uwtable
define internal x86_fp80 @scale(x86_fp80 noundef %0, i32 noundef %1, double noundef %2) #0 {
  %4 = alloca x86_fp80, align 16
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  store x86_fp80 %0, ptr %4, align 16
  store i32 %1, ptr %5, align 4
  store double %2, ptr %6, align 8
  %7 = load x86_fp80, ptr %4, align 16
  %8 = load i32, ptr %5, align 4
  %9 = sitofp i32 %8 to x86_fp80
  %10 = load double, ptr %6, align 8
  %11 = fpext double %10 to x86_fp80
  %12 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %7, x86_fp80 %9, x86_fp80 %11)
  ret x86_fp80 %12
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fabs.f80(x86_fp80) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.floor.f80(x86_fp80) #2

; Function Attrs: nounwind
declare x86_fp80 @sqrtl(x86_fp80 noundef) #3

; Function Attrs: noinline nounwind uwtable
define internal x86_fp80 @pick(x86_fp80 noundef %0, x86_fp80 noundef %1) #0 {
  %3 = alloca x86_fp80, align 16
  %4 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %3, align 16
  store x86_fp80 %1, ptr %4, align 16
  %5 = load x86_fp80, ptr %3, align 16
  %6 = load x86_fp80, ptr %4, align 16
  %7 = fcmp ogt x86_fp80 %5, %6
  br i1 %7, label %8, label %10

8:                                                ; preds = %2
  %9 = load x86_fp80, ptr %3, align 16
  br label %12

10:                                               ; preds = %2
  %11 = load x86_fp80, ptr %4, align 16
  br label %12

12:                                               ; preds = %10, %8
  %13 = phi x86_fp80 [ %9, %8 ], [ %11, %10 ]
  ret x86_fp80 %13
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #4

; Function Attrs: nounwind
declare x86_fp80 @ldexpl(x86_fp80 noundef, i32 noundef) #3

; Function Attrs: nounwind
declare x86_fp80 @powl(x86_fp80 noundef, x86_fp80 noundef) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { nounwind }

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
