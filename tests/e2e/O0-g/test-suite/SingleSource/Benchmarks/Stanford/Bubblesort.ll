; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Bubblesort.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Bubblesort.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Bubblesort.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.element = type { i32, i32 }
%struct.complex = type { float, float }

@seed = dso_local global i64 0, align 8, !dbg !0
@biggest = dso_local global i32 0, align 4, !dbg !98
@littlest = dso_local global i32 0, align 4, !dbg !100
@sortlist = dso_local global [5001 x i32] zeroinitializer, align 16, !dbg !93
@top = dso_local global i32 0, align 4, !dbg !102
@.str = private unnamed_addr constant [19 x i8] c"Error3 in Bubble.\0A\00", align 1, !dbg !7
@.str.1 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !13
@value = dso_local global float 0.000000e+00, align 4, !dbg !18
@fixed = dso_local global float 0.000000e+00, align 4, !dbg !21
@floated = dso_local global float 0.000000e+00, align 4, !dbg !23
@permarray = dso_local global [11 x i32] zeroinitializer, align 16, !dbg !25
@pctr = dso_local global i32 0, align 4, !dbg !30
@tree = dso_local global ptr null, align 8, !dbg !33
@stack = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !41
@cellspace = dso_local global [19 x %struct.element] zeroinitializer, align 16, !dbg !44
@freelist = dso_local global i32 0, align 4, !dbg !51
@movesdone = dso_local global i32 0, align 4, !dbg !53
@ima = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !55
@imb = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !60
@imr = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !62
@rma = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !64
@rmb = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !67
@rmr = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !69
@piececount = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !71
@class = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !73
@piecemax = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !78
@puzzl = dso_local global [512 x i32] zeroinitializer, align 16, !dbg !80
@p = dso_local global [13 x [512 x i32]] zeroinitializer, align 16, !dbg !85
@n = dso_local global i32 0, align 4, !dbg !89
@kount = dso_local global i32 0, align 4, !dbg !91
@z = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !104
@w = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !113
@e = dso_local global [130 x %struct.complex] zeroinitializer, align 16, !dbg !115
@zr = dso_local global float 0.000000e+00, align 4, !dbg !120
@zi = dso_local global float 0.000000e+00, align 4, !dbg !122

; Function Attrs: noinline nounwind uwtable
define dso_local void @Initrand() #0 !dbg !132 {
  store i64 74755, ptr @seed, align 8, !dbg !135
  ret void, !dbg !136
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Rand() #0 !dbg !137 {
  %1 = load i64, ptr @seed, align 8, !dbg !139
  %2 = mul nsw i64 %1, 1309, !dbg !140
  %3 = add nsw i64 %2, 13849, !dbg !141
  %4 = and i64 %3, 65535, !dbg !142
  store i64 %4, ptr @seed, align 8, !dbg !143
  %5 = load i64, ptr @seed, align 8, !dbg !144
  %6 = trunc i64 %5 to i32, !dbg !145
  ret i32 %6, !dbg !146
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @bInitarr() #0 !dbg !147 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
    #dbg_declare(ptr %1, !149, !DIExpression(), !150)
    #dbg_declare(ptr %2, !151, !DIExpression(), !152)
  call void @Initrand(), !dbg !153
  store i32 0, ptr @biggest, align 4, !dbg !154
  store i32 0, ptr @littlest, align 4, !dbg !155
  store i32 1, ptr %1, align 4, !dbg !156
  br label %3, !dbg !158

3:                                                ; preds = %44, %0
  %4 = load i32, ptr %1, align 4, !dbg !159
  %5 = icmp sle i32 %4, 500, !dbg !161
  br i1 %5, label %6, label %47, !dbg !162

6:                                                ; preds = %3
  %7 = call i32 @Rand(), !dbg !163
  %8 = sext i32 %7 to i64, !dbg !163
  store i64 %8, ptr %2, align 8, !dbg !165
  %9 = load i64, ptr %2, align 8, !dbg !166
  %10 = load i64, ptr %2, align 8, !dbg !167
  %11 = sdiv i64 %10, 100000, !dbg !168
  %12 = mul nsw i64 %11, 100000, !dbg !169
  %13 = sub nsw i64 %9, %12, !dbg !170
  %14 = sub nsw i64 %13, 50000, !dbg !171
  %15 = trunc i64 %14 to i32, !dbg !172
  %16 = load i32, ptr %1, align 4, !dbg !173
  %17 = sext i32 %16 to i64, !dbg !174
  %18 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %17, !dbg !174
  store i32 %15, ptr %18, align 4, !dbg !175
  %19 = load i32, ptr %1, align 4, !dbg !176
  %20 = sext i32 %19 to i64, !dbg !178
  %21 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %20, !dbg !178
  %22 = load i32, ptr %21, align 4, !dbg !178
  %23 = load i32, ptr @biggest, align 4, !dbg !179
  %24 = icmp sgt i32 %22, %23, !dbg !180
  br i1 %24, label %25, label %30, !dbg !180

25:                                               ; preds = %6
  %26 = load i32, ptr %1, align 4, !dbg !181
  %27 = sext i32 %26 to i64, !dbg !182
  %28 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %27, !dbg !182
  %29 = load i32, ptr %28, align 4, !dbg !182
  store i32 %29, ptr @biggest, align 4, !dbg !183
  br label %43, !dbg !184

30:                                               ; preds = %6
  %31 = load i32, ptr %1, align 4, !dbg !185
  %32 = sext i32 %31 to i64, !dbg !187
  %33 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %32, !dbg !187
  %34 = load i32, ptr %33, align 4, !dbg !187
  %35 = load i32, ptr @littlest, align 4, !dbg !188
  %36 = icmp slt i32 %34, %35, !dbg !189
  br i1 %36, label %37, label %42, !dbg !189

37:                                               ; preds = %30
  %38 = load i32, ptr %1, align 4, !dbg !190
  %39 = sext i32 %38 to i64, !dbg !191
  %40 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %39, !dbg !191
  %41 = load i32, ptr %40, align 4, !dbg !191
  store i32 %41, ptr @littlest, align 4, !dbg !192
  br label %42, !dbg !193

42:                                               ; preds = %37, %30
  br label %43

43:                                               ; preds = %42, %25
  br label %44, !dbg !194

44:                                               ; preds = %43
  %45 = load i32, ptr %1, align 4, !dbg !195
  %46 = add nsw i32 %45, 1, !dbg !195
  store i32 %46, ptr %1, align 4, !dbg !195
  br label %3, !dbg !196, !llvm.loop !197

47:                                               ; preds = %3
  ret void, !dbg !200
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Bubble(i32 noundef %0) #0 !dbg !201 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !204, !DIExpression(), !205)
    #dbg_declare(ptr %3, !206, !DIExpression(), !207)
    #dbg_declare(ptr %4, !208, !DIExpression(), !209)
  call void @bInitarr(), !dbg !210
  store i32 500, ptr @top, align 4, !dbg !211
  br label %5, !dbg !212

5:                                                ; preds = %45, %1
  %6 = load i32, ptr @top, align 4, !dbg !213
  %7 = icmp sgt i32 %6, 1, !dbg !214
  br i1 %7, label %8, label %48, !dbg !212

8:                                                ; preds = %5
  store i32 1, ptr %3, align 4, !dbg !215
  br label %9, !dbg !217

9:                                                ; preds = %42, %8
  %10 = load i32, ptr %3, align 4, !dbg !218
  %11 = load i32, ptr @top, align 4, !dbg !219
  %12 = icmp slt i32 %10, %11, !dbg !220
  br i1 %12, label %13, label %45, !dbg !217

13:                                               ; preds = %9
  %14 = load i32, ptr %3, align 4, !dbg !221
  %15 = sext i32 %14 to i64, !dbg !224
  %16 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %15, !dbg !224
  %17 = load i32, ptr %16, align 4, !dbg !224
  %18 = load i32, ptr %3, align 4, !dbg !225
  %19 = add nsw i32 %18, 1, !dbg !226
  %20 = sext i32 %19 to i64, !dbg !227
  %21 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %20, !dbg !227
  %22 = load i32, ptr %21, align 4, !dbg !227
  %23 = icmp sgt i32 %17, %22, !dbg !228
  br i1 %23, label %24, label %42, !dbg !228

24:                                               ; preds = %13
  %25 = load i32, ptr %3, align 4, !dbg !229
  %26 = sext i32 %25 to i64, !dbg !231
  %27 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %26, !dbg !231
  %28 = load i32, ptr %27, align 4, !dbg !231
  store i32 %28, ptr %4, align 4, !dbg !232
  %29 = load i32, ptr %3, align 4, !dbg !233
  %30 = add nsw i32 %29, 1, !dbg !234
  %31 = sext i32 %30 to i64, !dbg !235
  %32 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %31, !dbg !235
  %33 = load i32, ptr %32, align 4, !dbg !235
  %34 = load i32, ptr %3, align 4, !dbg !236
  %35 = sext i32 %34 to i64, !dbg !237
  %36 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %35, !dbg !237
  store i32 %33, ptr %36, align 4, !dbg !238
  %37 = load i32, ptr %4, align 4, !dbg !239
  %38 = load i32, ptr %3, align 4, !dbg !240
  %39 = add nsw i32 %38, 1, !dbg !241
  %40 = sext i32 %39 to i64, !dbg !242
  %41 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %40, !dbg !242
  store i32 %37, ptr %41, align 4, !dbg !243
  br label %42, !dbg !244

42:                                               ; preds = %24, %13
  %43 = load i32, ptr %3, align 4, !dbg !245
  %44 = add nsw i32 %43, 1, !dbg !246
  store i32 %44, ptr %3, align 4, !dbg !247
  br label %9, !dbg !217, !llvm.loop !248

45:                                               ; preds = %9
  %46 = load i32, ptr @top, align 4, !dbg !250
  %47 = sub nsw i32 %46, 1, !dbg !251
  store i32 %47, ptr @top, align 4, !dbg !252
  br label %5, !dbg !212, !llvm.loop !253

48:                                               ; preds = %5
  %49 = load i32, ptr getelementptr inbounds nuw (i8, ptr @sortlist, i64 4), align 4, !dbg !255
  %50 = load i32, ptr @littlest, align 4, !dbg !257
  %51 = icmp ne i32 %49, %50, !dbg !258
  br i1 %51, label %56, label %52, !dbg !259

52:                                               ; preds = %48
  %53 = load i32, ptr getelementptr inbounds nuw (i8, ptr @sortlist, i64 2000), align 16, !dbg !260
  %54 = load i32, ptr @biggest, align 4, !dbg !261
  %55 = icmp ne i32 %53, %54, !dbg !262
  br i1 %55, label %56, label %58, !dbg !259

56:                                               ; preds = %52, %48
  %57 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !263
  br label %58, !dbg !263

58:                                               ; preds = %56, %52
  %59 = load i32, ptr %2, align 4, !dbg !264
  %60 = add nsw i32 %59, 1, !dbg !265
  %61 = sext i32 %60 to i64, !dbg !266
  %62 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %61, !dbg !266
  %63 = load i32, ptr %62, align 4, !dbg !266
  %64 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %63), !dbg !267
  ret void, !dbg !268
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !269 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !270, !DIExpression(), !271)
  store i32 0, ptr %2, align 4, !dbg !272
  br label %3, !dbg !274

3:                                                ; preds = %8, %0
  %4 = load i32, ptr %2, align 4, !dbg !275
  %5 = icmp slt i32 %4, 100, !dbg !277
  br i1 %5, label %6, label %11, !dbg !278

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !279
  call void @Bubble(i32 noundef %7), !dbg !280
  br label %8, !dbg !280

8:                                                ; preds = %6
  %9 = load i32, ptr %2, align 4, !dbg !281
  %10 = add nsw i32 %9, 1, !dbg !281
  store i32 %10, ptr %2, align 4, !dbg !281
  br label %3, !dbg !282, !llvm.loop !283

11:                                               ; preds = %3
  ret i32 0, !dbg !285
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!125, !126, !127, !128, !129, !130}
!llvm.ident = !{!131}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "seed", scope: !2, file: !3, line: 84, type: !124, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Bubblesort.c", directory: ".", checksumkind: CSK_MD5, checksum: "aab3e02f3686e62322493fe370f9032c")
!4 = !{!5}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{!7, !13, !18, !21, !23, !0, !25, !30, !33, !41, !44, !51, !53, !55, !60, !62, !64, !67, !69, !71, !73, !78, !80, !85, !89, !91, !93, !98, !100, !102, !104, !113, !115, !120, !122}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 162, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 152, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 19)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 163, type: !15, isLocal: true, isDefinition: true)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 32, elements: !16)
!16 = !{!17}
!17 = !DISubrange(count: 4)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(name: "value", scope: !2, file: !3, line: 81, type: !20, isLocal: false, isDefinition: true)
!20 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(name: "fixed", scope: !2, file: !3, line: 81, type: !20, isLocal: false, isDefinition: true)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(name: "floated", scope: !2, file: !3, line: 81, type: !20, isLocal: false, isDefinition: true)
!25 = !DIGlobalVariableExpression(var: !26, expr: !DIExpression())
!26 = distinct !DIGlobalVariable(name: "permarray", scope: !2, file: !3, line: 87, type: !27, isLocal: false, isDefinition: true)
!27 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 352, elements: !28)
!28 = !{!29}
!29 = !DISubrange(count: 11)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(name: "pctr", scope: !2, file: !3, line: 89, type: !32, isLocal: false, isDefinition: true)
!32 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(name: "tree", scope: !2, file: !3, line: 92, type: !35, isLocal: false, isDefinition: true)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !36, size: 64)
!36 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "node", file: !3, line: 45, size: 192, elements: !37)
!37 = !{!38, !39, !40}
!38 = !DIDerivedType(tag: DW_TAG_member, name: "left", scope: !36, file: !3, line: 46, baseType: !35, size: 64)
!39 = !DIDerivedType(tag: DW_TAG_member, name: "right", scope: !36, file: !3, line: 46, baseType: !35, size: 64, offset: 64)
!40 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !36, file: !3, line: 47, baseType: !5, size: 32, offset: 128)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(name: "stack", scope: !2, file: !3, line: 95, type: !43, isLocal: false, isDefinition: true)
!43 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 128, elements: !16)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(name: "cellspace", scope: !2, file: !3, line: 96, type: !46, isLocal: false, isDefinition: true)
!46 = !DICompositeType(tag: DW_TAG_array_type, baseType: !47, size: 1216, elements: !11)
!47 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "element", file: !3, line: 54, size: 64, elements: !48)
!48 = !{!49, !50}
!49 = !DIDerivedType(tag: DW_TAG_member, name: "discsize", scope: !47, file: !3, line: 55, baseType: !5, size: 32)
!50 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !47, file: !3, line: 56, baseType: !5, size: 32, offset: 32)
!51 = !DIGlobalVariableExpression(var: !52, expr: !DIExpression())
!52 = distinct !DIGlobalVariable(name: "freelist", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(name: "movesdone", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!55 = !DIGlobalVariableExpression(var: !56, expr: !DIExpression())
!56 = distinct !DIGlobalVariable(name: "ima", scope: !2, file: !3, line: 101, type: !57, isLocal: false, isDefinition: true)
!57 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 53792, elements: !58)
!58 = !{!59, !59}
!59 = !DISubrange(count: 41)
!60 = !DIGlobalVariableExpression(var: !61, expr: !DIExpression())
!61 = distinct !DIGlobalVariable(name: "imb", scope: !2, file: !3, line: 101, type: !57, isLocal: false, isDefinition: true)
!62 = !DIGlobalVariableExpression(var: !63, expr: !DIExpression())
!63 = distinct !DIGlobalVariable(name: "imr", scope: !2, file: !3, line: 101, type: !57, isLocal: false, isDefinition: true)
!64 = !DIGlobalVariableExpression(var: !65, expr: !DIExpression())
!65 = distinct !DIGlobalVariable(name: "rma", scope: !2, file: !3, line: 102, type: !66, isLocal: false, isDefinition: true)
!66 = !DICompositeType(tag: DW_TAG_array_type, baseType: !20, size: 53792, elements: !58)
!67 = !DIGlobalVariableExpression(var: !68, expr: !DIExpression())
!68 = distinct !DIGlobalVariable(name: "rmb", scope: !2, file: !3, line: 102, type: !66, isLocal: false, isDefinition: true)
!69 = !DIGlobalVariableExpression(var: !70, expr: !DIExpression())
!70 = distinct !DIGlobalVariable(name: "rmr", scope: !2, file: !3, line: 102, type: !66, isLocal: false, isDefinition: true)
!71 = !DIGlobalVariableExpression(var: !72, expr: !DIExpression())
!72 = distinct !DIGlobalVariable(name: "piececount", scope: !2, file: !3, line: 105, type: !43, isLocal: false, isDefinition: true)
!73 = !DIGlobalVariableExpression(var: !74, expr: !DIExpression())
!74 = distinct !DIGlobalVariable(name: "class", scope: !2, file: !3, line: 105, type: !75, isLocal: false, isDefinition: true)
!75 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 416, elements: !76)
!76 = !{!77}
!77 = !DISubrange(count: 13)
!78 = !DIGlobalVariableExpression(var: !79, expr: !DIExpression())
!79 = distinct !DIGlobalVariable(name: "piecemax", scope: !2, file: !3, line: 105, type: !75, isLocal: false, isDefinition: true)
!80 = !DIGlobalVariableExpression(var: !81, expr: !DIExpression())
!81 = distinct !DIGlobalVariable(name: "puzzl", scope: !2, file: !3, line: 106, type: !82, isLocal: false, isDefinition: true)
!82 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 16384, elements: !83)
!83 = !{!84}
!84 = !DISubrange(count: 512)
!85 = !DIGlobalVariableExpression(var: !86, expr: !DIExpression())
!86 = distinct !DIGlobalVariable(name: "p", scope: !2, file: !3, line: 106, type: !87, isLocal: false, isDefinition: true)
!87 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 212992, elements: !88)
!88 = !{!77, !84}
!89 = !DIGlobalVariableExpression(var: !90, expr: !DIExpression())
!90 = distinct !DIGlobalVariable(name: "n", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!91 = !DIGlobalVariableExpression(var: !92, expr: !DIExpression())
!92 = distinct !DIGlobalVariable(name: "kount", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!93 = !DIGlobalVariableExpression(var: !94, expr: !DIExpression())
!94 = distinct !DIGlobalVariable(name: "sortlist", scope: !2, file: !3, line: 109, type: !95, isLocal: false, isDefinition: true)
!95 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 160032, elements: !96)
!96 = !{!97}
!97 = !DISubrange(count: 5001)
!98 = !DIGlobalVariableExpression(var: !99, expr: !DIExpression())
!99 = distinct !DIGlobalVariable(name: "biggest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!100 = !DIGlobalVariableExpression(var: !101, expr: !DIExpression())
!101 = distinct !DIGlobalVariable(name: "littlest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!102 = !DIGlobalVariableExpression(var: !103, expr: !DIExpression())
!103 = distinct !DIGlobalVariable(name: "top", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!104 = !DIGlobalVariableExpression(var: !105, expr: !DIExpression())
!105 = distinct !DIGlobalVariable(name: "z", scope: !2, file: !3, line: 112, type: !106, isLocal: false, isDefinition: true)
!106 = !DICompositeType(tag: DW_TAG_array_type, baseType: !107, size: 16448, elements: !111)
!107 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "complex", file: !3, line: 75, size: 64, elements: !108)
!108 = !{!109, !110}
!109 = !DIDerivedType(tag: DW_TAG_member, name: "rp", scope: !107, file: !3, line: 75, baseType: !20, size: 32)
!110 = !DIDerivedType(tag: DW_TAG_member, name: "ip", scope: !107, file: !3, line: 75, baseType: !20, size: 32, offset: 32)
!111 = !{!112}
!112 = !DISubrange(count: 257)
!113 = !DIGlobalVariableExpression(var: !114, expr: !DIExpression())
!114 = distinct !DIGlobalVariable(name: "w", scope: !2, file: !3, line: 112, type: !106, isLocal: false, isDefinition: true)
!115 = !DIGlobalVariableExpression(var: !116, expr: !DIExpression())
!116 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 112, type: !117, isLocal: false, isDefinition: true)
!117 = !DICompositeType(tag: DW_TAG_array_type, baseType: !107, size: 8320, elements: !118)
!118 = !{!119}
!119 = !DISubrange(count: 130)
!120 = !DIGlobalVariableExpression(var: !121, expr: !DIExpression())
!121 = distinct !DIGlobalVariable(name: "zr", scope: !2, file: !3, line: 113, type: !20, isLocal: false, isDefinition: true)
!122 = !DIGlobalVariableExpression(var: !123, expr: !DIExpression())
!123 = distinct !DIGlobalVariable(name: "zi", scope: !2, file: !3, line: 113, type: !20, isLocal: false, isDefinition: true)
!124 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!125 = !{i32 7, !"Dwarf Version", i32 5}
!126 = !{i32 2, !"Debug Info Version", i32 3}
!127 = !{i32 8, !"PIC Level", i32 2}
!128 = !{i32 7, !"PIE Level", i32 2}
!129 = !{i32 7, !"uwtable", i32 2}
!130 = !{i32 7, !"frame-pointer", i32 2}
!131 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!132 = distinct !DISubprogram(name: "Initrand", scope: !3, file: !3, line: 115, type: !133, scopeLine: 115, spFlags: DISPFlagDefinition, unit: !2)
!133 = !DISubroutineType(types: !134)
!134 = !{null}
!135 = !DILocation(line: 116, column: 10, scope: !132)
!136 = !DILocation(line: 117, column: 1, scope: !132)
!137 = distinct !DISubprogram(name: "Rand", scope: !3, file: !3, line: 119, type: !138, scopeLine: 119, spFlags: DISPFlagDefinition, unit: !2)
!138 = !DISubroutineType(types: !4)
!139 = !DILocation(line: 120, column: 13, scope: !137)
!140 = !DILocation(line: 120, column: 18, scope: !137)
!141 = !DILocation(line: 120, column: 26, scope: !137)
!142 = !DILocation(line: 120, column: 36, scope: !137)
!143 = !DILocation(line: 120, column: 10, scope: !137)
!144 = !DILocation(line: 121, column: 18, scope: !137)
!145 = !DILocation(line: 121, column: 13, scope: !137)
!146 = !DILocation(line: 121, column: 5, scope: !137)
!147 = distinct !DISubprogram(name: "bInitarr", scope: !3, file: !3, line: 127, type: !133, scopeLine: 127, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !148)
!148 = !{}
!149 = !DILocalVariable(name: "i", scope: !147, file: !3, line: 128, type: !5)
!150 = !DILocation(line: 128, column: 6, scope: !147)
!151 = !DILocalVariable(name: "temp", scope: !147, file: !3, line: 129, type: !124)
!152 = !DILocation(line: 129, column: 7, scope: !147)
!153 = !DILocation(line: 130, column: 2, scope: !147)
!154 = !DILocation(line: 131, column: 10, scope: !147)
!155 = !DILocation(line: 131, column: 24, scope: !147)
!156 = !DILocation(line: 132, column: 10, scope: !157)
!157 = distinct !DILexicalBlock(scope: !147, file: !3, line: 132, column: 2)
!158 = !DILocation(line: 132, column: 8, scope: !157)
!159 = !DILocation(line: 132, column: 15, scope: !160)
!160 = distinct !DILexicalBlock(scope: !157, file: !3, line: 132, column: 2)
!161 = !DILocation(line: 132, column: 17, scope: !160)
!162 = !DILocation(line: 132, column: 2, scope: !157)
!163 = !DILocation(line: 133, column: 13, scope: !164)
!164 = distinct !DILexicalBlock(scope: !160, file: !3, line: 132, column: 39)
!165 = !DILocation(line: 133, column: 11, scope: !164)
!166 = !DILocation(line: 135, column: 26, scope: !164)
!167 = !DILocation(line: 135, column: 34, scope: !164)
!168 = !DILocation(line: 135, column: 38, scope: !164)
!169 = !DILocation(line: 135, column: 47, scope: !164)
!170 = !DILocation(line: 135, column: 31, scope: !164)
!171 = !DILocation(line: 135, column: 56, scope: !164)
!172 = !DILocation(line: 135, column: 20, scope: !164)
!173 = !DILocation(line: 135, column: 15, scope: !164)
!174 = !DILocation(line: 135, column: 6, scope: !164)
!175 = !DILocation(line: 135, column: 18, scope: !164)
!176 = !DILocation(line: 136, column: 20, scope: !177)
!177 = distinct !DILexicalBlock(scope: !164, file: !3, line: 136, column: 11)
!178 = !DILocation(line: 136, column: 11, scope: !177)
!179 = !DILocation(line: 136, column: 25, scope: !177)
!180 = !DILocation(line: 136, column: 23, scope: !177)
!181 = !DILocation(line: 136, column: 54, scope: !177)
!182 = !DILocation(line: 136, column: 45, scope: !177)
!183 = !DILocation(line: 136, column: 43, scope: !177)
!184 = !DILocation(line: 136, column: 35, scope: !177)
!185 = !DILocation(line: 137, column: 25, scope: !186)
!186 = distinct !DILexicalBlock(scope: !177, file: !3, line: 137, column: 16)
!187 = !DILocation(line: 137, column: 16, scope: !186)
!188 = !DILocation(line: 137, column: 30, scope: !186)
!189 = !DILocation(line: 137, column: 28, scope: !186)
!190 = !DILocation(line: 137, column: 61, scope: !186)
!191 = !DILocation(line: 137, column: 52, scope: !186)
!192 = !DILocation(line: 137, column: 50, scope: !186)
!193 = !DILocation(line: 137, column: 41, scope: !186)
!194 = !DILocation(line: 138, column: 2, scope: !164)
!195 = !DILocation(line: 132, column: 34, scope: !160)
!196 = !DILocation(line: 132, column: 2, scope: !160)
!197 = distinct !{!197, !162, !198, !199}
!198 = !DILocation(line: 138, column: 2, scope: !157)
!199 = !{!"llvm.loop.mustprogress"}
!200 = !DILocation(line: 139, column: 1, scope: !147)
!201 = distinct !DISubprogram(name: "Bubble", scope: !3, file: !3, line: 141, type: !202, scopeLine: 141, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !148)
!202 = !DISubroutineType(types: !203)
!203 = !{null, !5}
!204 = !DILocalVariable(name: "run", arg: 1, scope: !201, file: !3, line: 141, type: !5)
!205 = !DILocation(line: 141, column: 17, scope: !201)
!206 = !DILocalVariable(name: "i", scope: !201, file: !3, line: 142, type: !5)
!207 = !DILocation(line: 142, column: 6, scope: !201)
!208 = !DILocalVariable(name: "j", scope: !201, file: !3, line: 142, type: !5)
!209 = !DILocation(line: 142, column: 9, scope: !201)
!210 = !DILocation(line: 143, column: 2, scope: !201)
!211 = !DILocation(line: 144, column: 5, scope: !201)
!212 = !DILocation(line: 146, column: 2, scope: !201)
!213 = !DILocation(line: 146, column: 10, scope: !201)
!214 = !DILocation(line: 146, column: 13, scope: !201)
!215 = !DILocation(line: 148, column: 4, scope: !216)
!216 = distinct !DILexicalBlock(scope: !201, file: !3, line: 146, column: 18)
!217 = !DILocation(line: 149, column: 3, scope: !216)
!218 = !DILocation(line: 149, column: 11, scope: !216)
!219 = !DILocation(line: 149, column: 13, scope: !216)
!220 = !DILocation(line: 149, column: 12, scope: !216)
!221 = !DILocation(line: 151, column: 18, scope: !222)
!222 = distinct !DILexicalBlock(scope: !223, file: !3, line: 151, column: 9)
!223 = distinct !DILexicalBlock(scope: !216, file: !3, line: 149, column: 19)
!224 = !DILocation(line: 151, column: 9, scope: !222)
!225 = !DILocation(line: 151, column: 32, scope: !222)
!226 = !DILocation(line: 151, column: 33, scope: !222)
!227 = !DILocation(line: 151, column: 23, scope: !222)
!228 = !DILocation(line: 151, column: 21, scope: !222)
!229 = !DILocation(line: 152, column: 18, scope: !230)
!230 = distinct !DILexicalBlock(scope: !222, file: !3, line: 151, column: 39)
!231 = !DILocation(line: 152, column: 9, scope: !230)
!232 = !DILocation(line: 152, column: 7, scope: !230)
!233 = !DILocation(line: 153, column: 28, scope: !230)
!234 = !DILocation(line: 153, column: 29, scope: !230)
!235 = !DILocation(line: 153, column: 19, scope: !230)
!236 = !DILocation(line: 153, column: 14, scope: !230)
!237 = !DILocation(line: 153, column: 5, scope: !230)
!238 = !DILocation(line: 153, column: 17, scope: !230)
!239 = !DILocation(line: 154, column: 21, scope: !230)
!240 = !DILocation(line: 154, column: 14, scope: !230)
!241 = !DILocation(line: 154, column: 15, scope: !230)
!242 = !DILocation(line: 154, column: 5, scope: !230)
!243 = !DILocation(line: 154, column: 19, scope: !230)
!244 = !DILocation(line: 155, column: 4, scope: !230)
!245 = !DILocation(line: 156, column: 6, scope: !223)
!246 = !DILocation(line: 156, column: 7, scope: !223)
!247 = !DILocation(line: 156, column: 5, scope: !223)
!248 = distinct !{!248, !217, !249, !199}
!249 = !DILocation(line: 157, column: 3, scope: !216)
!250 = !DILocation(line: 159, column: 7, scope: !216)
!251 = !DILocation(line: 159, column: 10, scope: !216)
!252 = !DILocation(line: 159, column: 6, scope: !216)
!253 = distinct !{!253, !212, !254, !199}
!254 = !DILocation(line: 160, column: 2, scope: !201)
!255 = !DILocation(line: 161, column: 8, scope: !256)
!256 = distinct !DILexicalBlock(scope: !201, file: !3, line: 161, column: 7)
!257 = !DILocation(line: 161, column: 23, scope: !256)
!258 = !DILocation(line: 161, column: 20, scope: !256)
!259 = !DILocation(line: 161, column: 33, scope: !256)
!260 = !DILocation(line: 161, column: 37, scope: !256)
!261 = !DILocation(line: 161, column: 62, scope: !256)
!262 = !DILocation(line: 161, column: 59, scope: !256)
!263 = !DILocation(line: 162, column: 2, scope: !256)
!264 = !DILocation(line: 163, column: 26, scope: !201)
!265 = !DILocation(line: 163, column: 30, scope: !201)
!266 = !DILocation(line: 163, column: 17, scope: !201)
!267 = !DILocation(line: 163, column: 2, scope: !201)
!268 = !DILocation(line: 164, column: 1, scope: !201)
!269 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 166, type: !138, scopeLine: 167, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !148)
!270 = !DILocalVariable(name: "i", scope: !269, file: !3, line: 168, type: !5)
!271 = !DILocation(line: 168, column: 6, scope: !269)
!272 = !DILocation(line: 169, column: 9, scope: !273)
!273 = distinct !DILexicalBlock(scope: !269, file: !3, line: 169, column: 2)
!274 = !DILocation(line: 169, column: 7, scope: !273)
!275 = !DILocation(line: 169, column: 14, scope: !276)
!276 = distinct !DILexicalBlock(scope: !273, file: !3, line: 169, column: 2)
!277 = !DILocation(line: 169, column: 16, scope: !276)
!278 = !DILocation(line: 169, column: 2, scope: !273)
!279 = !DILocation(line: 169, column: 35, scope: !276)
!280 = !DILocation(line: 169, column: 28, scope: !276)
!281 = !DILocation(line: 169, column: 24, scope: !276)
!282 = !DILocation(line: 169, column: 2, scope: !276)
!283 = distinct !{!283, !278, !284, !199}
!284 = !DILocation(line: 169, column: 36, scope: !273)
!285 = !DILocation(line: 170, column: 2, scope: !269)
