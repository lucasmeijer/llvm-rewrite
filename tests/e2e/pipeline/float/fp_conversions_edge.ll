; @source: tests/e2e/src/float/fp_conversions_edge.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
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
  call void @llvm.lifetime.start.p0(ptr %2) #3
  store i32 0, ptr %2, align 4, !tbaa !9
  br label %13

13:                                               ; preds = %35, %0
  %14 = load i32, ptr %2, align 4, !tbaa !9
  %15 = zext i32 %14 to i64
  %16 = icmp ult i64 %15, 9
  br i1 %16, label %18, label %17

17:                                               ; preds = %13
  call void @llvm.lifetime.end.p0(ptr %2) #3
  br label %38

18:                                               ; preds = %13
  %19 = load i32, ptr %2, align 4, !tbaa !9
  %20 = zext i32 %19 to i64
  %21 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %20
  %22 = load volatile i64, ptr %21, align 8, !tbaa !10
  %23 = load i32, ptr %2, align 4, !tbaa !9
  %24 = zext i32 %23 to i64
  %25 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %24
  %26 = load volatile i64, ptr %25, align 8, !tbaa !10
  %27 = uitofp i64 %26 to double
  %28 = load i32, ptr %2, align 4, !tbaa !9
  %29 = zext i32 %28 to i64
  %30 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %29
  %31 = load volatile i64, ptr %30, align 8, !tbaa !10
  %32 = uitofp i64 %31 to float
  %33 = fpext float %32 to double
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %22, double noundef %27, double noundef %33)
  br label %35

35:                                               ; preds = %18
  %36 = load i32, ptr %2, align 4, !tbaa !9
  %37 = add i32 %36, 1
  store i32 %37, ptr %2, align 4, !tbaa !9
  br label %13, !llvm.loop !12

38:                                               ; preds = %17
  call void @llvm.lifetime.start.p0(ptr %3) #3
  store i32 0, ptr %3, align 4, !tbaa !9
  br label %39

39:                                               ; preds = %61, %38
  %40 = load i32, ptr %3, align 4, !tbaa !9
  %41 = zext i32 %40 to i64
  %42 = icmp ult i64 %41, 6
  br i1 %42, label %44, label %43

43:                                               ; preds = %39
  call void @llvm.lifetime.end.p0(ptr %3) #3
  br label %64

44:                                               ; preds = %39
  %45 = load i32, ptr %3, align 4, !tbaa !9
  %46 = zext i32 %45 to i64
  %47 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %46
  %48 = load volatile i64, ptr %47, align 8, !tbaa !10
  %49 = load i32, ptr %3, align 4, !tbaa !9
  %50 = zext i32 %49 to i64
  %51 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %50
  %52 = load volatile i64, ptr %51, align 8, !tbaa !10
  %53 = sitofp i64 %52 to double
  %54 = load i32, ptr %3, align 4, !tbaa !9
  %55 = zext i32 %54 to i64
  %56 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %55
  %57 = load volatile i64, ptr %56, align 8, !tbaa !10
  %58 = sitofp i64 %57 to float
  %59 = fpext float %58 to double
  %60 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %48, double noundef %53, double noundef %59)
  br label %61

61:                                               ; preds = %44
  %62 = load i32, ptr %3, align 4, !tbaa !9
  %63 = add i32 %62, 1
  store i32 %63, ptr %3, align 4, !tbaa !9
  br label %39, !llvm.loop !14

64:                                               ; preds = %43
  call void @llvm.lifetime.start.p0(ptr %4) #3
  store i32 0, ptr %4, align 4, !tbaa !9
  br label %65

65:                                               ; preds = %87, %64
  %66 = load i32, ptr %4, align 4, !tbaa !9
  %67 = zext i32 %66 to i64
  %68 = icmp ult i64 %67, 7
  br i1 %68, label %70, label %69

69:                                               ; preds = %65
  call void @llvm.lifetime.end.p0(ptr %4) #3
  br label %90

70:                                               ; preds = %65
  %71 = load i32, ptr %4, align 4, !tbaa !9
  %72 = zext i32 %71 to i64
  %73 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %72
  %74 = load volatile i32, ptr %73, align 4, !tbaa !9
  %75 = load i32, ptr %4, align 4, !tbaa !9
  %76 = zext i32 %75 to i64
  %77 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %76
  %78 = load volatile i32, ptr %77, align 4, !tbaa !9
  %79 = uitofp i32 %78 to double
  %80 = load i32, ptr %4, align 4, !tbaa !9
  %81 = zext i32 %80 to i64
  %82 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %81
  %83 = load volatile i32, ptr %82, align 4, !tbaa !9
  %84 = uitofp i32 %83 to float
  %85 = fpext float %84 to double
  %86 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %74, double noundef %79, double noundef %85)
  br label %87

87:                                               ; preds = %70
  %88 = load i32, ptr %4, align 4, !tbaa !9
  %89 = add i32 %88, 1
  store i32 %89, ptr %4, align 4, !tbaa !9
  br label %65, !llvm.loop !15

90:                                               ; preds = %69
  call void @llvm.lifetime.start.p0(ptr %5) #3
  store i32 0, ptr %5, align 4, !tbaa !9
  br label %91

91:                                               ; preds = %180, %90
  %92 = load i32, ptr %5, align 4, !tbaa !9
  %93 = zext i32 %92 to i64
  %94 = icmp ult i64 %93, 12
  br i1 %94, label %96, label %95

95:                                               ; preds = %91
  call void @llvm.lifetime.end.p0(ptr %5) #3
  br label %183

96:                                               ; preds = %91
  call void @llvm.lifetime.start.p0(ptr %6) #3
  %97 = load i32, ptr %5, align 4, !tbaa !9
  %98 = zext i32 %97 to i64
  %99 = getelementptr inbounds nuw [12 x double], ptr @ds, i64 0, i64 %98
  %100 = load volatile double, ptr %99, align 8, !tbaa !16
  store double %100, ptr %6, align 8, !tbaa !16
  call void @llvm.lifetime.start.p0(ptr %7) #3
  %101 = load double, ptr %6, align 8, !tbaa !16
  %102 = fptrunc double %101 to float
  store float %102, ptr %7, align 4, !tbaa !18
  %103 = load double, ptr %6, align 8, !tbaa !16
  %104 = load float, ptr %7, align 4, !tbaa !18
  %105 = fpext float %104 to double
  %106 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %103, double noundef %105)
  %107 = load double, ptr %6, align 8, !tbaa !16
  %108 = fcmp oge double %107, 0.000000e+00
  br i1 %108, label %109, label %116

109:                                              ; preds = %96
  %110 = load double, ptr %6, align 8, !tbaa !16
  %111 = fcmp olt double %110, f0x43F0000000000000
  br i1 %111, label %112, label %116

112:                                              ; preds = %109
  %113 = load double, ptr %6, align 8, !tbaa !16
  %114 = fptoui double %113 to i64
  %115 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %114)
  br label %116

116:                                              ; preds = %112, %109, %96
  %117 = load double, ptr %6, align 8, !tbaa !16
  %118 = fcmp ogt double %117, f0xC3E0000000000000
  br i1 %118, label %119, label %126

119:                                              ; preds = %116
  %120 = load double, ptr %6, align 8, !tbaa !16
  %121 = fcmp olt double %120, f0x43E0000000000000
  br i1 %121, label %122, label %126

122:                                              ; preds = %119
  %123 = load double, ptr %6, align 8, !tbaa !16
  %124 = fptosi double %123 to i64
  %125 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i64 noundef %124)
  br label %126

126:                                              ; preds = %122, %119, %116
  %127 = load double, ptr %6, align 8, !tbaa !16
  %128 = fcmp oge double %127, 0.000000e+00
  br i1 %128, label %129, label %136

129:                                              ; preds = %126
  %130 = load double, ptr %6, align 8, !tbaa !16
  %131 = fcmp olt double %130, f0x41F0000000000000
  br i1 %131, label %132, label %136

132:                                              ; preds = %129
  %133 = load double, ptr %6, align 8, !tbaa !16
  %134 = fptoui double %133 to i32
  %135 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %134)
  br label %136

136:                                              ; preds = %132, %129, %126
  %137 = load double, ptr %6, align 8, !tbaa !16
  %138 = fcmp ogt double %137, f0xC1E0000000200000
  br i1 %138, label %139, label %146

139:                                              ; preds = %136
  %140 = load double, ptr %6, align 8, !tbaa !16
  %141 = fcmp olt double %140, f0x41E0000000000000
  br i1 %141, label %142, label %146

142:                                              ; preds = %139
  %143 = load double, ptr %6, align 8, !tbaa !16
  %144 = fptosi double %143 to i32
  %145 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %144)
  br label %146

146:                                              ; preds = %142, %139, %136
  %147 = load double, ptr %6, align 8, !tbaa !16
  %148 = fcmp oge double %147, 0.000000e+00
  br i1 %148, label %149, label %157

149:                                              ; preds = %146
  %150 = load double, ptr %6, align 8, !tbaa !16
  %151 = fcmp olt double %150, 2.560000e+02
  br i1 %151, label %152, label %157

152:                                              ; preds = %149
  %153 = load double, ptr %6, align 8, !tbaa !16
  %154 = fptoui double %153 to i8
  %155 = zext i8 %154 to i32
  %156 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %155)
  br label %157

157:                                              ; preds = %152, %149, %146
  %158 = load double, ptr %6, align 8, !tbaa !16
  %159 = fcmp ogt double %158, -3.276900e+04
  br i1 %159, label %160, label %168

160:                                              ; preds = %157
  %161 = load double, ptr %6, align 8, !tbaa !16
  %162 = fcmp olt double %161, 3.276800e+04
  br i1 %162, label %163, label %168

163:                                              ; preds = %160
  %164 = load double, ptr %6, align 8, !tbaa !16
  %165 = fptosi double %164 to i16
  %166 = sext i16 %165 to i32
  %167 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef %166)
  br label %168

168:                                              ; preds = %163, %160, %157
  %169 = load float, ptr %7, align 4, !tbaa !18
  %170 = fcmp oge float %169, 0.000000e+00
  br i1 %170, label %171, label %178

171:                                              ; preds = %168
  %172 = load float, ptr %7, align 4, !tbaa !18
  %173 = fcmp olt float %172, f0x5F800000
  br i1 %173, label %174, label %178

174:                                              ; preds = %171
  %175 = load float, ptr %7, align 4, !tbaa !18
  %176 = fptoui float %175 to i64
  %177 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i64 noundef %176)
  br label %178

178:                                              ; preds = %174, %171, %168
  %179 = call i32 (ptr, ...) @printf(ptr noundef @.str.11)
  call void @llvm.lifetime.end.p0(ptr %7) #3
  call void @llvm.lifetime.end.p0(ptr %6) #3
  br label %180

180:                                              ; preds = %178
  %181 = load i32, ptr %5, align 4, !tbaa !9
  %182 = add i32 %181, 1
  store i32 %182, ptr %5, align 4, !tbaa !9
  br label %91, !llvm.loop !20

183:                                              ; preds = %95
  call void @llvm.lifetime.start.p0(ptr %8) #3
  store i32 -3, ptr %8, align 4, !tbaa !9
  br label %184

184:                                              ; preds = %212, %183
  %185 = load i32, ptr %8, align 4, !tbaa !9
  %186 = icmp sle i32 %185, 3
  br i1 %186, label %188, label %187

187:                                              ; preds = %184
  call void @llvm.lifetime.end.p0(ptr %8) #3
  br label %215

188:                                              ; preds = %184
  call void @llvm.lifetime.start.p0(ptr %9) #3
  %189 = load i32, ptr %8, align 4, !tbaa !9
  %190 = mul nsw i32 %189, 40
  %191 = trunc i32 %190 to i8
  store i8 %191, ptr %9, align 1, !tbaa !21
  call void @llvm.lifetime.start.p0(ptr %10) #3
  %192 = load i32, ptr %8, align 4, !tbaa !9
  %193 = mul nsw i32 %192, 70
  %194 = trunc i32 %193 to i8
  store i8 %194, ptr %10, align 1, !tbaa !21
  call void @llvm.lifetime.start.p0(ptr %11) #3
  %195 = load i32, ptr %8, align 4, !tbaa !9
  %196 = mul nsw i32 %195, 10000
  %197 = trunc i32 %196 to i16
  store i16 %197, ptr %11, align 2, !tbaa !22
  call void @llvm.lifetime.start.p0(ptr %12) #3
  %198 = load i32, ptr %8, align 4, !tbaa !9
  %199 = mul nsw i32 %198, 20000
  %200 = trunc i32 %199 to i16
  store i16 %200, ptr %12, align 2, !tbaa !22
  %201 = load i8, ptr %9, align 1, !tbaa !21
  %202 = sitofp i8 %201 to double
  %203 = load i8, ptr %10, align 1, !tbaa !21
  %204 = uitofp i8 %203 to float
  %205 = fpext float %204 to double
  %206 = load i16, ptr %11, align 2, !tbaa !22
  %207 = sitofp i16 %206 to double
  %208 = load i16, ptr %12, align 2, !tbaa !22
  %209 = uitofp i16 %208 to float
  %210 = fpext float %209 to double
  %211 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, double noundef %202, double noundef %205, double noundef %207, double noundef %210)
  call void @llvm.lifetime.end.p0(ptr %12) #3
  call void @llvm.lifetime.end.p0(ptr %11) #3
  call void @llvm.lifetime.end.p0(ptr %10) #3
  call void @llvm.lifetime.end.p0(ptr %9) #3
  br label %212

212:                                              ; preds = %188
  %213 = load i32, ptr %8, align 4, !tbaa !9
  %214 = add nsw i32 %213, 1
  store i32 %214, ptr %8, align 4, !tbaa !9
  br label %184, !llvm.loop !24

215:                                              ; preds = %187
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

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
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
!14 = distinct !{!14, !13}
!15 = distinct !{!15, !13}
!16 = !{!17, !17, i64 0}
!17 = !{!"double", !7, i64 0}
!18 = !{!19, !19, i64 0}
!19 = !{!"float", !7, i64 0}
!20 = distinct !{!20, !13}
!21 = !{!7, !7, i64 0}
!22 = !{!23, !23, i64 0}
!23 = !{!"short", !7, i64 0}
!24 = distinct !{!24, !13}
