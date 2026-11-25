; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/FloatMM.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/FloatMM.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/FloatMM.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.element = type { i32, i32 }
%struct.complex = type { float, float }

@seed = dso_local global i64 0, align 8, !dbg !0
@rma = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !61
@rmb = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !64
@rmr = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !66
@.str = private unnamed_addr constant [4 x i8] c"%f\0A\00", align 1, !dbg !8
@value = dso_local global float 0.000000e+00, align 4, !dbg !14
@fixed = dso_local global float 0.000000e+00, align 4, !dbg !16
@floated = dso_local global float 0.000000e+00, align 4, !dbg !18
@permarray = dso_local global [11 x i32] zeroinitializer, align 16, !dbg !20
@pctr = dso_local global i32 0, align 4, !dbg !25
@tree = dso_local global ptr null, align 8, !dbg !28
@stack = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !36
@cellspace = dso_local global [19 x %struct.element] zeroinitializer, align 16, !dbg !39
@freelist = dso_local global i32 0, align 4, !dbg !48
@movesdone = dso_local global i32 0, align 4, !dbg !50
@ima = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !52
@imb = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !57
@imr = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !59
@piececount = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !68
@class = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !70
@piecemax = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !75
@puzzl = dso_local global [512 x i32] zeroinitializer, align 16, !dbg !77
@p = dso_local global [13 x [512 x i32]] zeroinitializer, align 16, !dbg !82
@n = dso_local global i32 0, align 4, !dbg !86
@kount = dso_local global i32 0, align 4, !dbg !88
@sortlist = dso_local global [5001 x i32] zeroinitializer, align 16, !dbg !90
@biggest = dso_local global i32 0, align 4, !dbg !95
@littlest = dso_local global i32 0, align 4, !dbg !97
@top = dso_local global i32 0, align 4, !dbg !99
@z = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !101
@w = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !110
@e = dso_local global [130 x %struct.complex] zeroinitializer, align 16, !dbg !112
@zr = dso_local global float 0.000000e+00, align 4, !dbg !117
@zi = dso_local global float 0.000000e+00, align 4, !dbg !119

; Function Attrs: noinline nounwind uwtable
define dso_local void @Initrand() #0 !dbg !129 {
  store i64 74755, ptr @seed, align 8, !dbg !132
  ret void, !dbg !133
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Rand() #0 !dbg !134 {
  %1 = load i64, ptr @seed, align 8, !dbg !137
  %2 = mul nsw i64 %1, 1309, !dbg !138
  %3 = add nsw i64 %2, 13849, !dbg !139
  %4 = and i64 %3, 65535, !dbg !140
  store i64 %4, ptr @seed, align 8, !dbg !141
  %5 = load i64, ptr @seed, align 8, !dbg !142
  %6 = trunc i64 %5 to i32, !dbg !143
  ret i32 %6, !dbg !144
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @rInitmatrix(ptr noundef %0) #0 !dbg !145 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !152, !DIExpression(), !153)
    #dbg_declare(ptr %3, !154, !DIExpression(), !155)
    #dbg_declare(ptr %4, !156, !DIExpression(), !157)
    #dbg_declare(ptr %5, !158, !DIExpression(), !159)
  store i32 1, ptr %4, align 4, !dbg !160
  br label %6, !dbg !162

6:                                                ; preds = %34, %1
  %7 = load i32, ptr %4, align 4, !dbg !163
  %8 = icmp sle i32 %7, 40, !dbg !165
  br i1 %8, label %9, label %37, !dbg !166

9:                                                ; preds = %6
  store i32 1, ptr %5, align 4, !dbg !167
  br label %10, !dbg !169

10:                                               ; preds = %30, %9
  %11 = load i32, ptr %5, align 4, !dbg !170
  %12 = icmp sle i32 %11, 40, !dbg !172
  br i1 %12, label %13, label %33, !dbg !173

13:                                               ; preds = %10
  %14 = call i32 @Rand(), !dbg !174
  store i32 %14, ptr %3, align 4, !dbg !176
  %15 = load i32, ptr %3, align 4, !dbg !177
  %16 = load i32, ptr %3, align 4, !dbg !178
  %17 = sdiv i32 %16, 120, !dbg !179
  %18 = mul nsw i32 %17, 120, !dbg !180
  %19 = sub nsw i32 %15, %18, !dbg !181
  %20 = sub nsw i32 %19, 60, !dbg !182
  %21 = sitofp i32 %20 to float, !dbg !183
  %22 = fdiv float %21, 3.000000e+00, !dbg !184
  %23 = load ptr, ptr %2, align 8, !dbg !185
  %24 = load i32, ptr %4, align 4, !dbg !186
  %25 = sext i32 %24 to i64, !dbg !185
  %26 = getelementptr inbounds [41 x float], ptr %23, i64 %25, !dbg !185
  %27 = load i32, ptr %5, align 4, !dbg !187
  %28 = sext i32 %27 to i64, !dbg !185
  %29 = getelementptr inbounds [41 x float], ptr %26, i64 0, i64 %28, !dbg !185
  store float %22, ptr %29, align 4, !dbg !188
  br label %30, !dbg !189

30:                                               ; preds = %13
  %31 = load i32, ptr %5, align 4, !dbg !190
  %32 = add nsw i32 %31, 1, !dbg !190
  store i32 %32, ptr %5, align 4, !dbg !190
  br label %10, !dbg !191, !llvm.loop !192

33:                                               ; preds = %10
  br label %34, !dbg !193

34:                                               ; preds = %33
  %35 = load i32, ptr %4, align 4, !dbg !195
  %36 = add nsw i32 %35, 1, !dbg !195
  store i32 %36, ptr %4, align 4, !dbg !195
  br label %6, !dbg !196, !llvm.loop !197

37:                                               ; preds = %6
  ret void, !dbg !199
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @rInnerproduct(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3, i32 noundef %4) #0 !dbg !200 {
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  store ptr %0, ptr %6, align 8
    #dbg_declare(ptr %6, !204, !DIExpression(), !205)
  store ptr %1, ptr %7, align 8
    #dbg_declare(ptr %7, !206, !DIExpression(), !207)
  store ptr %2, ptr %8, align 8
    #dbg_declare(ptr %8, !208, !DIExpression(), !209)
  store i32 %3, ptr %9, align 4
    #dbg_declare(ptr %9, !210, !DIExpression(), !211)
  store i32 %4, ptr %10, align 4
    #dbg_declare(ptr %10, !212, !DIExpression(), !213)
    #dbg_declare(ptr %11, !214, !DIExpression(), !215)
  %12 = load ptr, ptr %6, align 8, !dbg !216
  store float 0.000000e+00, ptr %12, align 4, !dbg !217
  store i32 1, ptr %11, align 4, !dbg !218
  br label %13, !dbg !220

13:                                               ; preds = %37, %5
  %14 = load i32, ptr %11, align 4, !dbg !221
  %15 = icmp sle i32 %14, 40, !dbg !223
  br i1 %15, label %16, label %40, !dbg !224

16:                                               ; preds = %13
  %17 = load ptr, ptr %6, align 8, !dbg !225
  %18 = load float, ptr %17, align 4, !dbg !226
  %19 = load ptr, ptr %7, align 8, !dbg !227
  %20 = load i32, ptr %9, align 4, !dbg !228
  %21 = sext i32 %20 to i64, !dbg !227
  %22 = getelementptr inbounds [41 x float], ptr %19, i64 %21, !dbg !227
  %23 = load i32, ptr %11, align 4, !dbg !229
  %24 = sext i32 %23 to i64, !dbg !227
  %25 = getelementptr inbounds [41 x float], ptr %22, i64 0, i64 %24, !dbg !227
  %26 = load float, ptr %25, align 4, !dbg !227
  %27 = load ptr, ptr %8, align 8, !dbg !230
  %28 = load i32, ptr %11, align 4, !dbg !231
  %29 = sext i32 %28 to i64, !dbg !230
  %30 = getelementptr inbounds [41 x float], ptr %27, i64 %29, !dbg !230
  %31 = load i32, ptr %10, align 4, !dbg !232
  %32 = sext i32 %31 to i64, !dbg !230
  %33 = getelementptr inbounds [41 x float], ptr %30, i64 0, i64 %32, !dbg !230
  %34 = load float, ptr %33, align 4, !dbg !230
  %35 = call float @llvm.fmuladd.f32(float %26, float %34, float %18), !dbg !233
  %36 = load ptr, ptr %6, align 8, !dbg !234
  store float %35, ptr %36, align 4, !dbg !235
  br label %37, !dbg !236

37:                                               ; preds = %16
  %38 = load i32, ptr %11, align 4, !dbg !237
  %39 = add nsw i32 %38, 1, !dbg !237
  store i32 %39, ptr %11, align 4, !dbg !237
  br label %13, !dbg !238, !llvm.loop !239

40:                                               ; preds = %13
  ret void, !dbg !241
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #1

; Function Attrs: noinline nounwind uwtable
define dso_local void @Mm(i32 noundef %0) #0 !dbg !242 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !245, !DIExpression(), !246)
    #dbg_declare(ptr %3, !247, !DIExpression(), !248)
    #dbg_declare(ptr %4, !249, !DIExpression(), !250)
  call void @Initrand(), !dbg !251
  call void @rInitmatrix(ptr noundef @rma), !dbg !252
  call void @rInitmatrix(ptr noundef @rmb), !dbg !253
  store i32 1, ptr %3, align 4, !dbg !254
  br label %5, !dbg !256

5:                                                ; preds = %25, %1
  %6 = load i32, ptr %3, align 4, !dbg !257
  %7 = icmp sle i32 %6, 40, !dbg !259
  br i1 %7, label %8, label %28, !dbg !260

8:                                                ; preds = %5
  store i32 1, ptr %4, align 4, !dbg !261
  br label %9, !dbg !263

9:                                                ; preds = %21, %8
  %10 = load i32, ptr %4, align 4, !dbg !264
  %11 = icmp sle i32 %10, 40, !dbg !266
  br i1 %11, label %12, label %24, !dbg !267

12:                                               ; preds = %9
  %13 = load i32, ptr %3, align 4, !dbg !268
  %14 = sext i32 %13 to i64, !dbg !269
  %15 = getelementptr inbounds [41 x [41 x float]], ptr @rmr, i64 0, i64 %14, !dbg !269
  %16 = load i32, ptr %4, align 4, !dbg !270
  %17 = sext i32 %16 to i64, !dbg !269
  %18 = getelementptr inbounds [41 x float], ptr %15, i64 0, i64 %17, !dbg !269
  %19 = load i32, ptr %3, align 4, !dbg !271
  %20 = load i32, ptr %4, align 4, !dbg !272
  call void @rInnerproduct(ptr noundef %18, ptr noundef @rma, ptr noundef @rmb, i32 noundef %19, i32 noundef %20), !dbg !273
  br label %21, !dbg !273

21:                                               ; preds = %12
  %22 = load i32, ptr %4, align 4, !dbg !274
  %23 = add nsw i32 %22, 1, !dbg !274
  store i32 %23, ptr %4, align 4, !dbg !274
  br label %9, !dbg !275, !llvm.loop !276

24:                                               ; preds = %9
  br label %25, !dbg !277

25:                                               ; preds = %24
  %26 = load i32, ptr %3, align 4, !dbg !278
  %27 = add nsw i32 %26, 1, !dbg !278
  store i32 %27, ptr %3, align 4, !dbg !278
  br label %5, !dbg !279, !llvm.loop !280

28:                                               ; preds = %5
  %29 = load i32, ptr %2, align 4, !dbg !282
  %30 = icmp slt i32 %29, 40, !dbg !284
  br i1 %30, label %31, label %43, !dbg !284

31:                                               ; preds = %28
  %32 = load i32, ptr %2, align 4, !dbg !285
  %33 = add nsw i32 %32, 1, !dbg !286
  %34 = sext i32 %33 to i64, !dbg !287
  %35 = getelementptr inbounds [41 x [41 x float]], ptr @rmr, i64 0, i64 %34, !dbg !287
  %36 = load i32, ptr %2, align 4, !dbg !288
  %37 = add nsw i32 %36, 1, !dbg !289
  %38 = sext i32 %37 to i64, !dbg !287
  %39 = getelementptr inbounds [41 x float], ptr %35, i64 0, i64 %38, !dbg !287
  %40 = load float, ptr %39, align 4, !dbg !287
  %41 = fpext float %40 to double, !dbg !287
  %42 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %41), !dbg !290
  br label %43, !dbg !290

43:                                               ; preds = %31, %28
  ret void, !dbg !291
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !292 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !293, !DIExpression(), !294)
  store i32 0, ptr %2, align 4, !dbg !295
  br label %3, !dbg !297

3:                                                ; preds = %8, %0
  %4 = load i32, ptr %2, align 4, !dbg !298
  %5 = icmp slt i32 %4, 5000, !dbg !300
  br i1 %5, label %6, label %11, !dbg !301

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !302
  call void @Mm(i32 noundef %7), !dbg !303
  br label %8, !dbg !303

8:                                                ; preds = %6
  %9 = load i32, ptr %2, align 4, !dbg !304
  %10 = add nsw i32 %9, 1, !dbg !304
  store i32 %10, ptr %2, align 4, !dbg !304
  br label %3, !dbg !305, !llvm.loop !306

11:                                               ; preds = %3
  ret i32 0, !dbg !308
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!122, !123, !124, !125, !126, !127}
!llvm.ident = !{!128}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "seed", scope: !2, file: !3, line: 84, type: !121, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !7, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/FloatMM.c", directory: ".", checksumkind: CSK_MD5, checksum: "502113c39dfd17fdf0e94681303d95cb")
!4 = !{!5, !6}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!7 = !{!8, !14, !16, !18, !0, !20, !25, !28, !36, !39, !48, !50, !52, !57, !59, !61, !64, !66, !68, !70, !75, !77, !82, !86, !88, !90, !95, !97, !99, !101, !110, !112, !117, !119}
!8 = !DIGlobalVariableExpression(var: !9, expr: !DIExpression())
!9 = distinct !DIGlobalVariable(scope: null, file: !3, line: 152, type: !10, isLocal: true, isDefinition: true)
!10 = !DICompositeType(tag: DW_TAG_array_type, baseType: !11, size: 32, elements: !12)
!11 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!12 = !{!13}
!13 = !DISubrange(count: 4)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(name: "value", scope: !2, file: !3, line: 81, type: !6, isLocal: false, isDefinition: true)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(name: "fixed", scope: !2, file: !3, line: 81, type: !6, isLocal: false, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(name: "floated", scope: !2, file: !3, line: 81, type: !6, isLocal: false, isDefinition: true)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(name: "permarray", scope: !2, file: !3, line: 87, type: !22, isLocal: false, isDefinition: true)
!22 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 352, elements: !23)
!23 = !{!24}
!24 = !DISubrange(count: 11)
!25 = !DIGlobalVariableExpression(var: !26, expr: !DIExpression())
!26 = distinct !DIGlobalVariable(name: "pctr", scope: !2, file: !3, line: 89, type: !27, isLocal: false, isDefinition: true)
!27 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(name: "tree", scope: !2, file: !3, line: 92, type: !30, isLocal: false, isDefinition: true)
!30 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !31, size: 64)
!31 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "node", file: !3, line: 45, size: 192, elements: !32)
!32 = !{!33, !34, !35}
!33 = !DIDerivedType(tag: DW_TAG_member, name: "left", scope: !31, file: !3, line: 46, baseType: !30, size: 64)
!34 = !DIDerivedType(tag: DW_TAG_member, name: "right", scope: !31, file: !3, line: 46, baseType: !30, size: 64, offset: 64)
!35 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !31, file: !3, line: 47, baseType: !5, size: 32, offset: 128)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(name: "stack", scope: !2, file: !3, line: 95, type: !38, isLocal: false, isDefinition: true)
!38 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 128, elements: !12)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(name: "cellspace", scope: !2, file: !3, line: 96, type: !41, isLocal: false, isDefinition: true)
!41 = !DICompositeType(tag: DW_TAG_array_type, baseType: !42, size: 1216, elements: !46)
!42 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "element", file: !3, line: 54, size: 64, elements: !43)
!43 = !{!44, !45}
!44 = !DIDerivedType(tag: DW_TAG_member, name: "discsize", scope: !42, file: !3, line: 55, baseType: !5, size: 32)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !42, file: !3, line: 56, baseType: !5, size: 32, offset: 32)
!46 = !{!47}
!47 = !DISubrange(count: 19)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(name: "freelist", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!50 = !DIGlobalVariableExpression(var: !51, expr: !DIExpression())
!51 = distinct !DIGlobalVariable(name: "movesdone", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(name: "ima", scope: !2, file: !3, line: 101, type: !54, isLocal: false, isDefinition: true)
!54 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 53792, elements: !55)
!55 = !{!56, !56}
!56 = !DISubrange(count: 41)
!57 = !DIGlobalVariableExpression(var: !58, expr: !DIExpression())
!58 = distinct !DIGlobalVariable(name: "imb", scope: !2, file: !3, line: 101, type: !54, isLocal: false, isDefinition: true)
!59 = !DIGlobalVariableExpression(var: !60, expr: !DIExpression())
!60 = distinct !DIGlobalVariable(name: "imr", scope: !2, file: !3, line: 101, type: !54, isLocal: false, isDefinition: true)
!61 = !DIGlobalVariableExpression(var: !62, expr: !DIExpression())
!62 = distinct !DIGlobalVariable(name: "rma", scope: !2, file: !3, line: 102, type: !63, isLocal: false, isDefinition: true)
!63 = !DICompositeType(tag: DW_TAG_array_type, baseType: !6, size: 53792, elements: !55)
!64 = !DIGlobalVariableExpression(var: !65, expr: !DIExpression())
!65 = distinct !DIGlobalVariable(name: "rmb", scope: !2, file: !3, line: 102, type: !63, isLocal: false, isDefinition: true)
!66 = !DIGlobalVariableExpression(var: !67, expr: !DIExpression())
!67 = distinct !DIGlobalVariable(name: "rmr", scope: !2, file: !3, line: 102, type: !63, isLocal: false, isDefinition: true)
!68 = !DIGlobalVariableExpression(var: !69, expr: !DIExpression())
!69 = distinct !DIGlobalVariable(name: "piececount", scope: !2, file: !3, line: 105, type: !38, isLocal: false, isDefinition: true)
!70 = !DIGlobalVariableExpression(var: !71, expr: !DIExpression())
!71 = distinct !DIGlobalVariable(name: "class", scope: !2, file: !3, line: 105, type: !72, isLocal: false, isDefinition: true)
!72 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 416, elements: !73)
!73 = !{!74}
!74 = !DISubrange(count: 13)
!75 = !DIGlobalVariableExpression(var: !76, expr: !DIExpression())
!76 = distinct !DIGlobalVariable(name: "piecemax", scope: !2, file: !3, line: 105, type: !72, isLocal: false, isDefinition: true)
!77 = !DIGlobalVariableExpression(var: !78, expr: !DIExpression())
!78 = distinct !DIGlobalVariable(name: "puzzl", scope: !2, file: !3, line: 106, type: !79, isLocal: false, isDefinition: true)
!79 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 16384, elements: !80)
!80 = !{!81}
!81 = !DISubrange(count: 512)
!82 = !DIGlobalVariableExpression(var: !83, expr: !DIExpression())
!83 = distinct !DIGlobalVariable(name: "p", scope: !2, file: !3, line: 106, type: !84, isLocal: false, isDefinition: true)
!84 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 212992, elements: !85)
!85 = !{!74, !81}
!86 = !DIGlobalVariableExpression(var: !87, expr: !DIExpression())
!87 = distinct !DIGlobalVariable(name: "n", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!88 = !DIGlobalVariableExpression(var: !89, expr: !DIExpression())
!89 = distinct !DIGlobalVariable(name: "kount", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!90 = !DIGlobalVariableExpression(var: !91, expr: !DIExpression())
!91 = distinct !DIGlobalVariable(name: "sortlist", scope: !2, file: !3, line: 109, type: !92, isLocal: false, isDefinition: true)
!92 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 160032, elements: !93)
!93 = !{!94}
!94 = !DISubrange(count: 5001)
!95 = !DIGlobalVariableExpression(var: !96, expr: !DIExpression())
!96 = distinct !DIGlobalVariable(name: "biggest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!97 = !DIGlobalVariableExpression(var: !98, expr: !DIExpression())
!98 = distinct !DIGlobalVariable(name: "littlest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!99 = !DIGlobalVariableExpression(var: !100, expr: !DIExpression())
!100 = distinct !DIGlobalVariable(name: "top", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!101 = !DIGlobalVariableExpression(var: !102, expr: !DIExpression())
!102 = distinct !DIGlobalVariable(name: "z", scope: !2, file: !3, line: 112, type: !103, isLocal: false, isDefinition: true)
!103 = !DICompositeType(tag: DW_TAG_array_type, baseType: !104, size: 16448, elements: !108)
!104 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "complex", file: !3, line: 75, size: 64, elements: !105)
!105 = !{!106, !107}
!106 = !DIDerivedType(tag: DW_TAG_member, name: "rp", scope: !104, file: !3, line: 75, baseType: !6, size: 32)
!107 = !DIDerivedType(tag: DW_TAG_member, name: "ip", scope: !104, file: !3, line: 75, baseType: !6, size: 32, offset: 32)
!108 = !{!109}
!109 = !DISubrange(count: 257)
!110 = !DIGlobalVariableExpression(var: !111, expr: !DIExpression())
!111 = distinct !DIGlobalVariable(name: "w", scope: !2, file: !3, line: 112, type: !103, isLocal: false, isDefinition: true)
!112 = !DIGlobalVariableExpression(var: !113, expr: !DIExpression())
!113 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 112, type: !114, isLocal: false, isDefinition: true)
!114 = !DICompositeType(tag: DW_TAG_array_type, baseType: !104, size: 8320, elements: !115)
!115 = !{!116}
!116 = !DISubrange(count: 130)
!117 = !DIGlobalVariableExpression(var: !118, expr: !DIExpression())
!118 = distinct !DIGlobalVariable(name: "zr", scope: !2, file: !3, line: 113, type: !6, isLocal: false, isDefinition: true)
!119 = !DIGlobalVariableExpression(var: !120, expr: !DIExpression())
!120 = distinct !DIGlobalVariable(name: "zi", scope: !2, file: !3, line: 113, type: !6, isLocal: false, isDefinition: true)
!121 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!122 = !{i32 7, !"Dwarf Version", i32 5}
!123 = !{i32 2, !"Debug Info Version", i32 3}
!124 = !{i32 8, !"PIC Level", i32 2}
!125 = !{i32 7, !"PIE Level", i32 2}
!126 = !{i32 7, !"uwtable", i32 2}
!127 = !{i32 7, !"frame-pointer", i32 2}
!128 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!129 = distinct !DISubprogram(name: "Initrand", scope: !3, file: !3, line: 115, type: !130, scopeLine: 115, spFlags: DISPFlagDefinition, unit: !2)
!130 = !DISubroutineType(types: !131)
!131 = !{null}
!132 = !DILocation(line: 116, column: 10, scope: !129)
!133 = !DILocation(line: 117, column: 1, scope: !129)
!134 = distinct !DISubprogram(name: "Rand", scope: !3, file: !3, line: 119, type: !135, scopeLine: 119, spFlags: DISPFlagDefinition, unit: !2)
!135 = !DISubroutineType(types: !136)
!136 = !{!5}
!137 = !DILocation(line: 120, column: 13, scope: !134)
!138 = !DILocation(line: 120, column: 18, scope: !134)
!139 = !DILocation(line: 120, column: 26, scope: !134)
!140 = !DILocation(line: 120, column: 36, scope: !134)
!141 = !DILocation(line: 120, column: 10, scope: !134)
!142 = !DILocation(line: 121, column: 18, scope: !134)
!143 = !DILocation(line: 121, column: 13, scope: !134)
!144 = !DILocation(line: 121, column: 5, scope: !134)
!145 = distinct !DISubprogram(name: "rInitmatrix", scope: !3, file: !3, line: 127, type: !146, scopeLine: 127, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !151)
!146 = !DISubroutineType(types: !147)
!147 = !{null, !148}
!148 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !149, size: 64)
!149 = !DICompositeType(tag: DW_TAG_array_type, baseType: !6, size: 1312, elements: !150)
!150 = !{!56}
!151 = !{}
!152 = !DILocalVariable(name: "m", arg: 1, scope: !145, file: !3, line: 127, type: !148)
!153 = !DILocation(line: 127, column: 26, scope: !145)
!154 = !DILocalVariable(name: "temp", scope: !145, file: !3, line: 128, type: !5)
!155 = !DILocation(line: 128, column: 6, scope: !145)
!156 = !DILocalVariable(name: "i", scope: !145, file: !3, line: 128, type: !5)
!157 = !DILocation(line: 128, column: 12, scope: !145)
!158 = !DILocalVariable(name: "j", scope: !145, file: !3, line: 128, type: !5)
!159 = !DILocation(line: 128, column: 15, scope: !145)
!160 = !DILocation(line: 129, column: 10, scope: !161)
!161 = distinct !DILexicalBlock(scope: !145, file: !3, line: 129, column: 2)
!162 = !DILocation(line: 129, column: 8, scope: !161)
!163 = !DILocation(line: 129, column: 15, scope: !164)
!164 = distinct !DILexicalBlock(scope: !161, file: !3, line: 129, column: 2)
!165 = !DILocation(line: 129, column: 17, scope: !164)
!166 = !DILocation(line: 129, column: 2, scope: !161)
!167 = !DILocation(line: 130, column: 14, scope: !168)
!168 = distinct !DILexicalBlock(scope: !164, file: !3, line: 130, column: 6)
!169 = !DILocation(line: 130, column: 12, scope: !168)
!170 = !DILocation(line: 130, column: 19, scope: !171)
!171 = distinct !DILexicalBlock(scope: !168, file: !3, line: 130, column: 6)
!172 = !DILocation(line: 130, column: 21, scope: !171)
!173 = !DILocation(line: 130, column: 6, scope: !168)
!174 = !DILocation(line: 131, column: 14, scope: !175)
!175 = distinct !DILexicalBlock(scope: !171, file: !3, line: 130, column: 39)
!176 = !DILocation(line: 131, column: 12, scope: !175)
!177 = !DILocation(line: 132, column: 22, scope: !175)
!178 = !DILocation(line: 132, column: 30, scope: !175)
!179 = !DILocation(line: 132, column: 34, scope: !175)
!180 = !DILocation(line: 132, column: 39, scope: !175)
!181 = !DILocation(line: 132, column: 27, scope: !175)
!182 = !DILocation(line: 132, column: 44, scope: !175)
!183 = !DILocation(line: 132, column: 14, scope: !175)
!184 = !DILocation(line: 132, column: 49, scope: !175)
!185 = !DILocation(line: 132, column: 4, scope: !175)
!186 = !DILocation(line: 132, column: 6, scope: !175)
!187 = !DILocation(line: 132, column: 9, scope: !175)
!188 = !DILocation(line: 132, column: 12, scope: !175)
!189 = !DILocation(line: 133, column: 9, scope: !175)
!190 = !DILocation(line: 130, column: 34, scope: !171)
!191 = !DILocation(line: 130, column: 6, scope: !171)
!192 = distinct !{!192, !173, !193, !194}
!193 = !DILocation(line: 133, column: 9, scope: !168)
!194 = !{!"llvm.loop.mustprogress"}
!195 = !DILocation(line: 129, column: 30, scope: !164)
!196 = !DILocation(line: 129, column: 2, scope: !164)
!197 = distinct !{!197, !166, !198, !194}
!198 = !DILocation(line: 133, column: 9, scope: !161)
!199 = !DILocation(line: 134, column: 1, scope: !145)
!200 = distinct !DISubprogram(name: "rInnerproduct", scope: !3, file: !3, line: 136, type: !201, scopeLine: 136, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !151)
!201 = !DISubroutineType(types: !202)
!202 = !{null, !203, !148, !148, !5, !5}
!203 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !6, size: 64)
!204 = !DILocalVariable(name: "result", arg: 1, scope: !200, file: !3, line: 136, type: !203)
!205 = !DILocation(line: 136, column: 27, scope: !200)
!206 = !DILocalVariable(name: "a", arg: 2, scope: !200, file: !3, line: 136, type: !148)
!207 = !DILocation(line: 136, column: 41, scope: !200)
!208 = !DILocalVariable(name: "b", arg: 3, scope: !200, file: !3, line: 136, type: !148)
!209 = !DILocation(line: 136, column: 72, scope: !200)
!210 = !DILocalVariable(name: "row", arg: 4, scope: !200, file: !3, line: 136, type: !5)
!211 = !DILocation(line: 136, column: 101, scope: !200)
!212 = !DILocalVariable(name: "column", arg: 5, scope: !200, file: !3, line: 136, type: !5)
!213 = !DILocation(line: 136, column: 110, scope: !200)
!214 = !DILocalVariable(name: "i", scope: !200, file: !3, line: 138, type: !5)
!215 = !DILocation(line: 138, column: 6, scope: !200)
!216 = !DILocation(line: 139, column: 3, scope: !200)
!217 = !DILocation(line: 139, column: 10, scope: !200)
!218 = !DILocation(line: 140, column: 9, scope: !219)
!219 = distinct !DILexicalBlock(scope: !200, file: !3, line: 140, column: 2)
!220 = !DILocation(line: 140, column: 7, scope: !219)
!221 = !DILocation(line: 140, column: 14, scope: !222)
!222 = distinct !DILexicalBlock(scope: !219, file: !3, line: 140, column: 2)
!223 = !DILocation(line: 140, column: 15, scope: !222)
!224 = !DILocation(line: 140, column: 2, scope: !219)
!225 = !DILocation(line: 140, column: 42, scope: !222)
!226 = !DILocation(line: 140, column: 41, scope: !222)
!227 = !DILocation(line: 140, column: 49, scope: !222)
!228 = !DILocation(line: 140, column: 51, scope: !222)
!229 = !DILocation(line: 140, column: 56, scope: !222)
!230 = !DILocation(line: 140, column: 59, scope: !222)
!231 = !DILocation(line: 140, column: 61, scope: !222)
!232 = !DILocation(line: 140, column: 64, scope: !222)
!233 = !DILocation(line: 140, column: 48, scope: !222)
!234 = !DILocation(line: 140, column: 32, scope: !222)
!235 = !DILocation(line: 140, column: 39, scope: !222)
!236 = !DILocation(line: 140, column: 31, scope: !222)
!237 = !DILocation(line: 140, column: 27, scope: !222)
!238 = !DILocation(line: 140, column: 2, scope: !222)
!239 = distinct !{!239, !224, !240, !194}
!240 = !DILocation(line: 140, column: 70, scope: !219)
!241 = !DILocation(line: 141, column: 1, scope: !200)
!242 = distinct !DISubprogram(name: "Mm", scope: !3, file: !3, line: 143, type: !243, scopeLine: 143, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !151)
!243 = !DISubroutineType(types: !244)
!244 = !{null, !5}
!245 = !DILocalVariable(name: "run", arg: 1, scope: !242, file: !3, line: 143, type: !5)
!246 = !DILocation(line: 143, column: 14, scope: !242)
!247 = !DILocalVariable(name: "i", scope: !242, file: !3, line: 144, type: !5)
!248 = !DILocation(line: 144, column: 9, scope: !242)
!249 = !DILocalVariable(name: "j", scope: !242, file: !3, line: 144, type: !5)
!250 = !DILocation(line: 144, column: 12, scope: !242)
!251 = !DILocation(line: 145, column: 5, scope: !242)
!252 = !DILocation(line: 146, column: 5, scope: !242)
!253 = !DILocation(line: 147, column: 5, scope: !242)
!254 = !DILocation(line: 148, column: 13, scope: !255)
!255 = distinct !DILexicalBlock(scope: !242, file: !3, line: 148, column: 5)
!256 = !DILocation(line: 148, column: 11, scope: !255)
!257 = !DILocation(line: 148, column: 18, scope: !258)
!258 = distinct !DILexicalBlock(scope: !255, file: !3, line: 148, column: 5)
!259 = !DILocation(line: 148, column: 20, scope: !258)
!260 = !DILocation(line: 148, column: 5, scope: !255)
!261 = !DILocation(line: 149, column: 11, scope: !262)
!262 = distinct !DILexicalBlock(scope: !258, file: !3, line: 149, column: 3)
!263 = !DILocation(line: 149, column: 9, scope: !262)
!264 = !DILocation(line: 149, column: 16, scope: !265)
!265 = distinct !DILexicalBlock(scope: !262, file: !3, line: 149, column: 3)
!266 = !DILocation(line: 149, column: 18, scope: !265)
!267 = !DILocation(line: 149, column: 3, scope: !262)
!268 = !DILocation(line: 150, column: 23, scope: !265)
!269 = !DILocation(line: 150, column: 19, scope: !265)
!270 = !DILocation(line: 150, column: 26, scope: !265)
!271 = !DILocation(line: 150, column: 37, scope: !265)
!272 = !DILocation(line: 150, column: 39, scope: !265)
!273 = !DILocation(line: 150, column: 4, scope: !265)
!274 = !DILocation(line: 149, column: 31, scope: !265)
!275 = !DILocation(line: 149, column: 3, scope: !265)
!276 = distinct !{!276, !267, !277, !194}
!277 = !DILocation(line: 150, column: 40, scope: !262)
!278 = !DILocation(line: 148, column: 33, scope: !258)
!279 = !DILocation(line: 148, column: 5, scope: !258)
!280 = distinct !{!280, !260, !281, !194}
!281 = !DILocation(line: 150, column: 40, scope: !255)
!282 = !DILocation(line: 151, column: 9, scope: !283)
!283 = distinct !DILexicalBlock(scope: !242, file: !3, line: 151, column: 9)
!284 = !DILocation(line: 151, column: 13, scope: !283)
!285 = !DILocation(line: 152, column: 26, scope: !283)
!286 = !DILocation(line: 152, column: 30, scope: !283)
!287 = !DILocation(line: 152, column: 22, scope: !283)
!288 = !DILocation(line: 152, column: 35, scope: !283)
!289 = !DILocation(line: 152, column: 39, scope: !283)
!290 = !DILocation(line: 152, column: 7, scope: !283)
!291 = !DILocation(line: 153, column: 1, scope: !242)
!292 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 155, type: !135, scopeLine: 156, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !151)
!293 = !DILocalVariable(name: "i", scope: !292, file: !3, line: 157, type: !5)
!294 = !DILocation(line: 157, column: 6, scope: !292)
!295 = !DILocation(line: 158, column: 9, scope: !296)
!296 = distinct !DILexicalBlock(scope: !292, file: !3, line: 158, column: 2)
!297 = !DILocation(line: 158, column: 7, scope: !296)
!298 = !DILocation(line: 158, column: 14, scope: !299)
!299 = distinct !DILexicalBlock(scope: !296, file: !3, line: 158, column: 2)
!300 = !DILocation(line: 158, column: 16, scope: !299)
!301 = !DILocation(line: 158, column: 2, scope: !296)
!302 = !DILocation(line: 158, column: 32, scope: !299)
!303 = !DILocation(line: 158, column: 29, scope: !299)
!304 = !DILocation(line: 158, column: 25, scope: !299)
!305 = !DILocation(line: 158, column: 2, scope: !299)
!306 = distinct !{!306, !301, !307, !194}
!307 = !DILocation(line: 158, column: 33, scope: !296)
!308 = !DILocation(line: 159, column: 2, scope: !292)
