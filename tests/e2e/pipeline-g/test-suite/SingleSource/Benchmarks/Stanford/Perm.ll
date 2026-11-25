; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Perm.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Perm.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Perm.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.element = type { i32, i32 }
%struct.complex = type { float, float }

@seed = dso_local global i64 0, align 8, !dbg !0
@permarray = dso_local global [11 x i32] zeroinitializer, align 16, !dbg !25
@pctr = dso_local global i32 0, align 4, !dbg !30
@.str = private unnamed_addr constant [17 x i8] c" Error in Perm.\0A\00", align 1, !dbg !7
@.str.1 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !13
@value = dso_local global float 0.000000e+00, align 4, !dbg !18
@fixed = dso_local global float 0.000000e+00, align 4, !dbg !21
@floated = dso_local global float 0.000000e+00, align 4, !dbg !23
@tree = dso_local global ptr null, align 8, !dbg !33
@stack = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !41
@cellspace = dso_local global [19 x %struct.element] zeroinitializer, align 16, !dbg !44
@freelist = dso_local global i32 0, align 4, !dbg !53
@movesdone = dso_local global i32 0, align 4, !dbg !55
@ima = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !57
@imb = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !62
@imr = dso_local global [41 x [41 x i32]] zeroinitializer, align 16, !dbg !64
@rma = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !66
@rmb = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !69
@rmr = dso_local global [41 x [41 x float]] zeroinitializer, align 16, !dbg !71
@piececount = dso_local global [4 x i32] zeroinitializer, align 16, !dbg !73
@class = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !75
@piecemax = dso_local global [13 x i32] zeroinitializer, align 16, !dbg !80
@puzzl = dso_local global [512 x i32] zeroinitializer, align 16, !dbg !82
@p = dso_local global [13 x [512 x i32]] zeroinitializer, align 16, !dbg !87
@n = dso_local global i32 0, align 4, !dbg !91
@kount = dso_local global i32 0, align 4, !dbg !93
@sortlist = dso_local global [5001 x i32] zeroinitializer, align 16, !dbg !95
@biggest = dso_local global i32 0, align 4, !dbg !100
@littlest = dso_local global i32 0, align 4, !dbg !102
@top = dso_local global i32 0, align 4, !dbg !104
@z = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !106
@w = dso_local global [257 x %struct.complex] zeroinitializer, align 16, !dbg !115
@e = dso_local global [130 x %struct.complex] zeroinitializer, align 16, !dbg !117
@zr = dso_local global float 0.000000e+00, align 4, !dbg !122
@zi = dso_local global float 0.000000e+00, align 4, !dbg !124

; Function Attrs: nounwind uwtable
define dso_local void @Initrand() #0 !dbg !138 {
  store i64 74755, ptr @seed, align 8, !dbg !141, !tbaa !142
  ret void, !dbg !144
}

; Function Attrs: nounwind uwtable
define dso_local i32 @Rand() #0 !dbg !145 {
  %1 = load i64, ptr @seed, align 8, !dbg !147, !tbaa !142
  %2 = mul nsw i64 %1, 1309, !dbg !148
  %3 = add nsw i64 %2, 13849, !dbg !149
  %4 = and i64 %3, 65535, !dbg !150
  store i64 %4, ptr @seed, align 8, !dbg !151, !tbaa !142
  %5 = load i64, ptr @seed, align 8, !dbg !152, !tbaa !142
  %6 = trunc i64 %5 to i32, !dbg !153
  ret i32 %6, !dbg !154
}

; Function Attrs: nounwind uwtable
define dso_local void @Swap(ptr noundef %0, ptr noundef %1) #0 !dbg !155 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !163
    #dbg_declare(ptr %3, !160, !DIExpression(), !166)
  store ptr %1, ptr %4, align 8, !tbaa !163
    #dbg_declare(ptr %4, !161, !DIExpression(), !167)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !168
    #dbg_declare(ptr %5, !162, !DIExpression(), !169)
  %6 = load ptr, ptr %3, align 8, !dbg !170, !tbaa !163
  %7 = load i32, ptr %6, align 4, !dbg !171, !tbaa !172
  store i32 %7, ptr %5, align 4, !dbg !173, !tbaa !172
  %8 = load ptr, ptr %4, align 8, !dbg !174, !tbaa !163
  %9 = load i32, ptr %8, align 4, !dbg !175, !tbaa !172
  %10 = load ptr, ptr %3, align 8, !dbg !176, !tbaa !163
  store i32 %9, ptr %10, align 4, !dbg !177, !tbaa !172
  %11 = load i32, ptr %5, align 4, !dbg !178, !tbaa !172
  %12 = load ptr, ptr %4, align 8, !dbg !179, !tbaa !163
  store i32 %11, ptr %12, align 4, !dbg !180, !tbaa !172
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !181
  ret void, !dbg !182
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local void @Initialize() #0 !dbg !183 {
  %1 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !186
    #dbg_declare(ptr %1, !185, !DIExpression(), !187)
  store i32 1, ptr %1, align 4, !dbg !188, !tbaa !172
  br label %2, !dbg !190

2:                                                ; preds = %11, %0
  %3 = load i32, ptr %1, align 4, !dbg !191, !tbaa !172
  %4 = icmp sle i32 %3, 7, !dbg !193
  br i1 %4, label %5, label %14, !dbg !194

5:                                                ; preds = %2
  %6 = load i32, ptr %1, align 4, !dbg !195, !tbaa !172
  %7 = sub nsw i32 %6, 1, !dbg !197
  %8 = load i32, ptr %1, align 4, !dbg !198, !tbaa !172
  %9 = sext i32 %8 to i64, !dbg !199
  %10 = getelementptr inbounds [11 x i32], ptr @permarray, i64 0, i64 %9, !dbg !199
  store i32 %7, ptr %10, align 4, !dbg !200, !tbaa !172
  br label %11, !dbg !201

11:                                               ; preds = %5
  %12 = load i32, ptr %1, align 4, !dbg !202, !tbaa !172
  %13 = add nsw i32 %12, 1, !dbg !203
  store i32 %13, ptr %1, align 4, !dbg !204, !tbaa !172
  br label %2, !dbg !205, !llvm.loop !206

14:                                               ; preds = %2
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !210
  ret void, !dbg !211
}

; Function Attrs: nounwind uwtable
define dso_local void @Permute(i32 noundef %0) #0 !dbg !212 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !172
    #dbg_declare(ptr %2, !216, !DIExpression(), !218)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !219
    #dbg_declare(ptr %3, !217, !DIExpression(), !220)
  %4 = load i32, ptr @pctr, align 4, !dbg !221, !tbaa !172
  %5 = add i32 %4, 1, !dbg !222
  store i32 %5, ptr @pctr, align 4, !dbg !223, !tbaa !172
  %6 = load i32, ptr %2, align 4, !dbg !224, !tbaa !172
  %7 = icmp ne i32 %6, 1, !dbg !226
  br i1 %7, label %8, label %35, !dbg !227

8:                                                ; preds = %1
  %9 = load i32, ptr %2, align 4, !dbg !228, !tbaa !172
  %10 = sub nsw i32 %9, 1, !dbg !230
  call void @Permute(i32 noundef %10), !dbg !231
  %11 = load i32, ptr %2, align 4, !dbg !232, !tbaa !172
  %12 = sub nsw i32 %11, 1, !dbg !234
  store i32 %12, ptr %3, align 4, !dbg !235, !tbaa !172
  br label %13, !dbg !236

13:                                               ; preds = %31, %8
  %14 = load i32, ptr %3, align 4, !dbg !237, !tbaa !172
  %15 = icmp sge i32 %14, 1, !dbg !239
  br i1 %15, label %16, label %34, !dbg !240

16:                                               ; preds = %13
  %17 = load i32, ptr %2, align 4, !dbg !241, !tbaa !172
  %18 = sext i32 %17 to i64, !dbg !243
  %19 = getelementptr inbounds [11 x i32], ptr @permarray, i64 0, i64 %18, !dbg !243
  %20 = load i32, ptr %3, align 4, !dbg !244, !tbaa !172
  %21 = sext i32 %20 to i64, !dbg !245
  %22 = getelementptr inbounds [11 x i32], ptr @permarray, i64 0, i64 %21, !dbg !245
  call void @Swap(ptr noundef %19, ptr noundef %22), !dbg !246
  %23 = load i32, ptr %2, align 4, !dbg !247, !tbaa !172
  %24 = sub nsw i32 %23, 1, !dbg !248
  call void @Permute(i32 noundef %24), !dbg !249
  %25 = load i32, ptr %2, align 4, !dbg !250, !tbaa !172
  %26 = sext i32 %25 to i64, !dbg !251
  %27 = getelementptr inbounds [11 x i32], ptr @permarray, i64 0, i64 %26, !dbg !251
  %28 = load i32, ptr %3, align 4, !dbg !252, !tbaa !172
  %29 = sext i32 %28 to i64, !dbg !253
  %30 = getelementptr inbounds [11 x i32], ptr @permarray, i64 0, i64 %29, !dbg !253
  call void @Swap(ptr noundef %27, ptr noundef %30), !dbg !254
  br label %31, !dbg !255

31:                                               ; preds = %16
  %32 = load i32, ptr %3, align 4, !dbg !256, !tbaa !172
  %33 = add nsw i32 %32, -1, !dbg !257
  store i32 %33, ptr %3, align 4, !dbg !258, !tbaa !172
  br label %13, !dbg !259, !llvm.loop !260

34:                                               ; preds = %13
  br label %35, !dbg !263

35:                                               ; preds = %34, %1
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !264
  ret void, !dbg !265
}

; Function Attrs: nounwind uwtable
define dso_local void @Perm() #0 !dbg !266 {
  %1 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !269
    #dbg_declare(ptr %1, !268, !DIExpression(), !270)
  store i32 0, ptr @pctr, align 4, !dbg !271, !tbaa !172
  store i32 1, ptr %1, align 4, !dbg !272, !tbaa !172
  br label %2, !dbg !274

2:                                                ; preds = %6, %0
  %3 = load i32, ptr %1, align 4, !dbg !275, !tbaa !172
  %4 = icmp sle i32 %3, 5, !dbg !277
  br i1 %4, label %5, label %9, !dbg !278

5:                                                ; preds = %2
  call void @Initialize(), !dbg !279
  call void @Permute(i32 noundef 7), !dbg !281
  br label %6, !dbg !282

6:                                                ; preds = %5
  %7 = load i32, ptr %1, align 4, !dbg !283, !tbaa !172
  %8 = add nsw i32 %7, 1, !dbg !284
  store i32 %8, ptr %1, align 4, !dbg !285, !tbaa !172
  br label %2, !dbg !286, !llvm.loop !287

9:                                                ; preds = %2
  %10 = load i32, ptr @pctr, align 4, !dbg !290, !tbaa !172
  %11 = icmp ne i32 %10, 43300, !dbg !292
  br i1 %11, label %12, label %14, !dbg !293

12:                                               ; preds = %9
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !294
  br label %14, !dbg !294

14:                                               ; preds = %12, %9
  %15 = load i32, ptr @pctr, align 4, !dbg !295, !tbaa !172
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %15), !dbg !296
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !297
  ret void, !dbg !298
}

declare !dbg !299 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !306 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !309
    #dbg_declare(ptr %2, !308, !DIExpression(), !310)
  store i32 0, ptr %2, align 4, !dbg !311, !tbaa !172
  br label %3, !dbg !313

3:                                                ; preds = %7, %0
  %4 = load i32, ptr %2, align 4, !dbg !314, !tbaa !172
  %5 = icmp slt i32 %4, 100, !dbg !316
  br i1 %5, label %6, label %10, !dbg !317

6:                                                ; preds = %3
  call void @Perm(), !dbg !318
  br label %7, !dbg !319

7:                                                ; preds = %6
  %8 = load i32, ptr %2, align 4, !dbg !320, !tbaa !172
  %9 = add nsw i32 %8, 1, !dbg !321
  store i32 %9, ptr %2, align 4, !dbg !322, !tbaa !172
  br label %3, !dbg !323, !llvm.loop !324

10:                                               ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !327
  ret i32 0, !dbg !328
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!127, !128, !129, !130, !131}
!llvm.ident = !{!132}
!llvm.errno.tbaa = !{!133}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "seed", scope: !2, file: !3, line: 84, type: !126, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Perm.c", directory: ".", checksumkind: CSK_MD5, checksum: "e79aea3f6765eb651d548074d7d4349a")
!4 = !{!5}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{!7, !13, !18, !21, !23, !0, !25, !30, !33, !41, !44, !53, !55, !57, !62, !64, !66, !69, !71, !73, !75, !80, !82, !87, !91, !93, !95, !100, !102, !104, !106, !115, !117, !122, !124}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !3, line: 159, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 136, elements: !11)
!10 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!11 = !{!12}
!12 = !DISubrange(count: 17)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 160, type: !15, isLocal: true, isDefinition: true)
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
!46 = !DICompositeType(tag: DW_TAG_array_type, baseType: !47, size: 1216, elements: !51)
!47 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "element", file: !3, line: 54, size: 64, elements: !48)
!48 = !{!49, !50}
!49 = !DIDerivedType(tag: DW_TAG_member, name: "discsize", scope: !47, file: !3, line: 55, baseType: !5, size: 32)
!50 = !DIDerivedType(tag: DW_TAG_member, name: "next", scope: !47, file: !3, line: 56, baseType: !5, size: 32, offset: 32)
!51 = !{!52}
!52 = !DISubrange(count: 19)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(name: "freelist", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!55 = !DIGlobalVariableExpression(var: !56, expr: !DIExpression())
!56 = distinct !DIGlobalVariable(name: "movesdone", scope: !2, file: !3, line: 97, type: !5, isLocal: false, isDefinition: true)
!57 = !DIGlobalVariableExpression(var: !58, expr: !DIExpression())
!58 = distinct !DIGlobalVariable(name: "ima", scope: !2, file: !3, line: 101, type: !59, isLocal: false, isDefinition: true)
!59 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 53792, elements: !60)
!60 = !{!61, !61}
!61 = !DISubrange(count: 41)
!62 = !DIGlobalVariableExpression(var: !63, expr: !DIExpression())
!63 = distinct !DIGlobalVariable(name: "imb", scope: !2, file: !3, line: 101, type: !59, isLocal: false, isDefinition: true)
!64 = !DIGlobalVariableExpression(var: !65, expr: !DIExpression())
!65 = distinct !DIGlobalVariable(name: "imr", scope: !2, file: !3, line: 101, type: !59, isLocal: false, isDefinition: true)
!66 = !DIGlobalVariableExpression(var: !67, expr: !DIExpression())
!67 = distinct !DIGlobalVariable(name: "rma", scope: !2, file: !3, line: 102, type: !68, isLocal: false, isDefinition: true)
!68 = !DICompositeType(tag: DW_TAG_array_type, baseType: !20, size: 53792, elements: !60)
!69 = !DIGlobalVariableExpression(var: !70, expr: !DIExpression())
!70 = distinct !DIGlobalVariable(name: "rmb", scope: !2, file: !3, line: 102, type: !68, isLocal: false, isDefinition: true)
!71 = !DIGlobalVariableExpression(var: !72, expr: !DIExpression())
!72 = distinct !DIGlobalVariable(name: "rmr", scope: !2, file: !3, line: 102, type: !68, isLocal: false, isDefinition: true)
!73 = !DIGlobalVariableExpression(var: !74, expr: !DIExpression())
!74 = distinct !DIGlobalVariable(name: "piececount", scope: !2, file: !3, line: 105, type: !43, isLocal: false, isDefinition: true)
!75 = !DIGlobalVariableExpression(var: !76, expr: !DIExpression())
!76 = distinct !DIGlobalVariable(name: "class", scope: !2, file: !3, line: 105, type: !77, isLocal: false, isDefinition: true)
!77 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 416, elements: !78)
!78 = !{!79}
!79 = !DISubrange(count: 13)
!80 = !DIGlobalVariableExpression(var: !81, expr: !DIExpression())
!81 = distinct !DIGlobalVariable(name: "piecemax", scope: !2, file: !3, line: 105, type: !77, isLocal: false, isDefinition: true)
!82 = !DIGlobalVariableExpression(var: !83, expr: !DIExpression())
!83 = distinct !DIGlobalVariable(name: "puzzl", scope: !2, file: !3, line: 106, type: !84, isLocal: false, isDefinition: true)
!84 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 16384, elements: !85)
!85 = !{!86}
!86 = !DISubrange(count: 512)
!87 = !DIGlobalVariableExpression(var: !88, expr: !DIExpression())
!88 = distinct !DIGlobalVariable(name: "p", scope: !2, file: !3, line: 106, type: !89, isLocal: false, isDefinition: true)
!89 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 212992, elements: !90)
!90 = !{!79, !86}
!91 = !DIGlobalVariableExpression(var: !92, expr: !DIExpression())
!92 = distinct !DIGlobalVariable(name: "n", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!93 = !DIGlobalVariableExpression(var: !94, expr: !DIExpression())
!94 = distinct !DIGlobalVariable(name: "kount", scope: !2, file: !3, line: 106, type: !5, isLocal: false, isDefinition: true)
!95 = !DIGlobalVariableExpression(var: !96, expr: !DIExpression())
!96 = distinct !DIGlobalVariable(name: "sortlist", scope: !2, file: !3, line: 109, type: !97, isLocal: false, isDefinition: true)
!97 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 160032, elements: !98)
!98 = !{!99}
!99 = !DISubrange(count: 5001)
!100 = !DIGlobalVariableExpression(var: !101, expr: !DIExpression())
!101 = distinct !DIGlobalVariable(name: "biggest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!102 = !DIGlobalVariableExpression(var: !103, expr: !DIExpression())
!103 = distinct !DIGlobalVariable(name: "littlest", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!104 = !DIGlobalVariableExpression(var: !105, expr: !DIExpression())
!105 = distinct !DIGlobalVariable(name: "top", scope: !2, file: !3, line: 109, type: !5, isLocal: false, isDefinition: true)
!106 = !DIGlobalVariableExpression(var: !107, expr: !DIExpression())
!107 = distinct !DIGlobalVariable(name: "z", scope: !2, file: !3, line: 112, type: !108, isLocal: false, isDefinition: true)
!108 = !DICompositeType(tag: DW_TAG_array_type, baseType: !109, size: 16448, elements: !113)
!109 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "complex", file: !3, line: 75, size: 64, elements: !110)
!110 = !{!111, !112}
!111 = !DIDerivedType(tag: DW_TAG_member, name: "rp", scope: !109, file: !3, line: 75, baseType: !20, size: 32)
!112 = !DIDerivedType(tag: DW_TAG_member, name: "ip", scope: !109, file: !3, line: 75, baseType: !20, size: 32, offset: 32)
!113 = !{!114}
!114 = !DISubrange(count: 257)
!115 = !DIGlobalVariableExpression(var: !116, expr: !DIExpression())
!116 = distinct !DIGlobalVariable(name: "w", scope: !2, file: !3, line: 112, type: !108, isLocal: false, isDefinition: true)
!117 = !DIGlobalVariableExpression(var: !118, expr: !DIExpression())
!118 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 112, type: !119, isLocal: false, isDefinition: true)
!119 = !DICompositeType(tag: DW_TAG_array_type, baseType: !109, size: 8320, elements: !120)
!120 = !{!121}
!121 = !DISubrange(count: 130)
!122 = !DIGlobalVariableExpression(var: !123, expr: !DIExpression())
!123 = distinct !DIGlobalVariable(name: "zr", scope: !2, file: !3, line: 113, type: !20, isLocal: false, isDefinition: true)
!124 = !DIGlobalVariableExpression(var: !125, expr: !DIExpression())
!125 = distinct !DIGlobalVariable(name: "zi", scope: !2, file: !3, line: 113, type: !20, isLocal: false, isDefinition: true)
!126 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!127 = !{i32 7, !"Dwarf Version", i32 5}
!128 = !{i32 2, !"Debug Info Version", i32 3}
!129 = !{i32 8, !"PIC Level", i32 2}
!130 = !{i32 7, !"PIE Level", i32 2}
!131 = !{i32 7, !"uwtable", i32 2}
!132 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!133 = !{!134, !135, i64 0}
!134 = !{!"__libc_errno", !135, i64 0}
!135 = !{!"int", !136, i64 0}
!136 = !{!"omnipotent char", !137, i64 0}
!137 = !{!"Simple C/C++ TBAA"}
!138 = distinct !DISubprogram(name: "Initrand", scope: !3, file: !3, line: 115, type: !139, scopeLine: 115, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!139 = !DISubroutineType(types: !140)
!140 = !{null}
!141 = !DILocation(line: 116, column: 10, scope: !138, atomGroup: 1, atomRank: 1)
!142 = !{!143, !143, i64 0}
!143 = !{!"long", !136, i64 0}
!144 = !DILocation(line: 117, column: 1, scope: !138, atomGroup: 2, atomRank: 1)
!145 = distinct !DISubprogram(name: "Rand", scope: !3, file: !3, line: 119, type: !146, scopeLine: 119, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!146 = !DISubroutineType(types: !4)
!147 = !DILocation(line: 120, column: 13, scope: !145)
!148 = !DILocation(line: 120, column: 18, scope: !145)
!149 = !DILocation(line: 120, column: 26, scope: !145)
!150 = !DILocation(line: 120, column: 36, scope: !145, atomGroup: 1, atomRank: 2)
!151 = !DILocation(line: 120, column: 10, scope: !145, atomGroup: 1, atomRank: 1)
!152 = !DILocation(line: 121, column: 18, scope: !145, atomGroup: 2, atomRank: 3)
!153 = !DILocation(line: 121, column: 13, scope: !145, atomGroup: 2, atomRank: 2)
!154 = !DILocation(line: 121, column: 5, scope: !145, atomGroup: 2, atomRank: 1)
!155 = distinct !DISubprogram(name: "Swap", scope: !3, file: !3, line: 126, type: !156, scopeLine: 126, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !159, keyInstructions: true)
!156 = !DISubroutineType(types: !157)
!157 = !{null, !158, !158}
!158 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !5, size: 64)
!159 = !{!160, !161, !162}
!160 = !DILocalVariable(name: "a", arg: 1, scope: !155, file: !3, line: 126, type: !158)
!161 = !DILocalVariable(name: "b", arg: 2, scope: !155, file: !3, line: 126, type: !158)
!162 = !DILocalVariable(name: "t", scope: !155, file: !3, line: 127, type: !5)
!163 = !{!164, !164, i64 0}
!164 = !{!"p1 int", !165, i64 0}
!165 = !{!"any pointer", !136, i64 0}
!166 = !DILocation(line: 126, column: 18, scope: !155)
!167 = !DILocation(line: 126, column: 26, scope: !155)
!168 = !DILocation(line: 127, column: 2, scope: !155)
!169 = !DILocation(line: 127, column: 6, scope: !155)
!170 = !DILocation(line: 128, column: 7, scope: !155)
!171 = !DILocation(line: 128, column: 6, scope: !155, atomGroup: 1, atomRank: 2)
!172 = !{!135, !135, i64 0}
!173 = !DILocation(line: 128, column: 4, scope: !155, atomGroup: 1, atomRank: 1)
!174 = !DILocation(line: 128, column: 17, scope: !155)
!175 = !DILocation(line: 128, column: 16, scope: !155, atomGroup: 2, atomRank: 2)
!176 = !DILocation(line: 128, column: 12, scope: !155)
!177 = !DILocation(line: 128, column: 14, scope: !155, atomGroup: 2, atomRank: 1)
!178 = !DILocation(line: 128, column: 26, scope: !155, atomGroup: 3, atomRank: 2)
!179 = !DILocation(line: 128, column: 22, scope: !155)
!180 = !DILocation(line: 128, column: 24, scope: !155, atomGroup: 3, atomRank: 1)
!181 = !DILocation(line: 129, column: 1, scope: !155)
!182 = !DILocation(line: 129, column: 1, scope: !155, atomGroup: 4, atomRank: 1)
!183 = distinct !DISubprogram(name: "Initialize", scope: !3, file: !3, line: 131, type: !139, scopeLine: 131, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !184, keyInstructions: true)
!184 = !{!185}
!185 = !DILocalVariable(name: "i", scope: !183, file: !3, line: 132, type: !5)
!186 = !DILocation(line: 132, column: 2, scope: !183)
!187 = !DILocation(line: 132, column: 6, scope: !183)
!188 = !DILocation(line: 133, column: 10, scope: !189, atomGroup: 1, atomRank: 1)
!189 = distinct !DILexicalBlock(scope: !183, file: !3, line: 133, column: 2)
!190 = !DILocation(line: 133, column: 8, scope: !189)
!191 = !DILocation(line: 133, column: 15, scope: !192)
!192 = distinct !DILexicalBlock(scope: !189, file: !3, line: 133, column: 2)
!193 = !DILocation(line: 133, column: 17, scope: !192, atomGroup: 2, atomRank: 1)
!194 = !DILocation(line: 133, column: 2, scope: !189, atomGroup: 3, atomRank: 1)
!195 = !DILocation(line: 134, column: 19, scope: !196)
!196 = distinct !DILexicalBlock(scope: !192, file: !3, line: 133, column: 29)
!197 = !DILocation(line: 134, column: 20, scope: !196, atomGroup: 4, atomRank: 2)
!198 = !DILocation(line: 134, column: 16, scope: !196)
!199 = !DILocation(line: 134, column: 6, scope: !196)
!200 = !DILocation(line: 134, column: 18, scope: !196, atomGroup: 4, atomRank: 1)
!201 = !DILocation(line: 135, column: 2, scope: !196, atomGroup: 6, atomRank: 1)
!202 = !DILocation(line: 133, column: 24, scope: !192)
!203 = !DILocation(line: 133, column: 24, scope: !192, atomGroup: 5, atomRank: 2)
!204 = !DILocation(line: 133, column: 24, scope: !192, atomGroup: 5, atomRank: 1)
!205 = !DILocation(line: 133, column: 2, scope: !192)
!206 = distinct !{!206, !207, !208, !209}
!207 = !DILocation(line: 133, column: 2, scope: !189)
!208 = !DILocation(line: 135, column: 2, scope: !189)
!209 = !{!"llvm.loop.mustprogress"}
!210 = !DILocation(line: 136, column: 1, scope: !183)
!211 = !DILocation(line: 136, column: 1, scope: !183, atomGroup: 7, atomRank: 1)
!212 = distinct !DISubprogram(name: "Permute", scope: !3, file: !3, line: 138, type: !213, scopeLine: 138, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !215, keyInstructions: true)
!213 = !DISubroutineType(types: !214)
!214 = !{null, !5}
!215 = !{!216, !217}
!216 = !DILocalVariable(name: "n", arg: 1, scope: !212, file: !3, line: 138, type: !5)
!217 = !DILocalVariable(name: "k", scope: !212, file: !3, line: 139, type: !5)
!218 = !DILocation(line: 138, column: 19, scope: !212)
!219 = !DILocation(line: 139, column: 2, scope: !212)
!220 = !DILocation(line: 139, column: 6, scope: !212)
!221 = !DILocation(line: 140, column: 9, scope: !212)
!222 = !DILocation(line: 140, column: 14, scope: !212, atomGroup: 1, atomRank: 2)
!223 = !DILocation(line: 140, column: 7, scope: !212, atomGroup: 1, atomRank: 1)
!224 = !DILocation(line: 141, column: 7, scope: !225)
!225 = distinct !DILexicalBlock(scope: !212, file: !3, line: 141, column: 7)
!226 = !DILocation(line: 141, column: 8, scope: !225, atomGroup: 2, atomRank: 2)
!227 = !DILocation(line: 141, column: 8, scope: !225, atomGroup: 2, atomRank: 1)
!228 = !DILocation(line: 142, column: 14, scope: !229)
!229 = distinct !DILexicalBlock(scope: !225, file: !3, line: 141, column: 15)
!230 = !DILocation(line: 142, column: 15, scope: !229)
!231 = !DILocation(line: 142, column: 6, scope: !229)
!232 = !DILocation(line: 143, column: 16, scope: !233)
!233 = distinct !DILexicalBlock(scope: !229, file: !3, line: 143, column: 6)
!234 = !DILocation(line: 143, column: 17, scope: !233, atomGroup: 3, atomRank: 2)
!235 = !DILocation(line: 143, column: 14, scope: !233, atomGroup: 3, atomRank: 1)
!236 = !DILocation(line: 143, column: 12, scope: !233)
!237 = !DILocation(line: 143, column: 21, scope: !238)
!238 = distinct !DILexicalBlock(scope: !233, file: !3, line: 143, column: 6)
!239 = !DILocation(line: 143, column: 23, scope: !238, atomGroup: 4, atomRank: 1)
!240 = !DILocation(line: 143, column: 6, scope: !233, atomGroup: 5, atomRank: 1)
!241 = !DILocation(line: 144, column: 20, scope: !242)
!242 = distinct !DILexicalBlock(scope: !238, file: !3, line: 143, column: 35)
!243 = !DILocation(line: 144, column: 10, scope: !242)
!244 = !DILocation(line: 144, column: 34, scope: !242)
!245 = !DILocation(line: 144, column: 24, scope: !242)
!246 = !DILocation(line: 144, column: 4, scope: !242)
!247 = !DILocation(line: 145, column: 12, scope: !242)
!248 = !DILocation(line: 145, column: 13, scope: !242)
!249 = !DILocation(line: 145, column: 4, scope: !242)
!250 = !DILocation(line: 146, column: 20, scope: !242)
!251 = !DILocation(line: 146, column: 10, scope: !242)
!252 = !DILocation(line: 146, column: 34, scope: !242)
!253 = !DILocation(line: 146, column: 24, scope: !242)
!254 = !DILocation(line: 146, column: 4, scope: !242)
!255 = !DILocation(line: 147, column: 3, scope: !242, atomGroup: 7, atomRank: 1)
!256 = !DILocation(line: 143, column: 30, scope: !238)
!257 = !DILocation(line: 143, column: 30, scope: !238, atomGroup: 6, atomRank: 2)
!258 = !DILocation(line: 143, column: 30, scope: !238, atomGroup: 6, atomRank: 1)
!259 = !DILocation(line: 143, column: 6, scope: !238)
!260 = distinct !{!260, !261, !262, !209}
!261 = !DILocation(line: 143, column: 6, scope: !233)
!262 = !DILocation(line: 147, column: 3, scope: !233)
!263 = !DILocation(line: 148, column: 5, scope: !229)
!264 = !DILocation(line: 149, column: 1, scope: !212)
!265 = !DILocation(line: 149, column: 1, scope: !212, atomGroup: 8, atomRank: 1)
!266 = distinct !DISubprogram(name: "Perm", scope: !3, file: !3, line: 151, type: !139, scopeLine: 151, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !267, keyInstructions: true)
!267 = !{!268}
!268 = !DILocalVariable(name: "i", scope: !266, file: !3, line: 152, type: !5)
!269 = !DILocation(line: 152, column: 5, scope: !266)
!270 = !DILocation(line: 152, column: 9, scope: !266)
!271 = !DILocation(line: 153, column: 10, scope: !266, atomGroup: 1, atomRank: 1)
!272 = !DILocation(line: 154, column: 13, scope: !273, atomGroup: 2, atomRank: 1)
!273 = distinct !DILexicalBlock(scope: !266, file: !3, line: 154, column: 5)
!274 = !DILocation(line: 154, column: 11, scope: !273)
!275 = !DILocation(line: 154, column: 18, scope: !276)
!276 = distinct !DILexicalBlock(scope: !273, file: !3, line: 154, column: 5)
!277 = !DILocation(line: 154, column: 20, scope: !276, atomGroup: 3, atomRank: 1)
!278 = !DILocation(line: 154, column: 5, scope: !273, atomGroup: 4, atomRank: 1)
!279 = !DILocation(line: 155, column: 3, scope: !280)
!280 = distinct !DILexicalBlock(scope: !276, file: !3, line: 154, column: 32)
!281 = !DILocation(line: 156, column: 3, scope: !280)
!282 = !DILocation(line: 157, column: 2, scope: !280, atomGroup: 6, atomRank: 1)
!283 = !DILocation(line: 154, column: 27, scope: !276)
!284 = !DILocation(line: 154, column: 27, scope: !276, atomGroup: 5, atomRank: 2)
!285 = !DILocation(line: 154, column: 27, scope: !276, atomGroup: 5, atomRank: 1)
!286 = !DILocation(line: 154, column: 5, scope: !276)
!287 = distinct !{!287, !288, !289, !209}
!288 = !DILocation(line: 154, column: 5, scope: !273)
!289 = !DILocation(line: 157, column: 2, scope: !273)
!290 = !DILocation(line: 158, column: 10, scope: !291)
!291 = distinct !DILexicalBlock(scope: !266, file: !3, line: 158, column: 10)
!292 = !DILocation(line: 158, column: 15, scope: !291, atomGroup: 7, atomRank: 2)
!293 = !DILocation(line: 158, column: 15, scope: !291, atomGroup: 7, atomRank: 1)
!294 = !DILocation(line: 159, column: 2, scope: !291)
!295 = !DILocation(line: 160, column: 17, scope: !266)
!296 = !DILocation(line: 160, column: 2, scope: !266)
!297 = !DILocation(line: 161, column: 1, scope: !266)
!298 = !DILocation(line: 161, column: 1, scope: !266, atomGroup: 8, atomRank: 1)
!299 = !DISubprogram(name: "printf", scope: !300, file: !300, line: 370, type: !301, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!300 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!301 = !DISubroutineType(types: !302)
!302 = !{!5, !303, null}
!303 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !304)
!304 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !305, size: 64)
!305 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !10)
!306 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 163, type: !146, scopeLine: 164, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !307, keyInstructions: true)
!307 = !{!308}
!308 = !DILocalVariable(name: "i", scope: !306, file: !3, line: 165, type: !5)
!309 = !DILocation(line: 165, column: 2, scope: !306)
!310 = !DILocation(line: 165, column: 6, scope: !306)
!311 = !DILocation(line: 166, column: 9, scope: !312, atomGroup: 1, atomRank: 1)
!312 = distinct !DILexicalBlock(scope: !306, file: !3, line: 166, column: 2)
!313 = !DILocation(line: 166, column: 7, scope: !312)
!314 = !DILocation(line: 166, column: 14, scope: !315)
!315 = distinct !DILexicalBlock(scope: !312, file: !3, line: 166, column: 2)
!316 = !DILocation(line: 166, column: 16, scope: !315, atomGroup: 2, atomRank: 1)
!317 = !DILocation(line: 166, column: 2, scope: !312, atomGroup: 3, atomRank: 1)
!318 = !DILocation(line: 166, column: 28, scope: !315)
!319 = !DILocation(line: 166, column: 28, scope: !315, atomGroup: 5, atomRank: 1)
!320 = !DILocation(line: 166, column: 24, scope: !315)
!321 = !DILocation(line: 166, column: 24, scope: !315, atomGroup: 4, atomRank: 2)
!322 = !DILocation(line: 166, column: 24, scope: !315, atomGroup: 4, atomRank: 1)
!323 = !DILocation(line: 166, column: 2, scope: !315)
!324 = distinct !{!324, !325, !326, !209}
!325 = !DILocation(line: 166, column: 2, scope: !312)
!326 = !DILocation(line: 166, column: 33, scope: !312)
!327 = !DILocation(line: 168, column: 1, scope: !306)
!328 = !DILocation(line: 167, column: 2, scope: !306, atomGroup: 7, atomRank: 1)
