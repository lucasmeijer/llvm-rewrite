; @source: tests/e2e/src/structs/struct_by_value.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !21 {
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
    #dbg_declare(ptr %2, !26, !DIExpression(), !30)
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %2, ptr align 1 @__const.main.a, i64 1, i1 false), !dbg !30
    #dbg_declare(ptr %3, !31, !DIExpression(), !36)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 4 @__const.main.b, i64 8, i1 false), !dbg !36
    #dbg_declare(ptr %4, !37, !DIExpression(), !43)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 8 @__const.main.c, i64 16, i1 false), !dbg !43
    #dbg_declare(ptr %5, !44, !DIExpression(), !50)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %5, ptr align 8 @__const.main.d, i64 24, i1 false), !dbg !50
    #dbg_declare(ptr %6, !51, !DIExpression(), !57)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %6, ptr align 4 @__const.main.e, i64 8, i1 false), !dbg !57
    #dbg_declare(ptr %7, !58, !DIExpression(), !64)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %7, ptr align 8 @__const.main.g, i64 16, i1 false), !dbg !64
    #dbg_declare(ptr %8, !65, !DIExpression(), !72)
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %8, ptr align 1 @__const.main.h, i64 3, i1 false), !dbg !72
  %15 = getelementptr inbounds nuw %struct.s1, ptr %2, i32 0, i32 0, !dbg !73
  %16 = load i8, ptr %15, align 1, !dbg !73
  %17 = call i32 @f1(i8 %16), !dbg !73
  %18 = load i64, ptr %3, align 4, !dbg !74
  %19 = call i32 @f8(i64 %18), !dbg !74
  %20 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 0, !dbg !75
  %21 = load i64, ptr %20, align 8, !dbg !75
  %22 = getelementptr inbounds nuw { i64, i64 }, ptr %4, i32 0, i32 1, !dbg !75
  %23 = load i64, ptr %22, align 8, !dbg !75
  %24 = call i64 @f16(i64 %21, i64 %23), !dbg !75
  %25 = call i64 @f24(ptr noundef byval(%struct.s24) align 8 %5), !dbg !76
  %26 = load <2 x float>, ptr %6, align 4, !dbg !77
  %27 = call float @ff(<2 x float> %26), !dbg !77
  %28 = fpext float %27 to double, !dbg !77
  %29 = getelementptr inbounds nuw { double, i64 }, ptr %7, i32 0, i32 0, !dbg !78
  %30 = load double, ptr %29, align 8, !dbg !78
  %31 = getelementptr inbounds nuw { double, i64 }, ptr %7, i32 0, i32 1, !dbg !78
  %32 = load i64, ptr %31, align 8, !dbg !78
  %33 = call double @fd(double %30, i64 %32), !dbg !78
  %34 = getelementptr inbounds nuw %struct.s3, ptr %8, i32 0, i32 0, !dbg !79
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %9, ptr align 1 %34, i64 3, i1 false), !dbg !79
  %35 = load i24, ptr %9, align 4, !dbg !79
  %36 = call i32 @f3(i24 %35), !dbg !79
  %37 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %17, i32 noundef %19, i64 noundef %24, i64 noundef %25, double noundef %28, double noundef %33, i32 noundef %36), !dbg !80
    #dbg_declare(ptr %10, !81, !DIExpression(), !82)
  %38 = call i64 @r8(i32 noundef 5), !dbg !83
  store i64 %38, ptr %10, align 4, !dbg !83
    #dbg_declare(ptr %11, !84, !DIExpression(), !85)
  %39 = call { i64, i64 } @r16(i64 noundef 9), !dbg !86
  %40 = getelementptr inbounds nuw { i64, i64 }, ptr %11, i32 0, i32 0, !dbg !86
  %41 = extractvalue { i64, i64 } %39, 0, !dbg !86
  store i64 %41, ptr %40, align 8, !dbg !86
  %42 = getelementptr inbounds nuw { i64, i64 }, ptr %11, i32 0, i32 1, !dbg !86
  %43 = extractvalue { i64, i64 } %39, 1, !dbg !86
  store i64 %43, ptr %42, align 8, !dbg !86
    #dbg_declare(ptr %12, !87, !DIExpression(), !88)
  call void @r24(ptr dead_on_unwind writable sret(%struct.s24) align 8 %12, i64 noundef 100), !dbg !89
    #dbg_declare(ptr %13, !90, !DIExpression(), !91)
  %44 = call <2 x float> @rf(float noundef 3.000000e+00), !dbg !92
  store <2 x float> %44, ptr %13, align 4, !dbg !92
    #dbg_declare(ptr %14, !93, !DIExpression(), !94)
  %45 = call { double, i64 } @rd(double noundef 5.000000e-01), !dbg !95
  %46 = getelementptr inbounds nuw { double, i64 }, ptr %14, i32 0, i32 0, !dbg !95
  %47 = extractvalue { double, i64 } %45, 0, !dbg !95
  store double %47, ptr %46, align 8, !dbg !95
  %48 = getelementptr inbounds nuw { double, i64 }, ptr %14, i32 0, i32 1, !dbg !95
  %49 = extractvalue { double, i64 } %45, 1, !dbg !95
  store i64 %49, ptr %48, align 8, !dbg !95
  %50 = getelementptr inbounds nuw %struct.s8, ptr %10, i32 0, i32 0, !dbg !96
  %51 = load i32, ptr %50, align 4, !dbg !96
  %52 = getelementptr inbounds nuw %struct.s8, ptr %10, i32 0, i32 1, !dbg !97
  %53 = load i32, ptr %52, align 4, !dbg !97
  %54 = getelementptr inbounds nuw %struct.s16, ptr %11, i32 0, i32 0, !dbg !98
  %55 = load i64, ptr %54, align 8, !dbg !98
  %56 = getelementptr inbounds nuw %struct.s16, ptr %11, i32 0, i32 1, !dbg !99
  %57 = load i64, ptr %56, align 8, !dbg !99
  %58 = getelementptr inbounds nuw %struct.s24, ptr %12, i32 0, i32 0, !dbg !100
  %59 = load i64, ptr %58, align 8, !dbg !100
  %60 = getelementptr inbounds nuw %struct.s24, ptr %12, i32 0, i32 1, !dbg !101
  %61 = load i64, ptr %60, align 8, !dbg !101
  %62 = getelementptr inbounds nuw %struct.s24, ptr %12, i32 0, i32 2, !dbg !102
  %63 = load i64, ptr %62, align 8, !dbg !102
  %64 = getelementptr inbounds nuw %struct.sf, ptr %13, i32 0, i32 0, !dbg !103
  %65 = load float, ptr %64, align 4, !dbg !103
  %66 = fpext float %65 to double, !dbg !104
  %67 = getelementptr inbounds nuw %struct.sf, ptr %13, i32 0, i32 1, !dbg !105
  %68 = load float, ptr %67, align 4, !dbg !105
  %69 = fpext float %68 to double, !dbg !106
  %70 = getelementptr inbounds nuw %struct.sd, ptr %14, i32 0, i32 0, !dbg !107
  %71 = load double, ptr %70, align 8, !dbg !107
  %72 = getelementptr inbounds nuw %struct.sd, ptr %14, i32 0, i32 1, !dbg !108
  %73 = load i64, ptr %72, align 8, !dbg !108
  %74 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %51, i32 noundef %53, i64 noundef %55, i64 noundef %57, i64 noundef %59, i64 noundef %61, i64 noundef %63, double noundef %66, double noundef %69, double noundef %71, i64 noundef %73), !dbg !109
  ret i32 0, !dbg !110
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define internal i32 @f1(i8 %0) #3 !dbg !111 {
  %2 = alloca %struct.s1, align 1
  %3 = getelementptr inbounds nuw %struct.s1, ptr %2, i32 0, i32 0
  store i8 %0, ptr %3, align 1
    #dbg_declare(ptr %2, !114, !DIExpression(), !115)
  %4 = getelementptr inbounds nuw %struct.s1, ptr %2, i32 0, i32 0, !dbg !116
  %5 = load i8, ptr %4, align 1, !dbg !116
  %6 = sext i8 %5 to i32, !dbg !117
  %7 = mul nsw i32 %6, 2, !dbg !118
  ret i32 %7, !dbg !119
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @f8(i64 %0) #3 !dbg !120 {
  %2 = alloca %struct.s8, align 4
  store i64 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !123, !DIExpression(), !124)
  %3 = getelementptr inbounds nuw %struct.s8, ptr %2, i32 0, i32 0, !dbg !125
  %4 = load i32, ptr %3, align 4, !dbg !125
  %5 = getelementptr inbounds nuw %struct.s8, ptr %2, i32 0, i32 1, !dbg !126
  %6 = load i32, ptr %5, align 4, !dbg !126
  %7 = sub nsw i32 %4, %6, !dbg !127
  ret i32 %7, !dbg !128
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @f16(i64 %0, i64 %1) #3 !dbg !129 {
  %3 = alloca %struct.s16, align 8
  %4 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 0
  store i64 %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 1
  store i64 %1, ptr %5, align 8
    #dbg_declare(ptr %3, !132, !DIExpression(), !133)
  %6 = getelementptr inbounds nuw %struct.s16, ptr %3, i32 0, i32 0, !dbg !134
  %7 = load i64, ptr %6, align 8, !dbg !134
  %8 = getelementptr inbounds nuw %struct.s16, ptr %3, i32 0, i32 1, !dbg !135
  %9 = load i64, ptr %8, align 8, !dbg !135
  %10 = mul nsw i64 %7, %9, !dbg !136
  ret i64 %10, !dbg !137
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @f24(ptr noundef byval(%struct.s24) align 8 %0) #3 !dbg !138 {
    #dbg_declare(ptr %0, !141, !DIExpression(), !142)
  %2 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 0, !dbg !143
  %3 = load i64, ptr %2, align 8, !dbg !143
  %4 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 1, !dbg !144
  %5 = load i64, ptr %4, align 8, !dbg !144
  %6 = add nsw i64 %3, %5, !dbg !145
  %7 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 2, !dbg !146
  %8 = load i64, ptr %7, align 8, !dbg !146
  %9 = add nsw i64 %6, %8, !dbg !147
  ret i64 %9, !dbg !148
}

; Function Attrs: noinline nounwind uwtable
define internal float @ff(<2 x float> %0) #0 !dbg !149 {
  %2 = alloca %struct.sf, align 4
  store <2 x float> %0, ptr %2, align 4
    #dbg_declare(ptr %2, !152, !DIExpression(), !153)
  %3 = getelementptr inbounds nuw %struct.sf, ptr %2, i32 0, i32 0, !dbg !154
  %4 = load float, ptr %3, align 4, !dbg !154
  %5 = getelementptr inbounds nuw %struct.sf, ptr %2, i32 0, i32 1, !dbg !155
  %6 = load float, ptr %5, align 4, !dbg !155
  %7 = fmul float %4, %6, !dbg !156
  ret float %7, !dbg !157
}

; Function Attrs: noinline nounwind uwtable
define internal double @fd(double %0, i64 %1) #3 !dbg !158 {
  %3 = alloca %struct.sd, align 8
  %4 = getelementptr inbounds nuw { double, i64 }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, i64 }, ptr %3, i32 0, i32 1
  store i64 %1, ptr %5, align 8
    #dbg_declare(ptr %3, !161, !DIExpression(), !162)
  %6 = getelementptr inbounds nuw %struct.sd, ptr %3, i32 0, i32 0, !dbg !163
  %7 = load double, ptr %6, align 8, !dbg !163
  %8 = getelementptr inbounds nuw %struct.sd, ptr %3, i32 0, i32 1, !dbg !164
  %9 = load i64, ptr %8, align 8, !dbg !164
  %10 = sitofp i64 %9 to double, !dbg !165
  %11 = fmul double %7, %10, !dbg !166
  ret double %11, !dbg !167
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @f3(i24 %0) #3 !dbg !168 {
  %2 = alloca %struct.s3, align 1
  %3 = getelementptr inbounds nuw %struct.s3, ptr %2, i32 0, i32 0
  store i24 %0, ptr %3, align 1
    #dbg_declare(ptr %2, !171, !DIExpression(), !172)
  %4 = getelementptr inbounds nuw %struct.s3, ptr %2, i32 0, i32 0, !dbg !173
  %5 = getelementptr inbounds [3 x i8], ptr %4, i64 0, i64 0, !dbg !174
  %6 = load i8, ptr %5, align 1, !dbg !174
  %7 = sext i8 %6 to i32, !dbg !174
  %8 = getelementptr inbounds nuw %struct.s3, ptr %2, i32 0, i32 0, !dbg !175
  %9 = getelementptr inbounds [3 x i8], ptr %8, i64 0, i64 1, !dbg !176
  %10 = load i8, ptr %9, align 1, !dbg !176
  %11 = sext i8 %10 to i32, !dbg !176
  %12 = mul nsw i32 %11, 2, !dbg !177
  %13 = add nsw i32 %7, %12, !dbg !178
  %14 = getelementptr inbounds nuw %struct.s3, ptr %2, i32 0, i32 0, !dbg !179
  %15 = getelementptr inbounds [3 x i8], ptr %14, i64 0, i64 2, !dbg !180
  %16 = load i8, ptr %15, align 1, !dbg !180
  %17 = sext i8 %16 to i32, !dbg !180
  %18 = mul nsw i32 %17, 3, !dbg !181
  %19 = add nsw i32 %13, %18, !dbg !182
  ret i32 %19, !dbg !183
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @r8(i32 noundef %0) #3 !dbg !184 {
  %2 = alloca %struct.s8, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !187, !DIExpression(), !188)
    #dbg_declare(ptr %2, !189, !DIExpression(), !190)
  %4 = getelementptr inbounds nuw %struct.s8, ptr %2, i32 0, i32 0, !dbg !191
  %5 = load i32, ptr %3, align 4, !dbg !192
  store i32 %5, ptr %4, align 4, !dbg !191
  %6 = getelementptr inbounds nuw %struct.s8, ptr %2, i32 0, i32 1, !dbg !191
  %7 = load i32, ptr %3, align 4, !dbg !193
  %8 = mul nsw i32 %7, 2, !dbg !194
  store i32 %8, ptr %6, align 4, !dbg !191
  %9 = load i64, ptr %2, align 4, !dbg !195
  ret i64 %9, !dbg !195
}

; Function Attrs: noinline nounwind uwtable
define internal { i64, i64 } @r16(i64 noundef %0) #3 !dbg !196 {
  %2 = alloca %struct.s16, align 8
  %3 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !199, !DIExpression(), !200)
    #dbg_declare(ptr %2, !201, !DIExpression(), !202)
  %4 = getelementptr inbounds nuw %struct.s16, ptr %2, i32 0, i32 0, !dbg !203
  %5 = load i64, ptr %3, align 8, !dbg !204
  store i64 %5, ptr %4, align 8, !dbg !203
  %6 = getelementptr inbounds nuw %struct.s16, ptr %2, i32 0, i32 1, !dbg !203
  %7 = load i64, ptr %3, align 8, !dbg !205
  %8 = sub nsw i64 0, %7, !dbg !206
  store i64 %8, ptr %6, align 8, !dbg !203
  %9 = load { i64, i64 }, ptr %2, align 8, !dbg !207
  ret { i64, i64 } %9, !dbg !207
}

; Function Attrs: noinline nounwind uwtable
define internal void @r24(ptr dead_on_unwind noalias writable sret(%struct.s24) align 8 %0, i64 noundef %1) #3 !dbg !208 {
  %3 = alloca i64, align 8
  store i64 %1, ptr %3, align 8
    #dbg_declare(ptr %3, !211, !DIExpression(), !212)
    #dbg_declare(ptr %0, !213, !DIExpression(), !214)
  %4 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 0, !dbg !215
  %5 = load i64, ptr %3, align 8, !dbg !216
  store i64 %5, ptr %4, align 8, !dbg !215
  %6 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 1, !dbg !215
  %7 = load i64, ptr %3, align 8, !dbg !217
  %8 = add nsw i64 %7, 1, !dbg !218
  store i64 %8, ptr %6, align 8, !dbg !215
  %9 = getelementptr inbounds nuw %struct.s24, ptr %0, i32 0, i32 2, !dbg !215
  %10 = load i64, ptr %3, align 8, !dbg !219
  %11 = add nsw i64 %10, 2, !dbg !220
  store i64 %11, ptr %9, align 8, !dbg !215
  ret void, !dbg !221
}

; Function Attrs: noinline nounwind uwtable
define internal <2 x float> @rf(float noundef %0) #0 !dbg !222 {
  %2 = alloca %struct.sf, align 4
  %3 = alloca float, align 4
  store float %0, ptr %3, align 4
    #dbg_declare(ptr %3, !225, !DIExpression(), !226)
    #dbg_declare(ptr %2, !227, !DIExpression(), !228)
  %4 = getelementptr inbounds nuw %struct.sf, ptr %2, i32 0, i32 0, !dbg !229
  %5 = load float, ptr %3, align 4, !dbg !230
  store float %5, ptr %4, align 4, !dbg !229
  %6 = getelementptr inbounds nuw %struct.sf, ptr %2, i32 0, i32 1, !dbg !229
  %7 = load float, ptr %3, align 4, !dbg !231
  %8 = fdiv float %7, 2.000000e+00, !dbg !232
  store float %8, ptr %6, align 4, !dbg !229
  %9 = load <2 x float>, ptr %2, align 4, !dbg !233
  ret <2 x float> %9, !dbg !233
}

; Function Attrs: noinline nounwind uwtable
define internal { double, i64 } @rd(double noundef %0) #3 !dbg !234 {
  %2 = alloca %struct.sd, align 8
  %3 = alloca double, align 8
  store double %0, ptr %3, align 8
    #dbg_declare(ptr %3, !237, !DIExpression(), !238)
    #dbg_declare(ptr %2, !239, !DIExpression(), !240)
  %4 = getelementptr inbounds nuw %struct.sd, ptr %2, i32 0, i32 0, !dbg !241
  %5 = load double, ptr %3, align 8, !dbg !242
  store double %5, ptr %4, align 8, !dbg !241
  %6 = getelementptr inbounds nuw %struct.sd, ptr %2, i32 0, i32 1, !dbg !241
  store i64 7, ptr %6, align 8, !dbg !241
  %7 = load { double, i64 }, ptr %2, align 8, !dbg !243
  ret { double, i64 } %7, !dbg !243
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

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
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 21, type: !22, scopeLine: 21, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !25)
!22 = !DISubroutineType(types: !23)
!23 = !{!24}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !{}
!26 = !DILocalVariable(name: "a", scope: !21, file: !2, line: 22, type: !27)
!27 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s1", file: !2, line: 2, size: 8, elements: !28)
!28 = !{!29}
!29 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !27, file: !2, line: 2, baseType: !4, size: 8)
!30 = !DILocation(line: 22, column: 13, scope: !21)
!31 = !DILocalVariable(name: "b", scope: !21, file: !2, line: 22, type: !32)
!32 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s8", file: !2, line: 3, size: 64, elements: !33)
!33 = !{!34, !35}
!34 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !32, file: !2, line: 3, baseType: !24, size: 32)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !32, file: !2, line: 3, baseType: !24, size: 32, offset: 32)
!36 = !DILocation(line: 22, column: 33, scope: !21)
!37 = !DILocalVariable(name: "c", scope: !21, file: !2, line: 22, type: !38)
!38 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s16", file: !2, line: 4, size: 128, elements: !39)
!39 = !{!40, !42}
!40 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !38, file: !2, line: 4, baseType: !41, size: 64)
!41 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!42 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !38, file: !2, line: 4, baseType: !41, size: 64, offset: 64)
!43 = !DILocation(line: 22, column: 57, scope: !21)
!44 = !DILocalVariable(name: "d", scope: !21, file: !2, line: 22, type: !45)
!45 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s24", file: !2, line: 5, size: 192, elements: !46)
!46 = !{!47, !48, !49}
!47 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !45, file: !2, line: 5, baseType: !41, size: 64)
!48 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !45, file: !2, line: 5, baseType: !41, size: 64, offset: 64)
!49 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !45, file: !2, line: 5, baseType: !41, size: 64, offset: 128)
!50 = !DILocation(line: 22, column: 80, scope: !21)
!51 = !DILocalVariable(name: "e", scope: !21, file: !2, line: 23, type: !52)
!52 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sf", file: !2, line: 6, size: 64, elements: !53)
!53 = !{!54, !56}
!54 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !52, file: !2, line: 6, baseType: !55, size: 32)
!55 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!56 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !52, file: !2, line: 6, baseType: !55, size: 32, offset: 32)
!57 = !DILocation(line: 23, column: 13, scope: !21)
!58 = !DILocalVariable(name: "g", scope: !21, file: !2, line: 23, type: !59)
!59 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sd", file: !2, line: 7, size: 128, elements: !60)
!60 = !{!61, !63}
!61 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !59, file: !2, line: 7, baseType: !62, size: 64)
!62 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!63 = !DIDerivedType(tag: DW_TAG_member, name: "n", scope: !59, file: !2, line: 7, baseType: !41, size: 64, offset: 64)
!64 = !DILocation(line: 23, column: 41, scope: !21)
!65 = !DILocalVariable(name: "h", scope: !21, file: !2, line: 23, type: !66)
!66 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s3", file: !2, line: 8, size: 24, elements: !67)
!67 = !{!68}
!68 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !66, file: !2, line: 8, baseType: !69, size: 24)
!69 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !70)
!70 = !{!71}
!71 = !DISubrange(count: 3)
!72 = !DILocation(line: 23, column: 65, scope: !21)
!73 = !DILocation(line: 24, column: 42, scope: !21)
!74 = !DILocation(line: 24, column: 49, scope: !21)
!75 = !DILocation(line: 24, column: 56, scope: !21)
!76 = !DILocation(line: 24, column: 64, scope: !21)
!77 = !DILocation(line: 24, column: 72, scope: !21)
!78 = !DILocation(line: 24, column: 79, scope: !21)
!79 = !DILocation(line: 24, column: 86, scope: !21)
!80 = !DILocation(line: 24, column: 3, scope: !21)
!81 = !DILocalVariable(name: "x", scope: !21, file: !2, line: 25, type: !32)
!82 = !DILocation(line: 25, column: 13, scope: !21)
!83 = !DILocation(line: 25, column: 17, scope: !21)
!84 = !DILocalVariable(name: "y", scope: !21, file: !2, line: 25, type: !38)
!85 = !DILocation(line: 25, column: 35, scope: !21)
!86 = !DILocation(line: 25, column: 39, scope: !21)
!87 = !DILocalVariable(name: "z", scope: !21, file: !2, line: 25, type: !45)
!88 = !DILocation(line: 25, column: 58, scope: !21)
!89 = !DILocation(line: 25, column: 62, scope: !21)
!90 = !DILocalVariable(name: "w", scope: !21, file: !2, line: 25, type: !52)
!91 = !DILocation(line: 25, column: 82, scope: !21)
!92 = !DILocation(line: 25, column: 86, scope: !21)
!93 = !DILocalVariable(name: "v", scope: !21, file: !2, line: 25, type: !59)
!94 = !DILocation(line: 25, column: 103, scope: !21)
!95 = !DILocation(line: 25, column: 107, scope: !21)
!96 = !DILocation(line: 26, column: 62, scope: !21)
!97 = !DILocation(line: 26, column: 67, scope: !21)
!98 = !DILocation(line: 26, column: 72, scope: !21)
!99 = !DILocation(line: 26, column: 77, scope: !21)
!100 = !DILocation(line: 26, column: 82, scope: !21)
!101 = !DILocation(line: 26, column: 87, scope: !21)
!102 = !DILocation(line: 26, column: 92, scope: !21)
!103 = !DILocation(line: 26, column: 97, scope: !21)
!104 = !DILocation(line: 26, column: 95, scope: !21)
!105 = !DILocation(line: 26, column: 102, scope: !21)
!106 = !DILocation(line: 26, column: 100, scope: !21)
!107 = !DILocation(line: 26, column: 107, scope: !21)
!108 = !DILocation(line: 26, column: 112, scope: !21)
!109 = !DILocation(line: 26, column: 3, scope: !21)
!110 = !DILocation(line: 27, column: 3, scope: !21)
!111 = distinct !DISubprogram(name: "f1", scope: !2, file: !2, line: 9, type: !112, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!112 = !DISubroutineType(types: !113)
!113 = !{!24, !27}
!114 = !DILocalVariable(name: "s", arg: 1, scope: !111, file: !2, line: 9, type: !27)
!115 = !DILocation(line: 9, column: 25, scope: !111)
!116 = !DILocation(line: 9, column: 39, scope: !111)
!117 = !DILocation(line: 9, column: 37, scope: !111)
!118 = !DILocation(line: 9, column: 41, scope: !111)
!119 = !DILocation(line: 9, column: 30, scope: !111)
!120 = distinct !DISubprogram(name: "f8", scope: !2, file: !2, line: 10, type: !121, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!121 = !DISubroutineType(types: !122)
!122 = !{!24, !32}
!123 = !DILocalVariable(name: "s", arg: 1, scope: !120, file: !2, line: 10, type: !32)
!124 = !DILocation(line: 10, column: 25, scope: !120)
!125 = !DILocation(line: 10, column: 39, scope: !120)
!126 = !DILocation(line: 10, column: 45, scope: !120)
!127 = !DILocation(line: 10, column: 41, scope: !120)
!128 = !DILocation(line: 10, column: 30, scope: !120)
!129 = distinct !DISubprogram(name: "f16", scope: !2, file: !2, line: 11, type: !130, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!130 = !DISubroutineType(types: !131)
!131 = !{!41, !38}
!132 = !DILocalVariable(name: "s", arg: 1, scope: !129, file: !2, line: 11, type: !38)
!133 = !DILocation(line: 11, column: 28, scope: !129)
!134 = !DILocation(line: 11, column: 42, scope: !129)
!135 = !DILocation(line: 11, column: 48, scope: !129)
!136 = !DILocation(line: 11, column: 44, scope: !129)
!137 = !DILocation(line: 11, column: 33, scope: !129)
!138 = distinct !DISubprogram(name: "f24", scope: !2, file: !2, line: 12, type: !139, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!139 = !DISubroutineType(types: !140)
!140 = !{!41, !45}
!141 = !DILocalVariable(name: "s", arg: 1, scope: !138, file: !2, line: 12, type: !45)
!142 = !DILocation(line: 12, column: 28, scope: !138)
!143 = !DILocation(line: 12, column: 42, scope: !138)
!144 = !DILocation(line: 12, column: 48, scope: !138)
!145 = !DILocation(line: 12, column: 44, scope: !138)
!146 = !DILocation(line: 12, column: 54, scope: !138)
!147 = !DILocation(line: 12, column: 50, scope: !138)
!148 = !DILocation(line: 12, column: 33, scope: !138)
!149 = distinct !DISubprogram(name: "ff", scope: !2, file: !2, line: 13, type: !150, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!150 = !DISubroutineType(types: !151)
!151 = !{!55, !52}
!152 = !DILocalVariable(name: "s", arg: 1, scope: !149, file: !2, line: 13, type: !52)
!153 = !DILocation(line: 13, column: 27, scope: !149)
!154 = !DILocation(line: 13, column: 41, scope: !149)
!155 = !DILocation(line: 13, column: 47, scope: !149)
!156 = !DILocation(line: 13, column: 43, scope: !149)
!157 = !DILocation(line: 13, column: 32, scope: !149)
!158 = distinct !DISubprogram(name: "fd", scope: !2, file: !2, line: 14, type: !159, scopeLine: 14, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!159 = !DISubroutineType(types: !160)
!160 = !{!62, !59}
!161 = !DILocalVariable(name: "s", arg: 1, scope: !158, file: !2, line: 14, type: !59)
!162 = !DILocation(line: 14, column: 28, scope: !158)
!163 = !DILocation(line: 14, column: 42, scope: !158)
!164 = !DILocation(line: 14, column: 48, scope: !158)
!165 = !DILocation(line: 14, column: 46, scope: !158)
!166 = !DILocation(line: 14, column: 44, scope: !158)
!167 = !DILocation(line: 14, column: 33, scope: !158)
!168 = distinct !DISubprogram(name: "f3", scope: !2, file: !2, line: 15, type: !169, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!169 = !DISubroutineType(types: !170)
!170 = !{!24, !66}
!171 = !DILocalVariable(name: "s", arg: 1, scope: !168, file: !2, line: 15, type: !66)
!172 = !DILocation(line: 15, column: 25, scope: !168)
!173 = !DILocation(line: 15, column: 39, scope: !168)
!174 = !DILocation(line: 15, column: 37, scope: !168)
!175 = !DILocation(line: 15, column: 48, scope: !168)
!176 = !DILocation(line: 15, column: 46, scope: !168)
!177 = !DILocation(line: 15, column: 53, scope: !168)
!178 = !DILocation(line: 15, column: 44, scope: !168)
!179 = !DILocation(line: 15, column: 61, scope: !168)
!180 = !DILocation(line: 15, column: 59, scope: !168)
!181 = !DILocation(line: 15, column: 66, scope: !168)
!182 = !DILocation(line: 15, column: 57, scope: !168)
!183 = !DILocation(line: 15, column: 30, scope: !168)
!184 = distinct !DISubprogram(name: "r8", scope: !2, file: !2, line: 16, type: !185, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!185 = !DISubroutineType(types: !186)
!186 = !{!32, !24}
!187 = !DILocalVariable(name: "a", arg: 1, scope: !184, file: !2, line: 16, type: !24)
!188 = !DILocation(line: 16, column: 25, scope: !184)
!189 = !DILocalVariable(name: "s", scope: !184, file: !2, line: 16, type: !32)
!190 = !DILocation(line: 16, column: 40, scope: !184)
!191 = !DILocation(line: 16, column: 44, scope: !184)
!192 = !DILocation(line: 16, column: 45, scope: !184)
!193 = !DILocation(line: 16, column: 48, scope: !184)
!194 = !DILocation(line: 16, column: 50, scope: !184)
!195 = !DILocation(line: 16, column: 56, scope: !184)
!196 = distinct !DISubprogram(name: "r16", scope: !2, file: !2, line: 17, type: !197, scopeLine: 17, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!197 = !DISubroutineType(types: !198)
!198 = !{!38, !41}
!199 = !DILocalVariable(name: "a", arg: 1, scope: !196, file: !2, line: 17, type: !41)
!200 = !DILocation(line: 17, column: 28, scope: !196)
!201 = !DILocalVariable(name: "s", scope: !196, file: !2, line: 17, type: !38)
!202 = !DILocation(line: 17, column: 44, scope: !196)
!203 = !DILocation(line: 17, column: 48, scope: !196)
!204 = !DILocation(line: 17, column: 49, scope: !196)
!205 = !DILocation(line: 17, column: 53, scope: !196)
!206 = !DILocation(line: 17, column: 52, scope: !196)
!207 = !DILocation(line: 17, column: 57, scope: !196)
!208 = distinct !DISubprogram(name: "r24", scope: !2, file: !2, line: 18, type: !209, scopeLine: 18, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!209 = !DISubroutineType(types: !210)
!210 = !{!45, !41}
!211 = !DILocalVariable(name: "a", arg: 1, scope: !208, file: !2, line: 18, type: !41)
!212 = !DILocation(line: 18, column: 28, scope: !208)
!213 = !DILocalVariable(name: "s", scope: !208, file: !2, line: 18, type: !45)
!214 = !DILocation(line: 18, column: 44, scope: !208)
!215 = !DILocation(line: 18, column: 48, scope: !208)
!216 = !DILocation(line: 18, column: 49, scope: !208)
!217 = !DILocation(line: 18, column: 52, scope: !208)
!218 = !DILocation(line: 18, column: 54, scope: !208)
!219 = !DILocation(line: 18, column: 59, scope: !208)
!220 = !DILocation(line: 18, column: 61, scope: !208)
!221 = !DILocation(line: 18, column: 67, scope: !208)
!222 = distinct !DISubprogram(name: "rf", scope: !2, file: !2, line: 19, type: !223, scopeLine: 19, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!223 = !DISubroutineType(types: !224)
!224 = !{!52, !55}
!225 = !DILocalVariable(name: "a", arg: 1, scope: !222, file: !2, line: 19, type: !55)
!226 = !DILocation(line: 19, column: 27, scope: !222)
!227 = !DILocalVariable(name: "s", scope: !222, file: !2, line: 19, type: !52)
!228 = !DILocation(line: 19, column: 42, scope: !222)
!229 = !DILocation(line: 19, column: 46, scope: !222)
!230 = !DILocation(line: 19, column: 47, scope: !222)
!231 = !DILocation(line: 19, column: 50, scope: !222)
!232 = !DILocation(line: 19, column: 52, scope: !222)
!233 = !DILocation(line: 19, column: 58, scope: !222)
!234 = distinct !DISubprogram(name: "rd", scope: !2, file: !2, line: 20, type: !235, scopeLine: 20, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !25)
!235 = !DISubroutineType(types: !236)
!236 = !{!59, !62}
!237 = !DILocalVariable(name: "a", arg: 1, scope: !234, file: !2, line: 20, type: !62)
!238 = !DILocation(line: 20, column: 28, scope: !234)
!239 = !DILocalVariable(name: "s", scope: !234, file: !2, line: 20, type: !59)
!240 = !DILocation(line: 20, column: 43, scope: !234)
!241 = !DILocation(line: 20, column: 47, scope: !234)
!242 = !DILocation(line: 20, column: 48, scope: !234)
!243 = !DILocation(line: 20, column: 55, scope: !234)
