; @source: tests/function/src/abi/struct_shapes.c
; @llc: -O0
; @driver: tests/function/src/abi/struct_shapes.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/struct_shapes.c'
source_filename = "tests/function/src/abi/struct_shapes.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.c1 = type { i8 }
%struct.c3 = type { i8, i8, i8 }
%struct.sh = type { i16, i8 }
%struct.ii = type { i32, i32 }
%struct.iii = type { i32, i32, i32 }
%struct.ll = type { i64, i64 }
%struct.lll = type { i64, i64, i64 }
%struct.ff = type { float, float }
%struct.fff = type { float, float, float }
%struct.dd = type { double, double }
%struct.id = type { i32, double }
%struct.di = type { double, i32 }
%struct.fi = type { float, i32 }
%struct.big = type { [10 x i32] }

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum_c1(i8 %0) #0 !dbg !13 {
  %2 = alloca %struct.c1, align 1
  %3 = getelementptr inbounds nuw %struct.c1, ptr %2, i32 0, i32 0
  store i8 %0, ptr %3, align 1
    #dbg_declare(ptr %2, !20, !DIExpression(), !21)
  %4 = getelementptr inbounds nuw %struct.c1, ptr %2, i32 0, i32 0, !dbg !22
  %5 = load i8, ptr %4, align 1, !dbg !22
  %6 = sext i8 %5 to i32, !dbg !23
  ret i32 %6, !dbg !24
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum_c3(i24 %0) #0 !dbg !25 {
  %2 = alloca %struct.c3, align 1
  store i24 %0, ptr %2, align 1
    #dbg_declare(ptr %2, !33, !DIExpression(), !34)
  %3 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 0, !dbg !35
  %4 = load i8, ptr %3, align 1, !dbg !35
  %5 = sext i8 %4 to i32, !dbg !36
  %6 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 1, !dbg !37
  %7 = load i8, ptr %6, align 1, !dbg !37
  %8 = sext i8 %7 to i32, !dbg !38
  %9 = mul nsw i32 %8, 3, !dbg !39
  %10 = add nsw i32 %5, %9, !dbg !40
  %11 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 2, !dbg !41
  %12 = load i8, ptr %11, align 1, !dbg !41
  %13 = sext i8 %12 to i32, !dbg !42
  %14 = mul nsw i32 %13, 5, !dbg !43
  %15 = add nsw i32 %10, %14, !dbg !44
  ret i32 %15, !dbg !45
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @sum_sh(i32 %0) #0 !dbg !46 {
  %2 = alloca %struct.sh, align 2
  store i32 %0, ptr %2, align 2
    #dbg_declare(ptr %2, !54, !DIExpression(), !55)
  %3 = getelementptr inbounds nuw %struct.sh, ptr %2, i32 0, i32 0, !dbg !56
  %4 = load i16, ptr %3, align 2, !dbg !56
  %5 = sext i16 %4 to i32, !dbg !57
  %6 = mul nsw i32 %5, 2, !dbg !58
  %7 = getelementptr inbounds nuw %struct.sh, ptr %2, i32 0, i32 1, !dbg !59
  %8 = load i8, ptr %7, align 2, !dbg !59
  %9 = sext i8 %8 to i32, !dbg !60
  %10 = add nsw i32 %6, %9, !dbg !61
  ret i32 %10, !dbg !62
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @sum_ii(i64 %0) #0 !dbg !63 {
  %2 = alloca %struct.ii, align 4
  store i64 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !70, !DIExpression(), !71)
  %3 = getelementptr inbounds nuw %struct.ii, ptr %2, i32 0, i32 0, !dbg !72
  %4 = load i32, ptr %3, align 4, !dbg !72
  %5 = sext i32 %4 to i64, !dbg !73
  %6 = mul nsw i64 %5, 7, !dbg !74
  %7 = getelementptr inbounds nuw %struct.ii, ptr %2, i32 0, i32 1, !dbg !75
  %8 = load i32, ptr %7, align 4, !dbg !75
  %9 = sext i32 %8 to i64, !dbg !76
  %10 = add nsw i64 %6, %9, !dbg !77
  ret i64 %10, !dbg !78
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @sum_iii(i64 %0, i32 %1) #0 !dbg !79 {
  %3 = alloca %struct.iii, align 4
  %4 = alloca { i64, i32 }, align 4
  %5 = getelementptr inbounds nuw { i64, i32 }, ptr %4, i32 0, i32 0
  store i64 %0, ptr %5, align 4
  %6 = getelementptr inbounds nuw { i64, i32 }, ptr %4, i32 0, i32 1
  store i32 %1, ptr %6, align 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 4 %4, i64 12, i1 false)
    #dbg_declare(ptr %3, !87, !DIExpression(), !88)
  %7 = getelementptr inbounds nuw %struct.iii, ptr %3, i32 0, i32 0, !dbg !89
  %8 = load i32, ptr %7, align 4, !dbg !89
  %9 = sext i32 %8 to i64, !dbg !90
  %10 = getelementptr inbounds nuw %struct.iii, ptr %3, i32 0, i32 1, !dbg !91
  %11 = load i32, ptr %10, align 4, !dbg !91
  %12 = sext i32 %11 to i64, !dbg !92
  %13 = mul nsw i64 %12, 2, !dbg !93
  %14 = add nsw i64 %9, %13, !dbg !94
  %15 = getelementptr inbounds nuw %struct.iii, ptr %3, i32 0, i32 2, !dbg !95
  %16 = load i32, ptr %15, align 4, !dbg !95
  %17 = sext i32 %16 to i64, !dbg !96
  %18 = mul nsw i64 %17, 3, !dbg !97
  %19 = add nsw i64 %14, %18, !dbg !98
  ret i64 %19, !dbg !99
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @sum_ll(i64 %0, i64 %1) #0 !dbg !100 {
  %3 = alloca %struct.ll, align 8
  %4 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 0
  store i64 %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 1
  store i64 %1, ptr %5, align 8
    #dbg_declare(ptr %3, !107, !DIExpression(), !108)
  %6 = getelementptr inbounds nuw %struct.ll, ptr %3, i32 0, i32 0, !dbg !109
  %7 = load i64, ptr %6, align 8, !dbg !109
  %8 = getelementptr inbounds nuw %struct.ll, ptr %3, i32 0, i32 1, !dbg !110
  %9 = load i64, ptr %8, align 8, !dbg !110
  %10 = sub nsw i64 %7, %9, !dbg !111
  ret i64 %10, !dbg !112
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @sum_lll(ptr noundef byval(%struct.lll) align 8 %0) #0 !dbg !113 {
    #dbg_declare(ptr %0, !121, !DIExpression(), !122)
  %2 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 0, !dbg !123
  %3 = load i64, ptr %2, align 8, !dbg !123
  %4 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 1, !dbg !124
  %5 = load i64, ptr %4, align 8, !dbg !124
  %6 = mul nsw i64 %5, 2, !dbg !125
  %7 = add nsw i64 %3, %6, !dbg !126
  %8 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 2, !dbg !127
  %9 = load i64, ptr %8, align 8, !dbg !127
  %10 = mul nsw i64 %9, 3, !dbg !128
  %11 = add nsw i64 %7, %10, !dbg !129
  ret i64 %11, !dbg !130
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @sum_ff(<2 x float> %0) #2 !dbg !131 {
  %2 = alloca %struct.ff, align 4
  store <2 x float> %0, ptr %2, align 4
    #dbg_declare(ptr %2, !140, !DIExpression(), !141)
  %3 = getelementptr inbounds nuw %struct.ff, ptr %2, i32 0, i32 0, !dbg !142
  %4 = load float, ptr %3, align 4, !dbg !142
  %5 = getelementptr inbounds nuw %struct.ff, ptr %2, i32 0, i32 1, !dbg !143
  %6 = load float, ptr %5, align 4, !dbg !143
  %7 = call float @llvm.fmuladd.f32(float %4, float 2.000000e+00, float %6), !dbg !144
  %8 = fpext float %7 to double, !dbg !145
  ret double %8, !dbg !146
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #3

; Function Attrs: noinline nounwind uwtable
define dso_local double @sum_fff(<2 x float> %0, float %1) #2 !dbg !147 {
  %3 = alloca %struct.fff, align 4
  %4 = alloca { <2 x float>, float }, align 4
  %5 = getelementptr inbounds nuw { <2 x float>, float }, ptr %4, i32 0, i32 0
  store <2 x float> %0, ptr %5, align 4
  %6 = getelementptr inbounds nuw { <2 x float>, float }, ptr %4, i32 0, i32 1
  store float %1, ptr %6, align 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 4 %4, i64 12, i1 false)
    #dbg_declare(ptr %3, !155, !DIExpression(), !156)
  %7 = getelementptr inbounds nuw %struct.fff, ptr %3, i32 0, i32 0, !dbg !157
  %8 = load float, ptr %7, align 4, !dbg !157
  %9 = getelementptr inbounds nuw %struct.fff, ptr %3, i32 0, i32 1, !dbg !158
  %10 = load float, ptr %9, align 4, !dbg !158
  %11 = call float @llvm.fmuladd.f32(float %10, float 2.000000e+00, float %8), !dbg !159
  %12 = getelementptr inbounds nuw %struct.fff, ptr %3, i32 0, i32 2, !dbg !160
  %13 = load float, ptr %12, align 4, !dbg !160
  %14 = call float @llvm.fmuladd.f32(float %13, float 3.000000e+00, float %11), !dbg !161
  %15 = fpext float %14 to double, !dbg !162
  ret double %15, !dbg !163
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @sum_dd(double %0, double %1) #0 !dbg !164 {
  %3 = alloca %struct.dd, align 8
  %4 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %3, !171, !DIExpression(), !172)
  %6 = getelementptr inbounds nuw %struct.dd, ptr %3, i32 0, i32 0, !dbg !173
  %7 = load double, ptr %6, align 8, !dbg !173
  %8 = fdiv double %7, 2.000000e+00, !dbg !174
  %9 = getelementptr inbounds nuw %struct.dd, ptr %3, i32 0, i32 1, !dbg !175
  %10 = load double, ptr %9, align 8, !dbg !175
  %11 = fadd double %8, %10, !dbg !176
  ret double %11, !dbg !177
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @sum_id(i32 %0, double %1) #0 !dbg !178 {
  %3 = alloca %struct.id, align 8
  %4 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 0
  store i32 %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %3, !185, !DIExpression(), !186)
  %6 = getelementptr inbounds nuw %struct.id, ptr %3, i32 0, i32 0, !dbg !187
  %7 = load i32, ptr %6, align 8, !dbg !187
  %8 = sitofp i32 %7 to double, !dbg !188
  %9 = getelementptr inbounds nuw %struct.id, ptr %3, i32 0, i32 1, !dbg !189
  %10 = load double, ptr %9, align 8, !dbg !189
  %11 = fadd double %8, %10, !dbg !190
  ret double %11, !dbg !191
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @sum_di(double %0, i32 %1) #0 !dbg !192 {
  %3 = alloca %struct.di, align 8
  %4 = getelementptr inbounds nuw { double, i32 }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, i32 }, ptr %3, i32 0, i32 1
  store i32 %1, ptr %5, align 8
    #dbg_declare(ptr %3, !199, !DIExpression(), !200)
  %6 = getelementptr inbounds nuw %struct.di, ptr %3, i32 0, i32 0, !dbg !201
  %7 = load double, ptr %6, align 8, !dbg !201
  %8 = getelementptr inbounds nuw %struct.di, ptr %3, i32 0, i32 1, !dbg !202
  %9 = load i32, ptr %8, align 8, !dbg !202
  %10 = sitofp i32 %9 to double, !dbg !203
  %11 = fmul double %7, %10, !dbg !204
  ret double %11, !dbg !205
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @sum_fi(i64 %0) #0 !dbg !206 {
  %2 = alloca %struct.fi, align 4
  store i64 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !213, !DIExpression(), !214)
  %3 = getelementptr inbounds nuw %struct.fi, ptr %2, i32 0, i32 0, !dbg !215
  %4 = load float, ptr %3, align 4, !dbg !215
  %5 = getelementptr inbounds nuw %struct.fi, ptr %2, i32 0, i32 1, !dbg !216
  %6 = load i32, ptr %5, align 4, !dbg !216
  %7 = sitofp i32 %6 to float, !dbg !217
  %8 = fsub float %4, %7, !dbg !218
  %9 = fpext float %8 to double, !dbg !219
  ret double %9, !dbg !220
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @sum_big(ptr noundef byval(%struct.big) align 8 %0) #0 !dbg !221 {
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
    #dbg_declare(ptr %0, !230, !DIExpression(), !231)
    #dbg_declare(ptr %2, !232, !DIExpression(), !233)
  store i64 0, ptr %2, align 8, !dbg !233
    #dbg_declare(ptr %3, !234, !DIExpression(), !236)
  store i32 0, ptr %3, align 4, !dbg !236
  br label %4, !dbg !237

4:                                                ; preds = %20, %1
  %5 = load i32, ptr %3, align 4, !dbg !238
  %6 = icmp slt i32 %5, 10, !dbg !240
  br i1 %6, label %7, label %23, !dbg !241

7:                                                ; preds = %4
  %8 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 0, !dbg !242
  %9 = load i32, ptr %3, align 4, !dbg !243
  %10 = sext i32 %9 to i64, !dbg !244
  %11 = getelementptr inbounds [10 x i32], ptr %8, i64 0, i64 %10, !dbg !244
  %12 = load i32, ptr %11, align 4, !dbg !244
  %13 = sext i32 %12 to i64, !dbg !245
  %14 = load i32, ptr %3, align 4, !dbg !246
  %15 = add nsw i32 %14, 1, !dbg !247
  %16 = sext i32 %15 to i64, !dbg !248
  %17 = mul nsw i64 %13, %16, !dbg !249
  %18 = load i64, ptr %2, align 8, !dbg !250
  %19 = add nsw i64 %18, %17, !dbg !250
  store i64 %19, ptr %2, align 8, !dbg !250
  br label %20, !dbg !251

20:                                               ; preds = %7
  %21 = load i32, ptr %3, align 4, !dbg !252
  %22 = add nsw i32 %21, 1, !dbg !252
  store i32 %22, ptr %3, align 4, !dbg !252
  br label %4, !dbg !253, !llvm.loop !254

23:                                               ; preds = %4
  %24 = load i64, ptr %2, align 8, !dbg !257
  ret i64 %24, !dbg !258
}

; Function Attrs: noinline nounwind uwtable
define dso_local i24 @mk_c3(i32 noundef %0) #0 !dbg !259 {
  %2 = alloca %struct.c3, align 1
  %3 = alloca i32, align 4
  %4 = alloca i24, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !262, !DIExpression(), !263)
    #dbg_declare(ptr %2, !264, !DIExpression(), !265)
  %5 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 0, !dbg !266
  %6 = load i32, ptr %3, align 4, !dbg !267
  %7 = trunc i32 %6 to i8, !dbg !268
  store i8 %7, ptr %5, align 1, !dbg !266
  %8 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 1, !dbg !266
  %9 = load i32, ptr %3, align 4, !dbg !269
  %10 = add nsw i32 %9, 1, !dbg !270
  %11 = trunc i32 %10 to i8, !dbg !271
  store i8 %11, ptr %8, align 1, !dbg !266
  %12 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 2, !dbg !266
  %13 = load i32, ptr %3, align 4, !dbg !272
  %14 = add nsw i32 %13, 2, !dbg !273
  %15 = trunc i32 %14 to i8, !dbg !274
  store i8 %15, ptr %12, align 1, !dbg !266
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %4, ptr align 1 %2, i64 3, i1 false), !dbg !275
  %16 = load i24, ptr %4, align 4, !dbg !275
  ret i24 %16, !dbg !275
}

; Function Attrs: noinline nounwind uwtable
define dso_local { i64, i32 } @mk_iii(i32 noundef %0) #0 !dbg !276 {
  %2 = alloca %struct.iii, align 4
  %3 = alloca i32, align 4
  %4 = alloca { i64, i32 }, align 8
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !279, !DIExpression(), !280)
    #dbg_declare(ptr %2, !281, !DIExpression(), !282)
  %5 = getelementptr inbounds nuw %struct.iii, ptr %2, i32 0, i32 0, !dbg !283
  %6 = load i32, ptr %3, align 4, !dbg !284
  store i32 %6, ptr %5, align 4, !dbg !283
  %7 = getelementptr inbounds nuw %struct.iii, ptr %2, i32 0, i32 1, !dbg !283
  %8 = load i32, ptr %3, align 4, !dbg !285
  %9 = sub nsw i32 0, %8, !dbg !286
  store i32 %9, ptr %7, align 4, !dbg !283
  %10 = getelementptr inbounds nuw %struct.iii, ptr %2, i32 0, i32 2, !dbg !283
  %11 = load i32, ptr %3, align 4, !dbg !287
  %12 = mul nsw i32 %11, 3, !dbg !288
  store i32 %12, ptr %10, align 4, !dbg !283
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 4 %2, i64 12, i1 false), !dbg !289
  %13 = load { i64, i32 }, ptr %4, align 8, !dbg !289
  ret { i64, i32 } %13, !dbg !289
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @mk_lll(ptr dead_on_unwind noalias writable sret(%struct.lll) align 8 %0, i64 noundef %1) #0 !dbg !290 {
  %3 = alloca i64, align 8
  store i64 %1, ptr %3, align 8
    #dbg_declare(ptr %3, !293, !DIExpression(), !294)
    #dbg_declare(ptr %0, !295, !DIExpression(), !296)
  %4 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 0, !dbg !297
  %5 = load i64, ptr %3, align 8, !dbg !298
  store i64 %5, ptr %4, align 8, !dbg !297
  %6 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 1, !dbg !297
  %7 = load i64, ptr %3, align 8, !dbg !299
  %8 = mul nsw i64 %7, 1048576, !dbg !300
  store i64 %8, ptr %6, align 8, !dbg !297
  %9 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 2, !dbg !297
  %10 = load i64, ptr %3, align 8, !dbg !301
  %11 = xor i64 %10, -1, !dbg !302
  store i64 %11, ptr %9, align 8, !dbg !297
  ret void, !dbg !303
}

; Function Attrs: noinline nounwind uwtable
define dso_local { <2 x float>, float } @mk_fff(float noundef %0) #0 !dbg !304 {
  %2 = alloca %struct.fff, align 4
  %3 = alloca float, align 4
  %4 = alloca { <2 x float>, float }, align 8
  store float %0, ptr %3, align 4
    #dbg_declare(ptr %3, !307, !DIExpression(), !308)
    #dbg_declare(ptr %2, !309, !DIExpression(), !310)
  %5 = getelementptr inbounds nuw %struct.fff, ptr %2, i32 0, i32 0, !dbg !311
  %6 = load float, ptr %3, align 4, !dbg !312
  store float %6, ptr %5, align 4, !dbg !311
  %7 = getelementptr inbounds nuw %struct.fff, ptr %2, i32 0, i32 1, !dbg !311
  %8 = load float, ptr %3, align 4, !dbg !313
  %9 = fmul float %8, 2.000000e+00, !dbg !314
  store float %9, ptr %7, align 4, !dbg !311
  %10 = getelementptr inbounds nuw %struct.fff, ptr %2, i32 0, i32 2, !dbg !311
  %11 = load float, ptr %3, align 4, !dbg !315
  %12 = fmul float %11, 4.000000e+00, !dbg !316
  store float %12, ptr %10, align 4, !dbg !311
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 4 %2, i64 12, i1 false), !dbg !317
  %13 = load { <2 x float>, float }, ptr %4, align 8, !dbg !317
  ret { <2 x float>, float } %13, !dbg !317
}

; Function Attrs: noinline nounwind uwtable
define dso_local { double, double } @mk_dd(double noundef %0) #0 !dbg !318 {
  %2 = alloca %struct.dd, align 8
  %3 = alloca double, align 8
  store double %0, ptr %3, align 8
    #dbg_declare(ptr %3, !321, !DIExpression(), !322)
    #dbg_declare(ptr %2, !323, !DIExpression(), !324)
  %4 = getelementptr inbounds nuw %struct.dd, ptr %2, i32 0, i32 0, !dbg !325
  %5 = load double, ptr %3, align 8, !dbg !326
  store double %5, ptr %4, align 8, !dbg !325
  %6 = getelementptr inbounds nuw %struct.dd, ptr %2, i32 0, i32 1, !dbg !325
  %7 = load double, ptr %3, align 8, !dbg !327
  %8 = fneg double %7, !dbg !328
  store double %8, ptr %6, align 8, !dbg !325
  %9 = load { double, double }, ptr %2, align 8, !dbg !329
  ret { double, double } %9, !dbg !329
}

; Function Attrs: noinline nounwind uwtable
define dso_local { i32, double } @mk_id(i32 noundef %0) #0 !dbg !330 {
  %2 = alloca %struct.id, align 8
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !333, !DIExpression(), !334)
    #dbg_declare(ptr %2, !335, !DIExpression(), !336)
  %4 = getelementptr inbounds nuw %struct.id, ptr %2, i32 0, i32 0, !dbg !337
  %5 = load i32, ptr %3, align 4, !dbg !338
  store i32 %5, ptr %4, align 8, !dbg !337
  %6 = getelementptr i8, ptr %2, i64 4, !dbg !337
  call void @llvm.memset.p0.i64(ptr align 4 %6, i8 0, i64 4, i1 false), !dbg !337
  %7 = getelementptr inbounds nuw %struct.id, ptr %2, i32 0, i32 1, !dbg !337
  %8 = load i32, ptr %3, align 4, !dbg !339
  %9 = sitofp i32 %8 to double, !dbg !339
  %10 = fdiv double %9, 4.000000e+00, !dbg !340
  store double %10, ptr %7, align 8, !dbg !337
  %11 = load { i32, double }, ptr %2, align 8, !dbg !341
  ret { i32, double } %11, !dbg !341
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: noinline nounwind uwtable
define dso_local { double, i32 } @mk_di(double noundef %0) #0 !dbg !342 {
  %2 = alloca %struct.di, align 8
  %3 = alloca double, align 8
  store double %0, ptr %3, align 8
    #dbg_declare(ptr %3, !345, !DIExpression(), !346)
    #dbg_declare(ptr %2, !347, !DIExpression(), !348)
  %4 = getelementptr inbounds nuw %struct.di, ptr %2, i32 0, i32 0, !dbg !349
  %5 = load double, ptr %3, align 8, !dbg !350
  store double %5, ptr %4, align 8, !dbg !349
  %6 = getelementptr inbounds nuw %struct.di, ptr %2, i32 0, i32 1, !dbg !349
  %7 = load double, ptr %3, align 8, !dbg !351
  %8 = fptosi double %7 to i32, !dbg !352
  %9 = mul nsw i32 %8, 2, !dbg !353
  store i32 %9, ptr %6, align 8, !dbg !349
  %10 = getelementptr i8, ptr %2, i64 12, !dbg !349
  call void @llvm.memset.p0.i64(ptr align 4 %10, i8 0, i64 4, i1 false), !dbg !349
  %11 = load { double, i32 }, ptr %2, align 8, !dbg !354
  ret { double, i32 } %11, !dbg !354
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @mk_big(ptr dead_on_unwind noalias writable sret(%struct.big) align 4 %0, i32 noundef %1) #0 !dbg !355 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %1, ptr %3, align 4
    #dbg_declare(ptr %3, !358, !DIExpression(), !359)
    #dbg_declare(ptr %0, !360, !DIExpression(), !361)
    #dbg_declare(ptr %4, !362, !DIExpression(), !364)
  store i32 0, ptr %4, align 4, !dbg !364
  br label %5, !dbg !365

5:                                                ; preds = %16, %2
  %6 = load i32, ptr %4, align 4, !dbg !366
  %7 = icmp slt i32 %6, 10, !dbg !368
  br i1 %7, label %8, label %19, !dbg !369

8:                                                ; preds = %5
  %9 = load i32, ptr %3, align 4, !dbg !370
  %10 = load i32, ptr %4, align 4, !dbg !371
  %11 = mul nsw i32 %9, %10, !dbg !372
  %12 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 0, !dbg !373
  %13 = load i32, ptr %4, align 4, !dbg !374
  %14 = sext i32 %13 to i64, !dbg !375
  %15 = getelementptr inbounds [10 x i32], ptr %12, i64 0, i64 %14, !dbg !375
  store i32 %11, ptr %15, align 4, !dbg !376
  br label %16, !dbg !375

16:                                               ; preds = %8
  %17 = load i32, ptr %4, align 4, !dbg !377
  %18 = add nsw i32 %17, 1, !dbg !377
  store i32 %18, ptr %4, align 4, !dbg !377
  br label %5, !dbg !378, !llvm.loop !379

19:                                               ; preds = %5
  ret void, !dbg !381
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @many(i64 %0, double %1, double %2, ptr noundef byval(%struct.lll) align 8 %3, i64 %4, <2 x float> %5, i32 %6, double %7, i64 %8, i64 %9, double %10, double %11, i64 %12) #2 !dbg !382 {
  %14 = alloca %struct.ii, align 4
  %15 = alloca %struct.dd, align 8
  %16 = alloca %struct.fi, align 4
  %17 = alloca %struct.ff, align 4
  %18 = alloca %struct.id, align 8
  %19 = alloca %struct.ll, align 8
  %20 = alloca %struct.dd, align 8
  %21 = alloca %struct.ii, align 4
  store i64 %0, ptr %14, align 4
  %22 = getelementptr inbounds nuw { double, double }, ptr %15, i32 0, i32 0
  store double %1, ptr %22, align 8
  %23 = getelementptr inbounds nuw { double, double }, ptr %15, i32 0, i32 1
  store double %2, ptr %23, align 8
  store i64 %4, ptr %16, align 4
  store <2 x float> %5, ptr %17, align 4
  %24 = getelementptr inbounds nuw { i32, double }, ptr %18, i32 0, i32 0
  store i32 %6, ptr %24, align 8
  %25 = getelementptr inbounds nuw { i32, double }, ptr %18, i32 0, i32 1
  store double %7, ptr %25, align 8
  %26 = getelementptr inbounds nuw { i64, i64 }, ptr %19, i32 0, i32 0
  store i64 %8, ptr %26, align 8
  %27 = getelementptr inbounds nuw { i64, i64 }, ptr %19, i32 0, i32 1
  store i64 %9, ptr %27, align 8
  %28 = getelementptr inbounds nuw { double, double }, ptr %20, i32 0, i32 0
  store double %10, ptr %28, align 8
  %29 = getelementptr inbounds nuw { double, double }, ptr %20, i32 0, i32 1
  store double %11, ptr %29, align 8
  store i64 %12, ptr %21, align 4
    #dbg_declare(ptr %14, !385, !DIExpression(), !386)
    #dbg_declare(ptr %15, !387, !DIExpression(), !388)
    #dbg_declare(ptr %3, !389, !DIExpression(), !390)
    #dbg_declare(ptr %16, !391, !DIExpression(), !392)
    #dbg_declare(ptr %17, !393, !DIExpression(), !394)
    #dbg_declare(ptr %18, !395, !DIExpression(), !396)
    #dbg_declare(ptr %19, !397, !DIExpression(), !398)
    #dbg_declare(ptr %20, !399, !DIExpression(), !400)
    #dbg_declare(ptr %21, !401, !DIExpression(), !402)
  %30 = getelementptr inbounds nuw %struct.ii, ptr %14, i32 0, i32 0, !dbg !403
  %31 = load i32, ptr %30, align 4, !dbg !403
  %32 = getelementptr inbounds nuw %struct.ii, ptr %14, i32 0, i32 1, !dbg !404
  %33 = load i32, ptr %32, align 4, !dbg !404
  %34 = add nsw i32 %31, %33, !dbg !405
  %35 = sitofp i32 %34 to double, !dbg !406
  %36 = getelementptr inbounds nuw %struct.dd, ptr %15, i32 0, i32 0, !dbg !407
  %37 = load double, ptr %36, align 8, !dbg !407
  %38 = fadd double %35, %37, !dbg !408
  %39 = getelementptr inbounds nuw %struct.dd, ptr %15, i32 0, i32 1, !dbg !409
  %40 = load double, ptr %39, align 8, !dbg !409
  %41 = fadd double %38, %40, !dbg !410
  %42 = getelementptr inbounds nuw %struct.lll, ptr %3, i32 0, i32 0, !dbg !411
  %43 = load i64, ptr %42, align 8, !dbg !411
  %44 = sitofp i64 %43 to double, !dbg !412
  %45 = fadd double %41, %44, !dbg !413
  %46 = getelementptr inbounds nuw %struct.lll, ptr %3, i32 0, i32 1, !dbg !414
  %47 = load i64, ptr %46, align 8, !dbg !414
  %48 = sitofp i64 %47 to double, !dbg !415
  %49 = fadd double %45, %48, !dbg !416
  %50 = getelementptr inbounds nuw %struct.lll, ptr %3, i32 0, i32 2, !dbg !417
  %51 = load i64, ptr %50, align 8, !dbg !417
  %52 = sitofp i64 %51 to double, !dbg !418
  %53 = fadd double %49, %52, !dbg !419
  %54 = getelementptr inbounds nuw %struct.fi, ptr %16, i32 0, i32 0, !dbg !420
  %55 = load float, ptr %54, align 4, !dbg !420
  %56 = fpext float %55 to double, !dbg !421
  %57 = fadd double %53, %56, !dbg !422
  %58 = getelementptr inbounds nuw %struct.fi, ptr %16, i32 0, i32 1, !dbg !423
  %59 = load i32, ptr %58, align 4, !dbg !423
  %60 = sitofp i32 %59 to double, !dbg !424
  %61 = fadd double %57, %60, !dbg !425
  %62 = getelementptr inbounds nuw %struct.ff, ptr %17, i32 0, i32 0, !dbg !426
  %63 = load float, ptr %62, align 4, !dbg !426
  %64 = fpext float %63 to double, !dbg !427
  %65 = fadd double %61, %64, !dbg !428
  %66 = getelementptr inbounds nuw %struct.ff, ptr %17, i32 0, i32 1, !dbg !429
  %67 = load float, ptr %66, align 4, !dbg !429
  %68 = fpext float %67 to double, !dbg !430
  %69 = fadd double %65, %68, !dbg !431
  %70 = getelementptr inbounds nuw %struct.id, ptr %18, i32 0, i32 0, !dbg !432
  %71 = load i32, ptr %70, align 8, !dbg !432
  %72 = sitofp i32 %71 to double, !dbg !433
  %73 = fadd double %69, %72, !dbg !434
  %74 = getelementptr inbounds nuw %struct.id, ptr %18, i32 0, i32 1, !dbg !435
  %75 = load double, ptr %74, align 8, !dbg !435
  %76 = fadd double %73, %75, !dbg !436
  %77 = getelementptr inbounds nuw %struct.ll, ptr %19, i32 0, i32 0, !dbg !437
  %78 = load i64, ptr %77, align 8, !dbg !437
  %79 = sitofp i64 %78 to double, !dbg !438
  %80 = fadd double %76, %79, !dbg !439
  %81 = getelementptr inbounds nuw %struct.ll, ptr %19, i32 0, i32 1, !dbg !440
  %82 = load i64, ptr %81, align 8, !dbg !440
  %83 = sitofp i64 %82 to double, !dbg !441
  %84 = fadd double %80, %83, !dbg !442
  %85 = getelementptr inbounds nuw %struct.dd, ptr %20, i32 0, i32 0, !dbg !443
  %86 = load double, ptr %85, align 8, !dbg !443
  %87 = fadd double %84, %86, !dbg !444
  %88 = getelementptr inbounds nuw %struct.dd, ptr %20, i32 0, i32 1, !dbg !445
  %89 = load double, ptr %88, align 8, !dbg !445
  %90 = fadd double %87, %89, !dbg !446
  %91 = getelementptr inbounds nuw %struct.ii, ptr %21, i32 0, i32 0, !dbg !447
  %92 = load i32, ptr %91, align 4, !dbg !447
  %93 = sitofp i32 %92 to double, !dbg !448
  %94 = fadd double %90, %93, !dbg !449
  %95 = getelementptr inbounds nuw %struct.ii, ptr %21, i32 0, i32 1, !dbg !450
  %96 = load i32, ptr %95, align 4, !dbg !450
  %97 = sitofp i32 %96 to double, !dbg !451
  %98 = fadd double %94, %97, !dbg !452
  ret double %98, !dbg !453
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!6, !7, !8, !9, !10, !11}
!llvm.ident = !{!12}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/struct_shapes.c", directory: ".", checksumkind: CSK_MD5, checksum: "fe72266d839d5bbb7760a530a9acc3c5")
!2 = !{!3, !4, !5}
!3 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{i32 7, !"Dwarf Version", i32 5}
!7 = !{i32 2, !"Debug Info Version", i32 3}
!8 = !{i32 8, !"PIC Level", i32 2}
!9 = !{i32 7, !"PIE Level", i32 2}
!10 = !{i32 7, !"uwtable", i32 2}
!11 = !{i32 7, !"frame-pointer", i32 2}
!12 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!13 = distinct !DISubprogram(name: "sum_c1", scope: !1, file: !1, line: 15, type: !14, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!14 = !DISubroutineType(types: !15)
!15 = !{!5, !16}
!16 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "c1", file: !1, line: 1, size: 8, elements: !17)
!17 = !{!18}
!18 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !16, file: !1, line: 1, baseType: !4, size: 8)
!19 = !{}
!20 = !DILocalVariable(name: "s", arg: 1, scope: !13, file: !1, line: 15, type: !16)
!21 = !DILocation(line: 15, column: 22, scope: !13)
!22 = !DILocation(line: 15, column: 36, scope: !13)
!23 = !DILocation(line: 15, column: 34, scope: !13)
!24 = !DILocation(line: 15, column: 27, scope: !13)
!25 = distinct !DISubprogram(name: "sum_c3", scope: !1, file: !1, line: 16, type: !26, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!26 = !DISubroutineType(types: !27)
!27 = !{!5, !28}
!28 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "c3", file: !1, line: 2, size: 24, elements: !29)
!29 = !{!30, !31, !32}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !28, file: !1, line: 2, baseType: !4, size: 8)
!31 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !28, file: !1, line: 2, baseType: !4, size: 8, offset: 8)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !28, file: !1, line: 2, baseType: !4, size: 8, offset: 16)
!33 = !DILocalVariable(name: "s", arg: 1, scope: !25, file: !1, line: 16, type: !28)
!34 = !DILocation(line: 16, column: 22, scope: !25)
!35 = !DILocation(line: 16, column: 36, scope: !25)
!36 = !DILocation(line: 16, column: 34, scope: !25)
!37 = !DILocation(line: 16, column: 42, scope: !25)
!38 = !DILocation(line: 16, column: 40, scope: !25)
!39 = !DILocation(line: 16, column: 44, scope: !25)
!40 = !DILocation(line: 16, column: 38, scope: !25)
!41 = !DILocation(line: 16, column: 52, scope: !25)
!42 = !DILocation(line: 16, column: 50, scope: !25)
!43 = !DILocation(line: 16, column: 54, scope: !25)
!44 = !DILocation(line: 16, column: 48, scope: !25)
!45 = !DILocation(line: 16, column: 27, scope: !25)
!46 = distinct !DISubprogram(name: "sum_sh", scope: !1, file: !1, line: 17, type: !47, scopeLine: 17, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!47 = !DISubroutineType(types: !48)
!48 = !{!5, !49}
!49 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sh", file: !1, line: 3, size: 32, elements: !50)
!50 = !{!51, !53}
!51 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !49, file: !1, line: 3, baseType: !52, size: 16)
!52 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!53 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !49, file: !1, line: 3, baseType: !4, size: 8, offset: 16)
!54 = !DILocalVariable(name: "s", arg: 1, scope: !46, file: !1, line: 17, type: !49)
!55 = !DILocation(line: 17, column: 22, scope: !46)
!56 = !DILocation(line: 17, column: 36, scope: !46)
!57 = !DILocation(line: 17, column: 34, scope: !46)
!58 = !DILocation(line: 17, column: 38, scope: !46)
!59 = !DILocation(line: 17, column: 46, scope: !46)
!60 = !DILocation(line: 17, column: 44, scope: !46)
!61 = !DILocation(line: 17, column: 42, scope: !46)
!62 = !DILocation(line: 17, column: 27, scope: !46)
!63 = distinct !DISubprogram(name: "sum_ii", scope: !1, file: !1, line: 18, type: !64, scopeLine: 18, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!64 = !DISubroutineType(types: !65)
!65 = !{!3, !66}
!66 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "ii", file: !1, line: 4, size: 64, elements: !67)
!67 = !{!68, !69}
!68 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !66, file: !1, line: 4, baseType: !5, size: 32)
!69 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !66, file: !1, line: 4, baseType: !5, size: 32, offset: 32)
!70 = !DILocalVariable(name: "s", arg: 1, scope: !63, file: !1, line: 18, type: !66)
!71 = !DILocation(line: 18, column: 23, scope: !63)
!72 = !DILocation(line: 18, column: 43, scope: !63)
!73 = !DILocation(line: 18, column: 35, scope: !63)
!74 = !DILocation(line: 18, column: 45, scope: !63)
!75 = !DILocation(line: 18, column: 53, scope: !63)
!76 = !DILocation(line: 18, column: 51, scope: !63)
!77 = !DILocation(line: 18, column: 49, scope: !63)
!78 = !DILocation(line: 18, column: 28, scope: !63)
!79 = distinct !DISubprogram(name: "sum_iii", scope: !1, file: !1, line: 19, type: !80, scopeLine: 19, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!80 = !DISubroutineType(types: !81)
!81 = !{!3, !82}
!82 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "iii", file: !1, line: 5, size: 96, elements: !83)
!83 = !{!84, !85, !86}
!84 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !82, file: !1, line: 5, baseType: !5, size: 32)
!85 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !82, file: !1, line: 5, baseType: !5, size: 32, offset: 32)
!86 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !82, file: !1, line: 5, baseType: !5, size: 32, offset: 64)
!87 = !DILocalVariable(name: "s", arg: 1, scope: !79, file: !1, line: 19, type: !82)
!88 = !DILocation(line: 19, column: 25, scope: !79)
!89 = !DILocation(line: 19, column: 39, scope: !79)
!90 = !DILocation(line: 19, column: 37, scope: !79)
!91 = !DILocation(line: 19, column: 45, scope: !79)
!92 = !DILocation(line: 19, column: 43, scope: !79)
!93 = !DILocation(line: 19, column: 47, scope: !79)
!94 = !DILocation(line: 19, column: 41, scope: !79)
!95 = !DILocation(line: 19, column: 56, scope: !79)
!96 = !DILocation(line: 19, column: 54, scope: !79)
!97 = !DILocation(line: 19, column: 58, scope: !79)
!98 = !DILocation(line: 19, column: 52, scope: !79)
!99 = !DILocation(line: 19, column: 30, scope: !79)
!100 = distinct !DISubprogram(name: "sum_ll", scope: !1, file: !1, line: 20, type: !101, scopeLine: 20, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!101 = !DISubroutineType(types: !102)
!102 = !{!3, !103}
!103 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "ll", file: !1, line: 6, size: 128, elements: !104)
!104 = !{!105, !106}
!105 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !103, file: !1, line: 6, baseType: !3, size: 64)
!106 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !103, file: !1, line: 6, baseType: !3, size: 64, offset: 64)
!107 = !DILocalVariable(name: "s", arg: 1, scope: !100, file: !1, line: 20, type: !103)
!108 = !DILocation(line: 20, column: 23, scope: !100)
!109 = !DILocation(line: 20, column: 37, scope: !100)
!110 = !DILocation(line: 20, column: 43, scope: !100)
!111 = !DILocation(line: 20, column: 39, scope: !100)
!112 = !DILocation(line: 20, column: 28, scope: !100)
!113 = distinct !DISubprogram(name: "sum_lll", scope: !1, file: !1, line: 21, type: !114, scopeLine: 21, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!114 = !DISubroutineType(types: !115)
!115 = !{!3, !116}
!116 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "lll", file: !1, line: 7, size: 192, elements: !117)
!117 = !{!118, !119, !120}
!118 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !116, file: !1, line: 7, baseType: !3, size: 64)
!119 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !116, file: !1, line: 7, baseType: !3, size: 64, offset: 64)
!120 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !116, file: !1, line: 7, baseType: !3, size: 64, offset: 128)
!121 = !DILocalVariable(name: "s", arg: 1, scope: !113, file: !1, line: 21, type: !116)
!122 = !DILocation(line: 21, column: 25, scope: !113)
!123 = !DILocation(line: 21, column: 39, scope: !113)
!124 = !DILocation(line: 21, column: 45, scope: !113)
!125 = !DILocation(line: 21, column: 47, scope: !113)
!126 = !DILocation(line: 21, column: 41, scope: !113)
!127 = !DILocation(line: 21, column: 55, scope: !113)
!128 = !DILocation(line: 21, column: 57, scope: !113)
!129 = !DILocation(line: 21, column: 51, scope: !113)
!130 = !DILocation(line: 21, column: 30, scope: !113)
!131 = distinct !DISubprogram(name: "sum_ff", scope: !1, file: !1, line: 22, type: !132, scopeLine: 22, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!132 = !DISubroutineType(types: !133)
!133 = !{!134, !135}
!134 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!135 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "ff", file: !1, line: 8, size: 64, elements: !136)
!136 = !{!137, !139}
!137 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !135, file: !1, line: 8, baseType: !138, size: 32)
!138 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!139 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !135, file: !1, line: 8, baseType: !138, size: 32, offset: 32)
!140 = !DILocalVariable(name: "s", arg: 1, scope: !131, file: !1, line: 22, type: !135)
!141 = !DILocation(line: 22, column: 25, scope: !131)
!142 = !DILocation(line: 22, column: 39, scope: !131)
!143 = !DILocation(line: 22, column: 49, scope: !131)
!144 = !DILocation(line: 22, column: 45, scope: !131)
!145 = !DILocation(line: 22, column: 37, scope: !131)
!146 = !DILocation(line: 22, column: 30, scope: !131)
!147 = distinct !DISubprogram(name: "sum_fff", scope: !1, file: !1, line: 23, type: !148, scopeLine: 23, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!148 = !DISubroutineType(types: !149)
!149 = !{!134, !150}
!150 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "fff", file: !1, line: 9, size: 96, elements: !151)
!151 = !{!152, !153, !154}
!152 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !150, file: !1, line: 9, baseType: !138, size: 32)
!153 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !150, file: !1, line: 9, baseType: !138, size: 32, offset: 32)
!154 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !150, file: !1, line: 9, baseType: !138, size: 32, offset: 64)
!155 = !DILocalVariable(name: "s", arg: 1, scope: !147, file: !1, line: 23, type: !150)
!156 = !DILocation(line: 23, column: 27, scope: !147)
!157 = !DILocation(line: 23, column: 41, scope: !147)
!158 = !DILocation(line: 23, column: 47, scope: !147)
!159 = !DILocation(line: 23, column: 43, scope: !147)
!160 = !DILocation(line: 23, column: 57, scope: !147)
!161 = !DILocation(line: 23, column: 53, scope: !147)
!162 = !DILocation(line: 23, column: 39, scope: !147)
!163 = !DILocation(line: 23, column: 32, scope: !147)
!164 = distinct !DISubprogram(name: "sum_dd", scope: !1, file: !1, line: 24, type: !165, scopeLine: 24, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!165 = !DISubroutineType(types: !166)
!166 = !{!134, !167}
!167 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "dd", file: !1, line: 10, size: 128, elements: !168)
!168 = !{!169, !170}
!169 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !167, file: !1, line: 10, baseType: !134, size: 64)
!170 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !167, file: !1, line: 10, baseType: !134, size: 64, offset: 64)
!171 = !DILocalVariable(name: "s", arg: 1, scope: !164, file: !1, line: 24, type: !167)
!172 = !DILocation(line: 24, column: 25, scope: !164)
!173 = !DILocation(line: 24, column: 39, scope: !164)
!174 = !DILocation(line: 24, column: 41, scope: !164)
!175 = !DILocation(line: 24, column: 49, scope: !164)
!176 = !DILocation(line: 24, column: 45, scope: !164)
!177 = !DILocation(line: 24, column: 30, scope: !164)
!178 = distinct !DISubprogram(name: "sum_id", scope: !1, file: !1, line: 25, type: !179, scopeLine: 25, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!179 = !DISubroutineType(types: !180)
!180 = !{!134, !181}
!181 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "id", file: !1, line: 11, size: 128, elements: !182)
!182 = !{!183, !184}
!183 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !181, file: !1, line: 11, baseType: !5, size: 32)
!184 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !181, file: !1, line: 11, baseType: !134, size: 64, offset: 64)
!185 = !DILocalVariable(name: "s", arg: 1, scope: !178, file: !1, line: 25, type: !181)
!186 = !DILocation(line: 25, column: 25, scope: !178)
!187 = !DILocation(line: 25, column: 39, scope: !178)
!188 = !DILocation(line: 25, column: 37, scope: !178)
!189 = !DILocation(line: 25, column: 45, scope: !178)
!190 = !DILocation(line: 25, column: 41, scope: !178)
!191 = !DILocation(line: 25, column: 30, scope: !178)
!192 = distinct !DISubprogram(name: "sum_di", scope: !1, file: !1, line: 26, type: !193, scopeLine: 26, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!193 = !DISubroutineType(types: !194)
!194 = !{!134, !195}
!195 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "di", file: !1, line: 12, size: 128, elements: !196)
!196 = !{!197, !198}
!197 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !195, file: !1, line: 12, baseType: !134, size: 64)
!198 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !195, file: !1, line: 12, baseType: !5, size: 32, offset: 64)
!199 = !DILocalVariable(name: "s", arg: 1, scope: !192, file: !1, line: 26, type: !195)
!200 = !DILocation(line: 26, column: 25, scope: !192)
!201 = !DILocation(line: 26, column: 39, scope: !192)
!202 = !DILocation(line: 26, column: 45, scope: !192)
!203 = !DILocation(line: 26, column: 43, scope: !192)
!204 = !DILocation(line: 26, column: 41, scope: !192)
!205 = !DILocation(line: 26, column: 30, scope: !192)
!206 = distinct !DISubprogram(name: "sum_fi", scope: !1, file: !1, line: 27, type: !207, scopeLine: 27, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!207 = !DISubroutineType(types: !208)
!208 = !{!134, !209}
!209 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "fi", file: !1, line: 13, size: 64, elements: !210)
!210 = !{!211, !212}
!211 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !209, file: !1, line: 13, baseType: !138, size: 32)
!212 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !209, file: !1, line: 13, baseType: !5, size: 32, offset: 32)
!213 = !DILocalVariable(name: "s", arg: 1, scope: !206, file: !1, line: 27, type: !209)
!214 = !DILocation(line: 27, column: 25, scope: !206)
!215 = !DILocation(line: 27, column: 39, scope: !206)
!216 = !DILocation(line: 27, column: 45, scope: !206)
!217 = !DILocation(line: 27, column: 43, scope: !206)
!218 = !DILocation(line: 27, column: 41, scope: !206)
!219 = !DILocation(line: 27, column: 37, scope: !206)
!220 = !DILocation(line: 27, column: 30, scope: !206)
!221 = distinct !DISubprogram(name: "sum_big", scope: !1, file: !1, line: 28, type: !222, scopeLine: 28, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!222 = !DISubroutineType(types: !223)
!223 = !{!3, !224}
!224 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "big", file: !1, line: 14, size: 320, elements: !225)
!225 = !{!226}
!226 = !DIDerivedType(tag: DW_TAG_member, name: "v", scope: !224, file: !1, line: 14, baseType: !227, size: 320)
!227 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 320, elements: !228)
!228 = !{!229}
!229 = !DISubrange(count: 10)
!230 = !DILocalVariable(name: "s", arg: 1, scope: !221, file: !1, line: 28, type: !224)
!231 = !DILocation(line: 28, column: 25, scope: !221)
!232 = !DILocalVariable(name: "t", scope: !221, file: !1, line: 28, type: !3)
!233 = !DILocation(line: 28, column: 35, scope: !221)
!234 = !DILocalVariable(name: "i", scope: !235, file: !1, line: 28, type: !5)
!235 = distinct !DILexicalBlock(scope: !221, file: !1, line: 28, column: 42)
!236 = !DILocation(line: 28, column: 51, scope: !235)
!237 = !DILocation(line: 28, column: 47, scope: !235)
!238 = !DILocation(line: 28, column: 58, scope: !239)
!239 = distinct !DILexicalBlock(scope: !235, file: !1, line: 28, column: 42)
!240 = !DILocation(line: 28, column: 60, scope: !239)
!241 = !DILocation(line: 28, column: 42, scope: !235)
!242 = !DILocation(line: 28, column: 84, scope: !239)
!243 = !DILocation(line: 28, column: 86, scope: !239)
!244 = !DILocation(line: 28, column: 82, scope: !239)
!245 = !DILocation(line: 28, column: 76, scope: !239)
!246 = !DILocation(line: 28, column: 92, scope: !239)
!247 = !DILocation(line: 28, column: 94, scope: !239)
!248 = !DILocation(line: 28, column: 91, scope: !239)
!249 = !DILocation(line: 28, column: 89, scope: !239)
!250 = !DILocation(line: 28, column: 73, scope: !239)
!251 = !DILocation(line: 28, column: 71, scope: !239)
!252 = !DILocation(line: 28, column: 67, scope: !239)
!253 = !DILocation(line: 28, column: 42, scope: !239)
!254 = distinct !{!254, !241, !255, !256}
!255 = !DILocation(line: 28, column: 97, scope: !235)
!256 = !{!"llvm.loop.mustprogress"}
!257 = !DILocation(line: 28, column: 107, scope: !221)
!258 = !DILocation(line: 28, column: 100, scope: !221)
!259 = distinct !DISubprogram(name: "mk_c3", scope: !1, file: !1, line: 29, type: !260, scopeLine: 29, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!260 = !DISubroutineType(types: !261)
!261 = !{!28, !5}
!262 = !DILocalVariable(name: "x", arg: 1, scope: !259, file: !1, line: 29, type: !5)
!263 = !DILocation(line: 29, column: 21, scope: !259)
!264 = !DILocalVariable(name: "s", scope: !259, file: !1, line: 29, type: !28)
!265 = !DILocation(line: 29, column: 36, scope: !259)
!266 = !DILocation(line: 29, column: 40, scope: !259)
!267 = !DILocation(line: 29, column: 47, scope: !259)
!268 = !DILocation(line: 29, column: 41, scope: !259)
!269 = !DILocation(line: 29, column: 57, scope: !259)
!270 = !DILocation(line: 29, column: 59, scope: !259)
!271 = !DILocation(line: 29, column: 50, scope: !259)
!272 = !DILocation(line: 29, column: 72, scope: !259)
!273 = !DILocation(line: 29, column: 74, scope: !259)
!274 = !DILocation(line: 29, column: 65, scope: !259)
!275 = !DILocation(line: 29, column: 81, scope: !259)
!276 = distinct !DISubprogram(name: "mk_iii", scope: !1, file: !1, line: 30, type: !277, scopeLine: 30, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!277 = !DISubroutineType(types: !278)
!278 = !{!82, !5}
!279 = !DILocalVariable(name: "x", arg: 1, scope: !276, file: !1, line: 30, type: !5)
!280 = !DILocation(line: 30, column: 23, scope: !276)
!281 = !DILocalVariable(name: "s", scope: !276, file: !1, line: 30, type: !82)
!282 = !DILocation(line: 30, column: 39, scope: !276)
!283 = !DILocation(line: 30, column: 43, scope: !276)
!284 = !DILocation(line: 30, column: 44, scope: !276)
!285 = !DILocation(line: 30, column: 48, scope: !276)
!286 = !DILocation(line: 30, column: 47, scope: !276)
!287 = !DILocation(line: 30, column: 51, scope: !276)
!288 = !DILocation(line: 30, column: 53, scope: !276)
!289 = !DILocation(line: 30, column: 59, scope: !276)
!290 = distinct !DISubprogram(name: "mk_lll", scope: !1, file: !1, line: 31, type: !291, scopeLine: 31, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!291 = !DISubroutineType(types: !292)
!292 = !{!116, !3}
!293 = !DILocalVariable(name: "x", arg: 1, scope: !290, file: !1, line: 31, type: !3)
!294 = !DILocation(line: 31, column: 24, scope: !290)
!295 = !DILocalVariable(name: "s", scope: !290, file: !1, line: 31, type: !116)
!296 = !DILocation(line: 31, column: 40, scope: !290)
!297 = !DILocation(line: 31, column: 44, scope: !290)
!298 = !DILocation(line: 31, column: 45, scope: !290)
!299 = !DILocation(line: 31, column: 48, scope: !290)
!300 = !DILocation(line: 31, column: 50, scope: !290)
!301 = !DILocation(line: 31, column: 65, scope: !290)
!302 = !DILocation(line: 31, column: 64, scope: !290)
!303 = !DILocation(line: 31, column: 69, scope: !290)
!304 = distinct !DISubprogram(name: "mk_fff", scope: !1, file: !1, line: 32, type: !305, scopeLine: 32, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!305 = !DISubroutineType(types: !306)
!306 = !{!150, !138}
!307 = !DILocalVariable(name: "x", arg: 1, scope: !304, file: !1, line: 32, type: !138)
!308 = !DILocation(line: 32, column: 25, scope: !304)
!309 = !DILocalVariable(name: "s", scope: !304, file: !1, line: 32, type: !150)
!310 = !DILocation(line: 32, column: 41, scope: !304)
!311 = !DILocation(line: 32, column: 45, scope: !304)
!312 = !DILocation(line: 32, column: 46, scope: !304)
!313 = !DILocation(line: 32, column: 49, scope: !304)
!314 = !DILocation(line: 32, column: 51, scope: !304)
!315 = !DILocation(line: 32, column: 56, scope: !304)
!316 = !DILocation(line: 32, column: 58, scope: !304)
!317 = !DILocation(line: 32, column: 64, scope: !304)
!318 = distinct !DISubprogram(name: "mk_dd", scope: !1, file: !1, line: 33, type: !319, scopeLine: 33, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!319 = !DISubroutineType(types: !320)
!320 = !{!167, !134}
!321 = !DILocalVariable(name: "x", arg: 1, scope: !318, file: !1, line: 33, type: !134)
!322 = !DILocation(line: 33, column: 24, scope: !318)
!323 = !DILocalVariable(name: "s", scope: !318, file: !1, line: 33, type: !167)
!324 = !DILocation(line: 33, column: 39, scope: !318)
!325 = !DILocation(line: 33, column: 43, scope: !318)
!326 = !DILocation(line: 33, column: 44, scope: !318)
!327 = !DILocation(line: 33, column: 48, scope: !318)
!328 = !DILocation(line: 33, column: 47, scope: !318)
!329 = !DILocation(line: 33, column: 52, scope: !318)
!330 = distinct !DISubprogram(name: "mk_id", scope: !1, file: !1, line: 34, type: !331, scopeLine: 34, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!331 = !DISubroutineType(types: !332)
!332 = !{!181, !5}
!333 = !DILocalVariable(name: "x", arg: 1, scope: !330, file: !1, line: 34, type: !5)
!334 = !DILocation(line: 34, column: 21, scope: !330)
!335 = !DILocalVariable(name: "s", scope: !330, file: !1, line: 34, type: !181)
!336 = !DILocation(line: 34, column: 36, scope: !330)
!337 = !DILocation(line: 34, column: 40, scope: !330)
!338 = !DILocation(line: 34, column: 41, scope: !330)
!339 = !DILocation(line: 34, column: 44, scope: !330)
!340 = !DILocation(line: 34, column: 46, scope: !330)
!341 = !DILocation(line: 34, column: 54, scope: !330)
!342 = distinct !DISubprogram(name: "mk_di", scope: !1, file: !1, line: 35, type: !343, scopeLine: 35, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!343 = !DISubroutineType(types: !344)
!344 = !{!195, !134}
!345 = !DILocalVariable(name: "x", arg: 1, scope: !342, file: !1, line: 35, type: !134)
!346 = !DILocation(line: 35, column: 24, scope: !342)
!347 = !DILocalVariable(name: "s", scope: !342, file: !1, line: 35, type: !195)
!348 = !DILocation(line: 35, column: 39, scope: !342)
!349 = !DILocation(line: 35, column: 43, scope: !342)
!350 = !DILocation(line: 35, column: 44, scope: !342)
!351 = !DILocation(line: 35, column: 52, scope: !342)
!352 = !DILocation(line: 35, column: 47, scope: !342)
!353 = !DILocation(line: 35, column: 54, scope: !342)
!354 = !DILocation(line: 35, column: 60, scope: !342)
!355 = distinct !DISubprogram(name: "mk_big", scope: !1, file: !1, line: 36, type: !356, scopeLine: 36, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!356 = !DISubroutineType(types: !357)
!357 = !{!224, !5}
!358 = !DILocalVariable(name: "x", arg: 1, scope: !355, file: !1, line: 36, type: !5)
!359 = !DILocation(line: 36, column: 23, scope: !355)
!360 = !DILocalVariable(name: "s", scope: !355, file: !1, line: 36, type: !224)
!361 = !DILocation(line: 36, column: 39, scope: !355)
!362 = !DILocalVariable(name: "i", scope: !363, file: !1, line: 36, type: !5)
!363 = distinct !DILexicalBlock(scope: !355, file: !1, line: 36, column: 42)
!364 = !DILocation(line: 36, column: 51, scope: !363)
!365 = !DILocation(line: 36, column: 47, scope: !363)
!366 = !DILocation(line: 36, column: 58, scope: !367)
!367 = distinct !DILexicalBlock(scope: !363, file: !1, line: 36, column: 42)
!368 = !DILocation(line: 36, column: 60, scope: !367)
!369 = !DILocation(line: 36, column: 42, scope: !363)
!370 = !DILocation(line: 36, column: 80, scope: !367)
!371 = !DILocation(line: 36, column: 84, scope: !367)
!372 = !DILocation(line: 36, column: 82, scope: !367)
!373 = !DILocation(line: 36, column: 73, scope: !367)
!374 = !DILocation(line: 36, column: 75, scope: !367)
!375 = !DILocation(line: 36, column: 71, scope: !367)
!376 = !DILocation(line: 36, column: 78, scope: !367)
!377 = !DILocation(line: 36, column: 67, scope: !367)
!378 = !DILocation(line: 36, column: 42, scope: !367)
!379 = distinct !{!379, !369, !380, !256}
!380 = !DILocation(line: 36, column: 84, scope: !363)
!381 = !DILocation(line: 36, column: 87, scope: !355)
!382 = distinct !DISubprogram(name: "many", scope: !1, file: !1, line: 37, type: !383, scopeLine: 37, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !19)
!383 = !DISubroutineType(types: !384)
!384 = !{!134, !66, !167, !116, !209, !135, !181, !103, !167, !66}
!385 = !DILocalVariable(name: "a", arg: 1, scope: !382, file: !1, line: 37, type: !66)
!386 = !DILocation(line: 37, column: 23, scope: !382)
!387 = !DILocalVariable(name: "b", arg: 2, scope: !382, file: !1, line: 37, type: !167)
!388 = !DILocation(line: 37, column: 36, scope: !382)
!389 = !DILocalVariable(name: "c", arg: 3, scope: !382, file: !1, line: 37, type: !116)
!390 = !DILocation(line: 37, column: 50, scope: !382)
!391 = !DILocalVariable(name: "d", arg: 4, scope: !382, file: !1, line: 37, type: !209)
!392 = !DILocation(line: 37, column: 63, scope: !382)
!393 = !DILocalVariable(name: "e", arg: 5, scope: !382, file: !1, line: 37, type: !135)
!394 = !DILocation(line: 37, column: 76, scope: !382)
!395 = !DILocalVariable(name: "f", arg: 6, scope: !382, file: !1, line: 37, type: !181)
!396 = !DILocation(line: 37, column: 89, scope: !382)
!397 = !DILocalVariable(name: "g", arg: 7, scope: !382, file: !1, line: 37, type: !103)
!398 = !DILocation(line: 37, column: 102, scope: !382)
!399 = !DILocalVariable(name: "h", arg: 8, scope: !382, file: !1, line: 37, type: !167)
!400 = !DILocation(line: 37, column: 115, scope: !382)
!401 = !DILocalVariable(name: "i", arg: 9, scope: !382, file: !1, line: 37, type: !66)
!402 = !DILocation(line: 37, column: 128, scope: !382)
!403 = !DILocation(line: 38, column: 12, scope: !382)
!404 = !DILocation(line: 38, column: 18, scope: !382)
!405 = !DILocation(line: 38, column: 14, scope: !382)
!406 = !DILocation(line: 38, column: 10, scope: !382)
!407 = !DILocation(line: 38, column: 24, scope: !382)
!408 = !DILocation(line: 38, column: 20, scope: !382)
!409 = !DILocation(line: 38, column: 30, scope: !382)
!410 = !DILocation(line: 38, column: 26, scope: !382)
!411 = !DILocation(line: 38, column: 36, scope: !382)
!412 = !DILocation(line: 38, column: 34, scope: !382)
!413 = !DILocation(line: 38, column: 32, scope: !382)
!414 = !DILocation(line: 38, column: 42, scope: !382)
!415 = !DILocation(line: 38, column: 40, scope: !382)
!416 = !DILocation(line: 38, column: 38, scope: !382)
!417 = !DILocation(line: 38, column: 48, scope: !382)
!418 = !DILocation(line: 38, column: 46, scope: !382)
!419 = !DILocation(line: 38, column: 44, scope: !382)
!420 = !DILocation(line: 38, column: 54, scope: !382)
!421 = !DILocation(line: 38, column: 52, scope: !382)
!422 = !DILocation(line: 38, column: 50, scope: !382)
!423 = !DILocation(line: 38, column: 60, scope: !382)
!424 = !DILocation(line: 38, column: 58, scope: !382)
!425 = !DILocation(line: 38, column: 56, scope: !382)
!426 = !DILocation(line: 38, column: 66, scope: !382)
!427 = !DILocation(line: 38, column: 64, scope: !382)
!428 = !DILocation(line: 38, column: 62, scope: !382)
!429 = !DILocation(line: 38, column: 72, scope: !382)
!430 = !DILocation(line: 38, column: 70, scope: !382)
!431 = !DILocation(line: 38, column: 68, scope: !382)
!432 = !DILocation(line: 38, column: 78, scope: !382)
!433 = !DILocation(line: 38, column: 76, scope: !382)
!434 = !DILocation(line: 38, column: 74, scope: !382)
!435 = !DILocation(line: 38, column: 84, scope: !382)
!436 = !DILocation(line: 38, column: 80, scope: !382)
!437 = !DILocation(line: 38, column: 90, scope: !382)
!438 = !DILocation(line: 38, column: 88, scope: !382)
!439 = !DILocation(line: 38, column: 86, scope: !382)
!440 = !DILocation(line: 38, column: 96, scope: !382)
!441 = !DILocation(line: 38, column: 94, scope: !382)
!442 = !DILocation(line: 38, column: 92, scope: !382)
!443 = !DILocation(line: 38, column: 102, scope: !382)
!444 = !DILocation(line: 38, column: 98, scope: !382)
!445 = !DILocation(line: 38, column: 108, scope: !382)
!446 = !DILocation(line: 38, column: 104, scope: !382)
!447 = !DILocation(line: 38, column: 114, scope: !382)
!448 = !DILocation(line: 38, column: 112, scope: !382)
!449 = !DILocation(line: 38, column: 110, scope: !382)
!450 = !DILocation(line: 38, column: 120, scope: !382)
!451 = !DILocation(line: 38, column: 118, scope: !382)
!452 = !DILocation(line: 38, column: 116, scope: !382)
!453 = !DILocation(line: 38, column: 3, scope: !382)
