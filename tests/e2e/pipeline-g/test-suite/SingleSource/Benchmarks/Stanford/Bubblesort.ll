; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Bubblesort.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local void @Initrand() #0 !dbg !136 {
  store i64 74755, ptr @seed, align 8, !dbg !139, !tbaa !140
  ret void, !dbg !142
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Rand() #0 !dbg !143 {
  %1 = load i64, ptr @seed, align 8, !dbg !145, !tbaa !140
  %2 = mul nsw i64 %1, 1309, !dbg !146
  %3 = add nsw i64 %2, 13849, !dbg !147
  %4 = and i64 %3, 65535, !dbg !148
  store i64 %4, ptr @seed, align 8, !dbg !149, !tbaa !140
  %5 = load i64, ptr @seed, align 8, !dbg !150, !tbaa !140
  %6 = trunc i64 %5 to i32, !dbg !151
  ret i32 %6, !dbg !152
}

; Function Attrs: nounwind uwtable
define dso_local void @bInitarr() #0 !dbg !153 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !157
    #dbg_declare(ptr %1, !155, !DIExpression(), !158)
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !159
    #dbg_declare(ptr %2, !156, !DIExpression(), !160)
  call void @Initrand(), !dbg !161
  store i32 0, ptr @biggest, align 4, !dbg !162, !tbaa !163
  store i32 0, ptr @littlest, align 4, !dbg !164, !tbaa !163
  store i32 1, ptr %1, align 4, !dbg !165, !tbaa !163
  br label %3, !dbg !167

3:                                                ; preds = %44, %0
  %4 = load i32, ptr %1, align 4, !dbg !168, !tbaa !163
  %5 = icmp sle i32 %4, 500, !dbg !170
  br i1 %5, label %6, label %47, !dbg !171

6:                                                ; preds = %3
  %7 = call i32 @Rand(), !dbg !172
  %8 = sext i32 %7 to i64, !dbg !174
  store i64 %8, ptr %2, align 8, !dbg !175, !tbaa !140
  %9 = load i64, ptr %2, align 8, !dbg !176, !tbaa !140
  %10 = load i64, ptr %2, align 8, !dbg !177, !tbaa !140
  %11 = sdiv i64 %10, 100000, !dbg !178
  %12 = mul nsw i64 %11, 100000, !dbg !179
  %13 = sub nsw i64 %9, %12, !dbg !180
  %14 = sub nsw i64 %13, 50000, !dbg !181
  %15 = trunc i64 %14 to i32, !dbg !182
  %16 = load i32, ptr %1, align 4, !dbg !183, !tbaa !163
  %17 = sext i32 %16 to i64, !dbg !184
  %18 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %17, !dbg !184
  store i32 %15, ptr %18, align 4, !dbg !185, !tbaa !163
  %19 = load i32, ptr %1, align 4, !dbg !186, !tbaa !163
  %20 = sext i32 %19 to i64, !dbg !188
  %21 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %20, !dbg !188
  %22 = load i32, ptr %21, align 4, !dbg !188, !tbaa !163
  %23 = load i32, ptr @biggest, align 4, !dbg !189, !tbaa !163
  %24 = icmp sgt i32 %22, %23, !dbg !190
  br i1 %24, label %25, label %30, !dbg !191

25:                                               ; preds = %6
  %26 = load i32, ptr %1, align 4, !dbg !192, !tbaa !163
  %27 = sext i32 %26 to i64, !dbg !193
  %28 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %27, !dbg !193
  %29 = load i32, ptr %28, align 4, !dbg !194, !tbaa !163
  store i32 %29, ptr @biggest, align 4, !dbg !195, !tbaa !163
  br label %43, !dbg !196

30:                                               ; preds = %6
  %31 = load i32, ptr %1, align 4, !dbg !197, !tbaa !163
  %32 = sext i32 %31 to i64, !dbg !199
  %33 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %32, !dbg !199
  %34 = load i32, ptr %33, align 4, !dbg !199, !tbaa !163
  %35 = load i32, ptr @littlest, align 4, !dbg !200, !tbaa !163
  %36 = icmp slt i32 %34, %35, !dbg !201
  br i1 %36, label %37, label %42, !dbg !202

37:                                               ; preds = %30
  %38 = load i32, ptr %1, align 4, !dbg !203, !tbaa !163
  %39 = sext i32 %38 to i64, !dbg !204
  %40 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %39, !dbg !204
  %41 = load i32, ptr %40, align 4, !dbg !205, !tbaa !163
  store i32 %41, ptr @littlest, align 4, !dbg !206, !tbaa !163
  br label %42, !dbg !207

42:                                               ; preds = %37, %30
  br label %43

43:                                               ; preds = %42, %25
  br label %44, !dbg !208

44:                                               ; preds = %43
  %45 = load i32, ptr %1, align 4, !dbg !209, !tbaa !163
  %46 = add nsw i32 %45, 1, !dbg !210
  store i32 %46, ptr %1, align 4, !dbg !211, !tbaa !163
  br label %3, !dbg !212, !llvm.loop !213

47:                                               ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !217
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !217
  ret void, !dbg !218
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local void @Bubble(i32 noundef %0) #0 !dbg !219 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !163
    #dbg_declare(ptr %2, !223, !DIExpression(), !226)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !227
    #dbg_declare(ptr %3, !224, !DIExpression(), !228)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !227
    #dbg_declare(ptr %4, !225, !DIExpression(), !229)
  call void @bInitarr(), !dbg !230
  store i32 500, ptr @top, align 4, !dbg !231, !tbaa !163
  br label %5, !dbg !232

5:                                                ; preds = %45, %1
  %6 = load i32, ptr @top, align 4, !dbg !233, !tbaa !163
  %7 = icmp sgt i32 %6, 1, !dbg !234
  br i1 %7, label %8, label %48, !dbg !235

8:                                                ; preds = %5
  store i32 1, ptr %3, align 4, !dbg !236, !tbaa !163
  br label %9, !dbg !238

9:                                                ; preds = %42, %8
  %10 = load i32, ptr %3, align 4, !dbg !239, !tbaa !163
  %11 = load i32, ptr @top, align 4, !dbg !240, !tbaa !163
  %12 = icmp slt i32 %10, %11, !dbg !241
  br i1 %12, label %13, label %45, !dbg !242

13:                                               ; preds = %9
  %14 = load i32, ptr %3, align 4, !dbg !243, !tbaa !163
  %15 = sext i32 %14 to i64, !dbg !246
  %16 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %15, !dbg !246
  %17 = load i32, ptr %16, align 4, !dbg !246, !tbaa !163
  %18 = load i32, ptr %3, align 4, !dbg !247, !tbaa !163
  %19 = add nsw i32 %18, 1, !dbg !248
  %20 = sext i32 %19 to i64, !dbg !249
  %21 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %20, !dbg !249
  %22 = load i32, ptr %21, align 4, !dbg !249, !tbaa !163
  %23 = icmp sgt i32 %17, %22, !dbg !250
  br i1 %23, label %24, label %42, !dbg !251

24:                                               ; preds = %13
  %25 = load i32, ptr %3, align 4, !dbg !252, !tbaa !163
  %26 = sext i32 %25 to i64, !dbg !254
  %27 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %26, !dbg !254
  %28 = load i32, ptr %27, align 4, !dbg !255, !tbaa !163
  store i32 %28, ptr %4, align 4, !dbg !256, !tbaa !163
  %29 = load i32, ptr %3, align 4, !dbg !257, !tbaa !163
  %30 = add nsw i32 %29, 1, !dbg !258
  %31 = sext i32 %30 to i64, !dbg !259
  %32 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %31, !dbg !259
  %33 = load i32, ptr %32, align 4, !dbg !260, !tbaa !163
  %34 = load i32, ptr %3, align 4, !dbg !261, !tbaa !163
  %35 = sext i32 %34 to i64, !dbg !262
  %36 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %35, !dbg !262
  store i32 %33, ptr %36, align 4, !dbg !263, !tbaa !163
  %37 = load i32, ptr %4, align 4, !dbg !264, !tbaa !163
  %38 = load i32, ptr %3, align 4, !dbg !265, !tbaa !163
  %39 = add nsw i32 %38, 1, !dbg !266
  %40 = sext i32 %39 to i64, !dbg !267
  %41 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %40, !dbg !267
  store i32 %37, ptr %41, align 4, !dbg !268, !tbaa !163
  br label %42, !dbg !269

42:                                               ; preds = %24, %13
  %43 = load i32, ptr %3, align 4, !dbg !270, !tbaa !163
  %44 = add nsw i32 %43, 1, !dbg !271
  store i32 %44, ptr %3, align 4, !dbg !272, !tbaa !163
  br label %9, !dbg !238, !llvm.loop !273

45:                                               ; preds = %9
  %46 = load i32, ptr @top, align 4, !dbg !275, !tbaa !163
  %47 = sub nsw i32 %46, 1, !dbg !276
  store i32 %47, ptr @top, align 4, !dbg !277, !tbaa !163
  br label %5, !dbg !232, !llvm.loop !278

48:                                               ; preds = %5
  %49 = load i32, ptr getelementptr inbounds nuw (i8, ptr @sortlist, i64 4), align 4, !dbg !280, !tbaa !163
  %50 = load i32, ptr @littlest, align 4, !dbg !282, !tbaa !163
  %51 = icmp ne i32 %49, %50, !dbg !283
  br i1 %51, label %56, label %52, !dbg !284

52:                                               ; preds = %48
  %53 = load i32, ptr getelementptr inbounds nuw (i8, ptr @sortlist, i64 2000), align 16, !dbg !285, !tbaa !163
  %54 = load i32, ptr @biggest, align 4, !dbg !286, !tbaa !163
  %55 = icmp ne i32 %53, %54, !dbg !287
  br i1 %55, label %56, label %58, !dbg !288

56:                                               ; preds = %52, %48
  %57 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !289
  br label %58, !dbg !289

58:                                               ; preds = %56, %52
  %59 = load i32, ptr %2, align 4, !dbg !290, !tbaa !163
  %60 = add nsw i32 %59, 1, !dbg !291
  %61 = sext i32 %60 to i64, !dbg !292
  %62 = getelementptr inbounds [5001 x i32], ptr @sortlist, i64 0, i64 %61, !dbg !292
  %63 = load i32, ptr %62, align 4, !dbg !292, !tbaa !163
  %64 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %63), !dbg !293
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !294
  ret void, !dbg !295
}

declare !dbg !296 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !303 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !306
    #dbg_declare(ptr %2, !305, !DIExpression(), !307)
  store i32 0, ptr %2, align 4, !dbg !308, !tbaa !163
  br label %3, !dbg !310

3:                                                ; preds = %8, %0
  %4 = load i32, ptr %2, align 4, !dbg !311, !tbaa !163
  %5 = icmp slt i32 %4, 100, !dbg !313
  br i1 %5, label %6, label %11, !dbg !314

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !315, !tbaa !163
  call void @Bubble(i32 noundef %7), !dbg !316
  br label %8, !dbg !317

8:                                                ; preds = %6
  %9 = load i32, ptr %2, align 4, !dbg !318, !tbaa !163
  %10 = add nsw i32 %9, 1, !dbg !319
  store i32 %10, ptr %2, align 4, !dbg !320, !tbaa !163
  br label %3, !dbg !321, !llvm.loop !322

11:                                               ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !325
  ret i32 0, !dbg !326
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!125, !126, !127, !128, !129}
!llvm.ident = !{!130}
!llvm.errno.tbaa = !{!131}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "seed", scope: !2, file: !3, line: 84, type: !124, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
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
!130 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!131 = !{!132, !133, i64 0}
!132 = !{!"__libc_errno", !133, i64 0}
!133 = !{!"int", !134, i64 0}
!134 = !{!"omnipotent char", !135, i64 0}
!135 = !{!"Simple C/C++ TBAA"}
!136 = distinct !DISubprogram(name: "Initrand", scope: !3, file: !3, line: 115, type: !137, scopeLine: 115, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!137 = !DISubroutineType(types: !138)
!138 = !{null}
!139 = !DILocation(line: 116, column: 10, scope: !136, atomGroup: 1, atomRank: 1)
!140 = !{!141, !141, i64 0}
!141 = !{!"long", !134, i64 0}
!142 = !DILocation(line: 117, column: 1, scope: !136, atomGroup: 2, atomRank: 1)
!143 = distinct !DISubprogram(name: "Rand", scope: !3, file: !3, line: 119, type: !144, scopeLine: 119, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!144 = !DISubroutineType(types: !4)
!145 = !DILocation(line: 120, column: 13, scope: !143)
!146 = !DILocation(line: 120, column: 18, scope: !143)
!147 = !DILocation(line: 120, column: 26, scope: !143)
!148 = !DILocation(line: 120, column: 36, scope: !143, atomGroup: 1, atomRank: 2)
!149 = !DILocation(line: 120, column: 10, scope: !143, atomGroup: 1, atomRank: 1)
!150 = !DILocation(line: 121, column: 18, scope: !143, atomGroup: 2, atomRank: 3)
!151 = !DILocation(line: 121, column: 13, scope: !143, atomGroup: 2, atomRank: 2)
!152 = !DILocation(line: 121, column: 5, scope: !143, atomGroup: 2, atomRank: 1)
!153 = distinct !DISubprogram(name: "bInitarr", scope: !3, file: !3, line: 127, type: !137, scopeLine: 127, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !154, keyInstructions: true)
!154 = !{!155, !156}
!155 = !DILocalVariable(name: "i", scope: !153, file: !3, line: 128, type: !5)
!156 = !DILocalVariable(name: "temp", scope: !153, file: !3, line: 129, type: !124)
!157 = !DILocation(line: 128, column: 2, scope: !153)
!158 = !DILocation(line: 128, column: 6, scope: !153)
!159 = !DILocation(line: 129, column: 2, scope: !153)
!160 = !DILocation(line: 129, column: 7, scope: !153)
!161 = !DILocation(line: 130, column: 2, scope: !153)
!162 = !DILocation(line: 131, column: 10, scope: !153, atomGroup: 1, atomRank: 1)
!163 = !{!133, !133, i64 0}
!164 = !DILocation(line: 131, column: 24, scope: !153, atomGroup: 2, atomRank: 1)
!165 = !DILocation(line: 132, column: 10, scope: !166, atomGroup: 3, atomRank: 1)
!166 = distinct !DILexicalBlock(scope: !153, file: !3, line: 132, column: 2)
!167 = !DILocation(line: 132, column: 8, scope: !166)
!168 = !DILocation(line: 132, column: 15, scope: !169)
!169 = distinct !DILexicalBlock(scope: !166, file: !3, line: 132, column: 2)
!170 = !DILocation(line: 132, column: 17, scope: !169, atomGroup: 4, atomRank: 1)
!171 = !DILocation(line: 132, column: 2, scope: !166, atomGroup: 5, atomRank: 1)
!172 = !DILocation(line: 133, column: 13, scope: !173, atomGroup: 6, atomRank: 3)
!173 = distinct !DILexicalBlock(scope: !169, file: !3, line: 132, column: 39)
!174 = !DILocation(line: 133, column: 13, scope: !173, atomGroup: 6, atomRank: 2)
!175 = !DILocation(line: 133, column: 11, scope: !173, atomGroup: 6, atomRank: 1)
!176 = !DILocation(line: 135, column: 26, scope: !173)
!177 = !DILocation(line: 135, column: 34, scope: !173)
!178 = !DILocation(line: 135, column: 38, scope: !173)
!179 = !DILocation(line: 135, column: 47, scope: !173)
!180 = !DILocation(line: 135, column: 31, scope: !173)
!181 = !DILocation(line: 135, column: 56, scope: !173, atomGroup: 7, atomRank: 3)
!182 = !DILocation(line: 135, column: 20, scope: !173, atomGroup: 7, atomRank: 2)
!183 = !DILocation(line: 135, column: 15, scope: !173)
!184 = !DILocation(line: 135, column: 6, scope: !173)
!185 = !DILocation(line: 135, column: 18, scope: !173, atomGroup: 7, atomRank: 1)
!186 = !DILocation(line: 136, column: 20, scope: !187)
!187 = distinct !DILexicalBlock(scope: !173, file: !3, line: 136, column: 11)
!188 = !DILocation(line: 136, column: 11, scope: !187)
!189 = !DILocation(line: 136, column: 25, scope: !187)
!190 = !DILocation(line: 136, column: 23, scope: !187, atomGroup: 8, atomRank: 2)
!191 = !DILocation(line: 136, column: 23, scope: !187, atomGroup: 8, atomRank: 1)
!192 = !DILocation(line: 136, column: 54, scope: !187)
!193 = !DILocation(line: 136, column: 45, scope: !187)
!194 = !DILocation(line: 136, column: 45, scope: !187, atomGroup: 9, atomRank: 2)
!195 = !DILocation(line: 136, column: 43, scope: !187, atomGroup: 9, atomRank: 1)
!196 = !DILocation(line: 136, column: 35, scope: !187)
!197 = !DILocation(line: 137, column: 25, scope: !198)
!198 = distinct !DILexicalBlock(scope: !187, file: !3, line: 137, column: 16)
!199 = !DILocation(line: 137, column: 16, scope: !198)
!200 = !DILocation(line: 137, column: 30, scope: !198)
!201 = !DILocation(line: 137, column: 28, scope: !198, atomGroup: 10, atomRank: 2)
!202 = !DILocation(line: 137, column: 28, scope: !198, atomGroup: 10, atomRank: 1)
!203 = !DILocation(line: 137, column: 61, scope: !198)
!204 = !DILocation(line: 137, column: 52, scope: !198)
!205 = !DILocation(line: 137, column: 52, scope: !198, atomGroup: 11, atomRank: 2)
!206 = !DILocation(line: 137, column: 50, scope: !198, atomGroup: 11, atomRank: 1)
!207 = !DILocation(line: 137, column: 41, scope: !198)
!208 = !DILocation(line: 138, column: 2, scope: !173, atomGroup: 13, atomRank: 1)
!209 = !DILocation(line: 132, column: 34, scope: !169)
!210 = !DILocation(line: 132, column: 34, scope: !169, atomGroup: 12, atomRank: 2)
!211 = !DILocation(line: 132, column: 34, scope: !169, atomGroup: 12, atomRank: 1)
!212 = !DILocation(line: 132, column: 2, scope: !169)
!213 = distinct !{!213, !214, !215, !216}
!214 = !DILocation(line: 132, column: 2, scope: !166)
!215 = !DILocation(line: 138, column: 2, scope: !166)
!216 = !{!"llvm.loop.mustprogress"}
!217 = !DILocation(line: 139, column: 1, scope: !153)
!218 = !DILocation(line: 139, column: 1, scope: !153, atomGroup: 14, atomRank: 1)
!219 = distinct !DISubprogram(name: "Bubble", scope: !3, file: !3, line: 141, type: !220, scopeLine: 141, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !222, keyInstructions: true)
!220 = !DISubroutineType(types: !221)
!221 = !{null, !5}
!222 = !{!223, !224, !225}
!223 = !DILocalVariable(name: "run", arg: 1, scope: !219, file: !3, line: 141, type: !5)
!224 = !DILocalVariable(name: "i", scope: !219, file: !3, line: 142, type: !5)
!225 = !DILocalVariable(name: "j", scope: !219, file: !3, line: 142, type: !5)
!226 = !DILocation(line: 141, column: 17, scope: !219)
!227 = !DILocation(line: 142, column: 2, scope: !219)
!228 = !DILocation(line: 142, column: 6, scope: !219)
!229 = !DILocation(line: 142, column: 9, scope: !219)
!230 = !DILocation(line: 143, column: 2, scope: !219)
!231 = !DILocation(line: 144, column: 5, scope: !219, atomGroup: 1, atomRank: 1)
!232 = !DILocation(line: 146, column: 2, scope: !219)
!233 = !DILocation(line: 146, column: 10, scope: !219)
!234 = !DILocation(line: 146, column: 13, scope: !219, atomGroup: 2, atomRank: 1)
!235 = !DILocation(line: 146, column: 2, scope: !219, atomGroup: 3, atomRank: 1)
!236 = !DILocation(line: 148, column: 4, scope: !237, atomGroup: 4, atomRank: 1)
!237 = distinct !DILexicalBlock(scope: !219, file: !3, line: 146, column: 18)
!238 = !DILocation(line: 149, column: 3, scope: !237)
!239 = !DILocation(line: 149, column: 11, scope: !237)
!240 = !DILocation(line: 149, column: 13, scope: !237)
!241 = !DILocation(line: 149, column: 12, scope: !237, atomGroup: 5, atomRank: 1)
!242 = !DILocation(line: 149, column: 3, scope: !237, atomGroup: 6, atomRank: 1)
!243 = !DILocation(line: 151, column: 18, scope: !244)
!244 = distinct !DILexicalBlock(scope: !245, file: !3, line: 151, column: 9)
!245 = distinct !DILexicalBlock(scope: !237, file: !3, line: 149, column: 19)
!246 = !DILocation(line: 151, column: 9, scope: !244)
!247 = !DILocation(line: 151, column: 32, scope: !244)
!248 = !DILocation(line: 151, column: 33, scope: !244)
!249 = !DILocation(line: 151, column: 23, scope: !244)
!250 = !DILocation(line: 151, column: 21, scope: !244, atomGroup: 7, atomRank: 2)
!251 = !DILocation(line: 151, column: 21, scope: !244, atomGroup: 7, atomRank: 1)
!252 = !DILocation(line: 152, column: 18, scope: !253)
!253 = distinct !DILexicalBlock(scope: !244, file: !3, line: 151, column: 39)
!254 = !DILocation(line: 152, column: 9, scope: !253)
!255 = !DILocation(line: 152, column: 9, scope: !253, atomGroup: 8, atomRank: 2)
!256 = !DILocation(line: 152, column: 7, scope: !253, atomGroup: 8, atomRank: 1)
!257 = !DILocation(line: 153, column: 28, scope: !253)
!258 = !DILocation(line: 153, column: 29, scope: !253)
!259 = !DILocation(line: 153, column: 19, scope: !253)
!260 = !DILocation(line: 153, column: 19, scope: !253, atomGroup: 9, atomRank: 2)
!261 = !DILocation(line: 153, column: 14, scope: !253)
!262 = !DILocation(line: 153, column: 5, scope: !253)
!263 = !DILocation(line: 153, column: 17, scope: !253, atomGroup: 9, atomRank: 1)
!264 = !DILocation(line: 154, column: 21, scope: !253, atomGroup: 10, atomRank: 2)
!265 = !DILocation(line: 154, column: 14, scope: !253)
!266 = !DILocation(line: 154, column: 15, scope: !253)
!267 = !DILocation(line: 154, column: 5, scope: !253)
!268 = !DILocation(line: 154, column: 19, scope: !253, atomGroup: 10, atomRank: 1)
!269 = !DILocation(line: 155, column: 4, scope: !253)
!270 = !DILocation(line: 156, column: 6, scope: !245)
!271 = !DILocation(line: 156, column: 7, scope: !245, atomGroup: 11, atomRank: 2)
!272 = !DILocation(line: 156, column: 5, scope: !245, atomGroup: 11, atomRank: 1)
!273 = distinct !{!273, !238, !274, !216}
!274 = !DILocation(line: 157, column: 3, scope: !237)
!275 = !DILocation(line: 159, column: 7, scope: !237)
!276 = !DILocation(line: 159, column: 10, scope: !237, atomGroup: 12, atomRank: 2)
!277 = !DILocation(line: 159, column: 6, scope: !237, atomGroup: 12, atomRank: 1)
!278 = distinct !{!278, !232, !279, !216}
!279 = !DILocation(line: 160, column: 2, scope: !219)
!280 = !DILocation(line: 161, column: 8, scope: !281)
!281 = distinct !DILexicalBlock(scope: !219, file: !3, line: 161, column: 7)
!282 = !DILocation(line: 161, column: 23, scope: !281)
!283 = !DILocation(line: 161, column: 20, scope: !281, atomGroup: 13, atomRank: 2)
!284 = !DILocation(line: 161, column: 33, scope: !281, atomGroup: 13, atomRank: 1)
!285 = !DILocation(line: 161, column: 37, scope: !281)
!286 = !DILocation(line: 161, column: 62, scope: !281)
!287 = !DILocation(line: 161, column: 59, scope: !281, atomGroup: 14, atomRank: 2)
!288 = !DILocation(line: 161, column: 33, scope: !281, atomGroup: 14, atomRank: 1)
!289 = !DILocation(line: 162, column: 2, scope: !281)
!290 = !DILocation(line: 163, column: 26, scope: !219)
!291 = !DILocation(line: 163, column: 30, scope: !219)
!292 = !DILocation(line: 163, column: 17, scope: !219)
!293 = !DILocation(line: 163, column: 2, scope: !219)
!294 = !DILocation(line: 164, column: 1, scope: !219)
!295 = !DILocation(line: 164, column: 1, scope: !219, atomGroup: 15, atomRank: 1)
!296 = !DISubprogram(name: "printf", scope: !297, file: !297, line: 370, type: !298, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!297 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!298 = !DISubroutineType(types: !299)
!299 = !{!5, !300, null}
!300 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !301)
!301 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !302, size: 64)
!302 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !10)
!303 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 166, type: !144, scopeLine: 167, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !304, keyInstructions: true)
!304 = !{!305}
!305 = !DILocalVariable(name: "i", scope: !303, file: !3, line: 168, type: !5)
!306 = !DILocation(line: 168, column: 2, scope: !303)
!307 = !DILocation(line: 168, column: 6, scope: !303)
!308 = !DILocation(line: 169, column: 9, scope: !309, atomGroup: 1, atomRank: 1)
!309 = distinct !DILexicalBlock(scope: !303, file: !3, line: 169, column: 2)
!310 = !DILocation(line: 169, column: 7, scope: !309)
!311 = !DILocation(line: 169, column: 14, scope: !312)
!312 = distinct !DILexicalBlock(scope: !309, file: !3, line: 169, column: 2)
!313 = !DILocation(line: 169, column: 16, scope: !312, atomGroup: 2, atomRank: 1)
!314 = !DILocation(line: 169, column: 2, scope: !309, atomGroup: 3, atomRank: 1)
!315 = !DILocation(line: 169, column: 35, scope: !312)
!316 = !DILocation(line: 169, column: 28, scope: !312)
!317 = !DILocation(line: 169, column: 28, scope: !312, atomGroup: 5, atomRank: 1)
!318 = !DILocation(line: 169, column: 24, scope: !312)
!319 = !DILocation(line: 169, column: 24, scope: !312, atomGroup: 4, atomRank: 2)
!320 = !DILocation(line: 169, column: 24, scope: !312, atomGroup: 4, atomRank: 1)
!321 = !DILocation(line: 169, column: 2, scope: !312)
!322 = distinct !{!322, !323, !324, !216}
!323 = !DILocation(line: 169, column: 2, scope: !309)
!324 = !DILocation(line: 169, column: 36, scope: !309)
!325 = !DILocation(line: 171, column: 1, scope: !303)
!326 = !DILocation(line: 170, column: 2, scope: !303, atomGroup: 7, atomRank: 1)
