; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Stanford/Perm.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
define dso_local void @Initrand() #0 !dbg !134 {
  store i64 74755, ptr @seed, align 8, !dbg !137
  ret void, !dbg !138
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @Rand() #0 !dbg !139 {
  %1 = load i64, ptr @seed, align 8, !dbg !141
  %2 = mul nsw i64 %1, 1309, !dbg !142
  %3 = add nsw i64 %2, 13849, !dbg !143
  %4 = and i64 %3, 65535, !dbg !144
  store i64 %4, ptr @seed, align 8, !dbg !145
  %5 = load i64, ptr @seed, align 8, !dbg !146
  %6 = trunc i64 %5 to i32, !dbg !147
  ret i32 %6, !dbg !148
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Swap(ptr noundef %0, ptr noundef %1) #0 !dbg !149 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !154, !DIExpression(), !155)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !156, !DIExpression(), !157)
    #dbg_declare(ptr %5, !158, !DIExpression(), !159)
  %6 = load ptr, ptr %3, align 8, !dbg !160
  %7 = load i32, ptr %6, align 4, !dbg !161
  store i32 %7, ptr %5, align 4, !dbg !162
  %8 = load ptr, ptr %4, align 8, !dbg !163
  %9 = load i32, ptr %8, align 4, !dbg !164
  %10 = load ptr, ptr %3, align 8, !dbg !165
  store i32 %9, ptr %10, align 4, !dbg !166
  %11 = load i32, ptr %5, align 4, !dbg !167
  %12 = load ptr, ptr %4, align 8, !dbg !168
  store i32 %11, ptr %12, align 4, !dbg !169
  ret void, !dbg !170
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Initialize() #0 !dbg !171 {
  %1 = alloca i32, align 4
    #dbg_declare(ptr %1, !172, !DIExpression(), !173)
  store i32 1, ptr %1, align 4, !dbg !174
  br label %2, !dbg !176

2:                                                ; preds = %11, %0
  %3 = load i32, ptr %1, align 4, !dbg !177
  %4 = icmp sle i32 %3, 7, !dbg !179
  br i1 %4, label %5, label %14, !dbg !180

5:                                                ; preds = %2
  %6 = load i32, ptr %1, align 4, !dbg !181
  %7 = sub nsw i32 %6, 1, !dbg !183
  %8 = load i32, ptr %1, align 4, !dbg !184
  %9 = sext i32 %8 to i64, !dbg !185
  %10 = getelementptr inbounds [11 x i32], ptr @permarray, i64 0, i64 %9, !dbg !185
  store i32 %7, ptr %10, align 4, !dbg !186
  br label %11, !dbg !187

11:                                               ; preds = %5
  %12 = load i32, ptr %1, align 4, !dbg !188
  %13 = add nsw i32 %12, 1, !dbg !188
  store i32 %13, ptr %1, align 4, !dbg !188
  br label %2, !dbg !189, !llvm.loop !190

14:                                               ; preds = %2
  ret void, !dbg !193
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Permute(i32 noundef %0) #0 !dbg !194 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !197, !DIExpression(), !198)
    #dbg_declare(ptr %3, !199, !DIExpression(), !200)
  %4 = load i32, ptr @pctr, align 4, !dbg !201
  %5 = add i32 %4, 1, !dbg !202
  store i32 %5, ptr @pctr, align 4, !dbg !203
  %6 = load i32, ptr %2, align 4, !dbg !204
  %7 = icmp ne i32 %6, 1, !dbg !206
  br i1 %7, label %8, label %35, !dbg !206

8:                                                ; preds = %1
  %9 = load i32, ptr %2, align 4, !dbg !207
  %10 = sub nsw i32 %9, 1, !dbg !209
  call void @Permute(i32 noundef %10), !dbg !210
  %11 = load i32, ptr %2, align 4, !dbg !211
  %12 = sub nsw i32 %11, 1, !dbg !213
  store i32 %12, ptr %3, align 4, !dbg !214
  br label %13, !dbg !215

13:                                               ; preds = %31, %8
  %14 = load i32, ptr %3, align 4, !dbg !216
  %15 = icmp sge i32 %14, 1, !dbg !218
  br i1 %15, label %16, label %34, !dbg !219

16:                                               ; preds = %13
  %17 = load i32, ptr %2, align 4, !dbg !220
  %18 = sext i32 %17 to i64, !dbg !222
  %19 = getelementptr inbounds [11 x i32], ptr @permarray, i64 0, i64 %18, !dbg !222
  %20 = load i32, ptr %3, align 4, !dbg !223
  %21 = sext i32 %20 to i64, !dbg !224
  %22 = getelementptr inbounds [11 x i32], ptr @permarray, i64 0, i64 %21, !dbg !224
  call void @Swap(ptr noundef %19, ptr noundef %22), !dbg !225
  %23 = load i32, ptr %2, align 4, !dbg !226
  %24 = sub nsw i32 %23, 1, !dbg !227
  call void @Permute(i32 noundef %24), !dbg !228
  %25 = load i32, ptr %2, align 4, !dbg !229
  %26 = sext i32 %25 to i64, !dbg !230
  %27 = getelementptr inbounds [11 x i32], ptr @permarray, i64 0, i64 %26, !dbg !230
  %28 = load i32, ptr %3, align 4, !dbg !231
  %29 = sext i32 %28 to i64, !dbg !232
  %30 = getelementptr inbounds [11 x i32], ptr @permarray, i64 0, i64 %29, !dbg !232
  call void @Swap(ptr noundef %27, ptr noundef %30), !dbg !233
  br label %31, !dbg !234

31:                                               ; preds = %16
  %32 = load i32, ptr %3, align 4, !dbg !235
  %33 = add nsw i32 %32, -1, !dbg !235
  store i32 %33, ptr %3, align 4, !dbg !235
  br label %13, !dbg !236, !llvm.loop !237

34:                                               ; preds = %13
  br label %35, !dbg !239

35:                                               ; preds = %34, %1
  ret void, !dbg !240
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @Perm() #0 !dbg !241 {
  %1 = alloca i32, align 4
    #dbg_declare(ptr %1, !242, !DIExpression(), !243)
  store i32 0, ptr @pctr, align 4, !dbg !244
  store i32 1, ptr %1, align 4, !dbg !245
  br label %2, !dbg !247

2:                                                ; preds = %6, %0
  %3 = load i32, ptr %1, align 4, !dbg !248
  %4 = icmp sle i32 %3, 5, !dbg !250
  br i1 %4, label %5, label %9, !dbg !251

5:                                                ; preds = %2
  call void @Initialize(), !dbg !252
  call void @Permute(i32 noundef 7), !dbg !254
  br label %6, !dbg !255

6:                                                ; preds = %5
  %7 = load i32, ptr %1, align 4, !dbg !256
  %8 = add nsw i32 %7, 1, !dbg !256
  store i32 %8, ptr %1, align 4, !dbg !256
  br label %2, !dbg !257, !llvm.loop !258

9:                                                ; preds = %2
  %10 = load i32, ptr @pctr, align 4, !dbg !260
  %11 = icmp ne i32 %10, 43300, !dbg !262
  br i1 %11, label %12, label %14, !dbg !262

12:                                               ; preds = %9
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !263
  br label %14, !dbg !263

14:                                               ; preds = %12, %9
  %15 = load i32, ptr @pctr, align 4, !dbg !264
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %15), !dbg !265
  ret void, !dbg !266
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !267 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !268, !DIExpression(), !269)
  store i32 0, ptr %2, align 4, !dbg !270
  br label %3, !dbg !272

3:                                                ; preds = %7, %0
  %4 = load i32, ptr %2, align 4, !dbg !273
  %5 = icmp slt i32 %4, 100, !dbg !275
  br i1 %5, label %6, label %10, !dbg !276

6:                                                ; preds = %3
  call void @Perm(), !dbg !277
  br label %7, !dbg !277

7:                                                ; preds = %6
  %8 = load i32, ptr %2, align 4, !dbg !278
  %9 = add nsw i32 %8, 1, !dbg !278
  store i32 %9, ptr %2, align 4, !dbg !278
  br label %3, !dbg !279, !llvm.loop !280

10:                                               ; preds = %3
  ret i32 0, !dbg !282
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!127, !128, !129, !130, !131, !132}
!llvm.ident = !{!133}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "seed", scope: !2, file: !3, line: 84, type: !126, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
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
!132 = !{i32 7, !"frame-pointer", i32 2}
!133 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!134 = distinct !DISubprogram(name: "Initrand", scope: !3, file: !3, line: 115, type: !135, scopeLine: 115, spFlags: DISPFlagDefinition, unit: !2)
!135 = !DISubroutineType(types: !136)
!136 = !{null}
!137 = !DILocation(line: 116, column: 10, scope: !134)
!138 = !DILocation(line: 117, column: 1, scope: !134)
!139 = distinct !DISubprogram(name: "Rand", scope: !3, file: !3, line: 119, type: !140, scopeLine: 119, spFlags: DISPFlagDefinition, unit: !2)
!140 = !DISubroutineType(types: !4)
!141 = !DILocation(line: 120, column: 13, scope: !139)
!142 = !DILocation(line: 120, column: 18, scope: !139)
!143 = !DILocation(line: 120, column: 26, scope: !139)
!144 = !DILocation(line: 120, column: 36, scope: !139)
!145 = !DILocation(line: 120, column: 10, scope: !139)
!146 = !DILocation(line: 121, column: 18, scope: !139)
!147 = !DILocation(line: 121, column: 13, scope: !139)
!148 = !DILocation(line: 121, column: 5, scope: !139)
!149 = distinct !DISubprogram(name: "Swap", scope: !3, file: !3, line: 126, type: !150, scopeLine: 126, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !153)
!150 = !DISubroutineType(types: !151)
!151 = !{null, !152, !152}
!152 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !5, size: 64)
!153 = !{}
!154 = !DILocalVariable(name: "a", arg: 1, scope: !149, file: !3, line: 126, type: !152)
!155 = !DILocation(line: 126, column: 18, scope: !149)
!156 = !DILocalVariable(name: "b", arg: 2, scope: !149, file: !3, line: 126, type: !152)
!157 = !DILocation(line: 126, column: 26, scope: !149)
!158 = !DILocalVariable(name: "t", scope: !149, file: !3, line: 127, type: !5)
!159 = !DILocation(line: 127, column: 6, scope: !149)
!160 = !DILocation(line: 128, column: 7, scope: !149)
!161 = !DILocation(line: 128, column: 6, scope: !149)
!162 = !DILocation(line: 128, column: 4, scope: !149)
!163 = !DILocation(line: 128, column: 17, scope: !149)
!164 = !DILocation(line: 128, column: 16, scope: !149)
!165 = !DILocation(line: 128, column: 12, scope: !149)
!166 = !DILocation(line: 128, column: 14, scope: !149)
!167 = !DILocation(line: 128, column: 26, scope: !149)
!168 = !DILocation(line: 128, column: 22, scope: !149)
!169 = !DILocation(line: 128, column: 24, scope: !149)
!170 = !DILocation(line: 129, column: 1, scope: !149)
!171 = distinct !DISubprogram(name: "Initialize", scope: !3, file: !3, line: 131, type: !135, scopeLine: 131, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !153)
!172 = !DILocalVariable(name: "i", scope: !171, file: !3, line: 132, type: !5)
!173 = !DILocation(line: 132, column: 6, scope: !171)
!174 = !DILocation(line: 133, column: 10, scope: !175)
!175 = distinct !DILexicalBlock(scope: !171, file: !3, line: 133, column: 2)
!176 = !DILocation(line: 133, column: 8, scope: !175)
!177 = !DILocation(line: 133, column: 15, scope: !178)
!178 = distinct !DILexicalBlock(scope: !175, file: !3, line: 133, column: 2)
!179 = !DILocation(line: 133, column: 17, scope: !178)
!180 = !DILocation(line: 133, column: 2, scope: !175)
!181 = !DILocation(line: 134, column: 19, scope: !182)
!182 = distinct !DILexicalBlock(scope: !178, file: !3, line: 133, column: 29)
!183 = !DILocation(line: 134, column: 20, scope: !182)
!184 = !DILocation(line: 134, column: 16, scope: !182)
!185 = !DILocation(line: 134, column: 6, scope: !182)
!186 = !DILocation(line: 134, column: 18, scope: !182)
!187 = !DILocation(line: 135, column: 2, scope: !182)
!188 = !DILocation(line: 133, column: 24, scope: !178)
!189 = !DILocation(line: 133, column: 2, scope: !178)
!190 = distinct !{!190, !180, !191, !192}
!191 = !DILocation(line: 135, column: 2, scope: !175)
!192 = !{!"llvm.loop.mustprogress"}
!193 = !DILocation(line: 136, column: 1, scope: !171)
!194 = distinct !DISubprogram(name: "Permute", scope: !3, file: !3, line: 138, type: !195, scopeLine: 138, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !153)
!195 = !DISubroutineType(types: !196)
!196 = !{null, !5}
!197 = !DILocalVariable(name: "n", arg: 1, scope: !194, file: !3, line: 138, type: !5)
!198 = !DILocation(line: 138, column: 19, scope: !194)
!199 = !DILocalVariable(name: "k", scope: !194, file: !3, line: 139, type: !5)
!200 = !DILocation(line: 139, column: 6, scope: !194)
!201 = !DILocation(line: 140, column: 9, scope: !194)
!202 = !DILocation(line: 140, column: 14, scope: !194)
!203 = !DILocation(line: 140, column: 7, scope: !194)
!204 = !DILocation(line: 141, column: 7, scope: !205)
!205 = distinct !DILexicalBlock(scope: !194, file: !3, line: 141, column: 7)
!206 = !DILocation(line: 141, column: 8, scope: !205)
!207 = !DILocation(line: 142, column: 14, scope: !208)
!208 = distinct !DILexicalBlock(scope: !205, file: !3, line: 141, column: 15)
!209 = !DILocation(line: 142, column: 15, scope: !208)
!210 = !DILocation(line: 142, column: 6, scope: !208)
!211 = !DILocation(line: 143, column: 16, scope: !212)
!212 = distinct !DILexicalBlock(scope: !208, file: !3, line: 143, column: 6)
!213 = !DILocation(line: 143, column: 17, scope: !212)
!214 = !DILocation(line: 143, column: 14, scope: !212)
!215 = !DILocation(line: 143, column: 12, scope: !212)
!216 = !DILocation(line: 143, column: 21, scope: !217)
!217 = distinct !DILexicalBlock(scope: !212, file: !3, line: 143, column: 6)
!218 = !DILocation(line: 143, column: 23, scope: !217)
!219 = !DILocation(line: 143, column: 6, scope: !212)
!220 = !DILocation(line: 144, column: 20, scope: !221)
!221 = distinct !DILexicalBlock(scope: !217, file: !3, line: 143, column: 35)
!222 = !DILocation(line: 144, column: 10, scope: !221)
!223 = !DILocation(line: 144, column: 34, scope: !221)
!224 = !DILocation(line: 144, column: 24, scope: !221)
!225 = !DILocation(line: 144, column: 4, scope: !221)
!226 = !DILocation(line: 145, column: 12, scope: !221)
!227 = !DILocation(line: 145, column: 13, scope: !221)
!228 = !DILocation(line: 145, column: 4, scope: !221)
!229 = !DILocation(line: 146, column: 20, scope: !221)
!230 = !DILocation(line: 146, column: 10, scope: !221)
!231 = !DILocation(line: 146, column: 34, scope: !221)
!232 = !DILocation(line: 146, column: 24, scope: !221)
!233 = !DILocation(line: 146, column: 4, scope: !221)
!234 = !DILocation(line: 147, column: 3, scope: !221)
!235 = !DILocation(line: 143, column: 30, scope: !217)
!236 = !DILocation(line: 143, column: 6, scope: !217)
!237 = distinct !{!237, !219, !238, !192}
!238 = !DILocation(line: 147, column: 3, scope: !212)
!239 = !DILocation(line: 148, column: 5, scope: !208)
!240 = !DILocation(line: 149, column: 1, scope: !194)
!241 = distinct !DISubprogram(name: "Perm", scope: !3, file: !3, line: 151, type: !135, scopeLine: 151, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !153)
!242 = !DILocalVariable(name: "i", scope: !241, file: !3, line: 152, type: !5)
!243 = !DILocation(line: 152, column: 9, scope: !241)
!244 = !DILocation(line: 153, column: 10, scope: !241)
!245 = !DILocation(line: 154, column: 13, scope: !246)
!246 = distinct !DILexicalBlock(scope: !241, file: !3, line: 154, column: 5)
!247 = !DILocation(line: 154, column: 11, scope: !246)
!248 = !DILocation(line: 154, column: 18, scope: !249)
!249 = distinct !DILexicalBlock(scope: !246, file: !3, line: 154, column: 5)
!250 = !DILocation(line: 154, column: 20, scope: !249)
!251 = !DILocation(line: 154, column: 5, scope: !246)
!252 = !DILocation(line: 155, column: 3, scope: !253)
!253 = distinct !DILexicalBlock(scope: !249, file: !3, line: 154, column: 32)
!254 = !DILocation(line: 156, column: 3, scope: !253)
!255 = !DILocation(line: 157, column: 2, scope: !253)
!256 = !DILocation(line: 154, column: 27, scope: !249)
!257 = !DILocation(line: 154, column: 5, scope: !249)
!258 = distinct !{!258, !251, !259, !192}
!259 = !DILocation(line: 157, column: 2, scope: !246)
!260 = !DILocation(line: 158, column: 10, scope: !261)
!261 = distinct !DILexicalBlock(scope: !241, file: !3, line: 158, column: 10)
!262 = !DILocation(line: 158, column: 15, scope: !261)
!263 = !DILocation(line: 159, column: 2, scope: !261)
!264 = !DILocation(line: 160, column: 17, scope: !241)
!265 = !DILocation(line: 160, column: 2, scope: !241)
!266 = !DILocation(line: 161, column: 1, scope: !241)
!267 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 163, type: !140, scopeLine: 164, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !153)
!268 = !DILocalVariable(name: "i", scope: !267, file: !3, line: 165, type: !5)
!269 = !DILocation(line: 165, column: 6, scope: !267)
!270 = !DILocation(line: 166, column: 9, scope: !271)
!271 = distinct !DILexicalBlock(scope: !267, file: !3, line: 166, column: 2)
!272 = !DILocation(line: 166, column: 7, scope: !271)
!273 = !DILocation(line: 166, column: 14, scope: !274)
!274 = distinct !DILexicalBlock(scope: !271, file: !3, line: 166, column: 2)
!275 = !DILocation(line: 166, column: 16, scope: !274)
!276 = !DILocation(line: 166, column: 2, scope: !271)
!277 = !DILocation(line: 166, column: 28, scope: !274)
!278 = !DILocation(line: 166, column: 24, scope: !274)
!279 = !DILocation(line: 166, column: 2, scope: !274)
!280 = distinct !{!280, !276, !281, !192}
!281 = !DILocation(line: 166, column: 33, scope: !271)
!282 = !DILocation(line: 167, column: 2, scope: !267)
