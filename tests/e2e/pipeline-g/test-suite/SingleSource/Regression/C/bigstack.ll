; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/bigstack.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/bigstack.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/bigstack.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.Mixed_struct = type { i32, [10 x double], [10 x [10 x double]], [10 x %struct.Flat_struct] }
%struct.Flat_struct = type { i8, float }

@.str = private unnamed_addr constant [16 x i8] c"Sum(M)  = %.2f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [20 x i8] c"Sum(MA[%d]) = %.2f\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local double @AddMixed(ptr noundef %0) #0 !dbg !27 {
  %2 = alloca ptr, align 8
  %3 = alloca double, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %2, align 8, !tbaa !56
    #dbg_declare(ptr %2, !52, !DIExpression(), !59)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !60
    #dbg_declare(ptr %3, !53, !DIExpression(), !61)
  store double 0.000000e+00, ptr %3, align 8, !dbg !62, !tbaa !63
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !65
    #dbg_declare(ptr %4, !54, !DIExpression(), !66)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !65
    #dbg_declare(ptr %5, !55, !DIExpression(), !67)
  store i32 0, ptr %4, align 4, !dbg !68, !tbaa !70
  br label %6, !dbg !71

6:                                                ; preds = %18, %1
  %7 = load i32, ptr %4, align 4, !dbg !72, !tbaa !70
  %8 = icmp slt i32 %7, 10, !dbg !74
  br i1 %8, label %9, label %21, !dbg !75

9:                                                ; preds = %6
  %10 = load ptr, ptr %2, align 8, !dbg !76, !tbaa !56
  %11 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %10, i32 0, i32 1, !dbg !77
  %12 = load i32, ptr %4, align 4, !dbg !78, !tbaa !70
  %13 = sext i32 %12 to i64, !dbg !76
  %14 = getelementptr inbounds [10 x double], ptr %11, i64 0, i64 %13, !dbg !76
  %15 = load double, ptr %14, align 8, !dbg !76, !tbaa !63
  %16 = load double, ptr %3, align 8, !dbg !79, !tbaa !63
  %17 = fadd double %16, %15, !dbg !80
  store double %17, ptr %3, align 8, !dbg !81, !tbaa !63
  br label %18, !dbg !82

18:                                               ; preds = %9
  %19 = load i32, ptr %4, align 4, !dbg !83, !tbaa !70
  %20 = add nsw i32 %19, 1, !dbg !84
  store i32 %20, ptr %4, align 4, !dbg !85, !tbaa !70
  br label %6, !dbg !86, !llvm.loop !87

21:                                               ; preds = %6
  store i32 0, ptr %4, align 4, !dbg !91, !tbaa !70
  br label %22, !dbg !93

22:                                               ; preds = %45, %21
  %23 = load i32, ptr %4, align 4, !dbg !94, !tbaa !70
  %24 = icmp slt i32 %23, 10, !dbg !96
  br i1 %24, label %25, label %48, !dbg !97

25:                                               ; preds = %22
  store i32 0, ptr %5, align 4, !dbg !98, !tbaa !70
  br label %26, !dbg !100

26:                                               ; preds = %41, %25
  %27 = load i32, ptr %5, align 4, !dbg !101, !tbaa !70
  %28 = icmp slt i32 %27, 10, !dbg !103
  br i1 %28, label %29, label %44, !dbg !104

29:                                               ; preds = %26
  %30 = load ptr, ptr %2, align 8, !dbg !105, !tbaa !56
  %31 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %30, i32 0, i32 2, !dbg !106
  %32 = load i32, ptr %4, align 4, !dbg !107, !tbaa !70
  %33 = sext i32 %32 to i64, !dbg !105
  %34 = getelementptr inbounds [10 x [10 x double]], ptr %31, i64 0, i64 %33, !dbg !105
  %35 = load i32, ptr %5, align 4, !dbg !108, !tbaa !70
  %36 = sext i32 %35 to i64, !dbg !105
  %37 = getelementptr inbounds [10 x double], ptr %34, i64 0, i64 %36, !dbg !105
  %38 = load double, ptr %37, align 8, !dbg !105, !tbaa !63
  %39 = load double, ptr %3, align 8, !dbg !109, !tbaa !63
  %40 = fadd double %39, %38, !dbg !110
  store double %40, ptr %3, align 8, !dbg !111, !tbaa !63
  br label %41, !dbg !112

41:                                               ; preds = %29
  %42 = load i32, ptr %5, align 4, !dbg !113, !tbaa !70
  %43 = add nsw i32 %42, 1, !dbg !114
  store i32 %43, ptr %5, align 4, !dbg !115, !tbaa !70
  br label %26, !dbg !116, !llvm.loop !117

44:                                               ; preds = %26
  br label %45, !dbg !120

45:                                               ; preds = %44
  %46 = load i32, ptr %4, align 4, !dbg !121, !tbaa !70
  %47 = add nsw i32 %46, 1, !dbg !122
  store i32 %47, ptr %4, align 4, !dbg !123, !tbaa !70
  br label %22, !dbg !124, !llvm.loop !125

48:                                               ; preds = %22
  store i32 0, ptr %4, align 4, !dbg !128, !tbaa !70
  br label %49, !dbg !130

49:                                               ; preds = %73, %48
  %50 = load i32, ptr %4, align 4, !dbg !131, !tbaa !70
  %51 = icmp slt i32 %50, 10, !dbg !133
  br i1 %51, label %52, label %76, !dbg !134

52:                                               ; preds = %49
  %53 = load ptr, ptr %2, align 8, !dbg !135, !tbaa !56
  %54 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %53, i32 0, i32 3, !dbg !137
  %55 = load i32, ptr %4, align 4, !dbg !138, !tbaa !70
  %56 = sext i32 %55 to i64, !dbg !135
  %57 = getelementptr inbounds [10 x %struct.Flat_struct], ptr %54, i64 0, i64 %56, !dbg !135
  %58 = getelementptr inbounds nuw %struct.Flat_struct, ptr %57, i32 0, i32 0, !dbg !139
  %59 = load i8, ptr %58, align 8, !dbg !139, !tbaa !140
  %60 = sitofp i8 %59 to double, !dbg !143
  %61 = load double, ptr %3, align 8, !dbg !144, !tbaa !63
  %62 = fadd double %61, %60, !dbg !145
  store double %62, ptr %3, align 8, !dbg !146, !tbaa !63
  %63 = load ptr, ptr %2, align 8, !dbg !147, !tbaa !56
  %64 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %63, i32 0, i32 3, !dbg !148
  %65 = load i32, ptr %4, align 4, !dbg !149, !tbaa !70
  %66 = sext i32 %65 to i64, !dbg !147
  %67 = getelementptr inbounds [10 x %struct.Flat_struct], ptr %64, i64 0, i64 %66, !dbg !147
  %68 = getelementptr inbounds nuw %struct.Flat_struct, ptr %67, i32 0, i32 1, !dbg !150
  %69 = load float, ptr %68, align 4, !dbg !150, !tbaa !151
  %70 = fpext float %69 to double, !dbg !147
  %71 = load double, ptr %3, align 8, !dbg !152, !tbaa !63
  %72 = fadd double %71, %70, !dbg !153
  store double %72, ptr %3, align 8, !dbg !154, !tbaa !63
  br label %73, !dbg !155

73:                                               ; preds = %52
  %74 = load i32, ptr %4, align 4, !dbg !156, !tbaa !70
  %75 = add nsw i32 %74, 1, !dbg !157
  store i32 %75, ptr %4, align 4, !dbg !158, !tbaa !70
  br label %49, !dbg !159, !llvm.loop !160

76:                                               ; preds = %49
  %77 = load double, ptr %3, align 8, !dbg !163, !tbaa !63
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !164
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !164
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !164
  ret double %77, !dbg !165
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local void @InitializeMixed(ptr noundef %0, i32 noundef %1) #0 !dbg !166 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !56
    #dbg_declare(ptr %3, !170, !DIExpression(), !174)
  store i32 %1, ptr %4, align 4, !tbaa !70
    #dbg_declare(ptr %4, !171, !DIExpression(), !175)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !176
    #dbg_declare(ptr %5, !172, !DIExpression(), !177)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !176
    #dbg_declare(ptr %6, !173, !DIExpression(), !178)
  store i32 0, ptr %5, align 4, !dbg !179, !tbaa !70
  br label %7, !dbg !181

7:                                                ; preds = %20, %2
  %8 = load i32, ptr %5, align 4, !dbg !182, !tbaa !70
  %9 = icmp slt i32 %8, 10, !dbg !184
  br i1 %9, label %10, label %23, !dbg !185

10:                                               ; preds = %7
  %11 = load i32, ptr %5, align 4, !dbg !186, !tbaa !70
  %12 = load i32, ptr %4, align 4, !dbg !187, !tbaa !70
  %13 = add nsw i32 %11, %12, !dbg !188
  %14 = sitofp i32 %13 to double, !dbg !189
  %15 = load ptr, ptr %3, align 8, !dbg !190, !tbaa !56
  %16 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %15, i32 0, i32 1, !dbg !191
  %17 = load i32, ptr %5, align 4, !dbg !192, !tbaa !70
  %18 = sext i32 %17 to i64, !dbg !190
  %19 = getelementptr inbounds [10 x double], ptr %16, i64 0, i64 %18, !dbg !190
  store double %14, ptr %19, align 8, !dbg !193, !tbaa !63
  br label %20, !dbg !194

20:                                               ; preds = %10
  %21 = load i32, ptr %5, align 4, !dbg !195, !tbaa !70
  %22 = add nsw i32 %21, 1, !dbg !196
  store i32 %22, ptr %5, align 4, !dbg !197, !tbaa !70
  br label %7, !dbg !198, !llvm.loop !199

23:                                               ; preds = %7
  store i32 0, ptr %5, align 4, !dbg !202, !tbaa !70
  br label %24, !dbg !204

24:                                               ; preds = %51, %23
  %25 = load i32, ptr %5, align 4, !dbg !205, !tbaa !70
  %26 = icmp slt i32 %25, 10, !dbg !207
  br i1 %26, label %27, label %54, !dbg !208

27:                                               ; preds = %24
  store i32 0, ptr %6, align 4, !dbg !209, !tbaa !70
  br label %28, !dbg !211

28:                                               ; preds = %47, %27
  %29 = load i32, ptr %6, align 4, !dbg !212, !tbaa !70
  %30 = icmp slt i32 %29, 10, !dbg !214
  br i1 %30, label %31, label %50, !dbg !215

31:                                               ; preds = %28
  %32 = load i32, ptr %5, align 4, !dbg !216, !tbaa !70
  %33 = mul nsw i32 %32, 10, !dbg !217
  %34 = load i32, ptr %6, align 4, !dbg !218, !tbaa !70
  %35 = add nsw i32 %33, %34, !dbg !219
  %36 = load i32, ptr %4, align 4, !dbg !220, !tbaa !70
  %37 = add nsw i32 %35, %36, !dbg !221
  %38 = sitofp i32 %37 to double, !dbg !222
  %39 = load ptr, ptr %3, align 8, !dbg !223, !tbaa !56
  %40 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %39, i32 0, i32 2, !dbg !224
  %41 = load i32, ptr %5, align 4, !dbg !225, !tbaa !70
  %42 = sext i32 %41 to i64, !dbg !223
  %43 = getelementptr inbounds [10 x [10 x double]], ptr %40, i64 0, i64 %42, !dbg !223
  %44 = load i32, ptr %6, align 4, !dbg !226, !tbaa !70
  %45 = sext i32 %44 to i64, !dbg !223
  %46 = getelementptr inbounds [10 x double], ptr %43, i64 0, i64 %45, !dbg !223
  store double %38, ptr %46, align 8, !dbg !227, !tbaa !63
  br label %47, !dbg !228

47:                                               ; preds = %31
  %48 = load i32, ptr %6, align 4, !dbg !229, !tbaa !70
  %49 = add nsw i32 %48, 1, !dbg !230
  store i32 %49, ptr %6, align 4, !dbg !231, !tbaa !70
  br label %28, !dbg !232, !llvm.loop !233

50:                                               ; preds = %28
  br label %51, !dbg !236

51:                                               ; preds = %50
  %52 = load i32, ptr %5, align 4, !dbg !237, !tbaa !70
  %53 = add nsw i32 %52, 1, !dbg !238
  store i32 %53, ptr %5, align 4, !dbg !239, !tbaa !70
  br label %24, !dbg !240, !llvm.loop !241

54:                                               ; preds = %24
  store i32 0, ptr %5, align 4, !dbg !244, !tbaa !70
  br label %55, !dbg !246

55:                                               ; preds = %76, %54
  %56 = load i32, ptr %5, align 4, !dbg !247, !tbaa !70
  %57 = icmp slt i32 %56, 10, !dbg !249
  br i1 %57, label %58, label %79, !dbg !250

58:                                               ; preds = %55
  %59 = load ptr, ptr %3, align 8, !dbg !251, !tbaa !56
  %60 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %59, i32 0, i32 3, !dbg !253
  %61 = load i32, ptr %5, align 4, !dbg !254, !tbaa !70
  %62 = sext i32 %61 to i64, !dbg !251
  %63 = getelementptr inbounds [10 x %struct.Flat_struct], ptr %60, i64 0, i64 %62, !dbg !251
  %64 = getelementptr inbounds nuw %struct.Flat_struct, ptr %63, i32 0, i32 0, !dbg !255
  store i8 81, ptr %64, align 8, !dbg !256, !tbaa !140
  %65 = load i32, ptr %5, align 4, !dbg !257, !tbaa !70
  %66 = sdiv i32 %65, 10, !dbg !258
  %67 = load i32, ptr %4, align 4, !dbg !259, !tbaa !70
  %68 = add nsw i32 %66, %67, !dbg !260
  %69 = sitofp i32 %68 to float, !dbg !261
  %70 = load ptr, ptr %3, align 8, !dbg !262, !tbaa !56
  %71 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %70, i32 0, i32 3, !dbg !263
  %72 = load i32, ptr %5, align 4, !dbg !264, !tbaa !70
  %73 = sext i32 %72 to i64, !dbg !262
  %74 = getelementptr inbounds [10 x %struct.Flat_struct], ptr %71, i64 0, i64 %73, !dbg !262
  %75 = getelementptr inbounds nuw %struct.Flat_struct, ptr %74, i32 0, i32 1, !dbg !265
  store float %69, ptr %75, align 4, !dbg !266, !tbaa !151
  br label %76, !dbg !267

76:                                               ; preds = %58
  %77 = load i32, ptr %5, align 4, !dbg !268, !tbaa !70
  %78 = add nsw i32 %77, 1, !dbg !269
  store i32 %78, ptr %5, align 4, !dbg !270, !tbaa !70
  br label %55, !dbg !271, !llvm.loop !272

79:                                               ; preds = %55
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !275
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !275
  ret void, !dbg !276
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !277 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca %struct.Mixed_struct, align 8
  %7 = alloca [4 x %struct.Mixed_struct], align 16
  %8 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !70
    #dbg_declare(ptr %4, !283, !DIExpression(), !291)
  store ptr %1, ptr %5, align 8, !tbaa !292
    #dbg_declare(ptr %5, !284, !DIExpression(), !295)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !296
    #dbg_declare(ptr %6, !285, !DIExpression(), !297)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !298
    #dbg_declare(ptr %7, !286, !DIExpression(), !299)
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !300
    #dbg_declare(ptr %8, !290, !DIExpression(), !301)
  call void @InitializeMixed(ptr noundef %6, i32 noundef 100), !dbg !302
  %9 = call double @AddMixed(ptr noundef %6), !dbg !303
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %9), !dbg !304
  store i32 0, ptr %8, align 4, !dbg !305, !tbaa !70
  br label %11, !dbg !307

11:                                               ; preds = %27, %2
  %12 = load i32, ptr %8, align 4, !dbg !308, !tbaa !70
  %13 = icmp slt i32 %12, 4, !dbg !310
  br i1 %13, label %14, label %30, !dbg !311

14:                                               ; preds = %11
  %15 = load i32, ptr %8, align 4, !dbg !312, !tbaa !70
  %16 = sext i32 %15 to i64, !dbg !314
  %17 = getelementptr inbounds [4 x %struct.Mixed_struct], ptr %7, i64 0, i64 %16, !dbg !314
  %18 = load i32, ptr %8, align 4, !dbg !315, !tbaa !70
  %19 = add nsw i32 %18, 2, !dbg !316
  %20 = mul nsw i32 100, %19, !dbg !317
  call void @InitializeMixed(ptr noundef %17, i32 noundef %20), !dbg !318
  %21 = load i32, ptr %8, align 4, !dbg !319, !tbaa !70
  %22 = load i32, ptr %8, align 4, !dbg !320, !tbaa !70
  %23 = sext i32 %22 to i64, !dbg !321
  %24 = getelementptr inbounds [4 x %struct.Mixed_struct], ptr %7, i64 0, i64 %23, !dbg !321
  %25 = call double @AddMixed(ptr noundef %24), !dbg !322
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %21, double noundef %25), !dbg !323
  br label %27, !dbg !324

27:                                               ; preds = %14
  %28 = load i32, ptr %8, align 4, !dbg !325, !tbaa !70
  %29 = add nsw i32 %28, 1, !dbg !326
  store i32 %29, ptr %8, align 4, !dbg !327, !tbaa !70
  br label %11, !dbg !328, !llvm.loop !329

30:                                               ; preds = %11
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !332
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !332
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !332
  ret i32 0, !dbg !333
}

declare !dbg !334 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 71, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/bigstack.c", directory: ".", checksumkind: CSK_MD5, checksum: "1d5b7fe31401b3ecc41811fa2cd2b6ff")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 16)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 75, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 160, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 20)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !15, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14}
!14 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!15 = !{!0, !7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = !{!23, !24, i64 0}
!23 = !{!"__libc_errno", !24, i64 0}
!24 = !{!"int", !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C/C++ TBAA"}
!27 = distinct !DISubprogram(name: "AddMixed", scope: !2, file: !2, line: 25, type: !28, scopeLine: 26, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !51, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{!14, !30}
!30 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !31, size: 64)
!31 = !DIDerivedType(tag: DW_TAG_typedef, name: "Mixed_t", file: !2, line: 21, baseType: !32)
!32 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "Mixed_struct", file: !2, line: 16, size: 7744, elements: !33)
!33 = !{!34, !36, !40, !43}
!34 = !DIDerivedType(tag: DW_TAG_member, name: "N", scope: !32, file: !2, line: 17, baseType: !35, size: 32)
!35 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!36 = !DIDerivedType(tag: DW_TAG_member, name: "A", scope: !32, file: !2, line: 18, baseType: !37, size: 640, offset: 64)
!37 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 640, elements: !38)
!38 = !{!39}
!39 = !DISubrange(count: 10)
!40 = !DIDerivedType(tag: DW_TAG_member, name: "B", scope: !32, file: !2, line: 19, baseType: !41, size: 6400, offset: 704)
!41 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 6400, elements: !42)
!42 = !{!39, !39}
!43 = !DIDerivedType(tag: DW_TAG_member, name: "F", scope: !32, file: !2, line: 20, baseType: !44, size: 640, offset: 7104)
!44 = !DICompositeType(tag: DW_TAG_array_type, baseType: !45, size: 640, elements: !38)
!45 = !DIDerivedType(tag: DW_TAG_typedef, name: "Flat_t", file: !2, line: 14, baseType: !46)
!46 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "Flat_struct", file: !2, line: 11, size: 64, elements: !47)
!47 = !{!48, !49}
!48 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !46, file: !2, line: 12, baseType: !4, size: 8)
!49 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !46, file: !2, line: 13, baseType: !50, size: 32, offset: 32)
!50 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!51 = !{!52, !53, !54, !55}
!52 = !DILocalVariable(name: "M", arg: 1, scope: !27, file: !2, line: 25, type: !30)
!53 = !DILocalVariable(name: "sum", scope: !27, file: !2, line: 27, type: !14)
!54 = !DILocalVariable(name: "i", scope: !27, file: !2, line: 28, type: !35)
!55 = !DILocalVariable(name: "j", scope: !27, file: !2, line: 28, type: !35)
!56 = !{!57, !57, i64 0}
!57 = !{!"p1 _ZTS12Mixed_struct", !58, i64 0}
!58 = !{!"any pointer", !25, i64 0}
!59 = !DILocation(line: 25, column: 19, scope: !27)
!60 = !DILocation(line: 27, column: 3, scope: !27)
!61 = !DILocation(line: 27, column: 10, scope: !27)
!62 = !DILocation(line: 27, column: 10, scope: !27, atomGroup: 1, atomRank: 1)
!63 = !{!64, !64, i64 0}
!64 = !{!"double", !25, i64 0}
!65 = !DILocation(line: 28, column: 3, scope: !27)
!66 = !DILocation(line: 28, column: 7, scope: !27)
!67 = !DILocation(line: 28, column: 10, scope: !27)
!68 = !DILocation(line: 30, column: 9, scope: !69, atomGroup: 2, atomRank: 1)
!69 = distinct !DILexicalBlock(scope: !27, file: !2, line: 30, column: 3)
!70 = !{!24, !24, i64 0}
!71 = !DILocation(line: 30, column: 8, scope: !69)
!72 = !DILocation(line: 30, column: 13, scope: !73)
!73 = distinct !DILexicalBlock(scope: !69, file: !2, line: 30, column: 3)
!74 = !DILocation(line: 30, column: 15, scope: !73, atomGroup: 3, atomRank: 1)
!75 = !DILocation(line: 30, column: 3, scope: !69, atomGroup: 4, atomRank: 1)
!76 = !DILocation(line: 31, column: 12, scope: !73)
!77 = !DILocation(line: 31, column: 15, scope: !73)
!78 = !DILocation(line: 31, column: 17, scope: !73)
!79 = !DILocation(line: 31, column: 9, scope: !73)
!80 = !DILocation(line: 31, column: 9, scope: !73, atomGroup: 5, atomRank: 2)
!81 = !DILocation(line: 31, column: 9, scope: !73, atomGroup: 5, atomRank: 1)
!82 = !DILocation(line: 31, column: 5, scope: !73, atomGroup: 7, atomRank: 1)
!83 = !DILocation(line: 30, column: 21, scope: !73)
!84 = !DILocation(line: 30, column: 21, scope: !73, atomGroup: 6, atomRank: 2)
!85 = !DILocation(line: 30, column: 21, scope: !73, atomGroup: 6, atomRank: 1)
!86 = !DILocation(line: 30, column: 3, scope: !73)
!87 = distinct !{!87, !88, !89, !90}
!88 = !DILocation(line: 30, column: 3, scope: !69)
!89 = !DILocation(line: 31, column: 18, scope: !69)
!90 = !{!"llvm.loop.mustprogress"}
!91 = !DILocation(line: 33, column: 9, scope: !92, atomGroup: 8, atomRank: 1)
!92 = distinct !DILexicalBlock(scope: !27, file: !2, line: 33, column: 3)
!93 = !DILocation(line: 33, column: 8, scope: !92)
!94 = !DILocation(line: 33, column: 13, scope: !95)
!95 = distinct !DILexicalBlock(scope: !92, file: !2, line: 33, column: 3)
!96 = !DILocation(line: 33, column: 15, scope: !95, atomGroup: 9, atomRank: 1)
!97 = !DILocation(line: 33, column: 3, scope: !92, atomGroup: 10, atomRank: 1)
!98 = !DILocation(line: 34, column: 11, scope: !99, atomGroup: 11, atomRank: 1)
!99 = distinct !DILexicalBlock(scope: !95, file: !2, line: 34, column: 5)
!100 = !DILocation(line: 34, column: 10, scope: !99)
!101 = !DILocation(line: 34, column: 15, scope: !102)
!102 = distinct !DILexicalBlock(scope: !99, file: !2, line: 34, column: 5)
!103 = !DILocation(line: 34, column: 17, scope: !102, atomGroup: 12, atomRank: 1)
!104 = !DILocation(line: 34, column: 5, scope: !99, atomGroup: 13, atomRank: 1)
!105 = !DILocation(line: 35, column: 14, scope: !102)
!106 = !DILocation(line: 35, column: 17, scope: !102)
!107 = !DILocation(line: 35, column: 19, scope: !102)
!108 = !DILocation(line: 35, column: 22, scope: !102)
!109 = !DILocation(line: 35, column: 11, scope: !102)
!110 = !DILocation(line: 35, column: 11, scope: !102, atomGroup: 14, atomRank: 2)
!111 = !DILocation(line: 35, column: 11, scope: !102, atomGroup: 14, atomRank: 1)
!112 = !DILocation(line: 35, column: 7, scope: !102, atomGroup: 16, atomRank: 1)
!113 = !DILocation(line: 34, column: 23, scope: !102)
!114 = !DILocation(line: 34, column: 23, scope: !102, atomGroup: 15, atomRank: 2)
!115 = !DILocation(line: 34, column: 23, scope: !102, atomGroup: 15, atomRank: 1)
!116 = !DILocation(line: 34, column: 5, scope: !102)
!117 = distinct !{!117, !118, !119, !90}
!118 = !DILocation(line: 34, column: 5, scope: !99)
!119 = !DILocation(line: 35, column: 23, scope: !99)
!120 = !DILocation(line: 35, column: 23, scope: !99, atomGroup: 18, atomRank: 1)
!121 = !DILocation(line: 33, column: 21, scope: !95)
!122 = !DILocation(line: 33, column: 21, scope: !95, atomGroup: 17, atomRank: 2)
!123 = !DILocation(line: 33, column: 21, scope: !95, atomGroup: 17, atomRank: 1)
!124 = !DILocation(line: 33, column: 3, scope: !95)
!125 = distinct !{!125, !126, !127, !90}
!126 = !DILocation(line: 33, column: 3, scope: !92)
!127 = !DILocation(line: 35, column: 23, scope: !92)
!128 = !DILocation(line: 37, column: 9, scope: !129, atomGroup: 19, atomRank: 1)
!129 = distinct !DILexicalBlock(scope: !27, file: !2, line: 37, column: 3)
!130 = !DILocation(line: 37, column: 8, scope: !129)
!131 = !DILocation(line: 37, column: 13, scope: !132)
!132 = distinct !DILexicalBlock(scope: !129, file: !2, line: 37, column: 3)
!133 = !DILocation(line: 37, column: 15, scope: !132, atomGroup: 20, atomRank: 1)
!134 = !DILocation(line: 37, column: 3, scope: !129, atomGroup: 21, atomRank: 1)
!135 = !DILocation(line: 38, column: 21, scope: !136)
!136 = distinct !DILexicalBlock(scope: !132, file: !2, line: 37, column: 26)
!137 = !DILocation(line: 38, column: 24, scope: !136)
!138 = !DILocation(line: 38, column: 26, scope: !136)
!139 = !DILocation(line: 38, column: 29, scope: !136)
!140 = !{!141, !25, i64 0}
!141 = !{!"Flat_struct", !25, i64 0, !142, i64 4}
!142 = !{!"float", !25, i64 0}
!143 = !DILocation(line: 38, column: 12, scope: !136)
!144 = !DILocation(line: 38, column: 9, scope: !136)
!145 = !DILocation(line: 38, column: 9, scope: !136, atomGroup: 22, atomRank: 2)
!146 = !DILocation(line: 38, column: 9, scope: !136, atomGroup: 22, atomRank: 1)
!147 = !DILocation(line: 39, column: 12, scope: !136)
!148 = !DILocation(line: 39, column: 15, scope: !136)
!149 = !DILocation(line: 39, column: 17, scope: !136)
!150 = !DILocation(line: 39, column: 20, scope: !136)
!151 = !{!141, !142, i64 4}
!152 = !DILocation(line: 39, column: 9, scope: !136)
!153 = !DILocation(line: 39, column: 9, scope: !136, atomGroup: 23, atomRank: 2)
!154 = !DILocation(line: 39, column: 9, scope: !136, atomGroup: 23, atomRank: 1)
!155 = !DILocation(line: 40, column: 3, scope: !136, atomGroup: 25, atomRank: 1)
!156 = !DILocation(line: 37, column: 21, scope: !132)
!157 = !DILocation(line: 37, column: 21, scope: !132, atomGroup: 24, atomRank: 2)
!158 = !DILocation(line: 37, column: 21, scope: !132, atomGroup: 24, atomRank: 1)
!159 = !DILocation(line: 37, column: 3, scope: !132)
!160 = distinct !{!160, !161, !162, !90}
!161 = !DILocation(line: 37, column: 3, scope: !129)
!162 = !DILocation(line: 40, column: 3, scope: !129)
!163 = !DILocation(line: 42, column: 10, scope: !27, atomGroup: 27, atomRank: 2)
!164 = !DILocation(line: 43, column: 1, scope: !27)
!165 = !DILocation(line: 42, column: 3, scope: !27, atomGroup: 27, atomRank: 1)
!166 = distinct !DISubprogram(name: "InitializeMixed", scope: !2, file: !2, line: 46, type: !167, scopeLine: 47, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !169, keyInstructions: true)
!167 = !DISubroutineType(types: !168)
!168 = !{null, !30, !35}
!169 = !{!170, !171, !172, !173}
!170 = !DILocalVariable(name: "M", arg: 1, scope: !166, file: !2, line: 46, type: !30)
!171 = !DILocalVariable(name: "base", arg: 2, scope: !166, file: !2, line: 46, type: !35)
!172 = !DILocalVariable(name: "i", scope: !166, file: !2, line: 48, type: !35)
!173 = !DILocalVariable(name: "j", scope: !166, file: !2, line: 48, type: !35)
!174 = !DILocation(line: 46, column: 26, scope: !166)
!175 = !DILocation(line: 46, column: 33, scope: !166)
!176 = !DILocation(line: 48, column: 3, scope: !166)
!177 = !DILocation(line: 48, column: 7, scope: !166)
!178 = !DILocation(line: 48, column: 10, scope: !166)
!179 = !DILocation(line: 50, column: 9, scope: !180, atomGroup: 1, atomRank: 1)
!180 = distinct !DILexicalBlock(scope: !166, file: !2, line: 50, column: 3)
!181 = !DILocation(line: 50, column: 8, scope: !180)
!182 = !DILocation(line: 50, column: 13, scope: !183)
!183 = distinct !DILexicalBlock(scope: !180, file: !2, line: 50, column: 3)
!184 = !DILocation(line: 50, column: 15, scope: !183, atomGroup: 2, atomRank: 1)
!185 = !DILocation(line: 50, column: 3, scope: !180, atomGroup: 3, atomRank: 1)
!186 = !DILocation(line: 51, column: 15, scope: !183)
!187 = !DILocation(line: 51, column: 19, scope: !183)
!188 = !DILocation(line: 51, column: 17, scope: !183, atomGroup: 4, atomRank: 3)
!189 = !DILocation(line: 51, column: 15, scope: !183, atomGroup: 4, atomRank: 2)
!190 = !DILocation(line: 51, column: 5, scope: !183)
!191 = !DILocation(line: 51, column: 8, scope: !183)
!192 = !DILocation(line: 51, column: 10, scope: !183)
!193 = !DILocation(line: 51, column: 13, scope: !183, atomGroup: 4, atomRank: 1)
!194 = !DILocation(line: 51, column: 5, scope: !183, atomGroup: 6, atomRank: 1)
!195 = !DILocation(line: 50, column: 21, scope: !183)
!196 = !DILocation(line: 50, column: 21, scope: !183, atomGroup: 5, atomRank: 2)
!197 = !DILocation(line: 50, column: 21, scope: !183, atomGroup: 5, atomRank: 1)
!198 = !DILocation(line: 50, column: 3, scope: !183)
!199 = distinct !{!199, !200, !201, !90}
!200 = !DILocation(line: 50, column: 3, scope: !180)
!201 = !DILocation(line: 51, column: 19, scope: !180)
!202 = !DILocation(line: 53, column: 9, scope: !203, atomGroup: 7, atomRank: 1)
!203 = distinct !DILexicalBlock(scope: !166, file: !2, line: 53, column: 3)
!204 = !DILocation(line: 53, column: 8, scope: !203)
!205 = !DILocation(line: 53, column: 13, scope: !206)
!206 = distinct !DILexicalBlock(scope: !203, file: !2, line: 53, column: 3)
!207 = !DILocation(line: 53, column: 15, scope: !206, atomGroup: 8, atomRank: 1)
!208 = !DILocation(line: 53, column: 3, scope: !203, atomGroup: 9, atomRank: 1)
!209 = !DILocation(line: 54, column: 11, scope: !210, atomGroup: 10, atomRank: 1)
!210 = distinct !DILexicalBlock(scope: !206, file: !2, line: 54, column: 5)
!211 = !DILocation(line: 54, column: 10, scope: !210)
!212 = !DILocation(line: 54, column: 15, scope: !213)
!213 = distinct !DILexicalBlock(scope: !210, file: !2, line: 54, column: 5)
!214 = !DILocation(line: 54, column: 17, scope: !213, atomGroup: 11, atomRank: 1)
!215 = !DILocation(line: 54, column: 5, scope: !210, atomGroup: 12, atomRank: 1)
!216 = !DILocation(line: 55, column: 20, scope: !213)
!217 = !DILocation(line: 55, column: 21, scope: !213)
!218 = !DILocation(line: 55, column: 27, scope: !213)
!219 = !DILocation(line: 55, column: 25, scope: !213)
!220 = !DILocation(line: 55, column: 31, scope: !213)
!221 = !DILocation(line: 55, column: 29, scope: !213, atomGroup: 13, atomRank: 3)
!222 = !DILocation(line: 55, column: 20, scope: !213, atomGroup: 13, atomRank: 2)
!223 = !DILocation(line: 55, column: 7, scope: !213)
!224 = !DILocation(line: 55, column: 10, scope: !213)
!225 = !DILocation(line: 55, column: 12, scope: !213)
!226 = !DILocation(line: 55, column: 15, scope: !213)
!227 = !DILocation(line: 55, column: 18, scope: !213, atomGroup: 13, atomRank: 1)
!228 = !DILocation(line: 55, column: 7, scope: !213, atomGroup: 15, atomRank: 1)
!229 = !DILocation(line: 54, column: 23, scope: !213)
!230 = !DILocation(line: 54, column: 23, scope: !213, atomGroup: 14, atomRank: 2)
!231 = !DILocation(line: 54, column: 23, scope: !213, atomGroup: 14, atomRank: 1)
!232 = !DILocation(line: 54, column: 5, scope: !213)
!233 = distinct !{!233, !234, !235, !90}
!234 = !DILocation(line: 54, column: 5, scope: !210)
!235 = !DILocation(line: 55, column: 31, scope: !210)
!236 = !DILocation(line: 55, column: 31, scope: !210, atomGroup: 17, atomRank: 1)
!237 = !DILocation(line: 53, column: 21, scope: !206)
!238 = !DILocation(line: 53, column: 21, scope: !206, atomGroup: 16, atomRank: 2)
!239 = !DILocation(line: 53, column: 21, scope: !206, atomGroup: 16, atomRank: 1)
!240 = !DILocation(line: 53, column: 3, scope: !206)
!241 = distinct !{!241, !242, !243, !90}
!242 = !DILocation(line: 53, column: 3, scope: !203)
!243 = !DILocation(line: 55, column: 31, scope: !203)
!244 = !DILocation(line: 57, column: 9, scope: !245, atomGroup: 18, atomRank: 1)
!245 = distinct !DILexicalBlock(scope: !166, file: !2, line: 57, column: 3)
!246 = !DILocation(line: 57, column: 8, scope: !245)
!247 = !DILocation(line: 57, column: 13, scope: !248)
!248 = distinct !DILexicalBlock(scope: !245, file: !2, line: 57, column: 3)
!249 = !DILocation(line: 57, column: 15, scope: !248, atomGroup: 19, atomRank: 1)
!250 = !DILocation(line: 57, column: 3, scope: !245, atomGroup: 20, atomRank: 1)
!251 = !DILocation(line: 58, column: 5, scope: !252)
!252 = distinct !DILexicalBlock(scope: !248, file: !2, line: 57, column: 26)
!253 = !DILocation(line: 58, column: 8, scope: !252)
!254 = !DILocation(line: 58, column: 10, scope: !252)
!255 = !DILocation(line: 58, column: 13, scope: !252)
!256 = !DILocation(line: 58, column: 15, scope: !252, atomGroup: 21, atomRank: 1)
!257 = !DILocation(line: 59, column: 17, scope: !252)
!258 = !DILocation(line: 59, column: 19, scope: !252)
!259 = !DILocation(line: 59, column: 26, scope: !252)
!260 = !DILocation(line: 59, column: 24, scope: !252, atomGroup: 22, atomRank: 3)
!261 = !DILocation(line: 59, column: 17, scope: !252, atomGroup: 22, atomRank: 2)
!262 = !DILocation(line: 59, column: 5, scope: !252)
!263 = !DILocation(line: 59, column: 8, scope: !252)
!264 = !DILocation(line: 59, column: 10, scope: !252)
!265 = !DILocation(line: 59, column: 13, scope: !252)
!266 = !DILocation(line: 59, column: 15, scope: !252, atomGroup: 22, atomRank: 1)
!267 = !DILocation(line: 60, column: 3, scope: !252, atomGroup: 24, atomRank: 1)
!268 = !DILocation(line: 57, column: 21, scope: !248)
!269 = !DILocation(line: 57, column: 21, scope: !248, atomGroup: 23, atomRank: 2)
!270 = !DILocation(line: 57, column: 21, scope: !248, atomGroup: 23, atomRank: 1)
!271 = !DILocation(line: 57, column: 3, scope: !248)
!272 = distinct !{!272, !273, !274, !90}
!273 = !DILocation(line: 57, column: 3, scope: !245)
!274 = !DILocation(line: 60, column: 3, scope: !245)
!275 = !DILocation(line: 61, column: 1, scope: !166)
!276 = !DILocation(line: 61, column: 1, scope: !166, atomGroup: 25, atomRank: 1)
!277 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 64, type: !278, scopeLine: 65, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !282, keyInstructions: true)
!278 = !DISubroutineType(types: !279)
!279 = !{!35, !35, !280}
!280 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !281, size: 64)
!281 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!282 = !{!283, !284, !285, !286, !290}
!283 = !DILocalVariable(name: "argc", arg: 1, scope: !277, file: !2, line: 64, type: !35)
!284 = !DILocalVariable(name: "argv", arg: 2, scope: !277, file: !2, line: 64, type: !280)
!285 = !DILocalVariable(name: "M", scope: !277, file: !2, line: 66, type: !31)
!286 = !DILocalVariable(name: "MA", scope: !277, file: !2, line: 67, type: !287)
!287 = !DICompositeType(tag: DW_TAG_array_type, baseType: !31, size: 30976, elements: !288)
!288 = !{!289}
!289 = !DISubrange(count: 4)
!290 = !DILocalVariable(name: "i", scope: !277, file: !2, line: 68, type: !35)
!291 = !DILocation(line: 64, column: 10, scope: !277)
!292 = !{!293, !293, i64 0}
!293 = !{!"p2 omnipotent char", !294, i64 0}
!294 = !{!"any p2 pointer", !58, i64 0}
!295 = !DILocation(line: 64, column: 23, scope: !277)
!296 = !DILocation(line: 66, column: 3, scope: !277)
!297 = !DILocation(line: 66, column: 11, scope: !277)
!298 = !DILocation(line: 67, column: 3, scope: !277)
!299 = !DILocation(line: 67, column: 11, scope: !277)
!300 = !DILocation(line: 68, column: 3, scope: !277)
!301 = !DILocation(line: 68, column: 7, scope: !277)
!302 = !DILocation(line: 70, column: 3, scope: !277)
!303 = !DILocation(line: 71, column: 30, scope: !277)
!304 = !DILocation(line: 71, column: 3, scope: !277)
!305 = !DILocation(line: 73, column: 9, scope: !306, atomGroup: 1, atomRank: 1)
!306 = distinct !DILexicalBlock(scope: !277, file: !2, line: 73, column: 3)
!307 = !DILocation(line: 73, column: 8, scope: !306)
!308 = !DILocation(line: 73, column: 13, scope: !309)
!309 = distinct !DILexicalBlock(scope: !306, file: !2, line: 73, column: 3)
!310 = !DILocation(line: 73, column: 15, scope: !309, atomGroup: 2, atomRank: 1)
!311 = !DILocation(line: 73, column: 3, scope: !306, atomGroup: 3, atomRank: 1)
!312 = !DILocation(line: 74, column: 25, scope: !313)
!313 = distinct !DILexicalBlock(scope: !309, file: !2, line: 73, column: 25)
!314 = !DILocation(line: 74, column: 22, scope: !313)
!315 = !DILocation(line: 74, column: 36, scope: !313)
!316 = !DILocation(line: 74, column: 37, scope: !313)
!317 = !DILocation(line: 74, column: 33, scope: !313)
!318 = !DILocation(line: 74, column: 5, scope: !313)
!319 = !DILocation(line: 75, column: 36, scope: !313)
!320 = !DILocation(line: 75, column: 52, scope: !313)
!321 = !DILocation(line: 75, column: 49, scope: !313)
!322 = !DILocation(line: 75, column: 39, scope: !313)
!323 = !DILocation(line: 75, column: 5, scope: !313)
!324 = !DILocation(line: 76, column: 3, scope: !313, atomGroup: 5, atomRank: 1)
!325 = !DILocation(line: 73, column: 21, scope: !309)
!326 = !DILocation(line: 73, column: 21, scope: !309, atomGroup: 4, atomRank: 2)
!327 = !DILocation(line: 73, column: 21, scope: !309, atomGroup: 4, atomRank: 1)
!328 = !DILocation(line: 73, column: 3, scope: !309)
!329 = distinct !{!329, !330, !331, !90}
!330 = !DILocation(line: 73, column: 3, scope: !306)
!331 = !DILocation(line: 76, column: 3, scope: !306)
!332 = !DILocation(line: 79, column: 1, scope: !277)
!333 = !DILocation(line: 78, column: 3, scope: !277, atomGroup: 7, atomRank: 1)
!334 = !DISubprogram(name: "printf", scope: !335, file: !335, line: 370, type: !336, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!335 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!336 = !DISubroutineType(types: !337)
!337 = !{!35, !338, null}
!338 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !339)
!339 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !340, size: 64)
!340 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
