; @source: tests/function/src/abi/struct_shapes.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/abi/struct_shapes.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @sum_c1(i8 %0) #0 !dbg !17 {
  %2 = alloca %struct.c1, align 1
  %3 = getelementptr inbounds nuw %struct.c1, ptr %2, i32 0, i32 0
  store i8 %0, ptr %3, align 1
    #dbg_declare(ptr %2, !24, !DIExpression(), !25)
  %4 = getelementptr inbounds nuw %struct.c1, ptr %2, i32 0, i32 0, !dbg !26
  %5 = load i8, ptr %4, align 1, !dbg !27, !tbaa !28
  %6 = sext i8 %5 to i32, !dbg !30
  ret i32 %6, !dbg !31
}

; Function Attrs: nounwind uwtable
define dso_local i32 @sum_c3(i24 %0) #0 !dbg !32 {
  %2 = alloca %struct.c3, align 1
  store i24 %0, ptr %2, align 1
    #dbg_declare(ptr %2, !41, !DIExpression(), !42)
  %3 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 0, !dbg !43
  %4 = load i8, ptr %3, align 1, !dbg !43, !tbaa !44
  %5 = sext i8 %4 to i32, !dbg !46
  %6 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 1, !dbg !47
  %7 = load i8, ptr %6, align 1, !dbg !47, !tbaa !48
  %8 = sext i8 %7 to i32, !dbg !49
  %9 = mul nsw i32 %8, 3, !dbg !50
  %10 = add nsw i32 %5, %9, !dbg !51
  %11 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 2, !dbg !52
  %12 = load i8, ptr %11, align 1, !dbg !52, !tbaa !53
  %13 = sext i8 %12 to i32, !dbg !54
  %14 = mul nsw i32 %13, 5, !dbg !55
  %15 = add nsw i32 %10, %14, !dbg !56
  ret i32 %15, !dbg !57
}

; Function Attrs: nounwind uwtable
define dso_local i32 @sum_sh(i32 %0) #0 !dbg !58 {
  %2 = alloca %struct.sh, align 2
  store i32 %0, ptr %2, align 2
    #dbg_declare(ptr %2, !67, !DIExpression(), !68)
  %3 = getelementptr inbounds nuw %struct.sh, ptr %2, i32 0, i32 0, !dbg !69
  %4 = load i16, ptr %3, align 2, !dbg !69, !tbaa !70
  %5 = sext i16 %4 to i32, !dbg !73
  %6 = mul nsw i32 %5, 2, !dbg !74
  %7 = getelementptr inbounds nuw %struct.sh, ptr %2, i32 0, i32 1, !dbg !75
  %8 = load i8, ptr %7, align 2, !dbg !75, !tbaa !76
  %9 = sext i8 %8 to i32, !dbg !77
  %10 = add nsw i32 %6, %9, !dbg !78
  ret i32 %10, !dbg !79
}

; Function Attrs: nounwind uwtable
define dso_local i64 @sum_ii(i64 %0) #0 !dbg !80 {
  %2 = alloca %struct.ii, align 4
  store i64 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !88, !DIExpression(), !89)
  %3 = getelementptr inbounds nuw %struct.ii, ptr %2, i32 0, i32 0, !dbg !90
  %4 = load i32, ptr %3, align 4, !dbg !90, !tbaa !91
  %5 = sext i32 %4 to i64, !dbg !93
  %6 = mul nsw i64 %5, 7, !dbg !94
  %7 = getelementptr inbounds nuw %struct.ii, ptr %2, i32 0, i32 1, !dbg !95
  %8 = load i32, ptr %7, align 4, !dbg !95, !tbaa !96
  %9 = sext i32 %8 to i64, !dbg !97
  %10 = add nsw i64 %6, %9, !dbg !98
  ret i64 %10, !dbg !99
}

; Function Attrs: nounwind uwtable
define dso_local i64 @sum_iii(i64 %0, i32 %1) #0 !dbg !100 {
  %3 = alloca %struct.iii, align 4
  %4 = alloca { i64, i32 }, align 4
  %5 = getelementptr inbounds nuw { i64, i32 }, ptr %4, i32 0, i32 0
  store i64 %0, ptr %5, align 4
  %6 = getelementptr inbounds nuw { i64, i32 }, ptr %4, i32 0, i32 1
  store i32 %1, ptr %6, align 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 4 %4, i64 12, i1 false)
    #dbg_declare(ptr %3, !109, !DIExpression(), !110)
  %7 = getelementptr inbounds nuw %struct.iii, ptr %3, i32 0, i32 0, !dbg !111
  %8 = load i32, ptr %7, align 4, !dbg !111, !tbaa !112
  %9 = sext i32 %8 to i64, !dbg !114
  %10 = getelementptr inbounds nuw %struct.iii, ptr %3, i32 0, i32 1, !dbg !115
  %11 = load i32, ptr %10, align 4, !dbg !115, !tbaa !116
  %12 = sext i32 %11 to i64, !dbg !117
  %13 = mul nsw i64 %12, 2, !dbg !118
  %14 = add nsw i64 %9, %13, !dbg !119
  %15 = getelementptr inbounds nuw %struct.iii, ptr %3, i32 0, i32 2, !dbg !120
  %16 = load i32, ptr %15, align 4, !dbg !120, !tbaa !121
  %17 = sext i32 %16 to i64, !dbg !122
  %18 = mul nsw i64 %17, 3, !dbg !123
  %19 = add nsw i64 %14, %18, !dbg !124
  ret i64 %19, !dbg !125
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nounwind uwtable
define dso_local i64 @sum_ll(i64 %0, i64 %1) #0 !dbg !126 {
  %3 = alloca %struct.ll, align 8
  %4 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 0
  store i64 %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { i64, i64 }, ptr %3, i32 0, i32 1
  store i64 %1, ptr %5, align 8
    #dbg_declare(ptr %3, !134, !DIExpression(), !135)
  %6 = getelementptr inbounds nuw %struct.ll, ptr %3, i32 0, i32 0, !dbg !136
  %7 = load i64, ptr %6, align 8, !dbg !136, !tbaa !137
  %8 = getelementptr inbounds nuw %struct.ll, ptr %3, i32 0, i32 1, !dbg !140
  %9 = load i64, ptr %8, align 8, !dbg !140, !tbaa !141
  %10 = sub nsw i64 %7, %9, !dbg !142
  ret i64 %10, !dbg !143
}

; Function Attrs: nounwind uwtable
define dso_local i64 @sum_lll(ptr noundef byval(%struct.lll) align 8 %0) #0 !dbg !144 {
    #dbg_declare(ptr %0, !153, !DIExpression(), !154)
  %2 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 0, !dbg !155
  %3 = load i64, ptr %2, align 8, !dbg !155, !tbaa !156
  %4 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 1, !dbg !158
  %5 = load i64, ptr %4, align 8, !dbg !158, !tbaa !159
  %6 = mul nsw i64 %5, 2, !dbg !160
  %7 = add nsw i64 %3, %6, !dbg !161
  %8 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 2, !dbg !162
  %9 = load i64, ptr %8, align 8, !dbg !162, !tbaa !163
  %10 = mul nsw i64 %9, 3, !dbg !164
  %11 = add nsw i64 %7, %10, !dbg !165
  ret i64 %11, !dbg !166
}

; Function Attrs: nounwind uwtable
define dso_local double @sum_ff(<2 x float> %0) #2 !dbg !167 {
  %2 = alloca %struct.ff, align 4
  store <2 x float> %0, ptr %2, align 4
    #dbg_declare(ptr %2, !177, !DIExpression(), !178)
  %3 = getelementptr inbounds nuw %struct.ff, ptr %2, i32 0, i32 0, !dbg !179
  %4 = load float, ptr %3, align 4, !dbg !179, !tbaa !180
  %5 = getelementptr inbounds nuw %struct.ff, ptr %2, i32 0, i32 1, !dbg !183
  %6 = load float, ptr %5, align 4, !dbg !183, !tbaa !184
  %7 = call float @llvm.fmuladd.f32(float %4, float 2.000000e+00, float %6), !dbg !185
  %8 = fpext float %7 to double, !dbg !186
  ret double %8, !dbg !187
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #3

; Function Attrs: nounwind uwtable
define dso_local double @sum_fff(<2 x float> %0, float %1) #2 !dbg !188 {
  %3 = alloca %struct.fff, align 4
  %4 = alloca { <2 x float>, float }, align 4
  %5 = getelementptr inbounds nuw { <2 x float>, float }, ptr %4, i32 0, i32 0
  store <2 x float> %0, ptr %5, align 4
  %6 = getelementptr inbounds nuw { <2 x float>, float }, ptr %4, i32 0, i32 1
  store float %1, ptr %6, align 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 4 %4, i64 12, i1 false)
    #dbg_declare(ptr %3, !197, !DIExpression(), !198)
  %7 = getelementptr inbounds nuw %struct.fff, ptr %3, i32 0, i32 0, !dbg !199
  %8 = load float, ptr %7, align 4, !dbg !199, !tbaa !200
  %9 = getelementptr inbounds nuw %struct.fff, ptr %3, i32 0, i32 1, !dbg !202
  %10 = load float, ptr %9, align 4, !dbg !202, !tbaa !203
  %11 = call float @llvm.fmuladd.f32(float %10, float 2.000000e+00, float %8), !dbg !204
  %12 = getelementptr inbounds nuw %struct.fff, ptr %3, i32 0, i32 2, !dbg !205
  %13 = load float, ptr %12, align 4, !dbg !205, !tbaa !206
  %14 = call float @llvm.fmuladd.f32(float %13, float 3.000000e+00, float %11), !dbg !207
  %15 = fpext float %14 to double, !dbg !208
  ret double %15, !dbg !209
}

; Function Attrs: nounwind uwtable
define dso_local double @sum_dd(double %0, double %1) #0 !dbg !210 {
  %3 = alloca %struct.dd, align 8
  %4 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %3, !218, !DIExpression(), !219)
  %6 = getelementptr inbounds nuw %struct.dd, ptr %3, i32 0, i32 0, !dbg !220
  %7 = load double, ptr %6, align 8, !dbg !220, !tbaa !221
  %8 = fdiv double %7, 2.000000e+00, !dbg !224
  %9 = getelementptr inbounds nuw %struct.dd, ptr %3, i32 0, i32 1, !dbg !225
  %10 = load double, ptr %9, align 8, !dbg !225, !tbaa !226
  %11 = fadd double %8, %10, !dbg !227
  ret double %11, !dbg !228
}

; Function Attrs: nounwind uwtable
define dso_local double @sum_id(i32 %0, double %1) #0 !dbg !229 {
  %3 = alloca %struct.id, align 8
  %4 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 0
  store i32 %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %3, !237, !DIExpression(), !238)
  %6 = getelementptr inbounds nuw %struct.id, ptr %3, i32 0, i32 0, !dbg !239
  %7 = load i32, ptr %6, align 8, !dbg !239, !tbaa !240
  %8 = sitofp i32 %7 to double, !dbg !242
  %9 = getelementptr inbounds nuw %struct.id, ptr %3, i32 0, i32 1, !dbg !243
  %10 = load double, ptr %9, align 8, !dbg !243, !tbaa !244
  %11 = fadd double %8, %10, !dbg !245
  ret double %11, !dbg !246
}

; Function Attrs: nounwind uwtable
define dso_local double @sum_di(double %0, i32 %1) #0 !dbg !247 {
  %3 = alloca %struct.di, align 8
  %4 = getelementptr inbounds nuw { double, i32 }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, i32 }, ptr %3, i32 0, i32 1
  store i32 %1, ptr %5, align 8
    #dbg_declare(ptr %3, !255, !DIExpression(), !256)
  %6 = getelementptr inbounds nuw %struct.di, ptr %3, i32 0, i32 0, !dbg !257
  %7 = load double, ptr %6, align 8, !dbg !257, !tbaa !258
  %8 = getelementptr inbounds nuw %struct.di, ptr %3, i32 0, i32 1, !dbg !260
  %9 = load i32, ptr %8, align 8, !dbg !260, !tbaa !261
  %10 = sitofp i32 %9 to double, !dbg !262
  %11 = fmul double %7, %10, !dbg !263
  ret double %11, !dbg !264
}

; Function Attrs: nounwind uwtable
define dso_local double @sum_fi(i64 %0) #0 !dbg !265 {
  %2 = alloca %struct.fi, align 4
  store i64 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !273, !DIExpression(), !274)
  %3 = getelementptr inbounds nuw %struct.fi, ptr %2, i32 0, i32 0, !dbg !275
  %4 = load float, ptr %3, align 4, !dbg !275, !tbaa !276
  %5 = getelementptr inbounds nuw %struct.fi, ptr %2, i32 0, i32 1, !dbg !278
  %6 = load i32, ptr %5, align 4, !dbg !278, !tbaa !279
  %7 = sitofp i32 %6 to float, !dbg !280
  %8 = fsub float %4, %7, !dbg !281
  %9 = fpext float %8 to double, !dbg !282
  ret double %9, !dbg !283
}

; Function Attrs: nounwind uwtable
define dso_local i64 @sum_big(ptr noundef byval(%struct.big) align 8 %0) #0 !dbg !284 {
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
    #dbg_declare(ptr %0, !294, !DIExpression(), !298)
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !299
    #dbg_declare(ptr %2, !295, !DIExpression(), !300)
  store i64 0, ptr %2, align 8, !dbg !301, !tbaa !302
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !303
    #dbg_declare(ptr %3, !296, !DIExpression(), !304)
  store i32 0, ptr %3, align 4, !dbg !305, !tbaa !306
  br label %4, !dbg !303

4:                                                ; preds = %21, %1
  %5 = load i32, ptr %3, align 4, !dbg !307, !tbaa !306
  %6 = icmp slt i32 %5, 10, !dbg !309
  br i1 %6, label %8, label %7, !dbg !310

7:                                                ; preds = %4
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !311
  br label %24

8:                                                ; preds = %4
  %9 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 0, !dbg !312
  %10 = load i32, ptr %3, align 4, !dbg !313, !tbaa !306
  %11 = sext i32 %10 to i64, !dbg !314
  %12 = getelementptr inbounds [10 x i32], ptr %9, i64 0, i64 %11, !dbg !314
  %13 = load i32, ptr %12, align 4, !dbg !314, !tbaa !306
  %14 = sext i32 %13 to i64, !dbg !315
  %15 = load i32, ptr %3, align 4, !dbg !316, !tbaa !306
  %16 = add nsw i32 %15, 1, !dbg !317
  %17 = sext i32 %16 to i64, !dbg !318
  %18 = mul nsw i64 %14, %17, !dbg !319
  %19 = load i64, ptr %2, align 8, !dbg !320, !tbaa !302
  %20 = add nsw i64 %19, %18, !dbg !321
  store i64 %20, ptr %2, align 8, !dbg !322, !tbaa !302
  br label %21, !dbg !323

21:                                               ; preds = %8
  %22 = load i32, ptr %3, align 4, !dbg !324, !tbaa !306
  %23 = add nsw i32 %22, 1, !dbg !325
  store i32 %23, ptr %3, align 4, !dbg !326, !tbaa !306
  br label %4, !dbg !311, !llvm.loop !327

24:                                               ; preds = %7
  %25 = load i64, ptr %2, align 8, !dbg !331, !tbaa !302
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !332
  ret i64 %25, !dbg !333
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i24 @mk_c3(i32 noundef %0) #0 !dbg !334 {
  %2 = alloca %struct.c3, align 1
  %3 = alloca i32, align 4
  %4 = alloca i24, align 4
  store i32 %0, ptr %3, align 4, !tbaa !306
    #dbg_declare(ptr %3, !338, !DIExpression(), !340)
    #dbg_declare(ptr %2, !339, !DIExpression(), !341)
  %5 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 0, !dbg !342
  %6 = load i32, ptr %3, align 4, !dbg !343, !tbaa !306
  %7 = trunc i32 %6 to i8, !dbg !344
  store i8 %7, ptr %5, align 1, !dbg !345, !tbaa !44
  %8 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 1, !dbg !342
  %9 = load i32, ptr %3, align 4, !dbg !346, !tbaa !306
  %10 = add nsw i32 %9, 1, !dbg !347
  %11 = trunc i32 %10 to i8, !dbg !348
  store i8 %11, ptr %8, align 1, !dbg !345, !tbaa !48
  %12 = getelementptr inbounds nuw %struct.c3, ptr %2, i32 0, i32 2, !dbg !342
  %13 = load i32, ptr %3, align 4, !dbg !349, !tbaa !306
  %14 = add nsw i32 %13, 2, !dbg !350
  %15 = trunc i32 %14 to i8, !dbg !351
  store i8 %15, ptr %12, align 1, !dbg !345, !tbaa !53
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %4, ptr align 1 %2, i64 3, i1 false), !dbg !352
  %16 = load i24, ptr %4, align 4, !dbg !353
  ret i24 %16, !dbg !354
}

; Function Attrs: nounwind uwtable
define dso_local { i64, i32 } @mk_iii(i32 noundef %0) #0 !dbg !355 {
  %2 = alloca %struct.iii, align 4
  %3 = alloca i32, align 4
  %4 = alloca { i64, i32 }, align 8
  store i32 %0, ptr %3, align 4, !tbaa !306
    #dbg_declare(ptr %3, !359, !DIExpression(), !361)
    #dbg_declare(ptr %2, !360, !DIExpression(), !362)
  %5 = getelementptr inbounds nuw %struct.iii, ptr %2, i32 0, i32 0, !dbg !363
  %6 = load i32, ptr %3, align 4, !dbg !364, !tbaa !306
  store i32 %6, ptr %5, align 4, !dbg !365, !tbaa !112
  %7 = getelementptr inbounds nuw %struct.iii, ptr %2, i32 0, i32 1, !dbg !363
  %8 = load i32, ptr %3, align 4, !dbg !366, !tbaa !306
  %9 = sub nsw i32 0, %8, !dbg !367
  store i32 %9, ptr %7, align 4, !dbg !365, !tbaa !116
  %10 = getelementptr inbounds nuw %struct.iii, ptr %2, i32 0, i32 2, !dbg !363
  %11 = load i32, ptr %3, align 4, !dbg !368, !tbaa !306
  %12 = mul nsw i32 %11, 3, !dbg !369
  store i32 %12, ptr %10, align 4, !dbg !365, !tbaa !121
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 4 %2, i64 12, i1 false), !dbg !370
  %13 = load { i64, i32 }, ptr %4, align 8, !dbg !371
  ret { i64, i32 } %13, !dbg !372
}

; Function Attrs: nounwind uwtable
define dso_local void @mk_lll(ptr dead_on_unwind noalias writable sret(%struct.lll) align 8 %0, i64 noundef %1) #0 !dbg !373 {
  %3 = alloca i64, align 8
  store i64 %1, ptr %3, align 8, !tbaa !302
    #dbg_declare(ptr %3, !377, !DIExpression(), !379)
    #dbg_declare(ptr %0, !378, !DIExpression(), !380)
  %4 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 0, !dbg !381
  %5 = load i64, ptr %3, align 8, !dbg !382, !tbaa !302
  store i64 %5, ptr %4, align 8, !dbg !383, !tbaa !156
  %6 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 1, !dbg !381
  %7 = load i64, ptr %3, align 8, !dbg !384, !tbaa !302
  %8 = mul nsw i64 %7, 1048576, !dbg !385
  store i64 %8, ptr %6, align 8, !dbg !383, !tbaa !159
  %9 = getelementptr inbounds nuw %struct.lll, ptr %0, i32 0, i32 2, !dbg !381
  %10 = load i64, ptr %3, align 8, !dbg !386, !tbaa !302
  %11 = xor i64 %10, -1, !dbg !387
  store i64 %11, ptr %9, align 8, !dbg !383, !tbaa !163
  ret void, !dbg !388
}

; Function Attrs: nounwind uwtable
define dso_local { <2 x float>, float } @mk_fff(float noundef %0) #0 !dbg !389 {
  %2 = alloca %struct.fff, align 4
  %3 = alloca float, align 4
  %4 = alloca { <2 x float>, float }, align 8
  store float %0, ptr %3, align 4, !tbaa !395
    #dbg_declare(ptr %3, !393, !DIExpression(), !396)
    #dbg_declare(ptr %2, !394, !DIExpression(), !397)
  %5 = getelementptr inbounds nuw %struct.fff, ptr %2, i32 0, i32 0, !dbg !398
  %6 = load float, ptr %3, align 4, !dbg !399, !tbaa !395
  store float %6, ptr %5, align 4, !dbg !400, !tbaa !200
  %7 = getelementptr inbounds nuw %struct.fff, ptr %2, i32 0, i32 1, !dbg !398
  %8 = load float, ptr %3, align 4, !dbg !401, !tbaa !395
  %9 = fmul float %8, 2.000000e+00, !dbg !402
  store float %9, ptr %7, align 4, !dbg !400, !tbaa !203
  %10 = getelementptr inbounds nuw %struct.fff, ptr %2, i32 0, i32 2, !dbg !398
  %11 = load float, ptr %3, align 4, !dbg !403, !tbaa !395
  %12 = fmul float %11, 4.000000e+00, !dbg !404
  store float %12, ptr %10, align 4, !dbg !400, !tbaa !206
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %4, ptr align 4 %2, i64 12, i1 false), !dbg !405
  %13 = load { <2 x float>, float }, ptr %4, align 8, !dbg !406
  ret { <2 x float>, float } %13, !dbg !407
}

; Function Attrs: nounwind uwtable
define dso_local { double, double } @mk_dd(double noundef %0) #0 !dbg !408 {
  %2 = alloca %struct.dd, align 8
  %3 = alloca double, align 8
  store double %0, ptr %3, align 8, !tbaa !414
    #dbg_declare(ptr %3, !412, !DIExpression(), !415)
    #dbg_declare(ptr %2, !413, !DIExpression(), !416)
  %4 = getelementptr inbounds nuw %struct.dd, ptr %2, i32 0, i32 0, !dbg !417
  %5 = load double, ptr %3, align 8, !dbg !418, !tbaa !414
  store double %5, ptr %4, align 8, !dbg !419, !tbaa !221
  %6 = getelementptr inbounds nuw %struct.dd, ptr %2, i32 0, i32 1, !dbg !417
  %7 = load double, ptr %3, align 8, !dbg !420, !tbaa !414
  %8 = fneg double %7, !dbg !421
  store double %8, ptr %6, align 8, !dbg !419, !tbaa !226
  %9 = load { double, double }, ptr %2, align 8, !dbg !422
  ret { double, double } %9, !dbg !423
}

; Function Attrs: nounwind uwtable
define dso_local { i32, double } @mk_id(i32 noundef %0) #0 !dbg !424 {
  %2 = alloca %struct.id, align 8
  %3 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !306
    #dbg_declare(ptr %3, !428, !DIExpression(), !430)
    #dbg_declare(ptr %2, !429, !DIExpression(), !431)
  %4 = getelementptr inbounds nuw %struct.id, ptr %2, i32 0, i32 0, !dbg !432
  %5 = load i32, ptr %3, align 4, !dbg !433, !tbaa !306
  store i32 %5, ptr %4, align 8, !dbg !434, !tbaa !240
  %6 = getelementptr i8, ptr %2, i64 4, !dbg !432
  call void @llvm.memset.p0.i64(ptr align 4 %6, i8 0, i64 4, i1 false), !dbg !432
  %7 = getelementptr inbounds nuw %struct.id, ptr %2, i32 0, i32 1, !dbg !432
  %8 = load i32, ptr %3, align 4, !dbg !435, !tbaa !306
  %9 = sitofp i32 %8 to double, !dbg !435
  %10 = fdiv double %9, 4.000000e+00, !dbg !436
  store double %10, ptr %7, align 8, !dbg !434, !tbaa !244
  %11 = load { i32, double }, ptr %2, align 8, !dbg !437
  ret { i32, double } %11, !dbg !438
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nounwind uwtable
define dso_local { double, i32 } @mk_di(double noundef %0) #0 !dbg !439 {
  %2 = alloca %struct.di, align 8
  %3 = alloca double, align 8
  store double %0, ptr %3, align 8, !tbaa !414
    #dbg_declare(ptr %3, !443, !DIExpression(), !445)
    #dbg_declare(ptr %2, !444, !DIExpression(), !446)
  %4 = getelementptr inbounds nuw %struct.di, ptr %2, i32 0, i32 0, !dbg !447
  %5 = load double, ptr %3, align 8, !dbg !448, !tbaa !414
  store double %5, ptr %4, align 8, !dbg !449, !tbaa !258
  %6 = getelementptr inbounds nuw %struct.di, ptr %2, i32 0, i32 1, !dbg !447
  %7 = load double, ptr %3, align 8, !dbg !450, !tbaa !414
  %8 = fptosi double %7 to i32, !dbg !451
  %9 = mul nsw i32 %8, 2, !dbg !452
  store i32 %9, ptr %6, align 8, !dbg !449, !tbaa !261
  %10 = getelementptr i8, ptr %2, i64 12, !dbg !447
  call void @llvm.memset.p0.i64(ptr align 4 %10, i8 0, i64 4, i1 false), !dbg !447
  %11 = load { double, i32 }, ptr %2, align 8, !dbg !453
  ret { double, i32 } %11, !dbg !454
}

; Function Attrs: nounwind uwtable
define dso_local void @mk_big(ptr dead_on_unwind noalias writable sret(%struct.big) align 4 %0, i32 noundef %1) #0 !dbg !455 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %1, ptr %3, align 4, !tbaa !306
    #dbg_declare(ptr %3, !459, !DIExpression(), !463)
    #dbg_declare(ptr %0, !460, !DIExpression(), !464)
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !465
    #dbg_declare(ptr %4, !461, !DIExpression(), !466)
  store i32 0, ptr %4, align 4, !dbg !467, !tbaa !306
  br label %5, !dbg !465

5:                                                ; preds = %17, %2
  %6 = load i32, ptr %4, align 4, !dbg !468, !tbaa !306
  %7 = icmp slt i32 %6, 10, !dbg !470
  br i1 %7, label %9, label %8, !dbg !471

8:                                                ; preds = %5
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !472
  br label %20

9:                                                ; preds = %5
  %10 = load i32, ptr %3, align 4, !dbg !473, !tbaa !306
  %11 = load i32, ptr %4, align 4, !dbg !474, !tbaa !306
  %12 = mul nsw i32 %10, %11, !dbg !475
  %13 = getelementptr inbounds nuw %struct.big, ptr %0, i32 0, i32 0, !dbg !476
  %14 = load i32, ptr %4, align 4, !dbg !477, !tbaa !306
  %15 = sext i32 %14 to i64, !dbg !478
  %16 = getelementptr inbounds [10 x i32], ptr %13, i64 0, i64 %15, !dbg !478
  store i32 %12, ptr %16, align 4, !dbg !479, !tbaa !306
  br label %17, !dbg !480

17:                                               ; preds = %9
  %18 = load i32, ptr %4, align 4, !dbg !481, !tbaa !306
  %19 = add nsw i32 %18, 1, !dbg !482
  store i32 %19, ptr %4, align 4, !dbg !483, !tbaa !306
  br label %5, !dbg !472, !llvm.loop !484

20:                                               ; preds = %8
  ret void, !dbg !487
}

; Function Attrs: nounwind uwtable
define dso_local double @many(i64 %0, double %1, double %2, ptr noundef byval(%struct.lll) align 8 %3, i64 %4, <2 x float> %5, i32 %6, double %7, i64 %8, i64 %9, double %10, double %11, i64 %12) #2 !dbg !488 {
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
    #dbg_declare(ptr %14, !492, !DIExpression(), !501)
    #dbg_declare(ptr %15, !493, !DIExpression(), !502)
    #dbg_declare(ptr %3, !494, !DIExpression(), !503)
    #dbg_declare(ptr %16, !495, !DIExpression(), !504)
    #dbg_declare(ptr %17, !496, !DIExpression(), !505)
    #dbg_declare(ptr %18, !497, !DIExpression(), !506)
    #dbg_declare(ptr %19, !498, !DIExpression(), !507)
    #dbg_declare(ptr %20, !499, !DIExpression(), !508)
    #dbg_declare(ptr %21, !500, !DIExpression(), !509)
  %30 = getelementptr inbounds nuw %struct.ii, ptr %14, i32 0, i32 0, !dbg !510
  %31 = load i32, ptr %30, align 4, !dbg !510, !tbaa !91
  %32 = getelementptr inbounds nuw %struct.ii, ptr %14, i32 0, i32 1, !dbg !511
  %33 = load i32, ptr %32, align 4, !dbg !511, !tbaa !96
  %34 = add nsw i32 %31, %33, !dbg !512
  %35 = sitofp i32 %34 to double, !dbg !513
  %36 = getelementptr inbounds nuw %struct.dd, ptr %15, i32 0, i32 0, !dbg !514
  %37 = load double, ptr %36, align 8, !dbg !514, !tbaa !221
  %38 = fadd double %35, %37, !dbg !515
  %39 = getelementptr inbounds nuw %struct.dd, ptr %15, i32 0, i32 1, !dbg !516
  %40 = load double, ptr %39, align 8, !dbg !516, !tbaa !226
  %41 = fadd double %38, %40, !dbg !517
  %42 = getelementptr inbounds nuw %struct.lll, ptr %3, i32 0, i32 0, !dbg !518
  %43 = load i64, ptr %42, align 8, !dbg !518, !tbaa !156
  %44 = sitofp i64 %43 to double, !dbg !519
  %45 = fadd double %41, %44, !dbg !520
  %46 = getelementptr inbounds nuw %struct.lll, ptr %3, i32 0, i32 1, !dbg !521
  %47 = load i64, ptr %46, align 8, !dbg !521, !tbaa !159
  %48 = sitofp i64 %47 to double, !dbg !522
  %49 = fadd double %45, %48, !dbg !523
  %50 = getelementptr inbounds nuw %struct.lll, ptr %3, i32 0, i32 2, !dbg !524
  %51 = load i64, ptr %50, align 8, !dbg !524, !tbaa !163
  %52 = sitofp i64 %51 to double, !dbg !525
  %53 = fadd double %49, %52, !dbg !526
  %54 = getelementptr inbounds nuw %struct.fi, ptr %16, i32 0, i32 0, !dbg !527
  %55 = load float, ptr %54, align 4, !dbg !527, !tbaa !276
  %56 = fpext float %55 to double, !dbg !528
  %57 = fadd double %53, %56, !dbg !529
  %58 = getelementptr inbounds nuw %struct.fi, ptr %16, i32 0, i32 1, !dbg !530
  %59 = load i32, ptr %58, align 4, !dbg !530, !tbaa !279
  %60 = sitofp i32 %59 to double, !dbg !531
  %61 = fadd double %57, %60, !dbg !532
  %62 = getelementptr inbounds nuw %struct.ff, ptr %17, i32 0, i32 0, !dbg !533
  %63 = load float, ptr %62, align 4, !dbg !533, !tbaa !180
  %64 = fpext float %63 to double, !dbg !534
  %65 = fadd double %61, %64, !dbg !535
  %66 = getelementptr inbounds nuw %struct.ff, ptr %17, i32 0, i32 1, !dbg !536
  %67 = load float, ptr %66, align 4, !dbg !536, !tbaa !184
  %68 = fpext float %67 to double, !dbg !537
  %69 = fadd double %65, %68, !dbg !538
  %70 = getelementptr inbounds nuw %struct.id, ptr %18, i32 0, i32 0, !dbg !539
  %71 = load i32, ptr %70, align 8, !dbg !539, !tbaa !240
  %72 = sitofp i32 %71 to double, !dbg !540
  %73 = fadd double %69, %72, !dbg !541
  %74 = getelementptr inbounds nuw %struct.id, ptr %18, i32 0, i32 1, !dbg !542
  %75 = load double, ptr %74, align 8, !dbg !542, !tbaa !244
  %76 = fadd double %73, %75, !dbg !543
  %77 = getelementptr inbounds nuw %struct.ll, ptr %19, i32 0, i32 0, !dbg !544
  %78 = load i64, ptr %77, align 8, !dbg !544, !tbaa !137
  %79 = sitofp i64 %78 to double, !dbg !545
  %80 = fadd double %76, %79, !dbg !546
  %81 = getelementptr inbounds nuw %struct.ll, ptr %19, i32 0, i32 1, !dbg !547
  %82 = load i64, ptr %81, align 8, !dbg !547, !tbaa !141
  %83 = sitofp i64 %82 to double, !dbg !548
  %84 = fadd double %80, %83, !dbg !549
  %85 = getelementptr inbounds nuw %struct.dd, ptr %20, i32 0, i32 0, !dbg !550
  %86 = load double, ptr %85, align 8, !dbg !550, !tbaa !221
  %87 = fadd double %84, %86, !dbg !551
  %88 = getelementptr inbounds nuw %struct.dd, ptr %20, i32 0, i32 1, !dbg !552
  %89 = load double, ptr %88, align 8, !dbg !552, !tbaa !226
  %90 = fadd double %87, %89, !dbg !553
  %91 = getelementptr inbounds nuw %struct.ii, ptr %21, i32 0, i32 0, !dbg !554
  %92 = load i32, ptr %91, align 4, !dbg !554, !tbaa !91
  %93 = sitofp i32 %92 to double, !dbg !555
  %94 = fadd double %90, %93, !dbg !556
  %95 = getelementptr inbounds nuw %struct.ii, ptr %21, i32 0, i32 1, !dbg !557
  %96 = load i32, ptr %95, align 4, !dbg !557, !tbaa !96
  %97 = sitofp i32 %96 to double, !dbg !558
  %98 = fadd double %94, %97, !dbg !559
  ret double %98, !dbg !560
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind uwtable "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!6, !7, !8, !9, !10}
!llvm.ident = !{!11}
!llvm.errno.tbaa = !{!12}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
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
!11 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!12 = !{!13, !14, i64 0}
!13 = !{!"__libc_errno", !14, i64 0}
!14 = !{!"int", !15, i64 0}
!15 = !{!"omnipotent char", !16, i64 0}
!16 = !{!"Simple C/C++ TBAA"}
!17 = distinct !DISubprogram(name: "sum_c1", scope: !1, file: !1, line: 15, type: !18, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !23, keyInstructions: true)
!18 = !DISubroutineType(types: !19)
!19 = !{!5, !20}
!20 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "c1", file: !1, line: 1, size: 8, elements: !21)
!21 = !{!22}
!22 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !20, file: !1, line: 1, baseType: !4, size: 8)
!23 = !{!24}
!24 = !DILocalVariable(name: "s", arg: 1, scope: !17, file: !1, line: 15, type: !20)
!25 = !DILocation(line: 15, column: 22, scope: !17)
!26 = !DILocation(line: 15, column: 36, scope: !17)
!27 = !DILocation(line: 15, column: 36, scope: !17, atomGroup: 1, atomRank: 3)
!28 = !{!29, !15, i64 0}
!29 = !{!"c1", !15, i64 0}
!30 = !DILocation(line: 15, column: 34, scope: !17, atomGroup: 1, atomRank: 2)
!31 = !DILocation(line: 15, column: 27, scope: !17, atomGroup: 1, atomRank: 1)
!32 = distinct !DISubprogram(name: "sum_c3", scope: !1, file: !1, line: 16, type: !33, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !40, keyInstructions: true)
!33 = !DISubroutineType(types: !34)
!34 = !{!5, !35}
!35 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "c3", file: !1, line: 2, size: 24, elements: !36)
!36 = !{!37, !38, !39}
!37 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !35, file: !1, line: 2, baseType: !4, size: 8)
!38 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !35, file: !1, line: 2, baseType: !4, size: 8, offset: 8)
!39 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !35, file: !1, line: 2, baseType: !4, size: 8, offset: 16)
!40 = !{!41}
!41 = !DILocalVariable(name: "s", arg: 1, scope: !32, file: !1, line: 16, type: !35)
!42 = !DILocation(line: 16, column: 22, scope: !32)
!43 = !DILocation(line: 16, column: 36, scope: !32)
!44 = !{!45, !15, i64 0}
!45 = !{!"c3", !15, i64 0, !15, i64 1, !15, i64 2}
!46 = !DILocation(line: 16, column: 34, scope: !32)
!47 = !DILocation(line: 16, column: 42, scope: !32)
!48 = !{!45, !15, i64 1}
!49 = !DILocation(line: 16, column: 40, scope: !32)
!50 = !DILocation(line: 16, column: 44, scope: !32)
!51 = !DILocation(line: 16, column: 38, scope: !32)
!52 = !DILocation(line: 16, column: 52, scope: !32)
!53 = !{!45, !15, i64 2}
!54 = !DILocation(line: 16, column: 50, scope: !32)
!55 = !DILocation(line: 16, column: 54, scope: !32)
!56 = !DILocation(line: 16, column: 48, scope: !32, atomGroup: 1, atomRank: 2)
!57 = !DILocation(line: 16, column: 27, scope: !32, atomGroup: 1, atomRank: 1)
!58 = distinct !DISubprogram(name: "sum_sh", scope: !1, file: !1, line: 17, type: !59, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !66, keyInstructions: true)
!59 = !DISubroutineType(types: !60)
!60 = !{!5, !61}
!61 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "sh", file: !1, line: 3, size: 32, elements: !62)
!62 = !{!63, !65}
!63 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !61, file: !1, line: 3, baseType: !64, size: 16)
!64 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!65 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !61, file: !1, line: 3, baseType: !4, size: 8, offset: 16)
!66 = !{!67}
!67 = !DILocalVariable(name: "s", arg: 1, scope: !58, file: !1, line: 17, type: !61)
!68 = !DILocation(line: 17, column: 22, scope: !58)
!69 = !DILocation(line: 17, column: 36, scope: !58)
!70 = !{!71, !72, i64 0}
!71 = !{!"sh", !72, i64 0, !15, i64 2}
!72 = !{!"short", !15, i64 0}
!73 = !DILocation(line: 17, column: 34, scope: !58)
!74 = !DILocation(line: 17, column: 38, scope: !58)
!75 = !DILocation(line: 17, column: 46, scope: !58)
!76 = !{!71, !15, i64 2}
!77 = !DILocation(line: 17, column: 44, scope: !58)
!78 = !DILocation(line: 17, column: 42, scope: !58, atomGroup: 1, atomRank: 2)
!79 = !DILocation(line: 17, column: 27, scope: !58, atomGroup: 1, atomRank: 1)
!80 = distinct !DISubprogram(name: "sum_ii", scope: !1, file: !1, line: 18, type: !81, scopeLine: 18, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !87, keyInstructions: true)
!81 = !DISubroutineType(types: !82)
!82 = !{!3, !83}
!83 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "ii", file: !1, line: 4, size: 64, elements: !84)
!84 = !{!85, !86}
!85 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !83, file: !1, line: 4, baseType: !5, size: 32)
!86 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !83, file: !1, line: 4, baseType: !5, size: 32, offset: 32)
!87 = !{!88}
!88 = !DILocalVariable(name: "s", arg: 1, scope: !80, file: !1, line: 18, type: !83)
!89 = !DILocation(line: 18, column: 23, scope: !80)
!90 = !DILocation(line: 18, column: 43, scope: !80)
!91 = !{!92, !14, i64 0}
!92 = !{!"ii", !14, i64 0, !14, i64 4}
!93 = !DILocation(line: 18, column: 35, scope: !80)
!94 = !DILocation(line: 18, column: 45, scope: !80)
!95 = !DILocation(line: 18, column: 53, scope: !80)
!96 = !{!92, !14, i64 4}
!97 = !DILocation(line: 18, column: 51, scope: !80)
!98 = !DILocation(line: 18, column: 49, scope: !80, atomGroup: 1, atomRank: 2)
!99 = !DILocation(line: 18, column: 28, scope: !80, atomGroup: 1, atomRank: 1)
!100 = distinct !DISubprogram(name: "sum_iii", scope: !1, file: !1, line: 19, type: !101, scopeLine: 19, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !108, keyInstructions: true)
!101 = !DISubroutineType(types: !102)
!102 = !{!3, !103}
!103 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "iii", file: !1, line: 5, size: 96, elements: !104)
!104 = !{!105, !106, !107}
!105 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !103, file: !1, line: 5, baseType: !5, size: 32)
!106 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !103, file: !1, line: 5, baseType: !5, size: 32, offset: 32)
!107 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !103, file: !1, line: 5, baseType: !5, size: 32, offset: 64)
!108 = !{!109}
!109 = !DILocalVariable(name: "s", arg: 1, scope: !100, file: !1, line: 19, type: !103)
!110 = !DILocation(line: 19, column: 25, scope: !100)
!111 = !DILocation(line: 19, column: 39, scope: !100)
!112 = !{!113, !14, i64 0}
!113 = !{!"iii", !14, i64 0, !14, i64 4, !14, i64 8}
!114 = !DILocation(line: 19, column: 37, scope: !100)
!115 = !DILocation(line: 19, column: 45, scope: !100)
!116 = !{!113, !14, i64 4}
!117 = !DILocation(line: 19, column: 43, scope: !100)
!118 = !DILocation(line: 19, column: 47, scope: !100)
!119 = !DILocation(line: 19, column: 41, scope: !100)
!120 = !DILocation(line: 19, column: 56, scope: !100)
!121 = !{!113, !14, i64 8}
!122 = !DILocation(line: 19, column: 54, scope: !100)
!123 = !DILocation(line: 19, column: 58, scope: !100)
!124 = !DILocation(line: 19, column: 52, scope: !100, atomGroup: 1, atomRank: 2)
!125 = !DILocation(line: 19, column: 30, scope: !100, atomGroup: 1, atomRank: 1)
!126 = distinct !DISubprogram(name: "sum_ll", scope: !1, file: !1, line: 20, type: !127, scopeLine: 20, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !133, keyInstructions: true)
!127 = !DISubroutineType(types: !128)
!128 = !{!3, !129}
!129 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "ll", file: !1, line: 6, size: 128, elements: !130)
!130 = !{!131, !132}
!131 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !129, file: !1, line: 6, baseType: !3, size: 64)
!132 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !129, file: !1, line: 6, baseType: !3, size: 64, offset: 64)
!133 = !{!134}
!134 = !DILocalVariable(name: "s", arg: 1, scope: !126, file: !1, line: 20, type: !129)
!135 = !DILocation(line: 20, column: 23, scope: !126)
!136 = !DILocation(line: 20, column: 37, scope: !126)
!137 = !{!138, !139, i64 0}
!138 = !{!"ll", !139, i64 0, !139, i64 8}
!139 = !{!"long", !15, i64 0}
!140 = !DILocation(line: 20, column: 43, scope: !126)
!141 = !{!138, !139, i64 8}
!142 = !DILocation(line: 20, column: 39, scope: !126, atomGroup: 1, atomRank: 2)
!143 = !DILocation(line: 20, column: 28, scope: !126, atomGroup: 1, atomRank: 1)
!144 = distinct !DISubprogram(name: "sum_lll", scope: !1, file: !1, line: 21, type: !145, scopeLine: 21, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !152, keyInstructions: true)
!145 = !DISubroutineType(types: !146)
!146 = !{!3, !147}
!147 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "lll", file: !1, line: 7, size: 192, elements: !148)
!148 = !{!149, !150, !151}
!149 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !147, file: !1, line: 7, baseType: !3, size: 64)
!150 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !147, file: !1, line: 7, baseType: !3, size: 64, offset: 64)
!151 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !147, file: !1, line: 7, baseType: !3, size: 64, offset: 128)
!152 = !{!153}
!153 = !DILocalVariable(name: "s", arg: 1, scope: !144, file: !1, line: 21, type: !147)
!154 = !DILocation(line: 21, column: 25, scope: !144)
!155 = !DILocation(line: 21, column: 39, scope: !144)
!156 = !{!157, !139, i64 0}
!157 = !{!"lll", !139, i64 0, !139, i64 8, !139, i64 16}
!158 = !DILocation(line: 21, column: 45, scope: !144)
!159 = !{!157, !139, i64 8}
!160 = !DILocation(line: 21, column: 47, scope: !144)
!161 = !DILocation(line: 21, column: 41, scope: !144)
!162 = !DILocation(line: 21, column: 55, scope: !144)
!163 = !{!157, !139, i64 16}
!164 = !DILocation(line: 21, column: 57, scope: !144)
!165 = !DILocation(line: 21, column: 51, scope: !144, atomGroup: 1, atomRank: 2)
!166 = !DILocation(line: 21, column: 30, scope: !144, atomGroup: 1, atomRank: 1)
!167 = distinct !DISubprogram(name: "sum_ff", scope: !1, file: !1, line: 22, type: !168, scopeLine: 22, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !176, keyInstructions: true)
!168 = !DISubroutineType(types: !169)
!169 = !{!170, !171}
!170 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!171 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "ff", file: !1, line: 8, size: 64, elements: !172)
!172 = !{!173, !175}
!173 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !171, file: !1, line: 8, baseType: !174, size: 32)
!174 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!175 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !171, file: !1, line: 8, baseType: !174, size: 32, offset: 32)
!176 = !{!177}
!177 = !DILocalVariable(name: "s", arg: 1, scope: !167, file: !1, line: 22, type: !171)
!178 = !DILocation(line: 22, column: 25, scope: !167)
!179 = !DILocation(line: 22, column: 39, scope: !167)
!180 = !{!181, !182, i64 0}
!181 = !{!"ff", !182, i64 0, !182, i64 4}
!182 = !{!"float", !15, i64 0}
!183 = !DILocation(line: 22, column: 49, scope: !167)
!184 = !{!181, !182, i64 4}
!185 = !DILocation(line: 22, column: 45, scope: !167, atomGroup: 1, atomRank: 3)
!186 = !DILocation(line: 22, column: 37, scope: !167, atomGroup: 1, atomRank: 2)
!187 = !DILocation(line: 22, column: 30, scope: !167, atomGroup: 1, atomRank: 1)
!188 = distinct !DISubprogram(name: "sum_fff", scope: !1, file: !1, line: 23, type: !189, scopeLine: 23, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !196, keyInstructions: true)
!189 = !DISubroutineType(types: !190)
!190 = !{!170, !191}
!191 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "fff", file: !1, line: 9, size: 96, elements: !192)
!192 = !{!193, !194, !195}
!193 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !191, file: !1, line: 9, baseType: !174, size: 32)
!194 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !191, file: !1, line: 9, baseType: !174, size: 32, offset: 32)
!195 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !191, file: !1, line: 9, baseType: !174, size: 32, offset: 64)
!196 = !{!197}
!197 = !DILocalVariable(name: "s", arg: 1, scope: !188, file: !1, line: 23, type: !191)
!198 = !DILocation(line: 23, column: 27, scope: !188)
!199 = !DILocation(line: 23, column: 41, scope: !188)
!200 = !{!201, !182, i64 0}
!201 = !{!"fff", !182, i64 0, !182, i64 4, !182, i64 8}
!202 = !DILocation(line: 23, column: 47, scope: !188)
!203 = !{!201, !182, i64 4}
!204 = !DILocation(line: 23, column: 43, scope: !188)
!205 = !DILocation(line: 23, column: 57, scope: !188)
!206 = !{!201, !182, i64 8}
!207 = !DILocation(line: 23, column: 53, scope: !188, atomGroup: 1, atomRank: 3)
!208 = !DILocation(line: 23, column: 39, scope: !188, atomGroup: 1, atomRank: 2)
!209 = !DILocation(line: 23, column: 32, scope: !188, atomGroup: 1, atomRank: 1)
!210 = distinct !DISubprogram(name: "sum_dd", scope: !1, file: !1, line: 24, type: !211, scopeLine: 24, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !217, keyInstructions: true)
!211 = !DISubroutineType(types: !212)
!212 = !{!170, !213}
!213 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "dd", file: !1, line: 10, size: 128, elements: !214)
!214 = !{!215, !216}
!215 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !213, file: !1, line: 10, baseType: !170, size: 64)
!216 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !213, file: !1, line: 10, baseType: !170, size: 64, offset: 64)
!217 = !{!218}
!218 = !DILocalVariable(name: "s", arg: 1, scope: !210, file: !1, line: 24, type: !213)
!219 = !DILocation(line: 24, column: 25, scope: !210)
!220 = !DILocation(line: 24, column: 39, scope: !210)
!221 = !{!222, !223, i64 0}
!222 = !{!"dd", !223, i64 0, !223, i64 8}
!223 = !{!"double", !15, i64 0}
!224 = !DILocation(line: 24, column: 41, scope: !210)
!225 = !DILocation(line: 24, column: 49, scope: !210)
!226 = !{!222, !223, i64 8}
!227 = !DILocation(line: 24, column: 45, scope: !210, atomGroup: 1, atomRank: 2)
!228 = !DILocation(line: 24, column: 30, scope: !210, atomGroup: 1, atomRank: 1)
!229 = distinct !DISubprogram(name: "sum_id", scope: !1, file: !1, line: 25, type: !230, scopeLine: 25, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !236, keyInstructions: true)
!230 = !DISubroutineType(types: !231)
!231 = !{!170, !232}
!232 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "id", file: !1, line: 11, size: 128, elements: !233)
!233 = !{!234, !235}
!234 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !232, file: !1, line: 11, baseType: !5, size: 32)
!235 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !232, file: !1, line: 11, baseType: !170, size: 64, offset: 64)
!236 = !{!237}
!237 = !DILocalVariable(name: "s", arg: 1, scope: !229, file: !1, line: 25, type: !232)
!238 = !DILocation(line: 25, column: 25, scope: !229)
!239 = !DILocation(line: 25, column: 39, scope: !229)
!240 = !{!241, !14, i64 0}
!241 = !{!"id", !14, i64 0, !223, i64 8}
!242 = !DILocation(line: 25, column: 37, scope: !229)
!243 = !DILocation(line: 25, column: 45, scope: !229)
!244 = !{!241, !223, i64 8}
!245 = !DILocation(line: 25, column: 41, scope: !229, atomGroup: 1, atomRank: 2)
!246 = !DILocation(line: 25, column: 30, scope: !229, atomGroup: 1, atomRank: 1)
!247 = distinct !DISubprogram(name: "sum_di", scope: !1, file: !1, line: 26, type: !248, scopeLine: 26, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !254, keyInstructions: true)
!248 = !DISubroutineType(types: !249)
!249 = !{!170, !250}
!250 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "di", file: !1, line: 12, size: 128, elements: !251)
!251 = !{!252, !253}
!252 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !250, file: !1, line: 12, baseType: !170, size: 64)
!253 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !250, file: !1, line: 12, baseType: !5, size: 32, offset: 64)
!254 = !{!255}
!255 = !DILocalVariable(name: "s", arg: 1, scope: !247, file: !1, line: 26, type: !250)
!256 = !DILocation(line: 26, column: 25, scope: !247)
!257 = !DILocation(line: 26, column: 39, scope: !247)
!258 = !{!259, !223, i64 0}
!259 = !{!"di", !223, i64 0, !14, i64 8}
!260 = !DILocation(line: 26, column: 45, scope: !247)
!261 = !{!259, !14, i64 8}
!262 = !DILocation(line: 26, column: 43, scope: !247)
!263 = !DILocation(line: 26, column: 41, scope: !247, atomGroup: 1, atomRank: 2)
!264 = !DILocation(line: 26, column: 30, scope: !247, atomGroup: 1, atomRank: 1)
!265 = distinct !DISubprogram(name: "sum_fi", scope: !1, file: !1, line: 27, type: !266, scopeLine: 27, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !272, keyInstructions: true)
!266 = !DISubroutineType(types: !267)
!267 = !{!170, !268}
!268 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "fi", file: !1, line: 13, size: 64, elements: !269)
!269 = !{!270, !271}
!270 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !268, file: !1, line: 13, baseType: !174, size: 32)
!271 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !268, file: !1, line: 13, baseType: !5, size: 32, offset: 32)
!272 = !{!273}
!273 = !DILocalVariable(name: "s", arg: 1, scope: !265, file: !1, line: 27, type: !268)
!274 = !DILocation(line: 27, column: 25, scope: !265)
!275 = !DILocation(line: 27, column: 39, scope: !265)
!276 = !{!277, !182, i64 0}
!277 = !{!"fi", !182, i64 0, !14, i64 4}
!278 = !DILocation(line: 27, column: 45, scope: !265)
!279 = !{!277, !14, i64 4}
!280 = !DILocation(line: 27, column: 43, scope: !265)
!281 = !DILocation(line: 27, column: 41, scope: !265, atomGroup: 1, atomRank: 3)
!282 = !DILocation(line: 27, column: 37, scope: !265, atomGroup: 1, atomRank: 2)
!283 = !DILocation(line: 27, column: 30, scope: !265, atomGroup: 1, atomRank: 1)
!284 = distinct !DISubprogram(name: "sum_big", scope: !1, file: !1, line: 28, type: !285, scopeLine: 28, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !293, keyInstructions: true)
!285 = !DISubroutineType(types: !286)
!286 = !{!3, !287}
!287 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "big", file: !1, line: 14, size: 320, elements: !288)
!288 = !{!289}
!289 = !DIDerivedType(tag: DW_TAG_member, name: "v", scope: !287, file: !1, line: 14, baseType: !290, size: 320)
!290 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 320, elements: !291)
!291 = !{!292}
!292 = !DISubrange(count: 10)
!293 = !{!294, !295, !296}
!294 = !DILocalVariable(name: "s", arg: 1, scope: !284, file: !1, line: 28, type: !287)
!295 = !DILocalVariable(name: "t", scope: !284, file: !1, line: 28, type: !3)
!296 = !DILocalVariable(name: "i", scope: !297, file: !1, line: 28, type: !5)
!297 = distinct !DILexicalBlock(scope: !284, file: !1, line: 28, column: 42)
!298 = !DILocation(line: 28, column: 25, scope: !284)
!299 = !DILocation(line: 28, column: 30, scope: !284)
!300 = !DILocation(line: 28, column: 35, scope: !284)
!301 = !DILocation(line: 28, column: 35, scope: !284, atomGroup: 1, atomRank: 1)
!302 = !{!139, !139, i64 0}
!303 = !DILocation(line: 28, column: 47, scope: !297)
!304 = !DILocation(line: 28, column: 51, scope: !297)
!305 = !DILocation(line: 28, column: 51, scope: !297, atomGroup: 2, atomRank: 1)
!306 = !{!14, !14, i64 0}
!307 = !DILocation(line: 28, column: 58, scope: !308)
!308 = distinct !DILexicalBlock(scope: !297, file: !1, line: 28, column: 42)
!309 = !DILocation(line: 28, column: 60, scope: !308, atomGroup: 3, atomRank: 1)
!310 = !DILocation(line: 28, column: 42, scope: !297, atomGroup: 4, atomRank: 1)
!311 = !DILocation(line: 28, column: 42, scope: !308)
!312 = !DILocation(line: 28, column: 84, scope: !308)
!313 = !DILocation(line: 28, column: 86, scope: !308)
!314 = !DILocation(line: 28, column: 82, scope: !308)
!315 = !DILocation(line: 28, column: 76, scope: !308)
!316 = !DILocation(line: 28, column: 92, scope: !308)
!317 = !DILocation(line: 28, column: 94, scope: !308)
!318 = !DILocation(line: 28, column: 91, scope: !308)
!319 = !DILocation(line: 28, column: 89, scope: !308)
!320 = !DILocation(line: 28, column: 73, scope: !308)
!321 = !DILocation(line: 28, column: 73, scope: !308, atomGroup: 5, atomRank: 2)
!322 = !DILocation(line: 28, column: 73, scope: !308, atomGroup: 5, atomRank: 1)
!323 = !DILocation(line: 28, column: 71, scope: !308, atomGroup: 7, atomRank: 1)
!324 = !DILocation(line: 28, column: 67, scope: !308)
!325 = !DILocation(line: 28, column: 67, scope: !308, atomGroup: 6, atomRank: 2)
!326 = !DILocation(line: 28, column: 67, scope: !308, atomGroup: 6, atomRank: 1)
!327 = distinct !{!327, !328, !329, !330}
!328 = !DILocation(line: 28, column: 42, scope: !297)
!329 = !DILocation(line: 28, column: 97, scope: !297)
!330 = !{!"llvm.loop.mustprogress"}
!331 = !DILocation(line: 28, column: 107, scope: !284, atomGroup: 9, atomRank: 2)
!332 = !DILocation(line: 28, column: 110, scope: !284)
!333 = !DILocation(line: 28, column: 100, scope: !284, atomGroup: 9, atomRank: 1)
!334 = distinct !DISubprogram(name: "mk_c3", scope: !1, file: !1, line: 29, type: !335, scopeLine: 29, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !337, keyInstructions: true)
!335 = !DISubroutineType(types: !336)
!336 = !{!35, !5}
!337 = !{!338, !339}
!338 = !DILocalVariable(name: "x", arg: 1, scope: !334, file: !1, line: 29, type: !5)
!339 = !DILocalVariable(name: "s", scope: !334, file: !1, line: 29, type: !35)
!340 = !DILocation(line: 29, column: 21, scope: !334)
!341 = !DILocation(line: 29, column: 36, scope: !334)
!342 = !DILocation(line: 29, column: 40, scope: !334)
!343 = !DILocation(line: 29, column: 47, scope: !334, atomGroup: 1, atomRank: 3)
!344 = !DILocation(line: 29, column: 41, scope: !334, atomGroup: 1, atomRank: 2)
!345 = !DILocation(line: 29, column: 40, scope: !334, atomGroup: 1, atomRank: 1)
!346 = !DILocation(line: 29, column: 57, scope: !334)
!347 = !DILocation(line: 29, column: 59, scope: !334, atomGroup: 1, atomRank: 3)
!348 = !DILocation(line: 29, column: 50, scope: !334, atomGroup: 1, atomRank: 2)
!349 = !DILocation(line: 29, column: 72, scope: !334)
!350 = !DILocation(line: 29, column: 74, scope: !334, atomGroup: 1, atomRank: 3)
!351 = !DILocation(line: 29, column: 65, scope: !334, atomGroup: 1, atomRank: 2)
!352 = !DILocation(line: 29, column: 81, scope: !334)
!353 = !DILocation(line: 29, column: 81, scope: !334, atomGroup: 2, atomRank: 2)
!354 = !DILocation(line: 29, column: 81, scope: !334, atomGroup: 2, atomRank: 1)
!355 = distinct !DISubprogram(name: "mk_iii", scope: !1, file: !1, line: 30, type: !356, scopeLine: 30, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !358, keyInstructions: true)
!356 = !DISubroutineType(types: !357)
!357 = !{!103, !5}
!358 = !{!359, !360}
!359 = !DILocalVariable(name: "x", arg: 1, scope: !355, file: !1, line: 30, type: !5)
!360 = !DILocalVariable(name: "s", scope: !355, file: !1, line: 30, type: !103)
!361 = !DILocation(line: 30, column: 23, scope: !355)
!362 = !DILocation(line: 30, column: 39, scope: !355)
!363 = !DILocation(line: 30, column: 43, scope: !355)
!364 = !DILocation(line: 30, column: 44, scope: !355, atomGroup: 1, atomRank: 2)
!365 = !DILocation(line: 30, column: 43, scope: !355, atomGroup: 1, atomRank: 1)
!366 = !DILocation(line: 30, column: 48, scope: !355)
!367 = !DILocation(line: 30, column: 47, scope: !355, atomGroup: 1, atomRank: 2)
!368 = !DILocation(line: 30, column: 51, scope: !355)
!369 = !DILocation(line: 30, column: 53, scope: !355, atomGroup: 1, atomRank: 2)
!370 = !DILocation(line: 30, column: 59, scope: !355)
!371 = !DILocation(line: 30, column: 59, scope: !355, atomGroup: 2, atomRank: 2)
!372 = !DILocation(line: 30, column: 59, scope: !355, atomGroup: 2, atomRank: 1)
!373 = distinct !DISubprogram(name: "mk_lll", scope: !1, file: !1, line: 31, type: !374, scopeLine: 31, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !376, keyInstructions: true)
!374 = !DISubroutineType(types: !375)
!375 = !{!147, !3}
!376 = !{!377, !378}
!377 = !DILocalVariable(name: "x", arg: 1, scope: !373, file: !1, line: 31, type: !3)
!378 = !DILocalVariable(name: "s", scope: !373, file: !1, line: 31, type: !147)
!379 = !DILocation(line: 31, column: 24, scope: !373)
!380 = !DILocation(line: 31, column: 40, scope: !373)
!381 = !DILocation(line: 31, column: 44, scope: !373)
!382 = !DILocation(line: 31, column: 45, scope: !373, atomGroup: 1, atomRank: 2)
!383 = !DILocation(line: 31, column: 44, scope: !373, atomGroup: 1, atomRank: 1)
!384 = !DILocation(line: 31, column: 48, scope: !373)
!385 = !DILocation(line: 31, column: 50, scope: !373, atomGroup: 1, atomRank: 2)
!386 = !DILocation(line: 31, column: 65, scope: !373)
!387 = !DILocation(line: 31, column: 64, scope: !373, atomGroup: 1, atomRank: 2)
!388 = !DILocation(line: 31, column: 69, scope: !373, atomGroup: 2, atomRank: 1)
!389 = distinct !DISubprogram(name: "mk_fff", scope: !1, file: !1, line: 32, type: !390, scopeLine: 32, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !392, keyInstructions: true)
!390 = !DISubroutineType(types: !391)
!391 = !{!191, !174}
!392 = !{!393, !394}
!393 = !DILocalVariable(name: "x", arg: 1, scope: !389, file: !1, line: 32, type: !174)
!394 = !DILocalVariable(name: "s", scope: !389, file: !1, line: 32, type: !191)
!395 = !{!182, !182, i64 0}
!396 = !DILocation(line: 32, column: 25, scope: !389)
!397 = !DILocation(line: 32, column: 41, scope: !389)
!398 = !DILocation(line: 32, column: 45, scope: !389)
!399 = !DILocation(line: 32, column: 46, scope: !389, atomGroup: 1, atomRank: 2)
!400 = !DILocation(line: 32, column: 45, scope: !389, atomGroup: 1, atomRank: 1)
!401 = !DILocation(line: 32, column: 49, scope: !389)
!402 = !DILocation(line: 32, column: 51, scope: !389, atomGroup: 1, atomRank: 2)
!403 = !DILocation(line: 32, column: 56, scope: !389)
!404 = !DILocation(line: 32, column: 58, scope: !389, atomGroup: 1, atomRank: 2)
!405 = !DILocation(line: 32, column: 64, scope: !389)
!406 = !DILocation(line: 32, column: 64, scope: !389, atomGroup: 2, atomRank: 2)
!407 = !DILocation(line: 32, column: 64, scope: !389, atomGroup: 2, atomRank: 1)
!408 = distinct !DISubprogram(name: "mk_dd", scope: !1, file: !1, line: 33, type: !409, scopeLine: 33, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !411, keyInstructions: true)
!409 = !DISubroutineType(types: !410)
!410 = !{!213, !170}
!411 = !{!412, !413}
!412 = !DILocalVariable(name: "x", arg: 1, scope: !408, file: !1, line: 33, type: !170)
!413 = !DILocalVariable(name: "s", scope: !408, file: !1, line: 33, type: !213)
!414 = !{!223, !223, i64 0}
!415 = !DILocation(line: 33, column: 24, scope: !408)
!416 = !DILocation(line: 33, column: 39, scope: !408)
!417 = !DILocation(line: 33, column: 43, scope: !408)
!418 = !DILocation(line: 33, column: 44, scope: !408, atomGroup: 1, atomRank: 2)
!419 = !DILocation(line: 33, column: 43, scope: !408, atomGroup: 1, atomRank: 1)
!420 = !DILocation(line: 33, column: 48, scope: !408)
!421 = !DILocation(line: 33, column: 47, scope: !408, atomGroup: 1, atomRank: 2)
!422 = !DILocation(line: 33, column: 52, scope: !408, atomGroup: 2, atomRank: 2)
!423 = !DILocation(line: 33, column: 52, scope: !408, atomGroup: 2, atomRank: 1)
!424 = distinct !DISubprogram(name: "mk_id", scope: !1, file: !1, line: 34, type: !425, scopeLine: 34, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !427, keyInstructions: true)
!425 = !DISubroutineType(types: !426)
!426 = !{!232, !5}
!427 = !{!428, !429}
!428 = !DILocalVariable(name: "x", arg: 1, scope: !424, file: !1, line: 34, type: !5)
!429 = !DILocalVariable(name: "s", scope: !424, file: !1, line: 34, type: !232)
!430 = !DILocation(line: 34, column: 21, scope: !424)
!431 = !DILocation(line: 34, column: 36, scope: !424)
!432 = !DILocation(line: 34, column: 40, scope: !424)
!433 = !DILocation(line: 34, column: 41, scope: !424, atomGroup: 1, atomRank: 2)
!434 = !DILocation(line: 34, column: 40, scope: !424, atomGroup: 1, atomRank: 1)
!435 = !DILocation(line: 34, column: 44, scope: !424)
!436 = !DILocation(line: 34, column: 46, scope: !424, atomGroup: 1, atomRank: 2)
!437 = !DILocation(line: 34, column: 54, scope: !424, atomGroup: 2, atomRank: 2)
!438 = !DILocation(line: 34, column: 54, scope: !424, atomGroup: 2, atomRank: 1)
!439 = distinct !DISubprogram(name: "mk_di", scope: !1, file: !1, line: 35, type: !440, scopeLine: 35, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !442, keyInstructions: true)
!440 = !DISubroutineType(types: !441)
!441 = !{!250, !170}
!442 = !{!443, !444}
!443 = !DILocalVariable(name: "x", arg: 1, scope: !439, file: !1, line: 35, type: !170)
!444 = !DILocalVariable(name: "s", scope: !439, file: !1, line: 35, type: !250)
!445 = !DILocation(line: 35, column: 24, scope: !439)
!446 = !DILocation(line: 35, column: 39, scope: !439)
!447 = !DILocation(line: 35, column: 43, scope: !439)
!448 = !DILocation(line: 35, column: 44, scope: !439, atomGroup: 1, atomRank: 2)
!449 = !DILocation(line: 35, column: 43, scope: !439, atomGroup: 1, atomRank: 1)
!450 = !DILocation(line: 35, column: 52, scope: !439)
!451 = !DILocation(line: 35, column: 47, scope: !439)
!452 = !DILocation(line: 35, column: 54, scope: !439, atomGroup: 1, atomRank: 2)
!453 = !DILocation(line: 35, column: 60, scope: !439, atomGroup: 2, atomRank: 2)
!454 = !DILocation(line: 35, column: 60, scope: !439, atomGroup: 2, atomRank: 1)
!455 = distinct !DISubprogram(name: "mk_big", scope: !1, file: !1, line: 36, type: !456, scopeLine: 36, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !458, keyInstructions: true)
!456 = !DISubroutineType(types: !457)
!457 = !{!287, !5}
!458 = !{!459, !460, !461}
!459 = !DILocalVariable(name: "x", arg: 1, scope: !455, file: !1, line: 36, type: !5)
!460 = !DILocalVariable(name: "s", scope: !455, file: !1, line: 36, type: !287)
!461 = !DILocalVariable(name: "i", scope: !462, file: !1, line: 36, type: !5)
!462 = distinct !DILexicalBlock(scope: !455, file: !1, line: 36, column: 42)
!463 = !DILocation(line: 36, column: 23, scope: !455)
!464 = !DILocation(line: 36, column: 39, scope: !455)
!465 = !DILocation(line: 36, column: 47, scope: !462)
!466 = !DILocation(line: 36, column: 51, scope: !462)
!467 = !DILocation(line: 36, column: 51, scope: !462, atomGroup: 1, atomRank: 1)
!468 = !DILocation(line: 36, column: 58, scope: !469)
!469 = distinct !DILexicalBlock(scope: !462, file: !1, line: 36, column: 42)
!470 = !DILocation(line: 36, column: 60, scope: !469, atomGroup: 2, atomRank: 1)
!471 = !DILocation(line: 36, column: 42, scope: !462, atomGroup: 3, atomRank: 1)
!472 = !DILocation(line: 36, column: 42, scope: !469)
!473 = !DILocation(line: 36, column: 80, scope: !469)
!474 = !DILocation(line: 36, column: 84, scope: !469)
!475 = !DILocation(line: 36, column: 82, scope: !469, atomGroup: 4, atomRank: 2)
!476 = !DILocation(line: 36, column: 73, scope: !469)
!477 = !DILocation(line: 36, column: 75, scope: !469)
!478 = !DILocation(line: 36, column: 71, scope: !469)
!479 = !DILocation(line: 36, column: 78, scope: !469, atomGroup: 4, atomRank: 1)
!480 = !DILocation(line: 36, column: 71, scope: !469, atomGroup: 6, atomRank: 1)
!481 = !DILocation(line: 36, column: 67, scope: !469)
!482 = !DILocation(line: 36, column: 67, scope: !469, atomGroup: 5, atomRank: 2)
!483 = !DILocation(line: 36, column: 67, scope: !469, atomGroup: 5, atomRank: 1)
!484 = distinct !{!484, !485, !486, !330}
!485 = !DILocation(line: 36, column: 42, scope: !462)
!486 = !DILocation(line: 36, column: 84, scope: !462)
!487 = !DILocation(line: 36, column: 87, scope: !455, atomGroup: 7, atomRank: 1)
!488 = distinct !DISubprogram(name: "many", scope: !1, file: !1, line: 37, type: !489, scopeLine: 37, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !491, keyInstructions: true)
!489 = !DISubroutineType(types: !490)
!490 = !{!170, !83, !213, !147, !268, !171, !232, !129, !213, !83}
!491 = !{!492, !493, !494, !495, !496, !497, !498, !499, !500}
!492 = !DILocalVariable(name: "a", arg: 1, scope: !488, file: !1, line: 37, type: !83)
!493 = !DILocalVariable(name: "b", arg: 2, scope: !488, file: !1, line: 37, type: !213)
!494 = !DILocalVariable(name: "c", arg: 3, scope: !488, file: !1, line: 37, type: !147)
!495 = !DILocalVariable(name: "d", arg: 4, scope: !488, file: !1, line: 37, type: !268)
!496 = !DILocalVariable(name: "e", arg: 5, scope: !488, file: !1, line: 37, type: !171)
!497 = !DILocalVariable(name: "f", arg: 6, scope: !488, file: !1, line: 37, type: !232)
!498 = !DILocalVariable(name: "g", arg: 7, scope: !488, file: !1, line: 37, type: !129)
!499 = !DILocalVariable(name: "h", arg: 8, scope: !488, file: !1, line: 37, type: !213)
!500 = !DILocalVariable(name: "i", arg: 9, scope: !488, file: !1, line: 37, type: !83)
!501 = !DILocation(line: 37, column: 23, scope: !488)
!502 = !DILocation(line: 37, column: 36, scope: !488)
!503 = !DILocation(line: 37, column: 50, scope: !488)
!504 = !DILocation(line: 37, column: 63, scope: !488)
!505 = !DILocation(line: 37, column: 76, scope: !488)
!506 = !DILocation(line: 37, column: 89, scope: !488)
!507 = !DILocation(line: 37, column: 102, scope: !488)
!508 = !DILocation(line: 37, column: 115, scope: !488)
!509 = !DILocation(line: 37, column: 128, scope: !488)
!510 = !DILocation(line: 38, column: 12, scope: !488)
!511 = !DILocation(line: 38, column: 18, scope: !488)
!512 = !DILocation(line: 38, column: 14, scope: !488)
!513 = !DILocation(line: 38, column: 10, scope: !488)
!514 = !DILocation(line: 38, column: 24, scope: !488)
!515 = !DILocation(line: 38, column: 20, scope: !488)
!516 = !DILocation(line: 38, column: 30, scope: !488)
!517 = !DILocation(line: 38, column: 26, scope: !488)
!518 = !DILocation(line: 38, column: 36, scope: !488)
!519 = !DILocation(line: 38, column: 34, scope: !488)
!520 = !DILocation(line: 38, column: 32, scope: !488)
!521 = !DILocation(line: 38, column: 42, scope: !488)
!522 = !DILocation(line: 38, column: 40, scope: !488)
!523 = !DILocation(line: 38, column: 38, scope: !488)
!524 = !DILocation(line: 38, column: 48, scope: !488)
!525 = !DILocation(line: 38, column: 46, scope: !488)
!526 = !DILocation(line: 38, column: 44, scope: !488)
!527 = !DILocation(line: 38, column: 54, scope: !488)
!528 = !DILocation(line: 38, column: 52, scope: !488)
!529 = !DILocation(line: 38, column: 50, scope: !488)
!530 = !DILocation(line: 38, column: 60, scope: !488)
!531 = !DILocation(line: 38, column: 58, scope: !488)
!532 = !DILocation(line: 38, column: 56, scope: !488)
!533 = !DILocation(line: 38, column: 66, scope: !488)
!534 = !DILocation(line: 38, column: 64, scope: !488)
!535 = !DILocation(line: 38, column: 62, scope: !488)
!536 = !DILocation(line: 38, column: 72, scope: !488)
!537 = !DILocation(line: 38, column: 70, scope: !488)
!538 = !DILocation(line: 38, column: 68, scope: !488)
!539 = !DILocation(line: 38, column: 78, scope: !488)
!540 = !DILocation(line: 38, column: 76, scope: !488)
!541 = !DILocation(line: 38, column: 74, scope: !488)
!542 = !DILocation(line: 38, column: 84, scope: !488)
!543 = !DILocation(line: 38, column: 80, scope: !488)
!544 = !DILocation(line: 38, column: 90, scope: !488)
!545 = !DILocation(line: 38, column: 88, scope: !488)
!546 = !DILocation(line: 38, column: 86, scope: !488)
!547 = !DILocation(line: 38, column: 96, scope: !488)
!548 = !DILocation(line: 38, column: 94, scope: !488)
!549 = !DILocation(line: 38, column: 92, scope: !488)
!550 = !DILocation(line: 38, column: 102, scope: !488)
!551 = !DILocation(line: 38, column: 98, scope: !488)
!552 = !DILocation(line: 38, column: 108, scope: !488)
!553 = !DILocation(line: 38, column: 104, scope: !488)
!554 = !DILocation(line: 38, column: 114, scope: !488)
!555 = !DILocation(line: 38, column: 112, scope: !488)
!556 = !DILocation(line: 38, column: 110, scope: !488)
!557 = !DILocation(line: 38, column: 120, scope: !488)
!558 = !DILocation(line: 38, column: 118, scope: !488)
!559 = !DILocation(line: 38, column: 116, scope: !488, atomGroup: 1, atomRank: 2)
!560 = !DILocation(line: 38, column: 3, scope: !488, atomGroup: 1, atomRank: 1)
