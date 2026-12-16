; @source: tests/e2e/src/float/fp_conversions_edge.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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
@.str.11 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1
@.str.12 = private unnamed_addr constant [20 x i8] c"narrow %a %a %a %a\0A\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  %7 = alloca float, align 4
  %8 = alloca i32, align 4
  %9 = alloca i8, align 1
  %10 = alloca i8, align 1
  %11 = alloca i16, align 2
  %12 = alloca i16, align 2
  store i32 0, ptr %1, align 4
  store i32 0, ptr %2, align 4
  br label %13

13:                                               ; preds = %34, %0
  %14 = load i32, ptr %2, align 4
  %15 = zext i32 %14 to i64
  %16 = icmp ult i64 %15, 9
  br i1 %16, label %17, label %37

17:                                               ; preds = %13
  %18 = load i32, ptr %2, align 4
  %19 = zext i32 %18 to i64
  %20 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %19
  %21 = load volatile i64, ptr %20, align 8
  %22 = load i32, ptr %2, align 4
  %23 = zext i32 %22 to i64
  %24 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %23
  %25 = load volatile i64, ptr %24, align 8
  %26 = uitofp i64 %25 to double
  %27 = load i32, ptr %2, align 4
  %28 = zext i32 %27 to i64
  %29 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %28
  %30 = load volatile i64, ptr %29, align 8
  %31 = uitofp i64 %30 to float
  %32 = fpext float %31 to double
  %33 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %21, double noundef %26, double noundef %32)
  br label %34

34:                                               ; preds = %17
  %35 = load i32, ptr %2, align 4
  %36 = add i32 %35, 1
  store i32 %36, ptr %2, align 4
  br label %13, !llvm.loop !5

37:                                               ; preds = %13
  store i32 0, ptr %3, align 4
  br label %38

38:                                               ; preds = %59, %37
  %39 = load i32, ptr %3, align 4
  %40 = zext i32 %39 to i64
  %41 = icmp ult i64 %40, 6
  br i1 %41, label %42, label %62

42:                                               ; preds = %38
  %43 = load i32, ptr %3, align 4
  %44 = zext i32 %43 to i64
  %45 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %44
  %46 = load volatile i64, ptr %45, align 8
  %47 = load i32, ptr %3, align 4
  %48 = zext i32 %47 to i64
  %49 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %48
  %50 = load volatile i64, ptr %49, align 8
  %51 = sitofp i64 %50 to double
  %52 = load i32, ptr %3, align 4
  %53 = zext i32 %52 to i64
  %54 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %53
  %55 = load volatile i64, ptr %54, align 8
  %56 = sitofp i64 %55 to float
  %57 = fpext float %56 to double
  %58 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %46, double noundef %51, double noundef %57)
  br label %59

59:                                               ; preds = %42
  %60 = load i32, ptr %3, align 4
  %61 = add i32 %60, 1
  store i32 %61, ptr %3, align 4
  br label %38, !llvm.loop !7

62:                                               ; preds = %38
  store i32 0, ptr %4, align 4
  br label %63

63:                                               ; preds = %84, %62
  %64 = load i32, ptr %4, align 4
  %65 = zext i32 %64 to i64
  %66 = icmp ult i64 %65, 7
  br i1 %66, label %67, label %87

67:                                               ; preds = %63
  %68 = load i32, ptr %4, align 4
  %69 = zext i32 %68 to i64
  %70 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %69
  %71 = load volatile i32, ptr %70, align 4
  %72 = load i32, ptr %4, align 4
  %73 = zext i32 %72 to i64
  %74 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %73
  %75 = load volatile i32, ptr %74, align 4
  %76 = uitofp i32 %75 to double
  %77 = load i32, ptr %4, align 4
  %78 = zext i32 %77 to i64
  %79 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %78
  %80 = load volatile i32, ptr %79, align 4
  %81 = uitofp i32 %80 to float
  %82 = fpext float %81 to double
  %83 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %71, double noundef %76, double noundef %82)
  br label %84

84:                                               ; preds = %67
  %85 = load i32, ptr %4, align 4
  %86 = add i32 %85, 1
  store i32 %86, ptr %4, align 4
  br label %63, !llvm.loop !8

87:                                               ; preds = %63
  store i32 0, ptr %5, align 4
  br label %88

88:                                               ; preds = %176, %87
  %89 = load i32, ptr %5, align 4
  %90 = zext i32 %89 to i64
  %91 = icmp ult i64 %90, 12
  br i1 %91, label %92, label %179

92:                                               ; preds = %88
  %93 = load i32, ptr %5, align 4
  %94 = zext i32 %93 to i64
  %95 = getelementptr inbounds nuw [12 x double], ptr @ds, i64 0, i64 %94
  %96 = load volatile double, ptr %95, align 8
  store double %96, ptr %6, align 8
  %97 = load double, ptr %6, align 8
  %98 = fptrunc double %97 to float
  store float %98, ptr %7, align 4
  %99 = load double, ptr %6, align 8
  %100 = load float, ptr %7, align 4
  %101 = fpext float %100 to double
  %102 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %99, double noundef %101)
  %103 = load double, ptr %6, align 8
  %104 = fcmp oge double %103, 0.000000e+00
  br i1 %104, label %105, label %112

105:                                              ; preds = %92
  %106 = load double, ptr %6, align 8
  %107 = fcmp olt double %106, f0x43F0000000000000
  br i1 %107, label %108, label %112

108:                                              ; preds = %105
  %109 = load double, ptr %6, align 8
  %110 = fptoui double %109 to i64
  %111 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %110)
  br label %112

112:                                              ; preds = %108, %105, %92
  %113 = load double, ptr %6, align 8
  %114 = fcmp ogt double %113, f0xC3E0000000000000
  br i1 %114, label %115, label %122

115:                                              ; preds = %112
  %116 = load double, ptr %6, align 8
  %117 = fcmp olt double %116, f0x43E0000000000000
  br i1 %117, label %118, label %122

118:                                              ; preds = %115
  %119 = load double, ptr %6, align 8
  %120 = fptosi double %119 to i64
  %121 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i64 noundef %120)
  br label %122

122:                                              ; preds = %118, %115, %112
  %123 = load double, ptr %6, align 8
  %124 = fcmp oge double %123, 0.000000e+00
  br i1 %124, label %125, label %132

125:                                              ; preds = %122
  %126 = load double, ptr %6, align 8
  %127 = fcmp olt double %126, f0x41F0000000000000
  br i1 %127, label %128, label %132

128:                                              ; preds = %125
  %129 = load double, ptr %6, align 8
  %130 = fptoui double %129 to i32
  %131 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %130)
  br label %132

132:                                              ; preds = %128, %125, %122
  %133 = load double, ptr %6, align 8
  %134 = fcmp ogt double %133, f0xC1E0000000200000
  br i1 %134, label %135, label %142

135:                                              ; preds = %132
  %136 = load double, ptr %6, align 8
  %137 = fcmp olt double %136, f0x41E0000000000000
  br i1 %137, label %138, label %142

138:                                              ; preds = %135
  %139 = load double, ptr %6, align 8
  %140 = fptosi double %139 to i32
  %141 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %140)
  br label %142

142:                                              ; preds = %138, %135, %132
  %143 = load double, ptr %6, align 8
  %144 = fcmp oge double %143, 0.000000e+00
  br i1 %144, label %145, label %153

145:                                              ; preds = %142
  %146 = load double, ptr %6, align 8
  %147 = fcmp olt double %146, 2.560000e+02
  br i1 %147, label %148, label %153

148:                                              ; preds = %145
  %149 = load double, ptr %6, align 8
  %150 = fptoui double %149 to i8
  %151 = zext i8 %150 to i32
  %152 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %151)
  br label %153

153:                                              ; preds = %148, %145, %142
  %154 = load double, ptr %6, align 8
  %155 = fcmp ogt double %154, -3.276900e+04
  br i1 %155, label %156, label %164

156:                                              ; preds = %153
  %157 = load double, ptr %6, align 8
  %158 = fcmp olt double %157, 3.276800e+04
  br i1 %158, label %159, label %164

159:                                              ; preds = %156
  %160 = load double, ptr %6, align 8
  %161 = fptosi double %160 to i16
  %162 = sext i16 %161 to i32
  %163 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef %162)
  br label %164

164:                                              ; preds = %159, %156, %153
  %165 = load float, ptr %7, align 4
  %166 = fcmp oge float %165, 0.000000e+00
  br i1 %166, label %167, label %174

167:                                              ; preds = %164
  %168 = load float, ptr %7, align 4
  %169 = fcmp olt float %168, f0x5F800000
  br i1 %169, label %170, label %174

170:                                              ; preds = %167
  %171 = load float, ptr %7, align 4
  %172 = fptoui float %171 to i64
  %173 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i64 noundef %172)
  br label %174

174:                                              ; preds = %170, %167, %164
  %175 = call i32 (ptr, ...) @printf(ptr noundef @.str.11)
  br label %176

176:                                              ; preds = %174
  %177 = load i32, ptr %5, align 4
  %178 = add i32 %177, 1
  store i32 %178, ptr %5, align 4
  br label %88, !llvm.loop !9

179:                                              ; preds = %88
  store i32 -3, ptr %8, align 4
  br label %180

180:                                              ; preds = %207, %179
  %181 = load i32, ptr %8, align 4
  %182 = icmp sle i32 %181, 3
  br i1 %182, label %183, label %210

183:                                              ; preds = %180
  %184 = load i32, ptr %8, align 4
  %185 = mul nsw i32 %184, 40
  %186 = trunc i32 %185 to i8
  store i8 %186, ptr %9, align 1
  %187 = load i32, ptr %8, align 4
  %188 = mul nsw i32 %187, 70
  %189 = trunc i32 %188 to i8
  store i8 %189, ptr %10, align 1
  %190 = load i32, ptr %8, align 4
  %191 = mul nsw i32 %190, 10000
  %192 = trunc i32 %191 to i16
  store i16 %192, ptr %11, align 2
  %193 = load i32, ptr %8, align 4
  %194 = mul nsw i32 %193, 20000
  %195 = trunc i32 %194 to i16
  store i16 %195, ptr %12, align 2
  %196 = load i8, ptr %9, align 1
  %197 = sitofp i8 %196 to double
  %198 = load i8, ptr %10, align 1
  %199 = uitofp i8 %198 to float
  %200 = fpext float %199 to double
  %201 = load i16, ptr %11, align 2
  %202 = sitofp i16 %201 to double
  %203 = load i16, ptr %12, align 2
  %204 = uitofp i16 %203 to float
  %205 = fpext float %204 to double
  %206 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, double noundef %197, double noundef %200, double noundef %202, double noundef %205)
  br label %207

207:                                              ; preds = %183
  %208 = load i32, ptr %8, align 4
  %209 = add nsw i32 %208, 1
  store i32 %209, ptr %8, align 4
  br label %180, !llvm.loop !10

210:                                              ; preds = %180
  ret i32 0
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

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
