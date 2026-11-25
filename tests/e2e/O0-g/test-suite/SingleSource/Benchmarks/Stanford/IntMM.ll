; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/IntMM.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/IntMM.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/IntMM.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.element = type { i32, i32 }
%struct.complex = type { float, float }

@seed = dso_local global i64 0, align 8, !dbg !0
@ima = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !52
@imb = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !57
@imr = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !59
@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !7
@value = dso_local global float 0.000000e+00, align 4, !dbg !13
@fixed = dso_local global float 0.000000e+00, align 4, !dbg !16
@floated = dso_local global float 0.000000e+00, align 4, !dbg !18
@permarray = dso_local global [11 x i32] zeroinitializer, align 16, !dbg !20
@pctr = dso_local global i32 0, align 4, !dbg !25
@tree = dso_local global ptr null, align 8, !dbg !28
@stack = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !36
@cellspace = dso_local global [19 x %struct.element] zeroinitializer, align 16, !dbg !39
@freelist = dso_local global i32 0, align 4, !dbg !48
@movesdone = dso_local global i32 0, align 4, !dbg !50
@rma = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !61
@rmb = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !64
@rmr = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !66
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
  %1 = load i64, ptr @seed, align 8, !dbg !136
  %2 = mul nsw i64 %1, 1309, !dbg !137
  %3 = add nsw i64 %2, 13849, !dbg !138
  %4 = and i64 %3, 65535, !dbg !139
  store i64 %4, ptr @seed, align 8, !dbg !140
  %5 = load i64, ptr @seed, align 8, !dbg !141
  %6 = trunc i64 %5 to i32, !dbg !142
  ret i32 %6, !dbg !143
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Initmatrix(ptr noundef %0) #0 !dbg !144 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !151, !DIExpression(), !152)
    #dbg_declare(ptr %3, !153, !DIExpression(), !154)
    #dbg_declare(ptr %4, !155, !DIExpression(), !156)
    #dbg_declare(ptr %5, !157, !DIExpression(), !158)
  store i32 1, ptr %4, align 4, !dbg !159
  br label %6, !dbg !161

6:                                                ; preds = %32, %1
  %7 = load i32, ptr %4, align 4, !dbg !162
  %8 = icmp sle i32 %7, 40, !dbg !164
  br i1 %8, label %9, label %35, !dbg !165

9:                                                ; preds = %6
  store i32 1, ptr %5, align 4, !dbg !166
  br label %10, !dbg !168

10:                                               ; preds = %28, %9
  %11 = load i32, ptr %5, align 4, !dbg !169
  %12 = icmp sle i32 %11, 40, !dbg !171
  br i1 %12, label %13, label %31, !dbg !172

13:                                               ; preds = %10
  %14 = call i32 @Rand(), !dbg !173
  store i32 %14, ptr %3, align 4, !dbg !175
  %15 = load i32, ptr %3, align 4, !dbg !176
  %16 = load i32, ptr %3, align 4, !dbg !177
  %17 = sdiv i32 %16, 120, !dbg !178
  %18 = mul nsw i32 %17, 120, !dbg !179
  %19 = sub nsw i32 %15, %18, !dbg !180
  %20 = sub nsw i32 %19, 60, !dbg !181
  %21 = load ptr, ptr %2, align 8, !dbg !182
  %22 = load i32, ptr %4, align 4, !dbg !183
  %23 = sext i32 %22 to i64, !dbg !182
  %24 = getelementptr inbounds [41 x i32], ptr %21, i64 %23, !dbg !182
  %25 = load i32, ptr %5, align 4, !dbg !184
  %26 = sext i32 %25 to i64, !dbg !182
  %27 = getelementptr inbounds [41 x i32], ptr %24, i64 0, i64 %26, !dbg !182
  store i32 %20, ptr %27, align 4, !dbg !185
  br label %28, !dbg !186

28:                                               ; preds = %13
  %29 = load i32, ptr %5, align 4, !dbg !187
  %30 = add nsw i32 %29, 1, !dbg !187
  store i32 %30, ptr %5, align 4, !dbg !187
  br label %10, !dbg !188, !llvm.loop !189

31:                                               ; preds = %10
  br label %32, !dbg !190

32:                                               ; preds = %31
  %33 = load i32, ptr %4, align 4, !dbg !192
  %34 = add nsw i32 %33, 1, !dbg !192
  store i32 %34, ptr %4, align 4, !dbg !192
  br label %6, !dbg !193, !llvm.loop !194

35:                                               ; preds = %6
  ret void, !dbg !196
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Innerproduct(ptr noundef %0, ptr noundef %1, ptr noundef %2, i32 noundef %3, i32 noundef %4) #0 !dbg !197 {
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca ptr, align 8
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  store ptr %0, ptr %6, align 8
    #dbg_declare(ptr %6, !201, !DIExpression(), !202)
  store ptr %1, ptr %7, align 8
    #dbg_declare(ptr %7, !203, !DIExpression(), !204)
  store ptr %2, ptr %8, align 8
    #dbg_declare(ptr %8, !205, !DIExpression(), !206)
  store i32 %3, ptr %9, align 4
    #dbg_declare(ptr %9, !207, !DIExpression(), !208)
  store i32 %4, ptr %10, align 4
    #dbg_declare(ptr %10, !209, !DIExpression(), !210)
    #dbg_declare(ptr %11, !211, !DIExpression(), !212)
  %12 = load ptr, ptr %6, align 8, !dbg !213
  store i32 0, ptr %12, align 4, !dbg !214
  store i32 1, ptr %11, align 4, !dbg !215
  br label %13, !dbg !217

13:                                               ; preds = %38, %5
  %14 = load i32, ptr %11, align 4, !dbg !218
  %15 = icmp sle i32 %14, 40, !dbg !220
  br i1 %15, label %16, label %41, !dbg !221

16:                                               ; preds = %13
  %17 = load ptr, ptr %6, align 8, !dbg !222
  %18 = load i32, ptr %17, align 4, !dbg !223
  %19 = load ptr, ptr %7, align 8, !dbg !224
  %20 = load i32, ptr %9, align 4, !dbg !225
  %21 = sext i32 %20 to i64, !dbg !224
  %22 = getelementptr inbounds [41 x i32], ptr %19, i64 %21, !dbg !224
  %23 = load i32, ptr %11, align 4, !dbg !226
  %24 = sext i32 %23 to i64, !dbg !224
  %25 = getelementptr inbounds [41 x i32], ptr %22, i64 0, i64 %24, !dbg !224
  %26 = load i32, ptr %25, align 4, !dbg !224
  %27 = load ptr, ptr %8, align 8, !dbg !227
  %28 = load i32, ptr %11, align 4, !dbg !228
  %29 = sext i32 %28 to i64, !dbg !227
  %30 = getelementptr inbounds [41 x i32], ptr %27, i64 %29, !dbg !227
  %31 = load i32, ptr %10, align 4, !dbg !229
  %32 = sext i32 %31 to i64, !dbg !227
  %33 = getelementptr inbounds [41 x i32], ptr %30, i64 0, i64 %32, !dbg !227
  %34 = load i32, ptr %33, align 4, !dbg !227
  %35 = mul nsw i32 %26, %34, !dbg !230
  %36 = add nsw i32 %18, %35, !dbg !231
  %37 = load ptr, ptr %6, align 8, !dbg !232
  store i32 %36, ptr %37, align 4, !dbg !233
  br label %38, !dbg !234

38:                                               ; preds = %16
  %39 = load i32, ptr %11, align 4, !dbg !235
  %40 = add nsw i32 %39, 1, !dbg !235
  store i32 %40, ptr %11, align 4, !dbg !235
  br label %13, !dbg !236, !llvm.loop !237

41:                                               ; preds = %13
  ret void, !dbg !239
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Intmm(i32 noundef %0) #0 !dbg !240 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !243, !DIExpression(), !244)
    #dbg_declare(ptr %3, !245, !DIExpression(), !246)
    #dbg_declare(ptr %4, !247, !DIExpression(), !248)
  call void @Initrand(), !dbg !249
  call void @Initmatrix(ptr noundef @ima), !dbg !250
  call void @Initmatrix(ptr noundef @imb), !dbg !251
  store i32 1, ptr %3, align 4, !dbg !252
  br label %5, !dbg !254

5:                                                ; preds = %25, %1
  %6 = load i32, ptr %3, align 4, !dbg !255
  %7 = icmp sle i32 %6, 40, !dbg !257
  br i1 %7, label %8, label %28, !dbg !258

8:                                                ; preds = %5
  store i32 1, ptr %4, align 4, !dbg !259
  br label %9, !dbg !261

9:                                                ; preds = %21, %8
  %10 = load i32, ptr %4, align 4, !dbg !262
  %11 = icmp sle i32 %10, 40, !dbg !264
  br i1 %11, label %12, label %24, !dbg !265

12:                                               ; preds = %9
  %13 = load i32, ptr %3, align 4, !dbg !266
  %14 = sext i32 %13 to i64, !dbg !267
  %15 = getelementptr inbounds [41 x [41 x i32]], ptr @imr, i64 0, i64 %14, !dbg !267
  %16 = load i32, ptr %4, align 4, !dbg !268
  %17 = sext i32 %16 to i64, !dbg !267
  %18 = getelementptr inbounds [41 x i32], ptr %15, i64 0, i64 %17, !dbg !267
  %19 = load i32, ptr %3, align 4, !dbg !269
  %20 = load i32, ptr %4, align 4, !dbg !270
  call void @Innerproduct(ptr noundef %18, ptr noundef @ima, ptr noundef @imb, i32 noundef %19, i32 noundef %20), !dbg !271
  br label %21, !dbg !271

21:                                               ; preds = %12
  %22 = load i32, ptr %4, align 4, !dbg !272
  %23 = add nsw i32 %22, 1, !dbg !272
  store i32 %23, ptr %4, align 4, !dbg !272
  br label %9, !dbg !273, !llvm.loop !274

24:                                               ; preds = %9
  br label %25, !dbg !275

25:                                               ; preds = %24
  %26 = load i32, ptr %3, align 4, !dbg !276
  %27 = add nsw i32 %26, 1, !dbg !276
  store i32 %27, ptr %3, align 4, !dbg !276
  br label %5, !dbg !277, !llvm.loop !278

28:                                               ; preds = %5
  %29 = load i32, ptr %2, align 4, !dbg !280
  %30 = add nsw i32 %29, 1, !dbg !281
  %31 = sext i32 %30 to i64, !dbg !282
  %32 = getelementptr inbounds [41 x [41 x i32]], ptr @imr, i64 0, i64 %31, !dbg !282
  %33 = load i32, ptr %2, align 4, !dbg !283
  %34 = add nsw i32 %33, 1, !dbg !284
  %35 = sext i32 %34 to i64, !dbg !282
  %36 = getelementptr inbounds [41 x i32], ptr %32, i64 0, i64 %35, !dbg !282
  %37 = load i32, ptr %36, align 4, !dbg !282
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %37), !dbg !285
  ret void, !dbg !286
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !287 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !288, !DIExpression(), !289)
  store i32 0, ptr %2, align 4, !dbg !290
  br label %3, !dbg !292

3:                                                ; preds = %8, %0
  %4 = load i32, ptr %2, align 4, !dbg !293
  %5 = icmp slt i32 %4, 10, !dbg !295
  br i1 %5, label %6, label %11, !dbg !296

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !297
  call void @Intmm(i32 noundef %7), !dbg !298
  br label %8, !dbg !298

8:                                                ; preds = %6
  %9 = load i32, ptr %2, align 4, !dbg !299
  %10 = add nsw i32 %9, 1, !dbg !299
  store i32 %10, ptr %2, align 4, !dbg !299
  br label %3, !dbg !300, !llvm.loop !301

11:                                               ; preds = %3
  ret i32 0, !dbg !303
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!122, !123, !124, !125, !126, !127}
!llvm.ident = !{!128}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "seed", scope: !2, file: !3, line: 84, type: !121, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/IntMM.c", directory: ".", checksumkind: CSK_MD5, checksum: "583fe5ce651de3fd4756d0a6d64f3be7")
!4 = !{!5}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{!7, !13, !16, !18, !0, !20, !25, !28, !36, !39, !48, !50, !52, !57, !59, !61, !64, !66, !68, !70, !75, !77, !82, !86, !88, !90, !95, !97, !99, !101, !110, !112, !117, !119}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 151, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 32, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 4)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(name: "value", scope: !2, file: !3, line: 81, type: !15, isLocal: false, isDefinition: true)
!15 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(name: "fixed", scope: !2, file: !3, line: 81, type: !15, isLocal: false, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(name: "floated", scope: !2, file: !3, line: 81, type: !15, isLocal: false, isDefinition: true)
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
!38 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 128, elements: !11)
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
!63 = !DICompositeType(tag: DW_TAG_array_type, baseType: !15, size: 53792, elements: !55)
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
!106 = !DIDerivedType(tag: DW_TAG_member, name: "rp", scope: !104, file: !3, line: 75, baseType: !15, size: 32)
!107 = !DIDerivedType(tag: DW_TAG_member, name: "ip", scope: !104, file: !3, line: 75, baseType: !15, size: 32, offset: 32)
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
!118 = distinct !DIGlobalVariable(name: "zr", scope: !2, file: !3, line: 113, type: !15, isLocal: false, isDefinition: true)
!119 = !DIGlobalVariableExpression(var: !120, expr: !DIExpression())
!120 = distinct !DIGlobalVariable(name: "zi", scope: !2, file: !3, line: 113, type: !15, isLocal: false, isDefinition: true)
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
!135 = !DISubroutineType(types: !4)
!136 = !DILocation(line: 120, column: 13, scope: !134)
!137 = !DILocation(line: 120, column: 18, scope: !134)
!138 = !DILocation(line: 120, column: 26, scope: !134)
!139 = !DILocation(line: 120, column: 36, scope: !134)
!140 = !DILocation(line: 120, column: 10, scope: !134)
!141 = !DILocation(line: 121, column: 18, scope: !134)
!142 = !DILocation(line: 121, column: 13, scope: !134)
!143 = !DILocation(line: 121, column: 5, scope: !134)
!144 = distinct !DISubprogram(name: "Initmatrix", scope: !3, file: !3, line: 127, type: !145, scopeLine: 127, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !150)
!145 = !DISubroutineType(types: !146)
!146 = !{null, !147}
!147 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !148, size: 64)
!148 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 1312, elements: !149)
!149 = !{!56}
!150 = !{}
!151 = !DILocalVariable(name: "m", arg: 1, scope: !144, file: !3, line: 127, type: !147)
!152 = !DILocation(line: 127, column: 22, scope: !144)
!153 = !DILocalVariable(name: "temp", scope: !144, file: !3, line: 128, type: !5)
!154 = !DILocation(line: 128, column: 6, scope: !144)
!155 = !DILocalVariable(name: "i", scope: !144, file: !3, line: 128, type: !5)
!156 = !DILocation(line: 128, column: 12, scope: !144)
!157 = !DILocalVariable(name: "j", scope: !144, file: !3, line: 128, type: !5)
!158 = !DILocation(line: 128, column: 15, scope: !144)
!159 = !DILocation(line: 129, column: 10, scope: !160)
!160 = distinct !DILexicalBlock(scope: !144, file: !3, line: 129, column: 2)
!161 = !DILocation(line: 129, column: 8, scope: !160)
!162 = !DILocation(line: 129, column: 15, scope: !163)
!163 = distinct !DILexicalBlock(scope: !160, file: !3, line: 129, column: 2)
!164 = !DILocation(line: 129, column: 17, scope: !163)
!165 = !DILocation(line: 129, column: 2, scope: !160)
!166 = !DILocation(line: 130, column: 14, scope: !167)
!167 = distinct !DILexicalBlock(scope: !163, file: !3, line: 130, column: 6)
!168 = !DILocation(line: 130, column: 12, scope: !167)
!169 = !DILocation(line: 130, column: 19, scope: !170)
!170 = distinct !DILexicalBlock(scope: !167, file: !3, line: 130, column: 6)
!171 = !DILocation(line: 130, column: 21, scope: !170)
!172 = !DILocation(line: 130, column: 6, scope: !167)
!173 = !DILocation(line: 131, column: 13, scope: !174)
!174 = distinct !DILexicalBlock(scope: !170, file: !3, line: 130, column: 39)
!175 = !DILocation(line: 131, column: 11, scope: !174)
!176 = !DILocation(line: 132, column: 13, scope: !174)
!177 = !DILocation(line: 132, column: 21, scope: !174)
!178 = !DILocation(line: 132, column: 25, scope: !174)
!179 = !DILocation(line: 132, column: 30, scope: !174)
!180 = !DILocation(line: 132, column: 18, scope: !174)
!181 = !DILocation(line: 132, column: 35, scope: !174)
!182 = !DILocation(line: 132, column: 3, scope: !174)
!183 = !DILocation(line: 132, column: 5, scope: !174)
!184 = !DILocation(line: 132, column: 8, scope: !174)
!185 = !DILocation(line: 132, column: 11, scope: !174)
!186 = !DILocation(line: 133, column: 2, scope: !174)
!187 = !DILocation(line: 130, column: 34, scope: !170)
!188 = !DILocation(line: 130, column: 6, scope: !170)
!189 = distinct !{!189, !172, !190, !191}
!190 = !DILocation(line: 133, column: 2, scope: !167)
!191 = !{!"llvm.loop.mustprogress"}
!192 = !DILocation(line: 129, column: 30, scope: !163)
!193 = !DILocation(line: 129, column: 2, scope: !163)
!194 = distinct !{!194, !165, !195, !191}
!195 = !DILocation(line: 133, column: 2, scope: !160)
!196 = !DILocation(line: 134, column: 1, scope: !144)
!197 = distinct !DISubprogram(name: "Innerproduct", scope: !3, file: !3, line: 136, type: !198, scopeLine: 136, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !150)
!198 = !DISubroutineType(types: !199)
!199 = !{null, !200, !147, !147, !5, !5}
!200 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !5, size: 64)
!201 = !DILocalVariable(name: "result", arg: 1, scope: !197, file: !3, line: 136, type: !200)
!202 = !DILocation(line: 136, column: 25, scope: !197)
!203 = !DILocalVariable(name: "a", arg: 2, scope: !197, file: !3, line: 136, type: !147)
!204 = !DILocation(line: 136, column: 37, scope: !197)
!205 = !DILocalVariable(name: "b", arg: 3, scope: !197, file: !3, line: 136, type: !147)
!206 = !DILocation(line: 136, column: 66, scope: !197)
!207 = !DILocalVariable(name: "row", arg: 4, scope: !197, file: !3, line: 136, type: !5)
!208 = !DILocation(line: 136, column: 95, scope: !197)
!209 = !DILocalVariable(name: "column", arg: 5, scope: !197, file: !3, line: 136, type: !5)
!210 = !DILocation(line: 136, column: 104, scope: !197)
!211 = !DILocalVariable(name: "i", scope: !197, file: !3, line: 138, type: !5)
!212 = !DILocation(line: 138, column: 6, scope: !197)
!213 = !DILocation(line: 139, column: 3, scope: !197)
!214 = !DILocation(line: 139, column: 10, scope: !197)
!215 = !DILocation(line: 140, column: 8, scope: !216)
!216 = distinct !DILexicalBlock(scope: !197, file: !3, line: 140, column: 2)
!217 = !DILocation(line: 140, column: 6, scope: !216)
!218 = !DILocation(line: 140, column: 13, scope: !219)
!219 = distinct !DILexicalBlock(scope: !216, file: !3, line: 140, column: 2)
!220 = !DILocation(line: 140, column: 15, scope: !219)
!221 = !DILocation(line: 140, column: 2, scope: !216)
!222 = !DILocation(line: 140, column: 43, scope: !219)
!223 = !DILocation(line: 140, column: 42, scope: !219)
!224 = !DILocation(line: 140, column: 50, scope: !219)
!225 = !DILocation(line: 140, column: 52, scope: !219)
!226 = !DILocation(line: 140, column: 57, scope: !219)
!227 = !DILocation(line: 140, column: 60, scope: !219)
!228 = !DILocation(line: 140, column: 62, scope: !219)
!229 = !DILocation(line: 140, column: 65, scope: !219)
!230 = !DILocation(line: 140, column: 59, scope: !219)
!231 = !DILocation(line: 140, column: 49, scope: !219)
!232 = !DILocation(line: 140, column: 33, scope: !219)
!233 = !DILocation(line: 140, column: 40, scope: !219)
!234 = !DILocation(line: 140, column: 32, scope: !219)
!235 = !DILocation(line: 140, column: 28, scope: !219)
!236 = !DILocation(line: 140, column: 2, scope: !219)
!237 = distinct !{!237, !221, !238, !191}
!238 = !DILocation(line: 140, column: 71, scope: !216)
!239 = !DILocation(line: 141, column: 1, scope: !197)
!240 = distinct !DISubprogram(name: "Intmm", scope: !3, file: !3, line: 143, type: !241, scopeLine: 143, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !150)
!241 = !DISubroutineType(types: !242)
!242 = !{null, !5}
!243 = !DILocalVariable(name: "run", arg: 1, scope: !240, file: !3, line: 143, type: !5)
!244 = !DILocation(line: 143, column: 17, scope: !240)
!245 = !DILocalVariable(name: "i", scope: !240, file: !3, line: 144, type: !5)
!246 = !DILocation(line: 144, column: 9, scope: !240)
!247 = !DILocalVariable(name: "j", scope: !240, file: !3, line: 144, type: !5)
!248 = !DILocation(line: 144, column: 12, scope: !240)
!249 = !DILocation(line: 145, column: 5, scope: !240)
!250 = !DILocation(line: 146, column: 5, scope: !240)
!251 = !DILocation(line: 147, column: 5, scope: !240)
!252 = !DILocation(line: 148, column: 13, scope: !253)
!253 = distinct !DILexicalBlock(scope: !240, file: !3, line: 148, column: 5)
!254 = !DILocation(line: 148, column: 11, scope: !253)
!255 = !DILocation(line: 148, column: 18, scope: !256)
!256 = distinct !DILexicalBlock(scope: !253, file: !3, line: 148, column: 5)
!257 = !DILocation(line: 148, column: 20, scope: !256)
!258 = !DILocation(line: 148, column: 5, scope: !253)
!259 = !DILocation(line: 149, column: 11, scope: !260)
!260 = distinct !DILexicalBlock(scope: !256, file: !3, line: 149, column: 3)
!261 = !DILocation(line: 149, column: 9, scope: !260)
!262 = !DILocation(line: 149, column: 16, scope: !263)
!263 = distinct !DILexicalBlock(scope: !260, file: !3, line: 149, column: 3)
!264 = !DILocation(line: 149, column: 18, scope: !263)
!265 = !DILocation(line: 149, column: 3, scope: !260)
!266 = !DILocation(line: 150, column: 22, scope: !263)
!267 = !DILocation(line: 150, column: 18, scope: !263)
!268 = !DILocation(line: 150, column: 25, scope: !263)
!269 = !DILocation(line: 150, column: 36, scope: !263)
!270 = !DILocation(line: 150, column: 38, scope: !263)
!271 = !DILocation(line: 150, column: 4, scope: !263)
!272 = !DILocation(line: 149, column: 31, scope: !263)
!273 = !DILocation(line: 149, column: 3, scope: !263)
!274 = distinct !{!274, !265, !275, !191}
!275 = !DILocation(line: 150, column: 39, scope: !260)
!276 = !DILocation(line: 148, column: 33, scope: !256)
!277 = !DILocation(line: 148, column: 5, scope: !256)
!278 = distinct !{!278, !258, !279, !191}
!279 = !DILocation(line: 150, column: 39, scope: !253)
!280 = !DILocation(line: 151, column: 21, scope: !240)
!281 = !DILocation(line: 151, column: 25, scope: !240)
!282 = !DILocation(line: 151, column: 17, scope: !240)
!283 = !DILocation(line: 151, column: 30, scope: !240)
!284 = !DILocation(line: 151, column: 34, scope: !240)
!285 = !DILocation(line: 151, column: 2, scope: !240)
!286 = !DILocation(line: 152, column: 1, scope: !240)
!287 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 154, type: !135, scopeLine: 155, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !150)
!288 = !DILocalVariable(name: "i", scope: !287, file: !3, line: 156, type: !5)
!289 = !DILocation(line: 156, column: 6, scope: !287)
!290 = !DILocation(line: 157, column: 9, scope: !291)
!291 = distinct !DILexicalBlock(scope: !287, file: !3, line: 157, column: 2)
!292 = !DILocation(line: 157, column: 7, scope: !291)
!293 = !DILocation(line: 157, column: 14, scope: !294)
!294 = distinct !DILexicalBlock(scope: !291, file: !3, line: 157, column: 2)
!295 = !DILocation(line: 157, column: 16, scope: !294)
!296 = !DILocation(line: 157, column: 2, scope: !291)
!297 = !DILocation(line: 157, column: 33, scope: !294)
!298 = !DILocation(line: 157, column: 27, scope: !294)
!299 = !DILocation(line: 157, column: 23, scope: !294)
!300 = !DILocation(line: 157, column: 2, scope: !294)
!301 = distinct !{!301, !296, !302, !191}
!302 = !DILocation(line: 157, column: 34, scope: !291)
!303 = !DILocation(line: 158, column: 2, scope: !287)
