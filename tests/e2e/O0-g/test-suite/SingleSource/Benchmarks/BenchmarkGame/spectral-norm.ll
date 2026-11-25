; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/spectral-norm.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/spectral-norm.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/spectral-norm.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%0.9f\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local double @eval_A(i32 noundef %0, i32 noundef %1) #0 !dbg !16 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !22, !DIExpression(), !23)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !24, !DIExpression(), !25)
  %5 = load i32, ptr %3, align 4, !dbg !26
  %6 = load i32, ptr %4, align 4, !dbg !27
  %7 = add nsw i32 %5, %6, !dbg !28
  %8 = load i32, ptr %3, align 4, !dbg !29
  %9 = load i32, ptr %4, align 4, !dbg !30
  %10 = add nsw i32 %8, %9, !dbg !31
  %11 = add nsw i32 %10, 1, !dbg !32
  %12 = mul nsw i32 %7, %11, !dbg !33
  %13 = sdiv i32 %12, 2, !dbg !34
  %14 = load i32, ptr %3, align 4, !dbg !35
  %15 = add nsw i32 %13, %14, !dbg !36
  %16 = add nsw i32 %15, 1, !dbg !37
  %17 = sitofp i32 %16 to double, !dbg !38
  %18 = fdiv double 1.000000e+00, %17, !dbg !39
  ret double %18, !dbg !40
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @eval_A_times_u(i32 noundef %0, ptr noundef %1, ptr noundef %2) #0 !dbg !41 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !47, !DIExpression(), !48)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !49, !DIExpression(), !50)
  store ptr %2, ptr %6, align 8
    #dbg_declare(ptr %6, !51, !DIExpression(), !52)
    #dbg_declare(ptr %7, !53, !DIExpression(), !54)
    #dbg_declare(ptr %8, !55, !DIExpression(), !56)
  store i32 0, ptr %7, align 4, !dbg !57
  br label %9, !dbg !59

9:                                                ; preds = %41, %3
  %10 = load i32, ptr %7, align 4, !dbg !60
  %11 = load i32, ptr %4, align 4, !dbg !62
  %12 = icmp slt i32 %10, %11, !dbg !63
  br i1 %12, label %13, label %44, !dbg !64

13:                                               ; preds = %9
  %14 = load ptr, ptr %6, align 8, !dbg !65
  %15 = load i32, ptr %7, align 4, !dbg !67
  %16 = sext i32 %15 to i64, !dbg !65
  %17 = getelementptr inbounds double, ptr %14, i64 %16, !dbg !65
  store double 0.000000e+00, ptr %17, align 8, !dbg !68
  store i32 0, ptr %8, align 4, !dbg !69
  br label %18, !dbg !71

18:                                               ; preds = %37, %13
  %19 = load i32, ptr %8, align 4, !dbg !72
  %20 = load i32, ptr %4, align 4, !dbg !74
  %21 = icmp slt i32 %19, %20, !dbg !75
  br i1 %21, label %22, label %40, !dbg !76

22:                                               ; preds = %18
  %23 = load i32, ptr %7, align 4, !dbg !77
  %24 = load i32, ptr %8, align 4, !dbg !78
  %25 = call double @eval_A(i32 noundef %23, i32 noundef %24), !dbg !79
  %26 = load ptr, ptr %5, align 8, !dbg !80
  %27 = load i32, ptr %8, align 4, !dbg !81
  %28 = sext i32 %27 to i64, !dbg !80
  %29 = getelementptr inbounds double, ptr %26, i64 %28, !dbg !80
  %30 = load double, ptr %29, align 8, !dbg !80
  %31 = load ptr, ptr %6, align 8, !dbg !82
  %32 = load i32, ptr %7, align 4, !dbg !83
  %33 = sext i32 %32 to i64, !dbg !82
  %34 = getelementptr inbounds double, ptr %31, i64 %33, !dbg !82
  %35 = load double, ptr %34, align 8, !dbg !84
  %36 = call double @llvm.fmuladd.f64(double %25, double %30, double %35), !dbg !84
  store double %36, ptr %34, align 8, !dbg !84
  br label %37, !dbg !82

37:                                               ; preds = %22
  %38 = load i32, ptr %8, align 4, !dbg !85
  %39 = add nsw i32 %38, 1, !dbg !85
  store i32 %39, ptr %8, align 4, !dbg !85
  br label %18, !dbg !86, !llvm.loop !87

40:                                               ; preds = %18
  br label %41, !dbg !90

41:                                               ; preds = %40
  %42 = load i32, ptr %7, align 4, !dbg !91
  %43 = add nsw i32 %42, 1, !dbg !91
  store i32 %43, ptr %7, align 4, !dbg !91
  br label %9, !dbg !92, !llvm.loop !93

44:                                               ; preds = %9
  ret void, !dbg !95
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

; Function Attrs: noinline nounwind uwtable
define dso_local void @eval_At_times_u(i32 noundef %0, ptr noundef %1, ptr noundef %2) #0 !dbg !96 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !97, !DIExpression(), !98)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !99, !DIExpression(), !100)
  store ptr %2, ptr %6, align 8
    #dbg_declare(ptr %6, !101, !DIExpression(), !102)
    #dbg_declare(ptr %7, !103, !DIExpression(), !104)
    #dbg_declare(ptr %8, !105, !DIExpression(), !106)
  store i32 0, ptr %7, align 4, !dbg !107
  br label %9, !dbg !109

9:                                                ; preds = %41, %3
  %10 = load i32, ptr %7, align 4, !dbg !110
  %11 = load i32, ptr %4, align 4, !dbg !112
  %12 = icmp slt i32 %10, %11, !dbg !113
  br i1 %12, label %13, label %44, !dbg !114

13:                                               ; preds = %9
  %14 = load ptr, ptr %6, align 8, !dbg !115
  %15 = load i32, ptr %7, align 4, !dbg !117
  %16 = sext i32 %15 to i64, !dbg !115
  %17 = getelementptr inbounds double, ptr %14, i64 %16, !dbg !115
  store double 0.000000e+00, ptr %17, align 8, !dbg !118
  store i32 0, ptr %8, align 4, !dbg !119
  br label %18, !dbg !121

18:                                               ; preds = %37, %13
  %19 = load i32, ptr %8, align 4, !dbg !122
  %20 = load i32, ptr %4, align 4, !dbg !124
  %21 = icmp slt i32 %19, %20, !dbg !125
  br i1 %21, label %22, label %40, !dbg !126

22:                                               ; preds = %18
  %23 = load i32, ptr %8, align 4, !dbg !127
  %24 = load i32, ptr %7, align 4, !dbg !128
  %25 = call double @eval_A(i32 noundef %23, i32 noundef %24), !dbg !129
  %26 = load ptr, ptr %5, align 8, !dbg !130
  %27 = load i32, ptr %8, align 4, !dbg !131
  %28 = sext i32 %27 to i64, !dbg !130
  %29 = getelementptr inbounds double, ptr %26, i64 %28, !dbg !130
  %30 = load double, ptr %29, align 8, !dbg !130
  %31 = load ptr, ptr %6, align 8, !dbg !132
  %32 = load i32, ptr %7, align 4, !dbg !133
  %33 = sext i32 %32 to i64, !dbg !132
  %34 = getelementptr inbounds double, ptr %31, i64 %33, !dbg !132
  %35 = load double, ptr %34, align 8, !dbg !134
  %36 = call double @llvm.fmuladd.f64(double %25, double %30, double %35), !dbg !134
  store double %36, ptr %34, align 8, !dbg !134
  br label %37, !dbg !132

37:                                               ; preds = %22
  %38 = load i32, ptr %8, align 4, !dbg !135
  %39 = add nsw i32 %38, 1, !dbg !135
  store i32 %39, ptr %8, align 4, !dbg !135
  br label %18, !dbg !136, !llvm.loop !137

40:                                               ; preds = %18
  br label %41, !dbg !139

41:                                               ; preds = %40
  %42 = load i32, ptr %7, align 4, !dbg !140
  %43 = add nsw i32 %42, 1, !dbg !140
  store i32 %43, ptr %7, align 4, !dbg !140
  br label %9, !dbg !141, !llvm.loop !142

44:                                               ; preds = %9
  ret void, !dbg !144
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @eval_AtA_times_u(i32 noundef %0, ptr noundef %1, ptr noundef %2) #0 !dbg !145 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i64, align 8
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !146, !DIExpression(), !147)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !148, !DIExpression(), !149)
  store ptr %2, ptr %6, align 8
    #dbg_declare(ptr %6, !150, !DIExpression(), !151)
  %9 = load i32, ptr %4, align 4, !dbg !152
  %10 = zext i32 %9 to i64, !dbg !153
  %11 = call ptr @llvm.stacksave.p0(), !dbg !153
  store ptr %11, ptr %7, align 8, !dbg !153
  %12 = alloca double, i64 %10, align 16, !dbg !153
  store i64 %10, ptr %8, align 8, !dbg !153
    #dbg_declare(ptr %8, !154, !DIExpression(), !156)
    #dbg_declare(ptr %12, !157, !DIExpression(), !161)
  %13 = load i32, ptr %4, align 4, !dbg !162
  %14 = load ptr, ptr %5, align 8, !dbg !163
  call void @eval_A_times_u(i32 noundef %13, ptr noundef %14, ptr noundef %12), !dbg !164
  %15 = load i32, ptr %4, align 4, !dbg !165
  %16 = load ptr, ptr %6, align 8, !dbg !166
  call void @eval_At_times_u(i32 noundef %15, ptr noundef %12, ptr noundef %16), !dbg !167
  %17 = load ptr, ptr %7, align 8, !dbg !168
  call void @llvm.stackrestore.p0(ptr %17), !dbg !168
  ret void, !dbg !168
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #2

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !169 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca double, align 8
  %12 = alloca double, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !174, !DIExpression(), !175)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !176, !DIExpression(), !177)
    #dbg_declare(ptr %6, !178, !DIExpression(), !179)
    #dbg_declare(ptr %7, !180, !DIExpression(), !181)
  %13 = load i32, ptr %4, align 4, !dbg !182
  %14 = icmp eq i32 %13, 2, !dbg !183
  br i1 %14, label %15, label %20, !dbg !184

15:                                               ; preds = %2
  %16 = load ptr, ptr %5, align 8, !dbg !185
  %17 = getelementptr inbounds ptr, ptr %16, i64 1, !dbg !185
  %18 = load ptr, ptr %17, align 8, !dbg !185
  %19 = call i32 @atoi(ptr noundef %18) #6, !dbg !186
  br label %21, !dbg !184

20:                                               ; preds = %2
  br label %21, !dbg !184

21:                                               ; preds = %20, %15
  %22 = phi i32 [ %19, %15 ], [ 2000, %20 ], !dbg !184
  store i32 %22, ptr %7, align 4, !dbg !181
  %23 = load i32, ptr %7, align 4, !dbg !187
  %24 = zext i32 %23 to i64, !dbg !188
  %25 = call ptr @llvm.stacksave.p0(), !dbg !188
  store ptr %25, ptr %8, align 8, !dbg !188
  %26 = alloca double, i64 %24, align 16, !dbg !188
  store i64 %24, ptr %9, align 8, !dbg !188
    #dbg_declare(ptr %9, !189, !DIExpression(), !190)
    #dbg_declare(ptr %26, !191, !DIExpression(), !195)
  %27 = load i32, ptr %7, align 4, !dbg !196
  %28 = zext i32 %27 to i64, !dbg !188
  %29 = alloca double, i64 %28, align 16, !dbg !188
  store i64 %28, ptr %10, align 8, !dbg !188
    #dbg_declare(ptr %10, !197, !DIExpression(), !190)
    #dbg_declare(ptr %29, !198, !DIExpression(), !202)
    #dbg_declare(ptr %11, !203, !DIExpression(), !204)
    #dbg_declare(ptr %12, !205, !DIExpression(), !206)
  store i32 0, ptr %6, align 4, !dbg !207
  br label %30, !dbg !209

30:                                               ; preds = %38, %21
  %31 = load i32, ptr %6, align 4, !dbg !210
  %32 = load i32, ptr %7, align 4, !dbg !212
  %33 = icmp slt i32 %31, %32, !dbg !213
  br i1 %33, label %34, label %41, !dbg !214

34:                                               ; preds = %30
  %35 = load i32, ptr %6, align 4, !dbg !215
  %36 = sext i32 %35 to i64, !dbg !216
  %37 = getelementptr inbounds double, ptr %26, i64 %36, !dbg !216
  store double 1.000000e+00, ptr %37, align 8, !dbg !217
  br label %38, !dbg !216

38:                                               ; preds = %34
  %39 = load i32, ptr %6, align 4, !dbg !218
  %40 = add nsw i32 %39, 1, !dbg !218
  store i32 %40, ptr %6, align 4, !dbg !218
  br label %30, !dbg !219, !llvm.loop !220

41:                                               ; preds = %30
  store i32 0, ptr %6, align 4, !dbg !222
  br label %42, !dbg !224

42:                                               ; preds = %48, %41
  %43 = load i32, ptr %6, align 4, !dbg !225
  %44 = icmp slt i32 %43, 10, !dbg !227
  br i1 %44, label %45, label %51, !dbg !228

45:                                               ; preds = %42
  %46 = load i32, ptr %7, align 4, !dbg !229
  call void @eval_AtA_times_u(i32 noundef %46, ptr noundef %26, ptr noundef %29), !dbg !231
  %47 = load i32, ptr %7, align 4, !dbg !232
  call void @eval_AtA_times_u(i32 noundef %47, ptr noundef %29, ptr noundef %26), !dbg !233
  br label %48, !dbg !234

48:                                               ; preds = %45
  %49 = load i32, ptr %6, align 4, !dbg !235
  %50 = add nsw i32 %49, 1, !dbg !235
  store i32 %50, ptr %6, align 4, !dbg !235
  br label %42, !dbg !236, !llvm.loop !237

51:                                               ; preds = %42
  store double 0.000000e+00, ptr %12, align 8, !dbg !239
  store double 0.000000e+00, ptr %11, align 8, !dbg !240
  store i32 0, ptr %6, align 4, !dbg !241
  br label %52, !dbg !243

52:                                               ; preds = %77, %51
  %53 = load i32, ptr %6, align 4, !dbg !244
  %54 = load i32, ptr %7, align 4, !dbg !246
  %55 = icmp slt i32 %53, %54, !dbg !247
  br i1 %55, label %56, label %80, !dbg !248

56:                                               ; preds = %52
  %57 = load i32, ptr %6, align 4, !dbg !249
  %58 = sext i32 %57 to i64, !dbg !251
  %59 = getelementptr inbounds double, ptr %26, i64 %58, !dbg !251
  %60 = load double, ptr %59, align 8, !dbg !251
  %61 = load i32, ptr %6, align 4, !dbg !252
  %62 = sext i32 %61 to i64, !dbg !253
  %63 = getelementptr inbounds double, ptr %29, i64 %62, !dbg !253
  %64 = load double, ptr %63, align 8, !dbg !253
  %65 = load double, ptr %11, align 8, !dbg !254
  %66 = call double @llvm.fmuladd.f64(double %60, double %64, double %65), !dbg !254
  store double %66, ptr %11, align 8, !dbg !254
  %67 = load i32, ptr %6, align 4, !dbg !255
  %68 = sext i32 %67 to i64, !dbg !256
  %69 = getelementptr inbounds double, ptr %29, i64 %68, !dbg !256
  %70 = load double, ptr %69, align 8, !dbg !256
  %71 = load i32, ptr %6, align 4, !dbg !257
  %72 = sext i32 %71 to i64, !dbg !258
  %73 = getelementptr inbounds double, ptr %29, i64 %72, !dbg !258
  %74 = load double, ptr %73, align 8, !dbg !258
  %75 = load double, ptr %12, align 8, !dbg !259
  %76 = call double @llvm.fmuladd.f64(double %70, double %74, double %75), !dbg !259
  store double %76, ptr %12, align 8, !dbg !259
  br label %77, !dbg !260

77:                                               ; preds = %56
  %78 = load i32, ptr %6, align 4, !dbg !261
  %79 = add nsw i32 %78, 1, !dbg !261
  store i32 %79, ptr %6, align 4, !dbg !261
  br label %52, !dbg !262, !llvm.loop !263

80:                                               ; preds = %52
  %81 = load double, ptr %11, align 8, !dbg !265
  %82 = load double, ptr %12, align 8, !dbg !266
  %83 = fdiv double %81, %82, !dbg !267
  %84 = call double @sqrt(double noundef %83) #7, !dbg !268
  %85 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %84), !dbg !269
  store i32 0, ptr %3, align 4, !dbg !270
  %86 = load ptr, ptr %8, align 8, !dbg !271
  call void @llvm.stackrestore.p0(ptr %86), !dbg !271
  %87 = load i32, ptr %3, align 4, !dbg !271
  ret i32 %87, !dbg !271
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @atoi(ptr noundef) #3

declare i32 @printf(ptr noundef, ...) #4

; Function Attrs: nounwind
declare double @sqrt(double noundef) #5

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nofree nosync nounwind willreturn }
attributes #3 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind willreturn memory(read) }
attributes #7 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 51, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/spectral-norm.c", directory: ".", checksumkind: CSK_MD5, checksum: "7bab3abcef9ce375e5e050bb4d5eb571")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "eval_A", scope: !2, file: !2, line: 13, type: !17, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !21)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !20, !20}
!19 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!20 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!21 = !{}
!22 = !DILocalVariable(name: "i", arg: 1, scope: !16, file: !2, line: 13, type: !20)
!23 = !DILocation(line: 13, column: 19, scope: !16)
!24 = !DILocalVariable(name: "j", arg: 2, scope: !16, file: !2, line: 13, type: !20)
!25 = !DILocation(line: 13, column: 26, scope: !16)
!26 = !DILocation(line: 13, column: 44, scope: !16)
!27 = !DILocation(line: 13, column: 46, scope: !16)
!28 = !DILocation(line: 13, column: 45, scope: !16)
!29 = !DILocation(line: 13, column: 50, scope: !16)
!30 = !DILocation(line: 13, column: 52, scope: !16)
!31 = !DILocation(line: 13, column: 51, scope: !16)
!32 = !DILocation(line: 13, column: 53, scope: !16)
!33 = !DILocation(line: 13, column: 48, scope: !16)
!34 = !DILocation(line: 13, column: 56, scope: !16)
!35 = !DILocation(line: 13, column: 59, scope: !16)
!36 = !DILocation(line: 13, column: 58, scope: !16)
!37 = !DILocation(line: 13, column: 60, scope: !16)
!38 = !DILocation(line: 13, column: 42, scope: !16)
!39 = !DILocation(line: 13, column: 41, scope: !16)
!40 = !DILocation(line: 13, column: 31, scope: !16)
!41 = distinct !DISubprogram(name: "eval_A_times_u", scope: !2, file: !2, line: 15, type: !42, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !21)
!42 = !DISubroutineType(types: !43)
!43 = !{null, !20, !44, !46}
!44 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !45, size: 64)
!45 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !19)
!46 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !19, size: 64)
!47 = !DILocalVariable(name: "N", arg: 1, scope: !41, file: !2, line: 15, type: !20)
!48 = !DILocation(line: 15, column: 25, scope: !41)
!49 = !DILocalVariable(name: "u", arg: 2, scope: !41, file: !2, line: 15, type: !44)
!50 = !DILocation(line: 15, column: 41, scope: !41)
!51 = !DILocalVariable(name: "Au", arg: 3, scope: !41, file: !2, line: 15, type: !46)
!52 = !DILocation(line: 15, column: 53, scope: !41)
!53 = !DILocalVariable(name: "i", scope: !41, file: !2, line: 17, type: !20)
!54 = !DILocation(line: 17, column: 7, scope: !41)
!55 = !DILocalVariable(name: "j", scope: !41, file: !2, line: 17, type: !20)
!56 = !DILocation(line: 17, column: 9, scope: !41)
!57 = !DILocation(line: 18, column: 8, scope: !58)
!58 = distinct !DILexicalBlock(scope: !41, file: !2, line: 18, column: 3)
!59 = !DILocation(line: 18, column: 7, scope: !58)
!60 = !DILocation(line: 18, column: 11, scope: !61)
!61 = distinct !DILexicalBlock(scope: !58, file: !2, line: 18, column: 3)
!62 = !DILocation(line: 18, column: 13, scope: !61)
!63 = !DILocation(line: 18, column: 12, scope: !61)
!64 = !DILocation(line: 18, column: 3, scope: !58)
!65 = !DILocation(line: 20, column: 7, scope: !66)
!66 = distinct !DILexicalBlock(scope: !61, file: !2, line: 19, column: 5)
!67 = !DILocation(line: 20, column: 10, scope: !66)
!68 = !DILocation(line: 20, column: 12, scope: !66)
!69 = !DILocation(line: 21, column: 12, scope: !70)
!70 = distinct !DILexicalBlock(scope: !66, file: !2, line: 21, column: 7)
!71 = !DILocation(line: 21, column: 11, scope: !70)
!72 = !DILocation(line: 21, column: 15, scope: !73)
!73 = distinct !DILexicalBlock(scope: !70, file: !2, line: 21, column: 7)
!74 = !DILocation(line: 21, column: 17, scope: !73)
!75 = !DILocation(line: 21, column: 16, scope: !73)
!76 = !DILocation(line: 21, column: 7, scope: !70)
!77 = !DILocation(line: 21, column: 38, scope: !73)
!78 = !DILocation(line: 21, column: 40, scope: !73)
!79 = !DILocation(line: 21, column: 31, scope: !73)
!80 = !DILocation(line: 21, column: 43, scope: !73)
!81 = !DILocation(line: 21, column: 45, scope: !73)
!82 = !DILocation(line: 21, column: 24, scope: !73)
!83 = !DILocation(line: 21, column: 27, scope: !73)
!84 = !DILocation(line: 21, column: 29, scope: !73)
!85 = !DILocation(line: 21, column: 20, scope: !73)
!86 = !DILocation(line: 21, column: 7, scope: !73)
!87 = distinct !{!87, !76, !88, !89}
!88 = !DILocation(line: 21, column: 46, scope: !70)
!89 = !{!"llvm.loop.mustprogress"}
!90 = !DILocation(line: 22, column: 5, scope: !66)
!91 = !DILocation(line: 18, column: 16, scope: !61)
!92 = !DILocation(line: 18, column: 3, scope: !61)
!93 = distinct !{!93, !64, !94, !89}
!94 = !DILocation(line: 22, column: 5, scope: !58)
!95 = !DILocation(line: 23, column: 1, scope: !41)
!96 = distinct !DISubprogram(name: "eval_At_times_u", scope: !2, file: !2, line: 25, type: !42, scopeLine: 26, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !21)
!97 = !DILocalVariable(name: "N", arg: 1, scope: !96, file: !2, line: 25, type: !20)
!98 = !DILocation(line: 25, column: 26, scope: !96)
!99 = !DILocalVariable(name: "u", arg: 2, scope: !96, file: !2, line: 25, type: !44)
!100 = !DILocation(line: 25, column: 42, scope: !96)
!101 = !DILocalVariable(name: "Au", arg: 3, scope: !96, file: !2, line: 25, type: !46)
!102 = !DILocation(line: 25, column: 54, scope: !96)
!103 = !DILocalVariable(name: "i", scope: !96, file: !2, line: 27, type: !20)
!104 = !DILocation(line: 27, column: 7, scope: !96)
!105 = !DILocalVariable(name: "j", scope: !96, file: !2, line: 27, type: !20)
!106 = !DILocation(line: 27, column: 9, scope: !96)
!107 = !DILocation(line: 28, column: 8, scope: !108)
!108 = distinct !DILexicalBlock(scope: !96, file: !2, line: 28, column: 3)
!109 = !DILocation(line: 28, column: 7, scope: !108)
!110 = !DILocation(line: 28, column: 11, scope: !111)
!111 = distinct !DILexicalBlock(scope: !108, file: !2, line: 28, column: 3)
!112 = !DILocation(line: 28, column: 13, scope: !111)
!113 = !DILocation(line: 28, column: 12, scope: !111)
!114 = !DILocation(line: 28, column: 3, scope: !108)
!115 = !DILocation(line: 30, column: 7, scope: !116)
!116 = distinct !DILexicalBlock(scope: !111, file: !2, line: 29, column: 5)
!117 = !DILocation(line: 30, column: 10, scope: !116)
!118 = !DILocation(line: 30, column: 12, scope: !116)
!119 = !DILocation(line: 31, column: 12, scope: !120)
!120 = distinct !DILexicalBlock(scope: !116, file: !2, line: 31, column: 7)
!121 = !DILocation(line: 31, column: 11, scope: !120)
!122 = !DILocation(line: 31, column: 15, scope: !123)
!123 = distinct !DILexicalBlock(scope: !120, file: !2, line: 31, column: 7)
!124 = !DILocation(line: 31, column: 17, scope: !123)
!125 = !DILocation(line: 31, column: 16, scope: !123)
!126 = !DILocation(line: 31, column: 7, scope: !120)
!127 = !DILocation(line: 31, column: 38, scope: !123)
!128 = !DILocation(line: 31, column: 40, scope: !123)
!129 = !DILocation(line: 31, column: 31, scope: !123)
!130 = !DILocation(line: 31, column: 43, scope: !123)
!131 = !DILocation(line: 31, column: 45, scope: !123)
!132 = !DILocation(line: 31, column: 24, scope: !123)
!133 = !DILocation(line: 31, column: 27, scope: !123)
!134 = !DILocation(line: 31, column: 29, scope: !123)
!135 = !DILocation(line: 31, column: 20, scope: !123)
!136 = !DILocation(line: 31, column: 7, scope: !123)
!137 = distinct !{!137, !126, !138, !89}
!138 = !DILocation(line: 31, column: 46, scope: !120)
!139 = !DILocation(line: 32, column: 5, scope: !116)
!140 = !DILocation(line: 28, column: 16, scope: !111)
!141 = !DILocation(line: 28, column: 3, scope: !111)
!142 = distinct !{!142, !114, !143, !89}
!143 = !DILocation(line: 32, column: 5, scope: !108)
!144 = !DILocation(line: 33, column: 1, scope: !96)
!145 = distinct !DISubprogram(name: "eval_AtA_times_u", scope: !2, file: !2, line: 35, type: !42, scopeLine: 36, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !21)
!146 = !DILocalVariable(name: "N", arg: 1, scope: !145, file: !2, line: 35, type: !20)
!147 = !DILocation(line: 35, column: 27, scope: !145)
!148 = !DILocalVariable(name: "u", arg: 2, scope: !145, file: !2, line: 35, type: !44)
!149 = !DILocation(line: 35, column: 43, scope: !145)
!150 = !DILocalVariable(name: "AtAu", arg: 3, scope: !145, file: !2, line: 35, type: !46)
!151 = !DILocation(line: 35, column: 55, scope: !145)
!152 = !DILocation(line: 36, column: 12, scope: !145)
!153 = !DILocation(line: 36, column: 3, scope: !145)
!154 = !DILocalVariable(name: "__vla_expr0", scope: !145, type: !155, flags: DIFlagArtificial)
!155 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!156 = !DILocation(line: 0, scope: !145)
!157 = !DILocalVariable(name: "v", scope: !145, file: !2, line: 36, type: !158)
!158 = !DICompositeType(tag: DW_TAG_array_type, baseType: !19, elements: !159)
!159 = !{!160}
!160 = !DISubrange(count: !154)
!161 = !DILocation(line: 36, column: 10, scope: !145)
!162 = !DILocation(line: 36, column: 31, scope: !145)
!163 = !DILocation(line: 36, column: 33, scope: !145)
!164 = !DILocation(line: 36, column: 16, scope: !145)
!165 = !DILocation(line: 36, column: 55, scope: !145)
!166 = !DILocation(line: 36, column: 59, scope: !145)
!167 = !DILocation(line: 36, column: 39, scope: !145)
!168 = !DILocation(line: 36, column: 66, scope: !145)
!169 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 38, type: !170, scopeLine: 39, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !21)
!170 = !DISubroutineType(types: !171)
!171 = !{!20, !20, !172}
!172 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !173, size: 64)
!173 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!174 = !DILocalVariable(name: "argc", arg: 1, scope: !169, file: !2, line: 38, type: !20)
!175 = !DILocation(line: 38, column: 14, scope: !169)
!176 = !DILocalVariable(name: "argv", arg: 2, scope: !169, file: !2, line: 38, type: !172)
!177 = !DILocation(line: 38, column: 26, scope: !169)
!178 = !DILocalVariable(name: "i", scope: !169, file: !2, line: 40, type: !20)
!179 = !DILocation(line: 40, column: 7, scope: !169)
!180 = !DILocalVariable(name: "N", scope: !169, file: !2, line: 41, type: !20)
!181 = !DILocation(line: 41, column: 7, scope: !169)
!182 = !DILocation(line: 41, column: 13, scope: !169)
!183 = !DILocation(line: 41, column: 18, scope: !169)
!184 = !DILocation(line: 41, column: 12, scope: !169)
!185 = !DILocation(line: 41, column: 31, scope: !169)
!186 = !DILocation(line: 41, column: 26, scope: !169)
!187 = !DILocation(line: 42, column: 12, scope: !169)
!188 = !DILocation(line: 42, column: 3, scope: !169)
!189 = !DILocalVariable(name: "__vla_expr0", scope: !169, type: !155, flags: DIFlagArtificial)
!190 = !DILocation(line: 0, scope: !169)
!191 = !DILocalVariable(name: "u", scope: !169, file: !2, line: 42, type: !192)
!192 = !DICompositeType(tag: DW_TAG_array_type, baseType: !19, elements: !193)
!193 = !{!194}
!194 = !DISubrange(count: !189)
!195 = !DILocation(line: 42, column: 10, scope: !169)
!196 = !DILocation(line: 42, column: 17, scope: !169)
!197 = !DILocalVariable(name: "__vla_expr1", scope: !169, type: !155, flags: DIFlagArtificial)
!198 = !DILocalVariable(name: "v", scope: !169, file: !2, line: 42, type: !199)
!199 = !DICompositeType(tag: DW_TAG_array_type, baseType: !19, elements: !200)
!200 = !{!201}
!201 = !DISubrange(count: !197)
!202 = !DILocation(line: 42, column: 15, scope: !169)
!203 = !DILocalVariable(name: "vBv", scope: !169, file: !2, line: 42, type: !19)
!204 = !DILocation(line: 42, column: 20, scope: !169)
!205 = !DILocalVariable(name: "vv", scope: !169, file: !2, line: 42, type: !19)
!206 = !DILocation(line: 42, column: 24, scope: !169)
!207 = !DILocation(line: 43, column: 8, scope: !208)
!208 = distinct !DILexicalBlock(scope: !169, file: !2, line: 43, column: 3)
!209 = !DILocation(line: 43, column: 7, scope: !208)
!210 = !DILocation(line: 43, column: 11, scope: !211)
!211 = distinct !DILexicalBlock(scope: !208, file: !2, line: 43, column: 3)
!212 = !DILocation(line: 43, column: 13, scope: !211)
!213 = !DILocation(line: 43, column: 12, scope: !211)
!214 = !DILocation(line: 43, column: 3, scope: !208)
!215 = !DILocation(line: 43, column: 22, scope: !211)
!216 = !DILocation(line: 43, column: 20, scope: !211)
!217 = !DILocation(line: 43, column: 24, scope: !211)
!218 = !DILocation(line: 43, column: 16, scope: !211)
!219 = !DILocation(line: 43, column: 3, scope: !211)
!220 = distinct !{!220, !214, !221, !89}
!221 = !DILocation(line: 43, column: 25, scope: !208)
!222 = !DILocation(line: 44, column: 8, scope: !223)
!223 = distinct !DILexicalBlock(scope: !169, file: !2, line: 44, column: 3)
!224 = !DILocation(line: 44, column: 7, scope: !223)
!225 = !DILocation(line: 44, column: 11, scope: !226)
!226 = distinct !DILexicalBlock(scope: !223, file: !2, line: 44, column: 3)
!227 = !DILocation(line: 44, column: 12, scope: !226)
!228 = !DILocation(line: 44, column: 3, scope: !223)
!229 = !DILocation(line: 46, column: 24, scope: !230)
!230 = distinct !DILexicalBlock(scope: !226, file: !2, line: 45, column: 5)
!231 = !DILocation(line: 46, column: 7, scope: !230)
!232 = !DILocation(line: 47, column: 24, scope: !230)
!233 = !DILocation(line: 47, column: 7, scope: !230)
!234 = !DILocation(line: 48, column: 5, scope: !230)
!235 = !DILocation(line: 44, column: 17, scope: !226)
!236 = !DILocation(line: 44, column: 3, scope: !226)
!237 = distinct !{!237, !228, !238, !89}
!238 = !DILocation(line: 48, column: 5, scope: !223)
!239 = !DILocation(line: 49, column: 9, scope: !169)
!240 = !DILocation(line: 49, column: 6, scope: !169)
!241 = !DILocation(line: 50, column: 8, scope: !242)
!242 = distinct !DILexicalBlock(scope: !169, file: !2, line: 50, column: 3)
!243 = !DILocation(line: 50, column: 7, scope: !242)
!244 = !DILocation(line: 50, column: 11, scope: !245)
!245 = distinct !DILexicalBlock(scope: !242, file: !2, line: 50, column: 3)
!246 = !DILocation(line: 50, column: 13, scope: !245)
!247 = !DILocation(line: 50, column: 12, scope: !245)
!248 = !DILocation(line: 50, column: 3, scope: !242)
!249 = !DILocation(line: 50, column: 29, scope: !250)
!250 = distinct !DILexicalBlock(scope: !245, file: !2, line: 50, column: 20)
!251 = !DILocation(line: 50, column: 27, scope: !250)
!252 = !DILocation(line: 50, column: 34, scope: !250)
!253 = !DILocation(line: 50, column: 32, scope: !250)
!254 = !DILocation(line: 50, column: 25, scope: !250)
!255 = !DILocation(line: 50, column: 44, scope: !250)
!256 = !DILocation(line: 50, column: 42, scope: !250)
!257 = !DILocation(line: 50, column: 49, scope: !250)
!258 = !DILocation(line: 50, column: 47, scope: !250)
!259 = !DILocation(line: 50, column: 40, scope: !250)
!260 = !DILocation(line: 50, column: 53, scope: !250)
!261 = !DILocation(line: 50, column: 16, scope: !245)
!262 = !DILocation(line: 50, column: 3, scope: !245)
!263 = distinct !{!263, !248, !264, !89}
!264 = !DILocation(line: 50, column: 53, scope: !242)
!265 = !DILocation(line: 51, column: 25, scope: !169)
!266 = !DILocation(line: 51, column: 29, scope: !169)
!267 = !DILocation(line: 51, column: 28, scope: !169)
!268 = !DILocation(line: 51, column: 20, scope: !169)
!269 = !DILocation(line: 51, column: 3, scope: !169)
!270 = !DILocation(line: 52, column: 3, scope: !169)
!271 = !DILocation(line: 53, column: 1, scope: !169)
