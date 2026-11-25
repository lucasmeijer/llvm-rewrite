; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-010.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-010.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-010.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@v = dso_local global i32 0, align 4, !dbg !0
@w = dso_local global i32 0, align 4, !dbg !63
@z = dso_local global i32 0, align 4, !dbg !61
@y = dso_local global i32 0, align 4, !dbg !59
@p = dso_local global ptr null, align 8, !dbg !56
@x = dso_local global i32 0, align 4, !dbg !54
@e = dso_local global i32 0, align 4, !dbg !51
@c = dso_local global i8 0, align 1, !dbg !46
@f = dso_local global i32 0, align 4, !dbg !44
@d = dso_local global i32 0, align 4, !dbg !42
@b = dso_local global i32 0, align 4, !dbg !40
@a = dso_local global ptr null, align 8, !dbg !32
@.str = private unnamed_addr constant [8 x i8] c"b = %i\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [10 x i8] c"c = %hhi\0A\00", align 1, !dbg !11
@.str.2 = private unnamed_addr constant [8 x i8] c"d = %i\0A\00", align 1, !dbg !16
@.str.3 = private unnamed_addr constant [8 x i8] c"x = %i\0A\00", align 1, !dbg !18
@.str.4 = private unnamed_addr constant [8 x i8] c"e = %i\0A\00", align 1, !dbg !20
@.str.5 = private unnamed_addr constant [8 x i8] c"y = %i\0A\00", align 1, !dbg !22
@.str.6 = private unnamed_addr constant [8 x i8] c"z = %i\0A\00", align 1, !dbg !24
@.str.7 = private unnamed_addr constant [8 x i8] c"v = %i\0A\00", align 1, !dbg !26
@.str.8 = private unnamed_addr constant [8 x i8] c"f = %i\0A\00", align 1, !dbg !28
@.str.9 = private unnamed_addr constant [8 x i8] c"w = %i\0A\00", align 1, !dbg !30

; Function Attrs: nounwind uwtable
define dso_local void @k() #0 !dbg !76 {
  %1 = call i32 @j(), !dbg !79
  store i32 %1, ptr @v, align 4, !dbg !80, !tbaa !81
  ret void, !dbg !82
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !83 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i8, align 1
  %7 = alloca i8, align 1
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i8, align 1
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !101
    #dbg_declare(ptr %2, !87, !DIExpression(), !102)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !103
    #dbg_declare(ptr %3, !88, !DIExpression(), !104)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !105
    #dbg_declare(ptr %4, !89, !DIExpression(), !106)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !107
    #dbg_declare(ptr %5, !90, !DIExpression(), !108)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !109
    #dbg_declare(ptr %6, !91, !DIExpression(), !110)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !111
    #dbg_declare(ptr %7, !92, !DIExpression(), !112)
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !113
    #dbg_declare(ptr %8, !93, !DIExpression(), !114)
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !115
    #dbg_declare(ptr %9, !94, !DIExpression(), !116)
  call void @llvm.lifetime.start.p0(ptr %10) #3, !dbg !117
    #dbg_declare(ptr %10, !95, !DIExpression(), !118)
  call void @llvm.lifetime.start.p0(ptr %11) #3, !dbg !119
    #dbg_declare(ptr %11, !96, !DIExpression(), !120)
  call void @llvm.lifetime.start.p0(ptr %12) #3, !dbg !121
    #dbg_declare(ptr %12, !97, !DIExpression(), !122)
  call void @llvm.lifetime.start.p0(ptr %13) #3, !dbg !123
    #dbg_declare(ptr %13, !98, !DIExpression(), !124)
  call void @llvm.lifetime.start.p0(ptr %14) #3, !dbg !125
    #dbg_declare(ptr %14, !99, !DIExpression(), !126)
  call void @llvm.lifetime.start.p0(ptr %15) #3, !dbg !127
    #dbg_declare(ptr %15, !100, !DIExpression(), !128)
  store i32 0, ptr %14, align 4, !dbg !129, !tbaa !81
  store i32 0, ptr %13, align 4, !dbg !130, !tbaa !81
  store i32 0, ptr %12, align 4, !dbg !131, !tbaa !81
  store i32 0, ptr %11, align 4, !dbg !132, !tbaa !81
  store i8 0, ptr %10, align 1, !dbg !133, !tbaa !134
  store i32 0, ptr %9, align 4, !dbg !135, !tbaa !81
  store i32 0, ptr %8, align 4, !dbg !136, !tbaa !81
  store i8 5, ptr %6, align 1, !dbg !137, !tbaa !134
  store i32 0, ptr %5, align 4, !dbg !138, !tbaa !81
  store i32 0, ptr %4, align 4, !dbg !139, !tbaa !81
  store i32 0, ptr %3, align 4, !dbg !140, !tbaa !81
  store i32 0, ptr %2, align 4, !dbg !141, !tbaa !81
  %16 = load i32, ptr %14, align 4, !dbg !142, !tbaa !81
  store i32 %16, ptr %15, align 4, !dbg !143, !tbaa !81
  %17 = load i8, ptr %6, align 1, !dbg !144, !tbaa !134
  store i8 %17, ptr %7, align 1, !dbg !145, !tbaa !134
  %18 = load i32, ptr %2, align 4, !dbg !146, !tbaa !81
  store i32 %18, ptr @v, align 4, !dbg !147, !tbaa !81
  %19 = load i32, ptr %3, align 4, !dbg !148, !tbaa !81
  store i32 %19, ptr @w, align 4, !dbg !149, !tbaa !81
  %20 = load i32, ptr %4, align 4, !dbg !150, !tbaa !81
  store i32 %20, ptr @z, align 4, !dbg !151, !tbaa !81
  %21 = load i32, ptr %5, align 4, !dbg !152, !tbaa !81
  store i32 %21, ptr @y, align 4, !dbg !153, !tbaa !81
  store ptr %7, ptr @p, align 8, !dbg !154, !tbaa !155
  %22 = load i32, ptr %8, align 4, !dbg !158, !tbaa !81
  store i32 %22, ptr @x, align 4, !dbg !159, !tbaa !81
  %23 = load i32, ptr %9, align 4, !dbg !160, !tbaa !81
  store volatile i32 %23, ptr @e, align 4, !dbg !161, !tbaa !81
  %24 = load i8, ptr %10, align 1, !dbg !162, !tbaa !134
  store i8 %24, ptr @c, align 1, !dbg !163, !tbaa !134
  %25 = load i32, ptr %11, align 4, !dbg !164, !tbaa !81
  store i32 %25, ptr @f, align 4, !dbg !165, !tbaa !81
  %26 = load i32, ptr %12, align 4, !dbg !166, !tbaa !81
  store i32 %26, ptr @d, align 4, !dbg !167, !tbaa !81
  %27 = load i32, ptr %13, align 4, !dbg !168, !tbaa !81
  store i32 %27, ptr @b, align 4, !dbg !169, !tbaa !81
  store ptr %15, ptr @a, align 8, !dbg !170, !tbaa !171
  call void @k(), !dbg !173
  %28 = load i32, ptr @b, align 4, !dbg !174, !tbaa !81
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %28), !dbg !175
  %30 = load i8, ptr @c, align 1, !dbg !176, !tbaa !134
  %31 = sext i8 %30 to i32, !dbg !176
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %31), !dbg !177
  %33 = load i32, ptr @d, align 4, !dbg !178, !tbaa !81
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %33), !dbg !179
  %35 = load i32, ptr @x, align 4, !dbg !180, !tbaa !81
  %36 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %35), !dbg !181
  %37 = load volatile i32, ptr @e, align 4, !dbg !182, !tbaa !81
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %37), !dbg !183
  %39 = load i32, ptr @y, align 4, !dbg !184, !tbaa !81
  %40 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %39), !dbg !185
  %41 = load i32, ptr @z, align 4, !dbg !186, !tbaa !81
  %42 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %41), !dbg !187
  %43 = load i32, ptr @v, align 4, !dbg !188, !tbaa !81
  %44 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %43), !dbg !189
  %45 = load i32, ptr @f, align 4, !dbg !190, !tbaa !81
  %46 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %45), !dbg !191
  %47 = load i32, ptr @w, align 4, !dbg !192, !tbaa !81
  %48 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef %47), !dbg !193
  call void @llvm.lifetime.end.p0(ptr %15) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %14) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %13) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %12) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %11) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %10) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !194
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !194
  ret i32 0, !dbg !195
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !196 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @j() #0 !dbg !203 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  call void @llvm.lifetime.start.p0(ptr %1) #3, !dbg !216
    #dbg_declare(ptr %1, !207, !DIExpression(), !217)
  store i32 5, ptr %1, align 4, !dbg !218, !tbaa !81
  %4 = load i32, ptr %1, align 4, !dbg !219, !tbaa !81
  store i32 %4, ptr @x, align 4, !dbg !220, !tbaa !81
  br label %5, !dbg !221

5:                                                ; preds = %27, %0
  %6 = load i32, ptr @b, align 4, !dbg !222, !tbaa !81
  %7 = icmp ne i32 %6, 0, !dbg !223
  br i1 %7, label %8, label %29, !dbg !224

8:                                                ; preds = %5
  store i32 0, ptr @f, align 4, !dbg !225, !tbaa !81
  br label %9, !dbg !226

9:                                                ; preds = %24, %8
  %10 = load i32, ptr @f, align 4, !dbg !227, !tbaa !81
  %11 = icmp sle i32 %10, 9, !dbg !228
  br i1 %11, label %12, label %27, !dbg !229

12:                                               ; preds = %9
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !230
    #dbg_declare(ptr %2, !208, !DIExpression(), !231)
  store ptr %1, ptr %2, align 8, !dbg !232, !tbaa !171
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !233
    #dbg_declare(ptr %3, !215, !DIExpression(), !234)
  store ptr @c, ptr %3, align 8, !dbg !235, !tbaa !155
  %13 = load ptr, ptr %3, align 8, !dbg !236, !tbaa !155
  store ptr %13, ptr @p, align 8, !dbg !237, !tbaa !155
  %14 = load ptr, ptr %2, align 8, !dbg !238, !tbaa !171
  %15 = load i32, ptr %14, align 4, !dbg !239, !tbaa !81
  %16 = add nsw i32 %15, 1, !dbg !240
  store i32 %16, ptr %14, align 4, !dbg !241, !tbaa !81
  %17 = icmp ne i32 %15, 0, !dbg !242
  br i1 %17, label %18, label %20, !dbg !243

18:                                               ; preds = %12
  %19 = load ptr, ptr %3, align 8, !dbg !244, !tbaa !155
  store i8 0, ptr %19, align 1, !dbg !245, !tbaa !134
  br label %20

20:                                               ; preds = %18, %12
  %21 = phi i1 [ false, %12 ], [ false, %18 ], !dbg !246
  %22 = zext i1 %21 to i32, !dbg !247
  store i32 %22, ptr @y, align 4, !dbg !248, !tbaa !81
  %23 = load volatile i32, ptr @e, align 4, !dbg !249, !tbaa !81
  store i32 %23, ptr @z, align 4, !dbg !250, !tbaa !81
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !251
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !251
  br label %24, !dbg !252

24:                                               ; preds = %20
  %25 = load i32, ptr @f, align 4, !dbg !253, !tbaa !81
  %26 = add nsw i32 %25, 1, !dbg !254
  store i32 %26, ptr @f, align 4, !dbg !255, !tbaa !81
  br label %9, !dbg !256, !llvm.loop !257

27:                                               ; preds = %9
  %28 = load ptr, ptr @a, align 8, !dbg !261, !tbaa !171
  store i32 0, ptr %28, align 4, !dbg !262, !tbaa !81
  br label %5, !dbg !263, !llvm.loop !264

29:                                               ; preds = %5
  %30 = load i32, ptr @d, align 4, !dbg !267, !tbaa !81
  store i32 %30, ptr @w, align 4, !dbg !269, !tbaa !81
  %31 = load i32, ptr @w, align 4, !dbg !270, !tbaa !81
  call void @llvm.lifetime.end.p0(ptr %1) #3, !dbg !271
  ret i32 %31, !dbg !272
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!65, !66, !67, !68, !69}
!llvm.ident = !{!70}
!llvm.errno.tbaa = !{!71}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "v", scope: !2, file: !3, line: 35, type: !35, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2020-01-06-coverage-010.c", directory: ".", checksumkind: CSK_MD5, checksum: "5a4b5b5f666ea6e598ae090aba550bb9")
!4 = !{!5, !11, !16, !18, !20, !22, !24, !26, !28, !30, !32, !40, !42, !44, !46, !51, !54, !56, !59, !61, !63, !0}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 84, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 64, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 8)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 85, type: !13, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 80, elements: !14)
!14 = !{!15}
!15 = !DISubrange(count: 10)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !3, line: 86, type: !7, isLocal: true, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(scope: null, file: !3, line: 87, type: !7, isLocal: true, isDefinition: true)
!20 = !DIGlobalVariableExpression(var: !21, expr: !DIExpression())
!21 = distinct !DIGlobalVariable(scope: null, file: !3, line: 88, type: !7, isLocal: true, isDefinition: true)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !3, line: 89, type: !7, isLocal: true, isDefinition: true)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !3, line: 90, type: !7, isLocal: true, isDefinition: true)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(scope: null, file: !3, line: 91, type: !7, isLocal: true, isDefinition: true)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(scope: null, file: !3, line: 92, type: !7, isLocal: true, isDefinition: true)
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(scope: null, file: !3, line: 93, type: !7, isLocal: true, isDefinition: true)
!32 = !DIGlobalVariableExpression(var: !33, expr: !DIExpression())
!33 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 5, type: !34, isLocal: false, isDefinition: true)
!34 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !35, size: 64)
!35 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !36, line: 26, baseType: !37)
!36 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "10d5fe006d042c979d10252beb26dc83")
!37 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !38, line: 41, baseType: !39)
!38 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!39 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!40 = !DIGlobalVariableExpression(var: !41, expr: !DIExpression())
!41 = distinct !DIGlobalVariable(name: "b", scope: !2, file: !3, line: 6, type: !35, isLocal: false, isDefinition: true)
!42 = !DIGlobalVariableExpression(var: !43, expr: !DIExpression())
!43 = distinct !DIGlobalVariable(name: "d", scope: !2, file: !3, line: 6, type: !35, isLocal: false, isDefinition: true)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(name: "f", scope: !2, file: !3, line: 6, type: !35, isLocal: false, isDefinition: true)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(name: "c", scope: !2, file: !3, line: 7, type: !48, isLocal: false, isDefinition: true)
!48 = !DIDerivedType(tag: DW_TAG_typedef, name: "int8_t", file: !36, line: 24, baseType: !49)
!49 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int8_t", file: !38, line: 37, baseType: !50)
!50 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!51 = !DIGlobalVariableExpression(var: !52, expr: !DIExpression())
!52 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 8, type: !53, isLocal: false, isDefinition: true)
!53 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !35)
!54 = !DIGlobalVariableExpression(var: !55, expr: !DIExpression())
!55 = distinct !DIGlobalVariable(name: "x", scope: !2, file: !3, line: 9, type: !35, isLocal: false, isDefinition: true)
!56 = !DIGlobalVariableExpression(var: !57, expr: !DIExpression())
!57 = distinct !DIGlobalVariable(name: "p", scope: !2, file: !3, line: 10, type: !58, isLocal: false, isDefinition: true)
!58 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !48, size: 64)
!59 = !DIGlobalVariableExpression(var: !60, expr: !DIExpression())
!60 = distinct !DIGlobalVariable(name: "y", scope: !2, file: !3, line: 11, type: !35, isLocal: false, isDefinition: true)
!61 = !DIGlobalVariableExpression(var: !62, expr: !DIExpression())
!62 = distinct !DIGlobalVariable(name: "z", scope: !2, file: !3, line: 12, type: !35, isLocal: false, isDefinition: true)
!63 = !DIGlobalVariableExpression(var: !64, expr: !DIExpression())
!64 = distinct !DIGlobalVariable(name: "w", scope: !2, file: !3, line: 13, type: !35, isLocal: false, isDefinition: true)
!65 = !{i32 7, !"Dwarf Version", i32 5}
!66 = !{i32 2, !"Debug Info Version", i32 3}
!67 = !{i32 8, !"PIC Level", i32 2}
!68 = !{i32 7, !"PIE Level", i32 2}
!69 = !{i32 7, !"uwtable", i32 2}
!70 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!71 = !{!72, !73, i64 0}
!72 = !{!"__libc_errno", !73, i64 0}
!73 = !{!"int", !74, i64 0}
!74 = !{!"omnipotent char", !75, i64 0}
!75 = !{!"Simple C/C++ TBAA"}
!76 = distinct !DISubprogram(name: "k", scope: !3, file: !3, line: 37, type: !77, scopeLine: 37, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!77 = !DISubroutineType(types: !78)
!78 = !{null}
!79 = !DILocation(line: 37, column: 16, scope: !76, atomGroup: 1, atomRank: 2)
!80 = !DILocation(line: 37, column: 14, scope: !76, atomGroup: 1, atomRank: 1)
!81 = !{!73, !73, i64 0}
!82 = !DILocation(line: 37, column: 21, scope: !76, atomGroup: 2, atomRank: 1)
!83 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 39, type: !84, scopeLine: 39, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !86, keyInstructions: true)
!84 = !DISubroutineType(types: !85)
!85 = !{!39}
!86 = !{!87, !88, !89, !90, !91, !92, !93, !94, !95, !96, !97, !98, !99, !100}
!87 = !DILocalVariable(name: "val_12", scope: !83, file: !3, line: 40, type: !35)
!88 = !DILocalVariable(name: "val_11", scope: !83, file: !3, line: 41, type: !35)
!89 = !DILocalVariable(name: "val_10", scope: !83, file: !3, line: 42, type: !35)
!90 = !DILocalVariable(name: "val_9", scope: !83, file: !3, line: 43, type: !35)
!91 = !DILocalVariable(name: "val_8", scope: !83, file: !3, line: 44, type: !48)
!92 = !DILocalVariable(name: "temp_2", scope: !83, file: !3, line: 45, type: !48)
!93 = !DILocalVariable(name: "val_7", scope: !83, file: !3, line: 46, type: !35)
!94 = !DILocalVariable(name: "val_6", scope: !83, file: !3, line: 47, type: !35)
!95 = !DILocalVariable(name: "val_5", scope: !83, file: !3, line: 48, type: !48)
!96 = !DILocalVariable(name: "val_4", scope: !83, file: !3, line: 49, type: !35)
!97 = !DILocalVariable(name: "val_3", scope: !83, file: !3, line: 50, type: !35)
!98 = !DILocalVariable(name: "val_2", scope: !83, file: !3, line: 51, type: !35)
!99 = !DILocalVariable(name: "val_1", scope: !83, file: !3, line: 52, type: !35)
!100 = !DILocalVariable(name: "temp_1", scope: !83, file: !3, line: 53, type: !35)
!101 = !DILocation(line: 40, column: 3, scope: !83)
!102 = !DILocation(line: 40, column: 11, scope: !83)
!103 = !DILocation(line: 41, column: 3, scope: !83)
!104 = !DILocation(line: 41, column: 11, scope: !83)
!105 = !DILocation(line: 42, column: 3, scope: !83)
!106 = !DILocation(line: 42, column: 11, scope: !83)
!107 = !DILocation(line: 43, column: 3, scope: !83)
!108 = !DILocation(line: 43, column: 11, scope: !83)
!109 = !DILocation(line: 44, column: 3, scope: !83)
!110 = !DILocation(line: 44, column: 10, scope: !83)
!111 = !DILocation(line: 45, column: 3, scope: !83)
!112 = !DILocation(line: 45, column: 10, scope: !83)
!113 = !DILocation(line: 46, column: 3, scope: !83)
!114 = !DILocation(line: 46, column: 11, scope: !83)
!115 = !DILocation(line: 47, column: 3, scope: !83)
!116 = !DILocation(line: 47, column: 11, scope: !83)
!117 = !DILocation(line: 48, column: 3, scope: !83)
!118 = !DILocation(line: 48, column: 10, scope: !83)
!119 = !DILocation(line: 49, column: 3, scope: !83)
!120 = !DILocation(line: 49, column: 11, scope: !83)
!121 = !DILocation(line: 50, column: 3, scope: !83)
!122 = !DILocation(line: 50, column: 11, scope: !83)
!123 = !DILocation(line: 51, column: 3, scope: !83)
!124 = !DILocation(line: 51, column: 11, scope: !83)
!125 = !DILocation(line: 52, column: 3, scope: !83)
!126 = !DILocation(line: 52, column: 11, scope: !83)
!127 = !DILocation(line: 53, column: 3, scope: !83)
!128 = !DILocation(line: 53, column: 11, scope: !83)
!129 = !DILocation(line: 55, column: 9, scope: !83, atomGroup: 1, atomRank: 1)
!130 = !DILocation(line: 56, column: 9, scope: !83, atomGroup: 2, atomRank: 1)
!131 = !DILocation(line: 57, column: 9, scope: !83, atomGroup: 3, atomRank: 1)
!132 = !DILocation(line: 58, column: 9, scope: !83, atomGroup: 4, atomRank: 1)
!133 = !DILocation(line: 59, column: 9, scope: !83, atomGroup: 5, atomRank: 1)
!134 = !{!74, !74, i64 0}
!135 = !DILocation(line: 60, column: 9, scope: !83, atomGroup: 6, atomRank: 1)
!136 = !DILocation(line: 61, column: 9, scope: !83, atomGroup: 7, atomRank: 1)
!137 = !DILocation(line: 62, column: 9, scope: !83, atomGroup: 8, atomRank: 1)
!138 = !DILocation(line: 63, column: 9, scope: !83, atomGroup: 9, atomRank: 1)
!139 = !DILocation(line: 64, column: 10, scope: !83, atomGroup: 10, atomRank: 1)
!140 = !DILocation(line: 65, column: 10, scope: !83, atomGroup: 11, atomRank: 1)
!141 = !DILocation(line: 66, column: 10, scope: !83, atomGroup: 12, atomRank: 1)
!142 = !DILocation(line: 67, column: 12, scope: !83, atomGroup: 13, atomRank: 2)
!143 = !DILocation(line: 67, column: 10, scope: !83, atomGroup: 13, atomRank: 1)
!144 = !DILocation(line: 68, column: 12, scope: !83, atomGroup: 14, atomRank: 2)
!145 = !DILocation(line: 68, column: 10, scope: !83, atomGroup: 14, atomRank: 1)
!146 = !DILocation(line: 70, column: 7, scope: !83, atomGroup: 15, atomRank: 2)
!147 = !DILocation(line: 70, column: 5, scope: !83, atomGroup: 15, atomRank: 1)
!148 = !DILocation(line: 71, column: 7, scope: !83, atomGroup: 16, atomRank: 2)
!149 = !DILocation(line: 71, column: 5, scope: !83, atomGroup: 16, atomRank: 1)
!150 = !DILocation(line: 72, column: 7, scope: !83, atomGroup: 17, atomRank: 2)
!151 = !DILocation(line: 72, column: 5, scope: !83, atomGroup: 17, atomRank: 1)
!152 = !DILocation(line: 73, column: 7, scope: !83, atomGroup: 18, atomRank: 2)
!153 = !DILocation(line: 73, column: 5, scope: !83, atomGroup: 18, atomRank: 1)
!154 = !DILocation(line: 74, column: 5, scope: !83, atomGroup: 19, atomRank: 1)
!155 = !{!156, !156, i64 0}
!156 = !{!"p1 omnipotent char", !157, i64 0}
!157 = !{!"any pointer", !74, i64 0}
!158 = !DILocation(line: 75, column: 7, scope: !83, atomGroup: 20, atomRank: 2)
!159 = !DILocation(line: 75, column: 5, scope: !83, atomGroup: 20, atomRank: 1)
!160 = !DILocation(line: 76, column: 7, scope: !83, atomGroup: 21, atomRank: 2)
!161 = !DILocation(line: 76, column: 5, scope: !83, atomGroup: 21, atomRank: 1)
!162 = !DILocation(line: 77, column: 7, scope: !83, atomGroup: 22, atomRank: 2)
!163 = !DILocation(line: 77, column: 5, scope: !83, atomGroup: 22, atomRank: 1)
!164 = !DILocation(line: 78, column: 7, scope: !83, atomGroup: 23, atomRank: 2)
!165 = !DILocation(line: 78, column: 5, scope: !83, atomGroup: 23, atomRank: 1)
!166 = !DILocation(line: 79, column: 7, scope: !83, atomGroup: 24, atomRank: 2)
!167 = !DILocation(line: 79, column: 5, scope: !83, atomGroup: 24, atomRank: 1)
!168 = !DILocation(line: 80, column: 7, scope: !83, atomGroup: 25, atomRank: 2)
!169 = !DILocation(line: 80, column: 5, scope: !83, atomGroup: 25, atomRank: 1)
!170 = !DILocation(line: 81, column: 5, scope: !83, atomGroup: 26, atomRank: 1)
!171 = !{!172, !172, i64 0}
!172 = !{!"p1 int", !157, i64 0}
!173 = !DILocation(line: 82, column: 3, scope: !83)
!174 = !DILocation(line: 84, column: 31, scope: !83)
!175 = !DILocation(line: 84, column: 3, scope: !83)
!176 = !DILocation(line: 85, column: 30, scope: !83)
!177 = !DILocation(line: 85, column: 3, scope: !83)
!178 = !DILocation(line: 86, column: 31, scope: !83)
!179 = !DILocation(line: 86, column: 3, scope: !83)
!180 = !DILocation(line: 87, column: 31, scope: !83)
!181 = !DILocation(line: 87, column: 3, scope: !83)
!182 = !DILocation(line: 88, column: 31, scope: !83)
!183 = !DILocation(line: 88, column: 3, scope: !83)
!184 = !DILocation(line: 89, column: 31, scope: !83)
!185 = !DILocation(line: 89, column: 3, scope: !83)
!186 = !DILocation(line: 90, column: 31, scope: !83)
!187 = !DILocation(line: 90, column: 3, scope: !83)
!188 = !DILocation(line: 91, column: 31, scope: !83)
!189 = !DILocation(line: 91, column: 3, scope: !83)
!190 = !DILocation(line: 92, column: 31, scope: !83)
!191 = !DILocation(line: 92, column: 3, scope: !83)
!192 = !DILocation(line: 93, column: 31, scope: !83)
!193 = !DILocation(line: 93, column: 3, scope: !83)
!194 = !DILocation(line: 96, column: 1, scope: !83)
!195 = !DILocation(line: 95, column: 3, scope: !83, atomGroup: 28, atomRank: 1)
!196 = !DISubprogram(name: "printf", scope: !197, file: !197, line: 370, type: !198, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!197 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!198 = !DISubroutineType(types: !199)
!199 = !{!39, !200, null}
!200 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !201)
!201 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !202, size: 64)
!202 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
!203 = distinct !DISubprogram(name: "j", scope: !3, file: !3, line: 15, type: !204, scopeLine: 15, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !206, keyInstructions: true)
!204 = !DISubroutineType(types: !205)
!205 = !{!35}
!206 = !{!207, !208, !215}
!207 = !DILocalVariable(name: "h", scope: !203, file: !3, line: 16, type: !35)
!208 = !DILocalVariable(name: "i", scope: !209, file: !3, line: 21, type: !34)
!209 = distinct !DILexicalBlock(scope: !210, file: !3, line: 20, column: 25)
!210 = distinct !DILexicalBlock(scope: !211, file: !3, line: 20, column: 5)
!211 = distinct !DILexicalBlock(scope: !212, file: !3, line: 20, column: 5)
!212 = distinct !DILexicalBlock(scope: !213, file: !3, line: 18, column: 14)
!213 = distinct !DILexicalBlock(scope: !214, file: !3, line: 18, column: 3)
!214 = distinct !DILexicalBlock(scope: !203, file: !3, line: 18, column: 3)
!215 = !DILocalVariable(name: "g", scope: !209, file: !3, line: 22, type: !58)
!216 = !DILocation(line: 16, column: 3, scope: !203)
!217 = !DILocation(line: 16, column: 11, scope: !203)
!218 = !DILocation(line: 16, column: 11, scope: !203, atomGroup: 1, atomRank: 1)
!219 = !DILocation(line: 17, column: 7, scope: !203, atomGroup: 2, atomRank: 2)
!220 = !DILocation(line: 17, column: 5, scope: !203, atomGroup: 2, atomRank: 1)
!221 = !DILocation(line: 18, column: 3, scope: !203)
!222 = !DILocation(line: 18, column: 10, scope: !213)
!223 = !DILocation(line: 18, column: 3, scope: !214, atomGroup: 3, atomRank: 1)
!224 = !DILocation(line: 18, column: 3, scope: !214, atomGroup: 4, atomRank: 1)
!225 = !DILocation(line: 19, column: 7, scope: !212, atomGroup: 5, atomRank: 1)
!226 = !DILocation(line: 20, column: 5, scope: !212)
!227 = !DILocation(line: 20, column: 12, scope: !210)
!228 = !DILocation(line: 20, column: 14, scope: !210, atomGroup: 6, atomRank: 1)
!229 = !DILocation(line: 20, column: 5, scope: !211, atomGroup: 7, atomRank: 1)
!230 = !DILocation(line: 21, column: 7, scope: !209)
!231 = !DILocation(line: 21, column: 16, scope: !209)
!232 = !DILocation(line: 21, column: 16, scope: !209, atomGroup: 8, atomRank: 1)
!233 = !DILocation(line: 22, column: 7, scope: !209)
!234 = !DILocation(line: 22, column: 15, scope: !209)
!235 = !DILocation(line: 22, column: 15, scope: !209, atomGroup: 9, atomRank: 1)
!236 = !DILocation(line: 23, column: 11, scope: !209, atomGroup: 10, atomRank: 2)
!237 = !DILocation(line: 23, column: 9, scope: !209, atomGroup: 10, atomRank: 1)
!238 = !DILocation(line: 24, column: 13, scope: !209)
!239 = !DILocation(line: 24, column: 15, scope: !209)
!240 = !DILocation(line: 24, column: 15, scope: !209, atomGroup: 12, atomRank: 2)
!241 = !DILocation(line: 24, column: 15, scope: !209, atomGroup: 12, atomRank: 1)
!242 = !DILocation(line: 24, column: 15, scope: !209, atomGroup: 13, atomRank: 2)
!243 = !DILocation(line: 24, column: 18, scope: !209, atomGroup: 13, atomRank: 1)
!244 = !DILocation(line: 24, column: 23, scope: !209)
!245 = !DILocation(line: 24, column: 25, scope: !209, atomGroup: 14, atomRank: 1)
!246 = !DILocation(line: 0, scope: !209)
!247 = !DILocation(line: 24, column: 18, scope: !209, atomGroup: 11, atomRank: 2)
!248 = !DILocation(line: 24, column: 9, scope: !209, atomGroup: 11, atomRank: 1)
!249 = !DILocation(line: 25, column: 11, scope: !209, atomGroup: 15, atomRank: 2)
!250 = !DILocation(line: 25, column: 9, scope: !209, atomGroup: 15, atomRank: 1)
!251 = !DILocation(line: 26, column: 5, scope: !210)
!252 = !DILocation(line: 26, column: 5, scope: !209, atomGroup: 17, atomRank: 1)
!253 = !DILocation(line: 20, column: 21, scope: !210)
!254 = !DILocation(line: 20, column: 21, scope: !210, atomGroup: 16, atomRank: 2)
!255 = !DILocation(line: 20, column: 21, scope: !210, atomGroup: 16, atomRank: 1)
!256 = !DILocation(line: 20, column: 5, scope: !210)
!257 = distinct !{!257, !258, !259, !260}
!258 = !DILocation(line: 20, column: 5, scope: !211)
!259 = !DILocation(line: 26, column: 5, scope: !211)
!260 = !{!"llvm.loop.mustprogress"}
!261 = !DILocation(line: 27, column: 6, scope: !212)
!262 = !DILocation(line: 27, column: 8, scope: !212, atomGroup: 18, atomRank: 1)
!263 = !DILocation(line: 18, column: 3, scope: !213, atomGroup: 19, atomRank: 1)
!264 = distinct !{!264, !265, !266, !260}
!265 = !DILocation(line: 18, column: 3, scope: !214)
!266 = !DILocation(line: 28, column: 3, scope: !214)
!267 = !DILocation(line: 30, column: 9, scope: !268, atomGroup: 20, atomRank: 2)
!268 = distinct !DILexicalBlock(scope: !203, file: !3, line: 29, column: 3)
!269 = !DILocation(line: 30, column: 7, scope: !268, atomGroup: 20, atomRank: 1)
!270 = !DILocation(line: 31, column: 12, scope: !268, atomGroup: 22, atomRank: 2)
!271 = !DILocation(line: 33, column: 1, scope: !203)
!272 = !DILocation(line: 31, column: 5, scope: !268, atomGroup: 22, atomRank: 1)
