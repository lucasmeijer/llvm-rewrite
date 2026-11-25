; @source: tests/e2e/src/structs/struct_by_value.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/structs/struct_by_value.c'
source_filename = "tests/e2e/src/structs/struct_by_value.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.s1 = type { i8 }
%struct.s8 = type { i32, i32 }
%struct.s16 = type { i64, i64 }
%struct.s24 = type { i64, i64, i64 }
%struct.sf = type { float, float }
%struct.sd = type { double, i64 }
%struct.s3 = type { [3 x i8] }

@__const.main.a = private unnamed_addr constant %struct.s1 { i8 21 }, align 1
@__const.main.b = private unnamed_addr constant %struct.s8 { i32 10, i32 3 }, align 4
@__const.main.c = private unnamed_addr constant %struct.s16 { i64 6, i64 7 }, align 8
@__const.main.d = private unnamed_addr constant %struct.s24 { i64 1, i64 2, i64 3 }, align 8
@__const.main.e = private unnamed_addr constant %struct.sf { float 1.500000e+00, float 4.000000e+00 }, align 4
@__const.main.g = private unnamed_addr constant %struct.sd { double 2.500000e+00, i64 4 }, align 8
@__const.main.h = private unnamed_addr constant %struct.s3 { [3 x i8] c"\01\02\03" }, align 1
@.str = private unnamed_addr constant [28 x i8] c"%d %d %ld %ld %.2f %.2f %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [46 x i8] c"%d %d %ld %ld %ld %ld %ld %.2f %.2f %.2f %ld\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !25 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.s1, align 1
  %3 = alloca %struct.s8, align 4
  %4 = alloca %struct.s16, align 8
  %5 = alloca %struct.s24, align 8
  %6 = alloca %struct.sf, align 4
  %7 = alloca %struct.sd, align 8
  %8 = alloca %struct.s3, align 1
  %9 = alloca i24, align 4
  %10 = alloca %struct.s8, align 4
  %11 = alloca %struct.s16, align 8
  %12 = alloca %struct.s24, align 8
  %13 = alloca %struct.sf, align 4
  %14 = alloca %struct.sd, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !75
    #dbg_declare(ptr %2, !30, !DIExpression(), !76)
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %2, ptr align 1 @__const.main.a, i64 1, i1 false), !dbg !77
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !78
    #dbg_declare(ptr %3, !34, !DIExpression(), !79)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 4 @__const.main.b, i64 8, i1 false), !dbg !80
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !81
    #dbg_declare(ptr %4, !39, !DIExpression(), !82)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 8 @__const.main.c, i64 16, i1 false), !dbg !83
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !84
    #dbg_declare(ptr %5, !45, !DIExpression(), !85)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %5, ptr align 8 @__const.main.d, i64 24, i1 false), !dbg !86
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !87
    #dbg_declare(ptr %6, !51, !DIExpression(), !88)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %6, ptr align 4 @__const.main.e, i64 8, i1 false), !dbg !89
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !90
    #dbg_declare(ptr %7, !57, !DIExpression(), !91)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %7, ptr align 8 @__const.main.g, i64 16, i1 false), !dbg !92
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !93
    #dbg_declare(ptr %8, !63, !DIExpression(), !94)
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %8, ptr align 1 @__const.main.h, i64 3, i1 false), !dbg !95
  %15 = getelementptr inbounds nuw %struct.s1, ptr %2, i32 0, i32 0, !dbg !96
  %16 = load i8, ptr %15, align 1, !dbg !96
  %17 = call i32 @f1(i8 %16), !dbg !96
  %18 = load i64, ptr %3, align 4, !dbg !97
  %19 = call i32 @f8(i64 %18), !dbg !97
  %20 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 0, !dbg !98
  %21 = load i64, ptr %20, align 8, !dbg !98
  %22 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 1, !dbg !98
  %23 = load i64, ptr %22, align 8, !dbg !98
  %24 = call i64 @f16(i64 %21, i64 %23), !dbg !98
  %25 = call i64 @f24(ptr noundef byval(%struct.s24) align 8 %5), !dbg !99
  %26 = load <2 x float>, ptr %6, align 4, !dbg !100
  %27 = call float @ff(<2 x float> %26), !dbg !100
  %28 = fpext float %27 to double, !dbg !100
  %29 = getelementptr inbounds nuw { double, i64 }, ptr %7, i32 0, i32 0, !dbg !101
  %30 = load double, ptr %29, align 8, !dbg !101
  %31 = getelementptr inbounds nuw { double, i64 }, ptr %7, i32 0, i32 1, !dbg !101
  %32 = load i64, ptr %31, align 8, !dbg !101
  %33 = call double @fd(double %30, i64 %32), !dbg !101
  %34 = getelementptr inbounds nuw %struct.s3, ptr %8, i32 0, i32 0, !dbg !102
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %9, ptr align 1 %34, i64 3, i1 false), !dbg !102
  %35 = load i24, ptr %9, align 4, !dbg !102
  %36 = call i32 @f3(i24 %35), !dbg !102
  %37 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %17, i32 noundef %19, i64 noundef %24, i64 noundef %25, double noundef %28, double noundef %33, i32 noundef %36), !dbg !103
  call void @llvm.lifetime.start.p0(ptr %10) #4, !dbg !104
    #dbg_declare(ptr %10, !70, !DIExpression(), !105)
  %38 = call i64 @r8(i32 noundef 5), !dbg !106
  store i64 %38, ptr %10, align 4, !dbg !107
  call void @llvm.lifetime.start.p0(ptr %11) #4, !dbg !108
    #dbg_declare(ptr %11, !71, !DIExpression(), !109)
  %39 = call { i64, i64 } @r16(i64 noundef 9), !dbg !110
  %40 = getelementptr inbounds nuw { i64, i64 }, ptr %11, i32 0, i32 0, !dbg !110
  %41 = extractvalue { i64, i64 } %39, 0, !dbg !111
  store i64 %41, ptr %40, align 8, !dbg !112
  %42 = getelementptr inbounds nuw { i64, i64 }, ptr %11, i32 0, i32 1, !dbg !110
  %43 = extractvalue { i64, i64 } %39, 1, !dbg !111
  store i64 %43, ptr %42, align 8, !dbg !112
  call void @llvm.lifetime.start.p0(ptr %12) #4, !dbg !113
    #dbg_declare(ptr %12, !72, !DIExpression(), !114)
  call void @r24(ptr dead_on_unwind writable sret(%struct.s24) align 8 %12, i64 noundef 100), !dbg !115
  call void @llvm.lifetime.start.p0(ptr %13) #4, !dbg !116
    #dbg_declare(ptr %13, !73, !DIExpression(), !117)
  %44 = call <2 x float> @rf(float noundef 3.000000e+00), !dbg !118
  store <2 x float> %44, ptr %13, align 4, !dbg !119
  call void @llvm.lifetime.start.p0(ptr %14) #4, !dbg !120
    #dbg_declare(ptr %14, !74, !DIExpression(), !121)
  %45 = call { double, i64 } @rd(double noundef 5.000000e-01), !dbg !122
  %46 = getelementptr inbounds nuw { double, i64 }, ptr %14, i32 0, i32 0, !dbg !122
  %47 = extractvalue { double, i64 } %45, 0, !dbg !123
  store double %47, ptr %46, align 8, !dbg !124
  %48 = getelementptr inbounds nuw { double, i64 }, ptr %14, i32 0, i32 1, !dbg !122
  %49 = extractvalue { double, i64 } %45, 1, !dbg !123
  store i64 %49, ptr %48, align 8, !dbg !124
  %50 = getelementptr inbounds nuw %struct.s8, ptr %10, i32 0, i32 0, !dbg !125
  %51 = load i32, ptr %50, align 4, !dbg !125, !tbaa !126
  %52 = getelementptr inbounds nuw %struct.s8, ptr %10, i32 0, i32 1, !dbg !128
  %53 = load i32, ptr %52, align 4, !dbg !128, !tbaa !129
  %54 = getelementptr inbounds nuw %struct.s16, ptr %11, i32 0, i32 0, !dbg !130
  %55 = load i64, ptr %54, align 8, !dbg !130, !tbaa !131
  %56 = getelementptr inbounds nuw %struct.s16, ptr %11, i32 0, i32 1, !dbg !134
  %57 = load i64, ptr %56, align 8, !dbg !134, !tbaa !135
  %58 = getelementptr inbounds nuw %struct.s24, ptr %12, i32 0, i32 0, !dbg !136
  %59 = load i64, ptr %58, align 8, !dbg !136, !tbaa !137
  %60 = getelementptr inbounds nuw %struct.s24, ptr %12, i32 0, i32 1, !dbg !139
  %61 = load i64, ptr %60, align 8, !dbg !139, !tbaa !140
  %62 = getelementptr inbounds nuw %struct.s24, ptr %12, i32 0, i32 2, !dbg !141
  %63 = load i64, ptr %62, align 8, !dbg !141, !tbaa !142
  %64 = getelementptr inbounds nuw %struct.sf, ptr %13, i32 0, i32 0, !dbg !143
  %65 = load float, ptr %64, align 4, !dbg !143, !tbaa !144
  %66 = fpext float %65 to double, !dbg !147
  %67 = getelementptr inbounds nuw %struct.sf, ptr %13, i32 0, i32 1, !dbg !148
  %68 = load float, ptr %67, align 4, !dbg !148, !tbaa !149
  %69 = fpext float %68 to double, !dbg !150
  %70 = getelementptr inbounds nuw %struct.sd, ptr %14, i32 0, i32 0, !dbg !151
  %71 = load double, ptr %70, align 8, !dbg !151, !tbaa !152
  %72 = getelementptr inbounds nuw %struct.sd, ptr %14, i32 0, i32 1, !dbg !155
  %73 = load i64, ptr %72, align 8, !dbg !155, !tbaa !156
  %74 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %51, i32 noundef %53, i64 noundef %55, i64 noundef %57, i64 noundef %59, i64 noundef %61, i64 noundef %63, double noundef %66, double noundef %69, double noundef %71, i64 noundef %73), !dbg !157
  call void @llvm.lifetime.end.p0(ptr %14) #4, !dbg !158
  call void @llvm.lifetime.end.p0(ptr %13) #4, !dbg !158
  call void @llvm.lifetime.end.p0(ptr %12) #4, !dbg !158
  call void @llvm.lifetime.end.p0(ptr %11) #4, !dbg !158
  call void @llvm.lifetime.end.p0(ptr %10) #4, !dbg !158
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !158
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !158
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !158
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !158
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !158
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !158
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !158
  ret i32 0, !dbg !159
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare !dbg !160 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal i32 @f1(i8 %0) #3 !dbg !167 {
  %2 = alloca %struct.s1, align 1
  %3 = getelementptr inbounds nuw %struct.s1, ptr %2, i32 0, i32 0
  store i8 %0, ptr %3, align 1
    #dbg_declare(ptr %2, !171, !DIExpression(), !172)
  %4 = getelementptr inbounds nuw %struct.s1, ptr %2, i32 0, i32 0, !dbg !173
  %5 = load i8, ptr %4, align 1, !dbg !173, !tbaa !174
  %6 = sext i8 %5 to i32, !dbg !176
  %7 = mul nsw i32 %6, 2, !dbg !177
  ret i32 %7, !dbg !178
}

; Function Attrs: nounwind uwtable
define internal i32 @f8(i64 %0) #3 !dbg !179 {
  %2 = alloca %struct.s8, align 4
  store i64 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !183, !DIExpression(), !184)
  %3 = getelementptr inbounds nuw %struct.s8, ptr %2, i32 0, i32 0, !dbg !185
  %4 = load i32, ptr %3, align 4, !dbg !185, !tbaa !126
  %5 = getelementptr inbounds nuw %struct.s8, ptr %2, i32 0, i32 1, !dbg !186
  %6 = load i32, ptr %5, align 4, !dbg !186, !tbaa !129
  %7 = sub nsw i32 %4, %6, !dbg !187
  ret i32 %7, !dbg !188
}

; Function Attrs: nounwind uwtable
define internal i64 @f16(i64 %0, i64 %1) #3 !dbg !189 {
  %3 = alloca %struct.s16, align 8
  %4 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 0
  store i64 %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 1
  store i64 %1, ptr %5, align 8
    #dbg_declare(ptr %3, !193, !DIExpression(), !194)
  %6 = getelementptr inbounds nuw %struct.s16, ptr %3, i32 0, i32 0, !dbg !195
  %7 = load i64, ptr %6, align 8, !dbg !195, !tbaa !131
  %8 = getelementptr inbounds nuw %struct.s16, ptr %3, i32 0, i32 1, !dbg !196
  %9 = load i64, ptr %8, align 8, !dbg !196, !tbaa !135
  %10 = mul nsw i64 %7, %9, !dbg !197
  ret i64 %10, !dbg !198
}

; Function Attrs: nounwind uwtable
define internal i64 @f24(ptr noundef byval(%struct.s24) align 8 %0) #3 !dbg !199 {
    #dbg_declare(ptr %0, !203, !DIExpression(), !204)
  %2 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 0, !dbg !205
  %3 = load i64, ptr %2, align 8, !dbg !205, !tbaa !137
  %4 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 1, !dbg !206
  %5 = load i64, ptr %4, align 8, !dbg !206, !tbaa !140
  %6 = add nsw i64 %3, %5, !dbg !207
  %7 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 2, !dbg !208
  %8 = load i64, ptr %7, align 8, !dbg !208, !tbaa !142
  %9 = add nsw i64 %6, %8, !dbg !209
  ret i64 %9, !dbg !210
}

; Function Attrs: nounwind uwtable
define internal float @ff(<2 x float> %0) #0 !dbg !211 {
  %2 = alloca %struct.sf, align 4
  store <2 x float> %0, ptr %2, align 4
    #dbg_declare(ptr %2, !215, !DIExpression(), !216)
  %3 = getelementptr inbounds nuw %struct.sf, ptr %2, i32 0, i32 0, !dbg !217
  %4 = load float, ptr %3, align 4, !dbg !217, !tbaa !144
  %5 = getelementptr inbounds nuw %struct.sf, ptr %2, i32 0, i32 1, !dbg !218
  %6 = load float, ptr %5, align 4, !dbg !218, !tbaa !149
  %7 = fmul float %4, %6, !dbg !219
  ret float %7, !dbg !220
}

; Function Attrs: nounwind uwtable
define internal double @fd(double %0, i64 %1) #3 !dbg !221 {
  %3 = alloca %struct.sd, align 8
  %4 = getelementptr inbounds nuw { double, i64 }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, i64 }, ptr %3, i32 0, i32 1
  store i64 %1, ptr %5, align 8
    #dbg_declare(ptr %3, !225, !DIExpression(), !226)
  %6 = getelementptr inbounds nuw %struct.sd, ptr %3, i32 0, i32 0, !dbg !227
  %7 = load double, ptr %6, align 8, !dbg !227, !tbaa !152
  %8 = getelementptr inbounds nuw %struct.sd, ptr %3, i32 0, i32 1, !dbg !228
  %9 = load i64, ptr %8, align 8, !dbg !228, !tbaa !156
  %10 = sitofp i64 %9 to double, !dbg !229
  %11 = fmul double %7, %10, !dbg !230
  ret double %11, !dbg !231
}

; Function Attrs: nounwind uwtable
define internal i32 @f3(i24 %0) #3 !dbg !232 {
  %2 = alloca %struct.s3, align 1
  %3 = getelementptr inbounds nuw %struct.s3, ptr %2, i32 0, i32 0
  store i24 %0, ptr %3, align 1
    #dbg_declare(ptr %2, !236, !DIExpression(), !237)
  %4 = getelementptr inbounds nuw %struct.s3, ptr %2, i32 0, i32 0, !dbg !238
  %5 = getelementptr inbounds [3 x i8], ptr %4, i64 0, i64 0, !dbg !239
  %6 = load i8, ptr %5, align 1, !dbg !239, !tbaa !240
  %7 = sext i8 %6 to i32, !dbg !239
  %8 = getelementptr inbounds nuw %struct.s3, ptr %2, i32 0, i32 0, !dbg !241
  %9 = getelementptr inbounds [3 x i8], ptr %8, i64 0, i64 1, !dbg !242
  %10 = load i8, ptr %9, align 1, !dbg !242, !tbaa !240
  %11 = sext i8 %10 to i32, !dbg !242
  %12 = mul nsw i32 %11, 2, !dbg !243
  %13 = add nsw i32 %7, %12, !dbg !244
  %14 = getelementptr inbounds nuw %struct.s3, ptr %2, i32 0, i32 0, !dbg !245
  %15 = getelementptr inbounds [3 x i8], ptr %14, i64 0, i64 2, !dbg !246
  %16 = load i8, ptr %15, align 1, !dbg !246, !tbaa !240
  %17 = sext i8 %16 to i32, !dbg !246
  %18 = mul nsw i32 %17, 3, !dbg !247
  %19 = add nsw i32 %13, %18, !dbg !248
  ret i32 %19, !dbg !249
}

; Function Attrs: nounwind uwtable
define internal i64 @r8(i32 noundef %0) #3 !dbg !250 {
  %2 = alloca %struct.s8, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !256
    #dbg_declare(ptr %3, !254, !DIExpression(), !257)
    #dbg_declare(ptr %2, !255, !DIExpression(), !258)
  %4 = getelementptr inbounds nuw %struct.s8, ptr %2, i32 0, i32 0, !dbg !259
  %5 = load i32, ptr %3, align 4, !dbg !260, !tbaa !256
  store i32 %5, ptr %4, align 4, !dbg !261, !tbaa !126
  %6 = getelementptr inbounds nuw %struct.s8, ptr %2, i32 0, i32 1, !dbg !259
  %7 = load i32, ptr %3, align 4, !dbg !262, !tbaa !256
  %8 = mul nsw i32 %7, 2, !dbg !263
  store i32 %8, ptr %6, align 4, !dbg !261, !tbaa !129
  %9 = load i64, ptr %2, align 4, !dbg !264
  ret i64 %9, !dbg !265
}

; Function Attrs: nounwind uwtable
define internal { i64, i64 } @r16(i64 noundef %0) #3 !dbg !266 {
  %2 = alloca %struct.s16, align 8
  %3 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !272
    #dbg_declare(ptr %3, !270, !DIExpression(), !273)
    #dbg_declare(ptr %2, !271, !DIExpression(), !274)
  %4 = getelementptr inbounds nuw %struct.s16, ptr %2, i32 0, i32 0, !dbg !275
  %5 = load i64, ptr %3, align 8, !dbg !276, !tbaa !272
  store i64 %5, ptr %4, align 8, !dbg !277, !tbaa !131
  %6 = getelementptr inbounds nuw %struct.s16, ptr %2, i32 0, i32 1, !dbg !275
  %7 = load i64, ptr %3, align 8, !dbg !278, !tbaa !272
  %8 = sub nsw i64 0, %7, !dbg !279
  store i64 %8, ptr %6, align 8, !dbg !277, !tbaa !135
  %9 = load { i64, i64 }, ptr %2, align 8, !dbg !280
  ret { i64, i64 } %9, !dbg !281
}

; Function Attrs: nounwind uwtable
define internal void @r24(ptr dead_on_unwind noalias writable sret(%struct.s24) align 8 %0, i64 noundef %1) #3 !dbg !282 {
  %3 = alloca i64, align 8
  store i64 %1, ptr %3, align 8, !tbaa !272
    #dbg_declare(ptr %3, !286, !DIExpression(), !288)
    #dbg_declare(ptr %0, !287, !DIExpression(), !289)
  %4 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 0, !dbg !290
  %5 = load i64, ptr %3, align 8, !dbg !291, !tbaa !272
  store i64 %5, ptr %4, align 8, !dbg !292, !tbaa !137
  %6 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 1, !dbg !290
  %7 = load i64, ptr %3, align 8, !dbg !293, !tbaa !272
  %8 = add nsw i64 %7, 1, !dbg !294
  store i64 %8, ptr %6, align 8, !dbg !292, !tbaa !140
  %9 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 2, !dbg !290
  %10 = load i64, ptr %3, align 8, !dbg !295, !tbaa !272
  %11 = add nsw i64 %10, 2, !dbg !296
  store i64 %11, ptr %9, align 8, !dbg !292, !tbaa !142
  ret void, !dbg !297
}

; Function Attrs: nounwind uwtable
define internal <2 x float> @rf(float noundef %0) #0 !dbg !298 {
  %2 = alloca %struct.sf, align 4
  %3 = alloca float, align 4
  store float %0, ptr %3, align 4, !tbaa !304
    #dbg_declare(ptr %3, !302, !DIExpression(), !305)
    #dbg_declare(ptr %2, !303, !DIExpression(), !306)
  %4 = getelementptr inbounds nuw %struct.sf, ptr %2, i32 0, i32 0, !dbg !307
  %5 = load float, ptr %3, align 4, !dbg !308, !tbaa !304
  store float %5, ptr %4, align 4, !dbg !309, !tbaa !144
  %6 = getelementptr inbounds nuw %struct.sf, ptr %2, i32 0, i32 1, !dbg !307
  %7 = load float, ptr %3, align 4, !dbg !310, !tbaa !304
  %8 = fdiv float %7, 2.000000e+00, !dbg !311
  store float %8, ptr %6, align 4, !dbg !309, !tbaa !149
  %9 = load <2 x float>, ptr %2, align 4, !dbg !312
  ret <2 x float> %9, !dbg !313
}

; Function Attrs: nounwind uwtable
define internal { double, i64 } @rd(double noundef %0) #3 !dbg !314 {
  %2 = alloca %struct.sd, align 8
  %3 = alloca double, align 8
  store double %0, ptr %3, align 8, !tbaa !320
    #dbg_declare(ptr %3, !318, !DIExpression(), !321)
    #dbg_declare(ptr %2, !319, !DIExpression(), !322)
  %4 = getelementptr inbounds nuw %struct.sd, ptr %2, i32 0, i32 0, !dbg !323
  %5 = load double, ptr %3, align 8, !dbg !324, !tbaa !320
  store double %5, ptr %4, align 8, !dbg !325, !tbaa !152
  %6 = getelementptr inbounds nuw %struct.sd, ptr %2, i32 0, i32 1, !dbg !323
  store i64 7, ptr %6, align 8, !dbg !325, !tbaa !156
  %7 = load { double, i64 }, ptr %2, align 8, !dbg !326
  ret { double, i64 } %7, !dbg !327
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/structs/struct_by_value.c", directory: ".", checksumkind: CSK_MD5, checksum: "0f7bc71732789f93b623d270a017df86")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 28)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 26, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 368, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 46)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 21, type: !26, scopeLine: 21, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !29, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!28}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !{!30, !34, !39, !45, !51, !57, !63, !70, !71, !72, !73, !74}
!30 = !DILocalVariable(name: "a", scope: !25, file: !2, line: 22, type: !31)
!31 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s1", file: !2, line: 2, size: 8, elements: !32)
!32 = !{!33}
!33 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !31, file: !2, line: 2, baseType: !4, size: 8)
!34 = !DILocalVariable(name: "b", scope: !25, file: !2, line: 22, type: !35)
!35 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s8", file: !2, line: 3, size: 64, elements: !36)
!36 = !{!37, !38}
!37 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !35, file: !2, line: 3, baseType: !28, size: 32)
!38 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !35, file: !2, line: 3, baseType: !28, size: 32, offset: 32)
!39 = !DILocalVariable(name: "c", scope: !25, file: !2, line: 22, type: !40)
!40 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s16", file: !2, line: 4, size: 128, elements: !41)
!41 = !{!42, !44}
!42 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !40, file: !2, line: 4, baseType: !43, size: 64)
!43 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!44 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !40, file: !2, line: 4, baseType: !43, size: 64, offset: 64)
!45 = !DILocalVariable(name: "d", scope: !25, file: !2, line: 22, type: !46)
!46 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s24", file: !2, line: 5, size: 192, elements: !47)
!47 = !{!48, !49, !50}
!48 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !46, file: !2, line: 5, baseType: !43, size: 64)
!49 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !46, file: !2, line: 5, baseType: !43, size: 64, offset: 64)
!50 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !46, file: !2, line: 5, baseType: !43, size: 64, offset: 128)
!51 = !DILocalVariable(name: "e", scope: !25, file: !2, line: 23, type: !52)
!52 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sf", file: !2, line: 6, size: 64, elements: !53)
!53 = !{!54, !56}
!54 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !52, file: !2, line: 6, baseType: !55, size: 32)
!55 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!56 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !52, file: !2, line: 6, baseType: !55, size: 32, offset: 32)
!57 = !DILocalVariable(name: "g", scope: !25, file: !2, line: 23, type: !58)
!58 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sd", file: !2, line: 7, size: 128, elements: !59)
!59 = !{!60, !62}
!60 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !58, file: !2, line: 7, baseType: !61, size: 64)
!61 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!62 = !DIDerivedType(tag: DW_TAG_member, name: "n", scope: !58, file: !2, line: 7, baseType: !43, size: 64, offset: 64)
!63 = !DILocalVariable(name: "h", scope: !25, file: !2, line: 23, type: !64)
!64 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s3", file: !2, line: 8, size: 24, elements: !65)
!65 = !{!66}
!66 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !64, file: !2, line: 8, baseType: !67, size: 24)
!67 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !68)
!68 = !{!69}
!69 = !DISubrange(count: 3)
!70 = !DILocalVariable(name: "x", scope: !25, file: !2, line: 25, type: !35)
!71 = !DILocalVariable(name: "y", scope: !25, file: !2, line: 25, type: !40)
!72 = !DILocalVariable(name: "z", scope: !25, file: !2, line: 25, type: !46)
!73 = !DILocalVariable(name: "w", scope: !25, file: !2, line: 25, type: !52)
!74 = !DILocalVariable(name: "v", scope: !25, file: !2, line: 25, type: !58)
!75 = !DILocation(line: 22, column: 3, scope: !25)
!76 = !DILocation(line: 22, column: 13, scope: !25)
!77 = !DILocation(line: 22, column: 13, scope: !25, atomGroup: 1, atomRank: 1)
!78 = !DILocation(line: 22, column: 23, scope: !25)
!79 = !DILocation(line: 22, column: 33, scope: !25)
!80 = !DILocation(line: 22, column: 33, scope: !25, atomGroup: 2, atomRank: 1)
!81 = !DILocation(line: 22, column: 46, scope: !25)
!82 = !DILocation(line: 22, column: 57, scope: !25)
!83 = !DILocation(line: 22, column: 57, scope: !25, atomGroup: 3, atomRank: 1)
!84 = !DILocation(line: 22, column: 69, scope: !25)
!85 = !DILocation(line: 22, column: 80, scope: !25)
!86 = !DILocation(line: 22, column: 80, scope: !25, atomGroup: 4, atomRank: 1)
!87 = !DILocation(line: 23, column: 3, scope: !25)
!88 = !DILocation(line: 23, column: 13, scope: !25)
!89 = !DILocation(line: 23, column: 13, scope: !25, atomGroup: 5, atomRank: 1)
!90 = !DILocation(line: 23, column: 31, scope: !25)
!91 = !DILocation(line: 23, column: 41, scope: !25)
!92 = !DILocation(line: 23, column: 41, scope: !25, atomGroup: 6, atomRank: 1)
!93 = !DILocation(line: 23, column: 55, scope: !25)
!94 = !DILocation(line: 23, column: 65, scope: !25)
!95 = !DILocation(line: 23, column: 65, scope: !25, atomGroup: 7, atomRank: 1)
!96 = !DILocation(line: 24, column: 42, scope: !25)
!97 = !DILocation(line: 24, column: 49, scope: !25)
!98 = !DILocation(line: 24, column: 56, scope: !25)
!99 = !DILocation(line: 24, column: 64, scope: !25)
!100 = !DILocation(line: 24, column: 72, scope: !25)
!101 = !DILocation(line: 24, column: 79, scope: !25)
!102 = !DILocation(line: 24, column: 86, scope: !25)
!103 = !DILocation(line: 24, column: 3, scope: !25)
!104 = !DILocation(line: 25, column: 3, scope: !25)
!105 = !DILocation(line: 25, column: 13, scope: !25)
!106 = !DILocation(line: 25, column: 17, scope: !25, atomGroup: 8, atomRank: 2)
!107 = !DILocation(line: 25, column: 17, scope: !25, atomGroup: 8, atomRank: 1)
!108 = !DILocation(line: 25, column: 24, scope: !25)
!109 = !DILocation(line: 25, column: 35, scope: !25)
!110 = !DILocation(line: 25, column: 39, scope: !25)
!111 = !DILocation(line: 25, column: 39, scope: !25, atomGroup: 9, atomRank: 2)
!112 = !DILocation(line: 25, column: 39, scope: !25, atomGroup: 9, atomRank: 1)
!113 = !DILocation(line: 25, column: 47, scope: !25)
!114 = !DILocation(line: 25, column: 58, scope: !25)
!115 = !DILocation(line: 25, column: 62, scope: !25)
!116 = !DILocation(line: 25, column: 72, scope: !25)
!117 = !DILocation(line: 25, column: 82, scope: !25)
!118 = !DILocation(line: 25, column: 86, scope: !25, atomGroup: 10, atomRank: 2)
!119 = !DILocation(line: 25, column: 86, scope: !25, atomGroup: 10, atomRank: 1)
!120 = !DILocation(line: 25, column: 93, scope: !25)
!121 = !DILocation(line: 25, column: 103, scope: !25)
!122 = !DILocation(line: 25, column: 107, scope: !25)
!123 = !DILocation(line: 25, column: 107, scope: !25, atomGroup: 11, atomRank: 2)
!124 = !DILocation(line: 25, column: 107, scope: !25, atomGroup: 11, atomRank: 1)
!125 = !DILocation(line: 26, column: 62, scope: !25)
!126 = !{!127, !22, i64 0}
!127 = !{!"s8", !22, i64 0, !22, i64 4}
!128 = !DILocation(line: 26, column: 67, scope: !25)
!129 = !{!127, !22, i64 4}
!130 = !DILocation(line: 26, column: 72, scope: !25)
!131 = !{!132, !133, i64 0}
!132 = !{!"s16", !133, i64 0, !133, i64 8}
!133 = !{!"long", !23, i64 0}
!134 = !DILocation(line: 26, column: 77, scope: !25)
!135 = !{!132, !133, i64 8}
!136 = !DILocation(line: 26, column: 82, scope: !25)
!137 = !{!138, !133, i64 0}
!138 = !{!"s24", !133, i64 0, !133, i64 8, !133, i64 16}
!139 = !DILocation(line: 26, column: 87, scope: !25)
!140 = !{!138, !133, i64 8}
!141 = !DILocation(line: 26, column: 92, scope: !25)
!142 = !{!138, !133, i64 16}
!143 = !DILocation(line: 26, column: 97, scope: !25)
!144 = !{!145, !146, i64 0}
!145 = !{!"sf", !146, i64 0, !146, i64 4}
!146 = !{!"float", !23, i64 0}
!147 = !DILocation(line: 26, column: 95, scope: !25)
!148 = !DILocation(line: 26, column: 102, scope: !25)
!149 = !{!145, !146, i64 4}
!150 = !DILocation(line: 26, column: 100, scope: !25)
!151 = !DILocation(line: 26, column: 107, scope: !25)
!152 = !{!153, !154, i64 0}
!153 = !{!"sd", !154, i64 0, !133, i64 8}
!154 = !{!"double", !23, i64 0}
!155 = !DILocation(line: 26, column: 112, scope: !25)
!156 = !{!153, !133, i64 8}
!157 = !DILocation(line: 26, column: 3, scope: !25)
!158 = !DILocation(line: 28, column: 1, scope: !25)
!159 = !DILocation(line: 27, column: 3, scope: !25, atomGroup: 13, atomRank: 1)
!160 = !DISubprogram(name: "printf", scope: !161, file: !161, line: 370, type: !162, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!161 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!162 = !DISubroutineType(types: !163)
!163 = !{!28, !164, null}
!164 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !165)
!165 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !166, size: 64)
!166 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!167 = distinct !DISubprogram(name: "f1", scope: !2, file: !2, line: 9, type: !168, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !170, keyInstructions: true)
!168 = !DISubroutineType(types: !169)
!169 = !{!28, !31}
!170 = !{!171}
!171 = !DILocalVariable(name: "s", arg: 1, scope: !167, file: !2, line: 9, type: !31)
!172 = !DILocation(line: 9, column: 25, scope: !167)
!173 = !DILocation(line: 9, column: 39, scope: !167)
!174 = !{!175, !23, i64 0}
!175 = !{!"s1", !23, i64 0}
!176 = !DILocation(line: 9, column: 37, scope: !167)
!177 = !DILocation(line: 9, column: 41, scope: !167, atomGroup: 1, atomRank: 2)
!178 = !DILocation(line: 9, column: 30, scope: !167, atomGroup: 1, atomRank: 1)
!179 = distinct !DISubprogram(name: "f8", scope: !2, file: !2, line: 10, type: !180, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !182, keyInstructions: true)
!180 = !DISubroutineType(types: !181)
!181 = !{!28, !35}
!182 = !{!183}
!183 = !DILocalVariable(name: "s", arg: 1, scope: !179, file: !2, line: 10, type: !35)
!184 = !DILocation(line: 10, column: 25, scope: !179)
!185 = !DILocation(line: 10, column: 39, scope: !179)
!186 = !DILocation(line: 10, column: 45, scope: !179)
!187 = !DILocation(line: 10, column: 41, scope: !179, atomGroup: 1, atomRank: 2)
!188 = !DILocation(line: 10, column: 30, scope: !179, atomGroup: 1, atomRank: 1)
!189 = distinct !DISubprogram(name: "f16", scope: !2, file: !2, line: 11, type: !190, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !192, keyInstructions: true)
!190 = !DISubroutineType(types: !191)
!191 = !{!43, !40}
!192 = !{!193}
!193 = !DILocalVariable(name: "s", arg: 1, scope: !189, file: !2, line: 11, type: !40)
!194 = !DILocation(line: 11, column: 28, scope: !189)
!195 = !DILocation(line: 11, column: 42, scope: !189)
!196 = !DILocation(line: 11, column: 48, scope: !189)
!197 = !DILocation(line: 11, column: 44, scope: !189, atomGroup: 1, atomRank: 2)
!198 = !DILocation(line: 11, column: 33, scope: !189, atomGroup: 1, atomRank: 1)
!199 = distinct !DISubprogram(name: "f24", scope: !2, file: !2, line: 12, type: !200, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !202, keyInstructions: true)
!200 = !DISubroutineType(types: !201)
!201 = !{!43, !46}
!202 = !{!203}
!203 = !DILocalVariable(name: "s", arg: 1, scope: !199, file: !2, line: 12, type: !46)
!204 = !DILocation(line: 12, column: 28, scope: !199)
!205 = !DILocation(line: 12, column: 42, scope: !199)
!206 = !DILocation(line: 12, column: 48, scope: !199)
!207 = !DILocation(line: 12, column: 44, scope: !199)
!208 = !DILocation(line: 12, column: 54, scope: !199)
!209 = !DILocation(line: 12, column: 50, scope: !199, atomGroup: 1, atomRank: 2)
!210 = !DILocation(line: 12, column: 33, scope: !199, atomGroup: 1, atomRank: 1)
!211 = distinct !DISubprogram(name: "ff", scope: !2, file: !2, line: 13, type: !212, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !214, keyInstructions: true)
!212 = !DISubroutineType(types: !213)
!213 = !{!55, !52}
!214 = !{!215}
!215 = !DILocalVariable(name: "s", arg: 1, scope: !211, file: !2, line: 13, type: !52)
!216 = !DILocation(line: 13, column: 27, scope: !211)
!217 = !DILocation(line: 13, column: 41, scope: !211)
!218 = !DILocation(line: 13, column: 47, scope: !211)
!219 = !DILocation(line: 13, column: 43, scope: !211, atomGroup: 1, atomRank: 2)
!220 = !DILocation(line: 13, column: 32, scope: !211, atomGroup: 1, atomRank: 1)
!221 = distinct !DISubprogram(name: "fd", scope: !2, file: !2, line: 14, type: !222, scopeLine: 14, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !224, keyInstructions: true)
!222 = !DISubroutineType(types: !223)
!223 = !{!61, !58}
!224 = !{!225}
!225 = !DILocalVariable(name: "s", arg: 1, scope: !221, file: !2, line: 14, type: !58)
!226 = !DILocation(line: 14, column: 28, scope: !221)
!227 = !DILocation(line: 14, column: 42, scope: !221)
!228 = !DILocation(line: 14, column: 48, scope: !221)
!229 = !DILocation(line: 14, column: 46, scope: !221)
!230 = !DILocation(line: 14, column: 44, scope: !221, atomGroup: 1, atomRank: 2)
!231 = !DILocation(line: 14, column: 33, scope: !221, atomGroup: 1, atomRank: 1)
!232 = distinct !DISubprogram(name: "f3", scope: !2, file: !2, line: 15, type: !233, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !235, keyInstructions: true)
!233 = !DISubroutineType(types: !234)
!234 = !{!28, !64}
!235 = !{!236}
!236 = !DILocalVariable(name: "s", arg: 1, scope: !232, file: !2, line: 15, type: !64)
!237 = !DILocation(line: 15, column: 25, scope: !232)
!238 = !DILocation(line: 15, column: 39, scope: !232)
!239 = !DILocation(line: 15, column: 37, scope: !232)
!240 = !{!23, !23, i64 0}
!241 = !DILocation(line: 15, column: 48, scope: !232)
!242 = !DILocation(line: 15, column: 46, scope: !232)
!243 = !DILocation(line: 15, column: 53, scope: !232)
!244 = !DILocation(line: 15, column: 44, scope: !232)
!245 = !DILocation(line: 15, column: 61, scope: !232)
!246 = !DILocation(line: 15, column: 59, scope: !232)
!247 = !DILocation(line: 15, column: 66, scope: !232)
!248 = !DILocation(line: 15, column: 57, scope: !232, atomGroup: 1, atomRank: 2)
!249 = !DILocation(line: 15, column: 30, scope: !232, atomGroup: 1, atomRank: 1)
!250 = distinct !DISubprogram(name: "r8", scope: !2, file: !2, line: 16, type: !251, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !253, keyInstructions: true)
!251 = !DISubroutineType(types: !252)
!252 = !{!35, !28}
!253 = !{!254, !255}
!254 = !DILocalVariable(name: "a", arg: 1, scope: !250, file: !2, line: 16, type: !28)
!255 = !DILocalVariable(name: "s", scope: !250, file: !2, line: 16, type: !35)
!256 = !{!22, !22, i64 0}
!257 = !DILocation(line: 16, column: 25, scope: !250)
!258 = !DILocation(line: 16, column: 40, scope: !250)
!259 = !DILocation(line: 16, column: 44, scope: !250)
!260 = !DILocation(line: 16, column: 45, scope: !250, atomGroup: 1, atomRank: 2)
!261 = !DILocation(line: 16, column: 44, scope: !250, atomGroup: 1, atomRank: 1)
!262 = !DILocation(line: 16, column: 48, scope: !250)
!263 = !DILocation(line: 16, column: 50, scope: !250, atomGroup: 1, atomRank: 2)
!264 = !DILocation(line: 16, column: 56, scope: !250, atomGroup: 2, atomRank: 2)
!265 = !DILocation(line: 16, column: 56, scope: !250, atomGroup: 2, atomRank: 1)
!266 = distinct !DISubprogram(name: "r16", scope: !2, file: !2, line: 17, type: !267, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !269, keyInstructions: true)
!267 = !DISubroutineType(types: !268)
!268 = !{!40, !43}
!269 = !{!270, !271}
!270 = !DILocalVariable(name: "a", arg: 1, scope: !266, file: !2, line: 17, type: !43)
!271 = !DILocalVariable(name: "s", scope: !266, file: !2, line: 17, type: !40)
!272 = !{!133, !133, i64 0}
!273 = !DILocation(line: 17, column: 28, scope: !266)
!274 = !DILocation(line: 17, column: 44, scope: !266)
!275 = !DILocation(line: 17, column: 48, scope: !266)
!276 = !DILocation(line: 17, column: 49, scope: !266, atomGroup: 1, atomRank: 2)
!277 = !DILocation(line: 17, column: 48, scope: !266, atomGroup: 1, atomRank: 1)
!278 = !DILocation(line: 17, column: 53, scope: !266)
!279 = !DILocation(line: 17, column: 52, scope: !266, atomGroup: 1, atomRank: 2)
!280 = !DILocation(line: 17, column: 57, scope: !266, atomGroup: 2, atomRank: 2)
!281 = !DILocation(line: 17, column: 57, scope: !266, atomGroup: 2, atomRank: 1)
!282 = distinct !DISubprogram(name: "r24", scope: !2, file: !2, line: 18, type: !283, scopeLine: 18, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !285, keyInstructions: true)
!283 = !DISubroutineType(types: !284)
!284 = !{!46, !43}
!285 = !{!286, !287}
!286 = !DILocalVariable(name: "a", arg: 1, scope: !282, file: !2, line: 18, type: !43)
!287 = !DILocalVariable(name: "s", scope: !282, file: !2, line: 18, type: !46)
!288 = !DILocation(line: 18, column: 28, scope: !282)
!289 = !DILocation(line: 18, column: 44, scope: !282)
!290 = !DILocation(line: 18, column: 48, scope: !282)
!291 = !DILocation(line: 18, column: 49, scope: !282, atomGroup: 1, atomRank: 2)
!292 = !DILocation(line: 18, column: 48, scope: !282, atomGroup: 1, atomRank: 1)
!293 = !DILocation(line: 18, column: 52, scope: !282)
!294 = !DILocation(line: 18, column: 54, scope: !282, atomGroup: 1, atomRank: 2)
!295 = !DILocation(line: 18, column: 59, scope: !282)
!296 = !DILocation(line: 18, column: 61, scope: !282, atomGroup: 1, atomRank: 2)
!297 = !DILocation(line: 18, column: 67, scope: !282, atomGroup: 2, atomRank: 1)
!298 = distinct !DISubprogram(name: "rf", scope: !2, file: !2, line: 19, type: !299, scopeLine: 19, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !301, keyInstructions: true)
!299 = !DISubroutineType(types: !300)
!300 = !{!52, !55}
!301 = !{!302, !303}
!302 = !DILocalVariable(name: "a", arg: 1, scope: !298, file: !2, line: 19, type: !55)
!303 = !DILocalVariable(name: "s", scope: !298, file: !2, line: 19, type: !52)
!304 = !{!146, !146, i64 0}
!305 = !DILocation(line: 19, column: 27, scope: !298)
!306 = !DILocation(line: 19, column: 42, scope: !298)
!307 = !DILocation(line: 19, column: 46, scope: !298)
!308 = !DILocation(line: 19, column: 47, scope: !298, atomGroup: 1, atomRank: 2)
!309 = !DILocation(line: 19, column: 46, scope: !298, atomGroup: 1, atomRank: 1)
!310 = !DILocation(line: 19, column: 50, scope: !298)
!311 = !DILocation(line: 19, column: 52, scope: !298, atomGroup: 1, atomRank: 2)
!312 = !DILocation(line: 19, column: 58, scope: !298, atomGroup: 2, atomRank: 2)
!313 = !DILocation(line: 19, column: 58, scope: !298, atomGroup: 2, atomRank: 1)
!314 = distinct !DISubprogram(name: "rd", scope: !2, file: !2, line: 20, type: !315, scopeLine: 20, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !317, keyInstructions: true)
!315 = !DISubroutineType(types: !316)
!316 = !{!58, !61}
!317 = !{!318, !319}
!318 = !DILocalVariable(name: "a", arg: 1, scope: !314, file: !2, line: 20, type: !61)
!319 = !DILocalVariable(name: "s", scope: !314, file: !2, line: 20, type: !58)
!320 = !{!154, !154, i64 0}
!321 = !DILocation(line: 20, column: 28, scope: !314)
!322 = !DILocation(line: 20, column: 43, scope: !314)
!323 = !DILocation(line: 20, column: 47, scope: !314)
!324 = !DILocation(line: 20, column: 48, scope: !314, atomGroup: 1, atomRank: 2)
!325 = !DILocation(line: 20, column: 47, scope: !314, atomGroup: 1, atomRank: 1)
!326 = !DILocation(line: 20, column: 55, scope: !314, atomGroup: 2, atomRank: 2)
!327 = !DILocation(line: 20, column: 55, scope: !314, atomGroup: 2, atomRank: 1)
