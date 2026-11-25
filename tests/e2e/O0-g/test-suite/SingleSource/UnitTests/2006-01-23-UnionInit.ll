; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-23-UnionInit.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-23-UnionInit.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-23-UnionInit.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.task_struct = type { [16 x i8] }
%struct.anon = type { i8, i8 }
%union.bt4 = type { %struct.at4 }
%struct.at4 = type { i64 }
%struct.anon.0 = type { i8, i8 }
%union.anon.3 = type { %struct.dvd_send_key }
%struct.dvd_send_key = type { i8, [5 x i8], [2 x i8] }
%struct.s = type { i32, i32, i32 }
%struct.foo2 = type <{ i16, [2 x i8], i64, i16, [2 x i8] }>
%union.ucast = type { %struct.s }
%struct.spinlock_t = type {}
%struct.emptystruct = type {}

@init_task_union = dso_local global { %struct.task_struct, [16368 x i8] } { %struct.task_struct { [16 x i8] c"swapper\00\00\00\00\00\00\00\00\00" }, [16368 x i8] zeroinitializer }, align 8, !dbg !0
@fixed_tl = dso_local global [1 x { { %struct.anon, [2 x i8] }, i32 }] [{ { %struct.anon, [2 x i8] }, i32 } { { %struct.anon, [2 x i8] } { %struct.anon { i8 96, i8 7 }, [2 x i8] zeroinitializer }, i32 256 }], align 4, !dbg !17
@bkv4 = dso_local global %union.bt4 { %struct.at4 { i64 61172160 } }, align 8, !dbg !36
@cav1 = dso_local global { i8, i8, [1 x i8], i8 } { i8 100, i8 1, [1 x i8] c"\02", i8 0 }, align 4, !dbg !47
@V = dso_local global { %struct.anon.0, [2 x i8] } { %struct.anon.0 { i8 1, i8 2 }, [2 x i8] zeroinitializer }, align 4, !dbg !55
@nd = dso_local global { [64 x i8] } { [64 x i8] c"relname\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00" }, align 4, !dbg !66
@hobbit = dso_local global { i32, [3 x i32] } { i32 5, [3 x i32] [i32 1, i32 2, i32 3] }, align 4, !dbg !75
@hobbit2 = dso_local global { i32, [3 x i32] } { i32 5, [3 x i32] [i32 1, i32 2, i32 3] }, align 4, !dbg !84
@data = dso_local global { i32, [3 x i32] } { i32 0, [3 x i32] [i32 1, i32 2, i32 3] }, align 4, !dbg !86
@s = dso_local global <{ ptr, [19 x i8] }> <{ ptr null, [19 x i8] c"   xyzkasjdlf     \00" }>, align 8, !dbg !92
@ai = dso_local global %union.anon.3 { %struct.dvd_send_key { i8 3, [5 x i8] c"foo\00\00", [2 x i8] zeroinitializer } }, align 4, !dbg !100
@.str = private unnamed_addr constant [20 x i8] c"returning raw_lock\0A\00", align 1, !dbg !112
@__const.ucast_test.y = private unnamed_addr constant %struct.s { i32 1, i32 2, i32 0 }, align 4
@foo2 = dso_local global %struct.foo2 <{ i16 23122, [2 x i8] zeroinitializer, i64 -12312731, i16 -312, [2 x i8] zeroinitializer }>, align 4, !dbg !117
@.str.2 = private unnamed_addr constant [11 x i8] c"PR156: %s\0A\00", align 1, !dbg !125
@.str.3 = private unnamed_addr constant [21 x i8] c"PR295/PR568: %d, %d\0A\00", align 1, !dbg !130
@.str.4 = private unnamed_addr constant [23 x i8] c"PR574: %d, %d, %d, %d\0A\00", align 1, !dbg !135
@.str.5 = private unnamed_addr constant [19 x i8] c"PR162: %d, %d, %d\0A\00", align 1, !dbg !140
@.str.6 = private unnamed_addr constant [15 x i8] c"PR650: %s, %d\0A\00", align 1, !dbg !145
@.str.7 = private unnamed_addr constant [23 x i8] c"PR199: %d, %d, %d, %d\0A\00", align 1, !dbg !150
@.str.8 = private unnamed_addr constant [23 x i8] c"PR431: %d, %d, %d, %d\0A\00", align 1, !dbg !152
@.str.9 = private unnamed_addr constant [18 x i8] c"PR654: %ld, '%s'\0A\00", align 1, !dbg !154
@.str.10 = private unnamed_addr constant [17 x i8] c"PR323: %d, '%s'\0A\00", align 1, !dbg !159
@.str.11 = private unnamed_addr constant [11 x i8] c"PR627: %d\0A\00", align 1, !dbg !164
@.str.12 = private unnamed_addr constant [22 x i8] c"PR684: %d, %d, %d %d\0A\00", align 1, !dbg !166
@.str.13 = private unnamed_addr constant [28 x i8] c"rdar://6828787: %d, %d, %d\0A\00", align 1, !dbg !171

; Function Attrs: noinline nounwind uwtable
define dso_local ptr @foo() #0 !dbg !196 {
  ret ptr @hobbit2, !dbg !200
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @one_raw_spinlock() #0 !dbg !201 {
    #dbg_declare(ptr poison, !207, !DIExpression(), !208)
  %1 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !209
  ret void, !dbg !210
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local { i64, i32 } @ucast_test() #0 !dbg !211 {
  %1 = alloca %union.ucast, align 4
  %2 = alloca %struct.s, align 4
  %3 = alloca { i64, i32 }, align 8
    #dbg_declare(ptr %2, !214, !DIExpression(), !215)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %2, ptr align 4 @__const.ucast_test.y, i64 12, i1 false), !dbg !215
    #dbg_declare(ptr %1, !216, !DIExpression(), !217)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %1, ptr align 4 %2, i64 12, i1 false), !dbg !218
  %4 = getelementptr inbounds nuw %union.ucast, ptr %1, i32 0, i32 0, !dbg !219
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %3, ptr align 4 %4, i64 12, i1 false), !dbg !219
  %5 = load { i64, i32 }, ptr %3, align 8, !dbg !219
  ret { i64, i32 } %5, !dbg !219
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !220 {
  %1 = alloca i32, align 4
  %2 = alloca %union.ucast, align 4
  %3 = alloca %struct.spinlock_t, align 1
  %4 = alloca %struct.spinlock_t, align 1
  %5 = alloca %struct.emptystruct, align 1
  %6 = alloca %union.ucast, align 4
  %7 = alloca { i64, i32 }, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !223, !DIExpression(), !224)
    #dbg_declare(ptr %3, !225, !DIExpression(), !230)
  %8 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, ptr noundef @init_task_union), !dbg !231
  %9 = load i32, ptr @fixed_tl, align 4, !dbg !232
  %10 = load i32, ptr getelementptr inbounds nuw (i8, ptr @fixed_tl, i64 4), align 4, !dbg !233
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %9, i32 noundef %10), !dbg !234
  %12 = load i64, ptr @bkv4, align 8, !dbg !235
  %13 = trunc i64 %12 to i32, !dbg !236
  %14 = load i16, ptr @cav1, align 4, !dbg !237
  %15 = shl i16 %14, 12, !dbg !237
  %16 = ashr i16 %15, 12, !dbg !237
  %17 = sext i16 %16 to i32, !dbg !237
  %18 = load i16, ptr @cav1, align 4, !dbg !238
  %19 = shl i16 %18, 6, !dbg !238
  %20 = ashr i16 %19, 10, !dbg !238
  %21 = sext i16 %20 to i32, !dbg !238
  %22 = load i8, ptr getelementptr inbounds nuw (i8, ptr @cav1, i64 2), align 2, !dbg !239
  %23 = zext i8 %22 to i32, !dbg !239
  %24 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %13, i32 noundef %17, i32 noundef %21, i32 noundef %23), !dbg !240
  %25 = load i8, ptr @V, align 4, !dbg !241
  %26 = sext i8 %25 to i32, !dbg !242
  %27 = load i8, ptr getelementptr inbounds nuw (i8, ptr @V, i64 1), align 1, !dbg !243
  %28 = sext i8 %27 to i32, !dbg !244
  %29 = load i32, ptr @V, align 4, !dbg !245
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %26, i32 noundef %28, i32 noundef %29), !dbg !246
  %31 = load i32, ptr @nd, align 4, !dbg !247
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, ptr noundef @nd, i32 noundef %31), !dbg !248
  %33 = load i32, ptr @hobbit, align 4, !dbg !249
  %34 = load i32, ptr getelementptr inbounds nuw (i8, ptr @hobbit, i64 4), align 4, !dbg !250
  %35 = load i32, ptr getelementptr inbounds nuw (i8, ptr @hobbit, i64 8), align 4, !dbg !251
  %36 = load i32, ptr getelementptr inbounds nuw (i8, ptr @hobbit, i64 12), align 4, !dbg !252
  %37 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %33, i32 noundef %34, i32 noundef %35, i32 noundef %36), !dbg !253
  %38 = load i32, ptr @hobbit2, align 4, !dbg !254
  %39 = load i32, ptr getelementptr inbounds nuw (i8, ptr @hobbit2, i64 4), align 4, !dbg !255
  %40 = load i32, ptr getelementptr inbounds nuw (i8, ptr @hobbit2, i64 8), align 4, !dbg !256
  %41 = load i32, ptr getelementptr inbounds nuw (i8, ptr @hobbit2, i64 12), align 4, !dbg !257
  %42 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %38, i32 noundef %39, i32 noundef %40, i32 noundef %41), !dbg !258
  %43 = load i32, ptr @data, align 4, !dbg !259
  %44 = load i32, ptr getelementptr inbounds nuw (i8, ptr @data, i64 4), align 4, !dbg !260
  %45 = load i32, ptr getelementptr inbounds nuw (i8, ptr @data, i64 8), align 4, !dbg !261
  %46 = load i32, ptr getelementptr inbounds nuw (i8, ptr @data, i64 12), align 4, !dbg !262
  %47 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %43, i32 noundef %44, i32 noundef %45, i32 noundef %46), !dbg !263
  %48 = load ptr, ptr @s, align 8, !dbg !264
  %49 = ptrtoint ptr %48 to i64, !dbg !265
  %50 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i64 noundef %49, ptr noundef getelementptr inbounds nuw (i8, ptr @s, i64 8)), !dbg !266
  %51 = load i8, ptr @ai, align 4, !dbg !267
  %52 = and i8 %51, 3, !dbg !267
  %53 = zext i8 %52 to i32, !dbg !267
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i32 noundef %53, ptr noundef getelementptr inbounds nuw (i8, ptr @ai, i64 1)), !dbg !268
  call void @one_raw_spinlock(), !dbg !269
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %3, ptr align 1 %4, i64 0, i1 false), !dbg !270
  %55 = call i32 (ptr, ...) @printf(ptr noundef @.str.11, i32 noundef 0), !dbg !271
  %56 = call { i64, i32 } @ucast_test(), !dbg !272
  %57 = getelementptr inbounds nuw %union.ucast, ptr %6, i32 0, i32 0, !dbg !272
  store { i64, i32 } %56, ptr %7, align 8, !dbg !272
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %57, ptr align 8 %7, i64 12, i1 false), !dbg !272
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %2, ptr align 4 %6, i64 12, i1 false), !dbg !272
  %58 = getelementptr inbounds nuw %struct.s, ptr %2, i32 0, i32 0, !dbg !273
  %59 = load i32, ptr %58, align 4, !dbg !273
  %60 = getelementptr inbounds nuw %struct.s, ptr %2, i32 0, i32 1, !dbg !274
  %61 = load i32, ptr %60, align 4, !dbg !274
  %62 = getelementptr inbounds nuw %struct.s, ptr %2, i32 0, i32 2, !dbg !275
  %63 = load i32, ptr %62, align 4, !dbg !275
  %64 = load i32, ptr %2, align 4, !dbg !276
  %65 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, i32 noundef %59, i32 noundef %61, i32 noundef %63, i32 noundef %64), !dbg !277
  %66 = load i16, ptr @foo2, align 4, !dbg !278
  %67 = sext i16 %66 to i32, !dbg !279
  %68 = load i64, ptr getelementptr inbounds nuw (i8, ptr @foo2, i64 4), align 4, !dbg !280
  %69 = trunc i64 %68 to i32, !dbg !281
  %70 = load i16, ptr getelementptr inbounds nuw (i8, ptr @foo2, i64 12), align 4, !dbg !282
  %71 = sext i16 %70 to i32, !dbg !283
  %72 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, i32 noundef %67, i32 noundef %69, i32 noundef %71), !dbg !284
  ret i32 0, !dbg !285
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!189, !190, !191, !192, !193, !194}
!llvm.ident = !{!195}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "init_task_union", scope: !2, file: !3, line: 11, type: !176, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !16, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2006-01-23-UnionInit.c", directory: ".", checksumkind: CSK_MD5, checksum: "354d7eeda716b3e7cb99e69ea4471055")
!4 = !{!5, !8, !15}
!5 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "ucast", file: !3, line: 108, size: 96, elements: !6)
!6 = !{!7, !9}
!7 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !5, file: !3, line: 109, baseType: !8, size: 32)
!8 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!9 = !DIDerivedType(tag: DW_TAG_member, name: "s", scope: !5, file: !3, line: 112, baseType: !10, size: 96)
!10 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "s", file: !3, line: 110, size: 96, elements: !11)
!11 = !{!12, !13, !14}
!12 = !DIDerivedType(tag: DW_TAG_member, name: "i1", scope: !10, file: !3, line: 111, baseType: !8, size: 32)
!13 = !DIDerivedType(tag: DW_TAG_member, name: "i2", scope: !10, file: !3, line: 111, baseType: !8, size: 32, offset: 32)
!14 = !DIDerivedType(tag: DW_TAG_member, name: "i3", scope: !10, file: !3, line: 111, baseType: !8, size: 32, offset: 64)
!15 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!16 = !{!0, !17, !36, !47, !55, !66, !75, !84, !86, !92, !100, !112, !117, !125, !130, !135, !140, !145, !150, !152, !154, !159, !164, !166, !171}
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(name: "fixed_tl", scope: !2, file: !3, line: 24, type: !19, isLocal: false, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !20, size: 64, elements: !34)
!20 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "inflate_huft_s", file: !3, line: 15, size: 64, elements: !21)
!21 = !{!22, !33}
!22 = !DIDerivedType(tag: DW_TAG_member, name: "word", scope: !20, file: !3, line: 22, baseType: !23, size: 32)
!23 = distinct !DICompositeType(tag: DW_TAG_union_type, scope: !20, file: !3, line: 16, size: 32, elements: !24)
!24 = !{!25, !31}
!25 = !DIDerivedType(tag: DW_TAG_member, name: "what", scope: !23, file: !3, line: 20, baseType: !26, size: 16)
!26 = distinct !DICompositeType(tag: DW_TAG_structure_type, scope: !23, file: !3, line: 17, size: 16, elements: !27)
!27 = !{!28, !30}
!28 = !DIDerivedType(tag: DW_TAG_member, name: "Exop", scope: !26, file: !3, line: 18, baseType: !29, size: 8)
!29 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!30 = !DIDerivedType(tag: DW_TAG_member, name: "Bits", scope: !26, file: !3, line: 19, baseType: !29, size: 8, offset: 8)
!31 = !DIDerivedType(tag: DW_TAG_member, name: "pad", scope: !23, file: !3, line: 21, baseType: !32, size: 32)
!32 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!33 = !DIDerivedType(tag: DW_TAG_member, name: "base", scope: !20, file: !3, line: 23, baseType: !32, size: 32, offset: 32)
!34 = !{!35}
!35 = !DISubrange(count: 1)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(name: "bkv4", scope: !2, file: !3, line: 35, type: !38, isLocal: false, isDefinition: true)
!38 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "bt4", file: !3, line: 30, size: 64, elements: !39)
!39 = !{!40, !45}
!40 = !DIDerivedType(tag: DW_TAG_member, name: "gv4", scope: !38, file: !3, line: 33, baseType: !41, size: 64)
!41 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "at4", file: !3, line: 31, size: 64, elements: !42)
!42 = !{!43}
!43 = !DIDerivedType(tag: DW_TAG_member, name: "av4", scope: !41, file: !3, line: 32, baseType: !44, size: 64)
!44 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "hv4", scope: !38, file: !3, line: 34, baseType: !46, size: 64)
!46 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!47 = !DIGlobalVariableExpression(var: !48, expr: !DIExpression())
!48 = distinct !DIGlobalVariable(name: "cav1", scope: !2, file: !3, line: 41, type: !49, isLocal: false, isDefinition: true)
!49 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "bt1", file: !3, line: 37, size: 32, elements: !50)
!50 = !{!51, !52, !53}
!51 = !DIDerivedType(tag: DW_TAG_member, name: "dv1", scope: !49, file: !3, line: 38, baseType: !8, size: 4, flags: DIFlagBitField, extraData: i64 0)
!52 = !DIDerivedType(tag: DW_TAG_member, name: "ev1", scope: !49, file: !3, line: 39, baseType: !8, size: 6, offset: 4, flags: DIFlagBitField, extraData: i64 0)
!53 = !DIDerivedType(tag: DW_TAG_member, name: "fv1", scope: !49, file: !3, line: 40, baseType: !54, size: 8, offset: 16)
!54 = !DICompositeType(tag: DW_TAG_array_type, baseType: !29, size: 8, elements: !34)
!55 = !DIGlobalVariableExpression(var: !56, expr: !DIExpression())
!56 = distinct !DIGlobalVariable(name: "V", scope: !2, file: !3, line: 48, type: !57, isLocal: false, isDefinition: true)
!57 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "foo", file: !3, line: 45, size: 32, elements: !58)
!58 = !{!59, !65}
!59 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !57, file: !3, line: 46, baseType: !60, size: 16)
!60 = distinct !DICompositeType(tag: DW_TAG_structure_type, scope: !57, file: !3, line: 46, size: 16, elements: !61)
!61 = !{!62, !64}
!62 = !DIDerivedType(tag: DW_TAG_member, name: "A", scope: !60, file: !3, line: 46, baseType: !63, size: 8)
!63 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!64 = !DIDerivedType(tag: DW_TAG_member, name: "B", scope: !60, file: !3, line: 46, baseType: !63, size: 8, offset: 8)
!65 = !DIDerivedType(tag: DW_TAG_member, name: "C", scope: !57, file: !3, line: 47, baseType: !8, size: 32)
!66 = !DIGlobalVariableExpression(var: !67, expr: !DIExpression())
!67 = distinct !DIGlobalVariable(name: "nd", scope: !2, file: !3, line: 55, type: !68, isLocal: false, isDefinition: true)
!68 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "nameData", file: !3, line: 52, size: 512, elements: !69)
!69 = !{!70, !74}
!70 = !DIDerivedType(tag: DW_TAG_member, name: "data", scope: !68, file: !3, line: 53, baseType: !71, size: 512)
!71 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 512, elements: !72)
!72 = !{!73}
!73 = !DISubrange(count: 64)
!74 = !DIDerivedType(tag: DW_TAG_member, name: "alignmentDummy", scope: !68, file: !3, line: 54, baseType: !8, size: 32)
!75 = !DIGlobalVariableExpression(var: !76, expr: !DIExpression())
!76 = distinct !DIGlobalVariable(name: "hobbit", scope: !2, file: !3, line: 62, type: !77, isLocal: false, isDefinition: true)
!77 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "one", file: !3, line: 59, size: 32, elements: !78)
!78 = !{!79, !80}
!79 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !77, file: !3, line: 60, baseType: !8, size: 32)
!80 = !DIDerivedType(tag: DW_TAG_member, name: "values", scope: !77, file: !3, line: 61, baseType: !81, offset: 32)
!81 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, elements: !82)
!82 = !{!83}
!83 = !DISubrange(count: -1)
!84 = !DIGlobalVariableExpression(var: !85, expr: !DIExpression())
!85 = distinct !DIGlobalVariable(name: "hobbit2", scope: !2, file: !3, line: 66, type: !77, isLocal: false, isDefinition: true)
!86 = !DIGlobalVariableExpression(var: !87, expr: !DIExpression())
!87 = distinct !DIGlobalVariable(name: "data", scope: !2, file: !3, line: 73, type: !88, isLocal: false, isDefinition: true)
!88 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 70, size: 32, elements: !89)
!89 = !{!90, !91}
!90 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !88, file: !3, line: 71, baseType: !8, size: 32)
!91 = !DIDerivedType(tag: DW_TAG_member, name: "v", scope: !88, file: !3, line: 72, baseType: !81, offset: 32)
!92 = !DIGlobalVariableExpression(var: !93, expr: !DIExpression())
!93 = distinct !DIGlobalVariable(name: "s", scope: !2, file: !3, line: 80, type: !94, isLocal: false, isDefinition: true)
!94 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 77, size: 64, elements: !95)
!95 = !{!96, !98}
!96 = !DIDerivedType(tag: DW_TAG_member, name: "inplace", scope: !94, file: !3, line: 78, baseType: !97, size: 64)
!97 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !63, size: 64)
!98 = !DIDerivedType(tag: DW_TAG_member, name: "chunk_data", scope: !94, file: !3, line: 79, baseType: !99, offset: 64)
!99 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, elements: !82)
!100 = !DIGlobalVariableExpression(var: !101, expr: !DIExpression())
!101 = distinct !DIGlobalVariable(name: "ai", scope: !2, file: !3, line: 91, type: !102, isLocal: false, isDefinition: true)
!102 = distinct !DICompositeType(tag: DW_TAG_union_type, file: !3, line: 89, size: 64, elements: !103)
!103 = !{!104}
!104 = !DIDerivedType(tag: DW_TAG_member, name: "lsk", scope: !102, file: !3, line: 90, baseType: !105, size: 64)
!105 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "dvd_send_key", file: !3, line: 84, size: 64, elements: !106)
!106 = !{!107, !108}
!107 = !DIDerivedType(tag: DW_TAG_member, name: "agid", scope: !105, file: !3, line: 85, baseType: !32, size: 2, flags: DIFlagBitField, extraData: i64 0)
!108 = !DIDerivedType(tag: DW_TAG_member, name: "key", scope: !105, file: !3, line: 86, baseType: !109, size: 40, offset: 8)
!109 = !DICompositeType(tag: DW_TAG_array_type, baseType: !29, size: 40, elements: !110)
!110 = !{!111}
!111 = !DISubrange(count: 5)
!112 = !DIGlobalVariableExpression(var: !113, expr: !DIExpression())
!113 = distinct !DIGlobalVariable(scope: null, file: !3, line: 102, type: !114, isLocal: true, isDefinition: true)
!114 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 160, elements: !115)
!115 = !{!116}
!116 = !DISubrange(count: 20)
!117 = !DIGlobalVariableExpression(var: !118, expr: !DIExpression())
!118 = distinct !DIGlobalVariable(name: "foo2", scope: !2, file: !3, line: 133, type: !119, isLocal: false, isDefinition: true)
!119 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "foo2", file: !3, line: 125, size: 128, align: 32, elements: !120)
!120 = !{!121, !123, !124}
!121 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !119, file: !3, line: 126, baseType: !122, size: 16)
!122 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!123 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !119, file: !3, line: 127, baseType: !15, size: 64, offset: 32)
!124 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !119, file: !3, line: 128, baseType: !122, size: 16, offset: 96)
!125 = !DIGlobalVariableExpression(var: !126, expr: !DIExpression())
!126 = distinct !DIGlobalVariable(scope: null, file: !3, line: 141, type: !127, isLocal: true, isDefinition: true)
!127 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 88, elements: !128)
!128 = !{!129}
!129 = !DISubrange(count: 11)
!130 = !DIGlobalVariableExpression(var: !131, expr: !DIExpression())
!131 = distinct !DIGlobalVariable(scope: null, file: !3, line: 142, type: !132, isLocal: true, isDefinition: true)
!132 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 168, elements: !133)
!133 = !{!134}
!134 = !DISubrange(count: 21)
!135 = !DIGlobalVariableExpression(var: !136, expr: !DIExpression())
!136 = distinct !DIGlobalVariable(scope: null, file: !3, line: 143, type: !137, isLocal: true, isDefinition: true)
!137 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 184, elements: !138)
!138 = !{!139}
!139 = !DISubrange(count: 23)
!140 = !DIGlobalVariableExpression(var: !141, expr: !DIExpression())
!141 = distinct !DIGlobalVariable(scope: null, file: !3, line: 145, type: !142, isLocal: true, isDefinition: true)
!142 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 152, elements: !143)
!143 = !{!144}
!144 = !DISubrange(count: 19)
!145 = !DIGlobalVariableExpression(var: !146, expr: !DIExpression())
!146 = distinct !DIGlobalVariable(scope: null, file: !3, line: 146, type: !147, isLocal: true, isDefinition: true)
!147 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 120, elements: !148)
!148 = !{!149}
!149 = !DISubrange(count: 15)
!150 = !DIGlobalVariableExpression(var: !151, expr: !DIExpression())
!151 = distinct !DIGlobalVariable(scope: null, file: !3, line: 147, type: !137, isLocal: true, isDefinition: true)
!152 = !DIGlobalVariableExpression(var: !153, expr: !DIExpression())
!153 = distinct !DIGlobalVariable(scope: null, file: !3, line: 151, type: !137, isLocal: true, isDefinition: true)
!154 = !DIGlobalVariableExpression(var: !155, expr: !DIExpression())
!155 = distinct !DIGlobalVariable(scope: null, file: !3, line: 153, type: !156, isLocal: true, isDefinition: true)
!156 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 144, elements: !157)
!157 = !{!158}
!158 = !DISubrange(count: 18)
!159 = !DIGlobalVariableExpression(var: !160, expr: !DIExpression())
!160 = distinct !DIGlobalVariable(scope: null, file: !3, line: 154, type: !161, isLocal: true, isDefinition: true)
!161 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 136, elements: !162)
!162 = !{!163}
!163 = !DISubrange(count: 17)
!164 = !DIGlobalVariableExpression(var: !165, expr: !DIExpression())
!165 = distinct !DIGlobalVariable(scope: null, file: !3, line: 156, type: !127, isLocal: true, isDefinition: true)
!166 = !DIGlobalVariableExpression(var: !167, expr: !DIExpression())
!167 = distinct !DIGlobalVariable(scope: null, file: !3, line: 158, type: !168, isLocal: true, isDefinition: true)
!168 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 176, elements: !169)
!169 = !{!170}
!170 = !DISubrange(count: 22)
!171 = !DIGlobalVariableExpression(var: !172, expr: !DIExpression())
!172 = distinct !DIGlobalVariable(scope: null, file: !3, line: 159, type: !173, isLocal: true, isDefinition: true)
!173 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 224, elements: !174)
!174 = !{!175}
!175 = !DISubrange(count: 28)
!176 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "task_union", file: !3, line: 7, size: 131072, elements: !177)
!177 = !{!178, !185}
!178 = !DIDerivedType(tag: DW_TAG_member, name: "task", scope: !176, file: !3, line: 8, baseType: !179, size: 128)
!179 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "task_struct", file: !3, line: 4, size: 128, elements: !180)
!180 = !{!181}
!181 = !DIDerivedType(tag: DW_TAG_member, name: "comm", scope: !179, file: !3, line: 5, baseType: !182, size: 128)
!182 = !DICompositeType(tag: DW_TAG_array_type, baseType: !63, size: 128, elements: !183)
!183 = !{!184}
!184 = !DISubrange(count: 16)
!185 = !DIDerivedType(tag: DW_TAG_member, name: "stack", scope: !176, file: !3, line: 9, baseType: !186, size: 131072)
!186 = !DICompositeType(tag: DW_TAG_array_type, baseType: !44, size: 131072, elements: !187)
!187 = !{!188}
!188 = !DISubrange(count: 2048)
!189 = !{i32 7, !"Dwarf Version", i32 5}
!190 = !{i32 2, !"Debug Info Version", i32 3}
!191 = !{i32 8, !"PIC Level", i32 2}
!192 = !{i32 7, !"PIE Level", i32 2}
!193 = !{i32 7, !"uwtable", i32 2}
!194 = !{i32 7, !"frame-pointer", i32 2}
!195 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!196 = distinct !DISubprogram(name: "foo", scope: !3, file: !3, line: 65, type: !197, scopeLine: 65, spFlags: DISPFlagDefinition, unit: !2)
!197 = !DISubroutineType(types: !198)
!198 = !{!199}
!199 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!200 = !DILocation(line: 65, column: 15, scope: !196)
!201 = distinct !DISubprogram(name: "one_raw_spinlock", scope: !3, file: !3, line: 100, type: !202, scopeLine: 100, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !206)
!202 = !DISubroutineType(types: !203)
!203 = !{!204}
!204 = !DIDerivedType(tag: DW_TAG_typedef, name: "emptystruct", file: !3, line: 95, baseType: !205)
!205 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 95, elements: !206)
!206 = !{}
!207 = !DILocalVariable(name: "raw", scope: !201, file: !3, line: 101, type: !204)
!208 = !DILocation(line: 101, column: 15, scope: !201)
!209 = !DILocation(line: 102, column: 3, scope: !201)
!210 = !DILocation(line: 103, column: 3, scope: !201)
!211 = distinct !DISubprogram(name: "ucast_test", scope: !3, file: !3, line: 114, type: !212, scopeLine: 114, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !206)
!212 = !DISubroutineType(types: !213)
!213 = !{!5}
!214 = !DILocalVariable(name: "y", scope: !211, file: !3, line: 115, type: !10)
!215 = !DILocation(line: 115, column: 12, scope: !211)
!216 = !DILocalVariable(name: "z", scope: !211, file: !3, line: 116, type: !5)
!217 = !DILocation(line: 116, column: 15, scope: !211)
!218 = !DILocation(line: 116, column: 32, scope: !211)
!219 = !DILocation(line: 117, column: 3, scope: !211)
!220 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 138, type: !221, scopeLine: 138, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !206)
!221 = !DISubroutineType(types: !222)
!222 = !{!8}
!223 = !DILocalVariable(name: "XX", scope: !220, file: !3, line: 139, type: !5)
!224 = !DILocation(line: 139, column: 15, scope: !220)
!225 = !DILocalVariable(name: "lock", scope: !220, file: !3, line: 140, type: !226)
!226 = !DIDerivedType(tag: DW_TAG_typedef, name: "spinlock_t", file: !3, line: 98, baseType: !227)
!227 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !3, line: 96, elements: !228)
!228 = !{!229}
!229 = !DIDerivedType(tag: DW_TAG_member, name: "raw_lock", scope: !227, file: !3, line: 97, baseType: !204)
!230 = !DILocation(line: 140, column: 14, scope: !220)
!231 = !DILocation(line: 141, column: 3, scope: !220)
!232 = !DILocation(line: 142, column: 52, scope: !220)
!233 = !DILocation(line: 142, column: 69, scope: !220)
!234 = !DILocation(line: 142, column: 3, scope: !220)
!235 = !DILocation(line: 143, column: 51, scope: !220)
!236 = !DILocation(line: 143, column: 37, scope: !220)
!237 = !DILocation(line: 143, column: 61, scope: !220)
!238 = !DILocation(line: 143, column: 71, scope: !220)
!239 = !DILocation(line: 144, column: 10, scope: !220)
!240 = !DILocation(line: 143, column: 3, scope: !220)
!241 = !DILocation(line: 145, column: 37, scope: !220)
!242 = !DILocation(line: 145, column: 33, scope: !220)
!243 = !DILocation(line: 145, column: 44, scope: !220)
!244 = !DILocation(line: 145, column: 40, scope: !220)
!245 = !DILocation(line: 145, column: 49, scope: !220)
!246 = !DILocation(line: 145, column: 3, scope: !220)
!247 = !DILocation(line: 146, column: 41, scope: !220)
!248 = !DILocation(line: 146, column: 3, scope: !220)
!249 = !DILocation(line: 147, column: 44, scope: !220)
!250 = !DILocation(line: 147, column: 47, scope: !220)
!251 = !DILocation(line: 148, column: 10, scope: !220)
!252 = !DILocation(line: 148, column: 28, scope: !220)
!253 = !DILocation(line: 147, column: 3, scope: !220)
!254 = !DILocation(line: 149, column: 45, scope: !220)
!255 = !DILocation(line: 149, column: 48, scope: !220)
!256 = !DILocation(line: 150, column: 10, scope: !220)
!257 = !DILocation(line: 150, column: 29, scope: !220)
!258 = !DILocation(line: 149, column: 3, scope: !220)
!259 = !DILocation(line: 151, column: 42, scope: !220)
!260 = !DILocation(line: 151, column: 45, scope: !220)
!261 = !DILocation(line: 152, column: 10, scope: !220)
!262 = !DILocation(line: 152, column: 21, scope: !220)
!263 = !DILocation(line: 151, column: 3, scope: !220)
!264 = !DILocation(line: 153, column: 41, scope: !220)
!265 = !DILocation(line: 153, column: 32, scope: !220)
!266 = !DILocation(line: 153, column: 3, scope: !220)
!267 = !DILocation(line: 154, column: 38, scope: !220)
!268 = !DILocation(line: 154, column: 3, scope: !220)
!269 = !DILocation(line: 155, column: 37, scope: !220)
!270 = !DILocation(line: 155, column: 10, scope: !220)
!271 = !DILocation(line: 156, column: 3, scope: !220)
!272 = !DILocation(line: 157, column: 8, scope: !220)
!273 = !DILocation(line: 158, column: 41, scope: !220)
!274 = !DILocation(line: 158, column: 50, scope: !220)
!275 = !DILocation(line: 158, column: 59, scope: !220)
!276 = !DILocation(line: 158, column: 66, scope: !220)
!277 = !DILocation(line: 158, column: 3, scope: !220)
!278 = !DILocation(line: 159, column: 47, scope: !220)
!279 = !DILocation(line: 159, column: 42, scope: !220)
!280 = !DILocation(line: 159, column: 60, scope: !220)
!281 = !DILocation(line: 159, column: 50, scope: !220)
!282 = !DILocation(line: 159, column: 68, scope: !220)
!283 = !DILocation(line: 159, column: 63, scope: !220)
!284 = !DILocation(line: 159, column: 3, scope: !220)
!285 = !DILocation(line: 160, column: 3, scope: !220)
