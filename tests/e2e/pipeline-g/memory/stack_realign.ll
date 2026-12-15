; @source: tests/e2e/src/memory/stack_realign.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/stack_realign.c'
source_filename = "tests/e2e/src/memory/stack_realign.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !22 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !31
    #dbg_declare(ptr %2, !27, !DIExpression(), !32)
  store i64 0, ptr %2, align 8, !dbg !33, !tbaa !34
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !36
    #dbg_declare(ptr %3, !29, !DIExpression(), !37)
  store i32 1, ptr %3, align 4, !dbg !38, !tbaa !39
  br label %4, !dbg !36

4:                                                ; preds = %24, %0
  %5 = load i32, ptr %3, align 4, !dbg !40, !tbaa !39
  %6 = icmp slt i32 %5, 10, !dbg !42
  br i1 %6, label %8, label %7, !dbg !43

7:                                                ; preds = %4
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !44
  br label %27

8:                                                ; preds = %4
  %9 = load i32, ptr %3, align 4, !dbg !45, !tbaa !39
  %10 = call i32 @f32(i32 noundef %9), !dbg !46
  %11 = load i32, ptr %3, align 4, !dbg !47, !tbaa !39
  %12 = call i32 @f64v(i32 noundef %11), !dbg !48
  %13 = add nsw i32 %10, %12, !dbg !49
  %14 = sext i32 %13 to i64, !dbg !46
  %15 = load i32, ptr %3, align 4, !dbg !50, !tbaa !39
  %16 = sext i32 %15 to i64, !dbg !50
  %17 = load i32, ptr %3, align 4, !dbg !51, !tbaa !39
  %18 = mul nsw i32 %17, 3, !dbg !52
  %19 = sext i32 %18 to i64, !dbg !51
  %20 = call i64 @many(i64 noundef %16, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef %19), !dbg !53
  %21 = add nsw i64 %14, %20, !dbg !54
  %22 = load i64, ptr %2, align 8, !dbg !55, !tbaa !34
  %23 = add nsw i64 %22, %21, !dbg !56
  store i64 %23, ptr %2, align 8, !dbg !57, !tbaa !34
  br label %24, !dbg !58

24:                                               ; preds = %8
  %25 = load i32, ptr %3, align 4, !dbg !59, !tbaa !39
  %26 = add nsw i32 %25, 1, !dbg !60
  store i32 %26, ptr %3, align 4, !dbg !61, !tbaa !39
  br label %4, !dbg !44, !llvm.loop !62

27:                                               ; preds = %7
  %28 = load i64, ptr %2, align 8, !dbg !66, !tbaa !34
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %28), !dbg !67
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !68
  ret i32 0, !dbg !69
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @f32(i32 noundef %0) #2 !dbg !70 {
  %2 = alloca i32, align 4
  %3 = alloca [40 x i8], align 32
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !39
    #dbg_declare(ptr %2, !74, !DIExpression(), !83)
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !84
    #dbg_declare(ptr %3, !75, !DIExpression(), !85)
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !86
    #dbg_declare(ptr %4, !79, !DIExpression(), !87)
  %6 = load i32, ptr %2, align 4, !dbg !88, !tbaa !39
  store i32 %6, ptr %4, align 4, !dbg !89, !tbaa !39
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !90
    #dbg_declare(ptr %5, !80, !DIExpression(), !91)
  store i32 0, ptr %5, align 4, !dbg !92, !tbaa !39
  br label %7, !dbg !90

7:                                                ; preds = %18, %1
  %8 = load i32, ptr %5, align 4, !dbg !93, !tbaa !39
  %9 = zext i32 %8 to i64, !dbg !93
  %10 = icmp ult i64 %9, 40, !dbg !95
  br i1 %10, label %12, label %11, !dbg !96

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !97
  br label %21

12:                                               ; preds = %7
  %13 = load i32, ptr %2, align 4, !dbg !98, !tbaa !39
  %14 = trunc i32 %13 to i8, !dbg !99
  %15 = load i32, ptr %5, align 4, !dbg !100, !tbaa !39
  %16 = zext i32 %15 to i64, !dbg !101
  %17 = getelementptr inbounds nuw [40 x i8], ptr %3, i64 0, i64 %16, !dbg !101
  store i8 %14, ptr %17, align 1, !dbg !102, !tbaa !103
  br label %18, !dbg !104

18:                                               ; preds = %12
  %19 = load i32, ptr %5, align 4, !dbg !105, !tbaa !39
  %20 = add i32 %19, 1, !dbg !106
  store i32 %20, ptr %5, align 4, !dbg !107, !tbaa !39
  br label %7, !dbg !97, !llvm.loop !108

21:                                               ; preds = %11
  %22 = getelementptr inbounds [40 x i8], ptr %3, i64 0, i64 0, !dbg !111
  %23 = call i32 @check(ptr noundef %22, i64 noundef 32), !dbg !112
  %24 = mul nsw i32 %23, 1000, !dbg !113
  %25 = getelementptr inbounds [40 x i8], ptr %3, i64 0, i64 39, !dbg !114
  %26 = load i8, ptr %25, align 1, !dbg !114, !tbaa !103
  %27 = sext i8 %26 to i32, !dbg !114
  %28 = add nsw i32 %24, %27, !dbg !115
  %29 = load i32, ptr %4, align 4, !dbg !116, !tbaa !39
  %30 = add nsw i32 %28, %29, !dbg !117
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !118
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !118
  ret i32 %30, !dbg !119
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @f64v(i32 noundef %0) #2 !dbg !120 {
  %2 = alloca i32, align 4
  %3 = alloca [3 x i32], align 64
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  store i32 %0, ptr %2, align 4, !tbaa !39
    #dbg_declare(ptr %2, !122, !DIExpression(), !139)
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !140
    #dbg_declare(ptr %3, !123, !DIExpression(), !141)
  %8 = load i32, ptr %2, align 4, !dbg !142, !tbaa !39
  %9 = zext i32 %8 to i64, !dbg !143
  %10 = call ptr @llvm.stacksave.p0(), !dbg !143
  store ptr %10, ptr %4, align 8, !dbg !143
  %11 = alloca i32, i64 %9, align 16, !dbg !143
  store i64 %9, ptr %5, align 8, !dbg !143
    #dbg_declare(ptr %5, !127, !DIExpression(), !144)
    #dbg_declare(ptr %11, !128, !DIExpression(), !145)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !146
    #dbg_declare(ptr %6, !132, !DIExpression(), !147)
  store i32 0, ptr %6, align 4, !dbg !148, !tbaa !39
  br label %12, !dbg !146

12:                                               ; preds = %22, %1
  %13 = load i32, ptr %6, align 4, !dbg !149, !tbaa !39
  %14 = load i32, ptr %2, align 4, !dbg !151, !tbaa !39
  %15 = icmp slt i32 %13, %14, !dbg !152
  br i1 %15, label %17, label %16, !dbg !153

16:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !154
  br label %25

17:                                               ; preds = %12
  %18 = load i32, ptr %6, align 4, !dbg !155, !tbaa !39
  %19 = load i32, ptr %6, align 4, !dbg !156, !tbaa !39
  %20 = sext i32 %19 to i64, !dbg !157
  %21 = getelementptr inbounds i32, ptr %11, i64 %20, !dbg !157
  store i32 %18, ptr %21, align 4, !dbg !158, !tbaa !39
  br label %22, !dbg !159

22:                                               ; preds = %17
  %23 = load i32, ptr %6, align 4, !dbg !160, !tbaa !39
  %24 = add nsw i32 %23, 1, !dbg !161
  store i32 %24, ptr %6, align 4, !dbg !162, !tbaa !39
  br label %12, !dbg !154, !llvm.loop !163

25:                                               ; preds = %16
  %26 = load i32, ptr %2, align 4, !dbg !166, !tbaa !39
  %27 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0, !dbg !167
  store i32 %26, ptr %27, align 64, !dbg !168, !tbaa !39
  %28 = load i32, ptr %2, align 4, !dbg !169, !tbaa !39
  %29 = sub nsw i32 %28, 1, !dbg !170
  %30 = sext i32 %29 to i64, !dbg !171
  %31 = getelementptr inbounds i32, ptr %11, i64 %30, !dbg !171
  %32 = load i32, ptr %31, align 4, !dbg !172, !tbaa !39
  %33 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 1, !dbg !173
  store i32 %32, ptr %33, align 4, !dbg !174, !tbaa !39
  %34 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0, !dbg !175
  %35 = call i32 @check(ptr noundef %34, i64 noundef 64), !dbg !176
  %36 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 2, !dbg !177
  store i32 %35, ptr %36, align 8, !dbg !178, !tbaa !39
  %37 = load i32, ptr %2, align 4, !dbg !179, !tbaa !39
  %38 = mul nsw i32 %37, 2, !dbg !180
  %39 = zext i32 %38 to i64, !dbg !181
  %40 = alloca i32, i64 %39, align 16, !dbg !181
  store i64 %39, ptr %7, align 8, !dbg !181
    #dbg_declare(ptr %7, !134, !DIExpression(), !144)
    #dbg_declare(ptr %40, !135, !DIExpression(), !182)
  %41 = load i32, ptr %2, align 4, !dbg !183, !tbaa !39
  %42 = mul nsw i32 %41, 2, !dbg !184
  %43 = sub nsw i32 %42, 1, !dbg !185
  %44 = sext i32 %43 to i64, !dbg !186
  %45 = getelementptr inbounds i32, ptr %40, i64 %44, !dbg !186
  store i32 7, ptr %45, align 4, !dbg !187, !tbaa !39
  %46 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 0, !dbg !188
  %47 = load i32, ptr %46, align 64, !dbg !188, !tbaa !39
  %48 = mul nsw i32 %47, 100, !dbg !189
  %49 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 1, !dbg !190
  %50 = load i32, ptr %49, align 4, !dbg !190, !tbaa !39
  %51 = mul nsw i32 %50, 10, !dbg !191
  %52 = add nsw i32 %48, %51, !dbg !192
  %53 = getelementptr inbounds [3 x i32], ptr %3, i64 0, i64 2, !dbg !193
  %54 = load i32, ptr %53, align 8, !dbg !193, !tbaa !39
  %55 = add nsw i32 %52, %54, !dbg !194
  %56 = load i32, ptr %2, align 4, !dbg !195, !tbaa !39
  %57 = mul nsw i32 %56, 2, !dbg !196
  %58 = sub nsw i32 %57, 1, !dbg !197
  %59 = sext i32 %58 to i64, !dbg !198
  %60 = getelementptr inbounds i32, ptr %40, i64 %59, !dbg !198
  %61 = load i32, ptr %60, align 4, !dbg !198, !tbaa !39
  %62 = mul nsw i32 %61, 1000, !dbg !199
  %63 = add nsw i32 %55, %62, !dbg !200
  %64 = call i32 @check(ptr noundef %11, i64 noundef 4), !dbg !201
  %65 = mul nsw i32 %64, 10000, !dbg !202
  %66 = add nsw i32 %63, %65, !dbg !203
  %67 = load ptr, ptr %4, align 8, !dbg !204
  call void @llvm.stackrestore.p0(ptr %67), !dbg !204
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !204
  ret i32 %66, !dbg !205
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @many(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i64 noundef %7) #2 !dbg !206 {
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca i64, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca [4 x i64], align 128
  store i64 %0, ptr %9, align 8, !tbaa !34
    #dbg_declare(ptr %9, !210, !DIExpression(), !222)
  store i64 %1, ptr %10, align 8, !tbaa !34
    #dbg_declare(ptr %10, !211, !DIExpression(), !223)
  store i64 %2, ptr %11, align 8, !tbaa !34
    #dbg_declare(ptr %11, !212, !DIExpression(), !224)
  store i64 %3, ptr %12, align 8, !tbaa !34
    #dbg_declare(ptr %12, !213, !DIExpression(), !225)
  store i64 %4, ptr %13, align 8, !tbaa !34
    #dbg_declare(ptr %13, !214, !DIExpression(), !226)
  store i64 %5, ptr %14, align 8, !tbaa !34
    #dbg_declare(ptr %14, !215, !DIExpression(), !227)
  store i64 %6, ptr %15, align 8, !tbaa !34
    #dbg_declare(ptr %15, !216, !DIExpression(), !228)
  store i64 %7, ptr %16, align 8, !tbaa !34
    #dbg_declare(ptr %16, !217, !DIExpression(), !229)
  call void @llvm.lifetime.start.p0(ptr %17) #5, !dbg !230
    #dbg_declare(ptr %17, !218, !DIExpression(), !231)
  %18 = load i64, ptr %9, align 8, !dbg !232, !tbaa !34
  %19 = load i64, ptr %13, align 8, !dbg !233, !tbaa !34
  %20 = add nsw i64 %18, %19, !dbg !234
  store i64 %20, ptr %17, align 8, !dbg !235, !tbaa !34
  %21 = getelementptr inbounds i64, ptr %17, i64 1, !dbg !236
  %22 = load i64, ptr %10, align 8, !dbg !237, !tbaa !34
  %23 = load i64, ptr %14, align 8, !dbg !238, !tbaa !34
  %24 = add nsw i64 %22, %23, !dbg !239
  store i64 %24, ptr %21, align 8, !dbg !235, !tbaa !34
  %25 = getelementptr inbounds i64, ptr %17, i64 2, !dbg !236
  %26 = load i64, ptr %11, align 8, !dbg !240, !tbaa !34
  %27 = load i64, ptr %15, align 8, !dbg !241, !tbaa !34
  %28 = add nsw i64 %26, %27, !dbg !242
  store i64 %28, ptr %25, align 8, !dbg !235, !tbaa !34
  %29 = getelementptr inbounds i64, ptr %17, i64 3, !dbg !236
  %30 = load i64, ptr %12, align 8, !dbg !243, !tbaa !34
  %31 = load i64, ptr %16, align 8, !dbg !244, !tbaa !34
  %32 = add nsw i64 %30, %31, !dbg !245
  store i64 %32, ptr %29, align 8, !dbg !235, !tbaa !34
  %33 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0, !dbg !246
  %34 = load i64, ptr %33, align 128, !dbg !246, !tbaa !34
  %35 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 1, !dbg !247
  %36 = load i64, ptr %35, align 8, !dbg !247, !tbaa !34
  %37 = mul nsw i64 %34, %36, !dbg !248
  %38 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 2, !dbg !249
  %39 = load i64, ptr %38, align 16, !dbg !249, !tbaa !34
  %40 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 3, !dbg !250
  %41 = load i64, ptr %40, align 8, !dbg !250, !tbaa !34
  %42 = mul nsw i64 %39, %41, !dbg !251
  %43 = add nsw i64 %37, %42, !dbg !252
  %44 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0, !dbg !253
  %45 = call i32 @check(ptr noundef %44, i64 noundef 128), !dbg !254
  %46 = sext i32 %45 to i64, !dbg !254
  %47 = add nsw i64 %43, %46, !dbg !255
  call void @llvm.lifetime.end.p0(ptr %17) #5, !dbg !256
  ret i64 %47, !dbg !257
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !258 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nounwind uwtable
define internal i32 @check(ptr noundef %0, i64 noundef %1) #0 !dbg !265 {
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  store ptr %0, ptr %3, align 8, !tbaa !272
    #dbg_declare(ptr %3, !270, !DIExpression(), !274)
  store i64 %1, ptr %4, align 8, !tbaa !34
    #dbg_declare(ptr %4, !271, !DIExpression(), !275)
  %5 = load ptr, ptr %3, align 8, !dbg !276, !tbaa !272
  %6 = ptrtoint ptr %5 to i64, !dbg !277
  %7 = load i64, ptr %4, align 8, !dbg !278, !tbaa !34
  %8 = urem i64 %6, %7, !dbg !279
  %9 = icmp eq i64 %8, 0, !dbg !280
  %10 = zext i1 %9 to i32, !dbg !281
  ret i32 %10, !dbg !282
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #4

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nofree nosync nounwind willreturn }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!11, !12, !13, !14, !15}
!llvm.ident = !{!16}
!llvm.errno.tbaa = !{!17}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 27, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/memory/stack_realign.c", directory: ".", checksumkind: CSK_MD5, checksum: "1c78c58431243fb547f47b090f5166d2")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 5)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !10, splitDebugInlining: false, nameTableKind: None)
!8 = !{!4, !9}
!9 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!10 = !{!0}
!11 = !{i32 7, !"Dwarf Version", i32 5}
!12 = !{i32 2, !"Debug Info Version", i32 3}
!13 = !{i32 8, !"PIC Level", i32 2}
!14 = !{i32 7, !"PIE Level", i32 2}
!15 = !{i32 7, !"uwtable", i32 2}
!16 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!17 = !{!18, !19, i64 0}
!18 = !{!"__libc_errno", !19, i64 0}
!19 = !{!"int", !20, i64 0}
!20 = !{!"omnipotent char", !21, i64 0}
!21 = !{!"Simple C/C++ TBAA"}
!22 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 24, type: !23, scopeLine: 24, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !26, keyInstructions: true)
!23 = !DISubroutineType(types: !24)
!24 = !{!25}
!25 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!26 = !{!27, !29}
!27 = !DILocalVariable(name: "s", scope: !22, file: !2, line: 25, type: !28)
!28 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!29 = !DILocalVariable(name: "i", scope: !30, file: !2, line: 26, type: !25)
!30 = distinct !DILexicalBlock(scope: !22, file: !2, line: 26, column: 3)
!31 = !DILocation(line: 25, column: 3, scope: !22)
!32 = !DILocation(line: 25, column: 8, scope: !22)
!33 = !DILocation(line: 25, column: 8, scope: !22, atomGroup: 1, atomRank: 1)
!34 = !{!35, !35, i64 0}
!35 = !{!"long", !20, i64 0}
!36 = !DILocation(line: 26, column: 8, scope: !30)
!37 = !DILocation(line: 26, column: 12, scope: !30)
!38 = !DILocation(line: 26, column: 12, scope: !30, atomGroup: 2, atomRank: 1)
!39 = !{!19, !19, i64 0}
!40 = !DILocation(line: 26, column: 19, scope: !41)
!41 = distinct !DILexicalBlock(scope: !30, file: !2, line: 26, column: 3)
!42 = !DILocation(line: 26, column: 21, scope: !41, atomGroup: 3, atomRank: 1)
!43 = !DILocation(line: 26, column: 3, scope: !30, atomGroup: 4, atomRank: 1)
!44 = !DILocation(line: 26, column: 3, scope: !41)
!45 = !DILocation(line: 26, column: 41, scope: !41)
!46 = !DILocation(line: 26, column: 37, scope: !41)
!47 = !DILocation(line: 26, column: 51, scope: !41)
!48 = !DILocation(line: 26, column: 46, scope: !41)
!49 = !DILocation(line: 26, column: 44, scope: !41)
!50 = !DILocation(line: 26, column: 61, scope: !41)
!51 = !DILocation(line: 26, column: 82, scope: !41)
!52 = !DILocation(line: 26, column: 84, scope: !41)
!53 = !DILocation(line: 26, column: 56, scope: !41)
!54 = !DILocation(line: 26, column: 54, scope: !41)
!55 = !DILocation(line: 26, column: 34, scope: !41)
!56 = !DILocation(line: 26, column: 34, scope: !41, atomGroup: 5, atomRank: 2)
!57 = !DILocation(line: 26, column: 34, scope: !41, atomGroup: 5, atomRank: 1)
!58 = !DILocation(line: 26, column: 32, scope: !41, atomGroup: 7, atomRank: 1)
!59 = !DILocation(line: 26, column: 28, scope: !41)
!60 = !DILocation(line: 26, column: 28, scope: !41, atomGroup: 6, atomRank: 2)
!61 = !DILocation(line: 26, column: 28, scope: !41, atomGroup: 6, atomRank: 1)
!62 = distinct !{!62, !63, !64, !65}
!63 = !DILocation(line: 26, column: 3, scope: !30)
!64 = !DILocation(line: 26, column: 87, scope: !30)
!65 = !{!"llvm.loop.mustprogress"}
!66 = !DILocation(line: 27, column: 19, scope: !22)
!67 = !DILocation(line: 27, column: 3, scope: !22)
!68 = !DILocation(line: 29, column: 1, scope: !22)
!69 = !DILocation(line: 28, column: 3, scope: !22, atomGroup: 9, atomRank: 1)
!70 = distinct !DISubprogram(name: "f32", scope: !2, file: !2, line: 5, type: !71, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !73, keyInstructions: true)
!71 = !DISubroutineType(types: !72)
!72 = !{!25, !25}
!73 = !{!74, !75, !79, !80}
!74 = !DILocalVariable(name: "k", arg: 1, scope: !70, file: !2, line: 5, type: !25)
!75 = !DILocalVariable(name: "buf", scope: !70, file: !2, line: 6, type: !76, align: 256)
!76 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 320, elements: !77)
!77 = !{!78}
!78 = !DISubrange(count: 40)
!79 = !DILocalVariable(name: "x", scope: !70, file: !2, line: 7, type: !25)
!80 = !DILocalVariable(name: "i", scope: !81, file: !2, line: 8, type: !82)
!81 = distinct !DILexicalBlock(scope: !70, file: !2, line: 8, column: 3)
!82 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!83 = !DILocation(line: 5, column: 46, scope: !70)
!84 = !DILocation(line: 6, column: 3, scope: !70)
!85 = !DILocation(line: 6, column: 21, scope: !70)
!86 = !DILocation(line: 7, column: 3, scope: !70)
!87 = !DILocation(line: 7, column: 7, scope: !70)
!88 = !DILocation(line: 7, column: 11, scope: !70, atomGroup: 1, atomRank: 2)
!89 = !DILocation(line: 7, column: 7, scope: !70, atomGroup: 1, atomRank: 1)
!90 = !DILocation(line: 8, column: 8, scope: !81)
!91 = !DILocation(line: 8, column: 17, scope: !81)
!92 = !DILocation(line: 8, column: 17, scope: !81, atomGroup: 2, atomRank: 1)
!93 = !DILocation(line: 8, column: 24, scope: !94)
!94 = distinct !DILexicalBlock(scope: !81, file: !2, line: 8, column: 3)
!95 = !DILocation(line: 8, column: 26, scope: !94, atomGroup: 3, atomRank: 1)
!96 = !DILocation(line: 8, column: 3, scope: !81, atomGroup: 4, atomRank: 1)
!97 = !DILocation(line: 8, column: 3, scope: !94)
!98 = !DILocation(line: 8, column: 60, scope: !94, atomGroup: 5, atomRank: 3)
!99 = !DILocation(line: 8, column: 54, scope: !94, atomGroup: 5, atomRank: 2)
!100 = !DILocation(line: 8, column: 49, scope: !94)
!101 = !DILocation(line: 8, column: 45, scope: !94)
!102 = !DILocation(line: 8, column: 52, scope: !94, atomGroup: 5, atomRank: 1)
!103 = !{!20, !20, i64 0}
!104 = !DILocation(line: 8, column: 45, scope: !94, atomGroup: 7, atomRank: 1)
!105 = !DILocation(line: 8, column: 41, scope: !94)
!106 = !DILocation(line: 8, column: 41, scope: !94, atomGroup: 6, atomRank: 2)
!107 = !DILocation(line: 8, column: 41, scope: !94, atomGroup: 6, atomRank: 1)
!108 = distinct !{!108, !109, !110, !65}
!109 = !DILocation(line: 8, column: 3, scope: !81)
!110 = !DILocation(line: 8, column: 60, scope: !81)
!111 = !DILocation(line: 9, column: 16, scope: !70)
!112 = !DILocation(line: 9, column: 10, scope: !70)
!113 = !DILocation(line: 9, column: 25, scope: !70)
!114 = !DILocation(line: 9, column: 34, scope: !70)
!115 = !DILocation(line: 9, column: 32, scope: !70)
!116 = !DILocation(line: 9, column: 44, scope: !70)
!117 = !DILocation(line: 9, column: 42, scope: !70, atomGroup: 9, atomRank: 2)
!118 = !DILocation(line: 10, column: 1, scope: !70)
!119 = !DILocation(line: 9, column: 3, scope: !70, atomGroup: 9, atomRank: 1)
!120 = distinct !DISubprogram(name: "f64v", scope: !2, file: !2, line: 11, type: !71, scopeLine: 11, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !121, keyInstructions: true)
!121 = !{!122, !123, !127, !128, !132, !134, !135}
!122 = !DILocalVariable(name: "n", arg: 1, scope: !120, file: !2, line: 11, type: !25)
!123 = !DILocalVariable(name: "a", scope: !120, file: !2, line: 12, type: !124, align: 512)
!124 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 96, elements: !125)
!125 = !{!126}
!126 = !DISubrange(count: 3)
!127 = !DILocalVariable(name: "__vla_expr0", scope: !120, type: !9, flags: DIFlagArtificial)
!128 = !DILocalVariable(name: "v", scope: !120, file: !2, line: 13, type: !129)
!129 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, elements: !130)
!130 = !{!131}
!131 = !DISubrange(count: !127)
!132 = !DILocalVariable(name: "i", scope: !133, file: !2, line: 14, type: !25)
!133 = distinct !DILexicalBlock(scope: !120, file: !2, line: 14, column: 3)
!134 = !DILocalVariable(name: "__vla_expr1", scope: !120, type: !9, flags: DIFlagArtificial)
!135 = !DILocalVariable(name: "w", scope: !120, file: !2, line: 16, type: !136)
!136 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, elements: !137)
!137 = !{!138}
!138 = !DISubrange(count: !134)
!139 = !DILocation(line: 11, column: 47, scope: !120)
!140 = !DILocation(line: 12, column: 3, scope: !120)
!141 = !DILocation(line: 12, column: 20, scope: !120)
!142 = !DILocation(line: 13, column: 9, scope: !120)
!143 = !DILocation(line: 13, column: 3, scope: !120)
!144 = !DILocation(line: 0, scope: !120)
!145 = !DILocation(line: 13, column: 7, scope: !120)
!146 = !DILocation(line: 14, column: 8, scope: !133)
!147 = !DILocation(line: 14, column: 12, scope: !133)
!148 = !DILocation(line: 14, column: 12, scope: !133, atomGroup: 1, atomRank: 1)
!149 = !DILocation(line: 14, column: 19, scope: !150)
!150 = distinct !DILexicalBlock(scope: !133, file: !2, line: 14, column: 3)
!151 = !DILocation(line: 14, column: 23, scope: !150)
!152 = !DILocation(line: 14, column: 21, scope: !150, atomGroup: 2, atomRank: 1)
!153 = !DILocation(line: 14, column: 3, scope: !133, atomGroup: 3, atomRank: 1)
!154 = !DILocation(line: 14, column: 3, scope: !150)
!155 = !DILocation(line: 14, column: 38, scope: !150, atomGroup: 4, atomRank: 2)
!156 = !DILocation(line: 14, column: 33, scope: !150)
!157 = !DILocation(line: 14, column: 31, scope: !150)
!158 = !DILocation(line: 14, column: 36, scope: !150, atomGroup: 4, atomRank: 1)
!159 = !DILocation(line: 14, column: 31, scope: !150, atomGroup: 6, atomRank: 1)
!160 = !DILocation(line: 14, column: 27, scope: !150)
!161 = !DILocation(line: 14, column: 27, scope: !150, atomGroup: 5, atomRank: 2)
!162 = !DILocation(line: 14, column: 27, scope: !150, atomGroup: 5, atomRank: 1)
!163 = distinct !{!163, !164, !165, !65}
!164 = !DILocation(line: 14, column: 3, scope: !133)
!165 = !DILocation(line: 14, column: 38, scope: !133)
!166 = !DILocation(line: 15, column: 10, scope: !120, atomGroup: 7, atomRank: 2)
!167 = !DILocation(line: 15, column: 3, scope: !120)
!168 = !DILocation(line: 15, column: 8, scope: !120, atomGroup: 7, atomRank: 1)
!169 = !DILocation(line: 15, column: 22, scope: !120)
!170 = !DILocation(line: 15, column: 24, scope: !120)
!171 = !DILocation(line: 15, column: 20, scope: !120)
!172 = !DILocation(line: 15, column: 20, scope: !120, atomGroup: 8, atomRank: 2)
!173 = !DILocation(line: 15, column: 13, scope: !120)
!174 = !DILocation(line: 15, column: 18, scope: !120, atomGroup: 8, atomRank: 1)
!175 = !DILocation(line: 15, column: 43, scope: !120)
!176 = !DILocation(line: 15, column: 37, scope: !120, atomGroup: 9, atomRank: 2)
!177 = !DILocation(line: 15, column: 30, scope: !120)
!178 = !DILocation(line: 15, column: 35, scope: !120, atomGroup: 9, atomRank: 1)
!179 = !DILocation(line: 16, column: 9, scope: !120)
!180 = !DILocation(line: 16, column: 11, scope: !120)
!181 = !DILocation(line: 16, column: 3, scope: !120)
!182 = !DILocation(line: 16, column: 7, scope: !120)
!183 = !DILocation(line: 17, column: 5, scope: !120)
!184 = !DILocation(line: 17, column: 7, scope: !120)
!185 = !DILocation(line: 17, column: 11, scope: !120)
!186 = !DILocation(line: 17, column: 3, scope: !120)
!187 = !DILocation(line: 17, column: 16, scope: !120, atomGroup: 10, atomRank: 1)
!188 = !DILocation(line: 18, column: 10, scope: !120)
!189 = !DILocation(line: 18, column: 15, scope: !120)
!190 = !DILocation(line: 18, column: 23, scope: !120)
!191 = !DILocation(line: 18, column: 28, scope: !120)
!192 = !DILocation(line: 18, column: 21, scope: !120)
!193 = !DILocation(line: 18, column: 35, scope: !120)
!194 = !DILocation(line: 18, column: 33, scope: !120)
!195 = !DILocation(line: 18, column: 44, scope: !120)
!196 = !DILocation(line: 18, column: 46, scope: !120)
!197 = !DILocation(line: 18, column: 50, scope: !120)
!198 = !DILocation(line: 18, column: 42, scope: !120)
!199 = !DILocation(line: 18, column: 55, scope: !120)
!200 = !DILocation(line: 18, column: 40, scope: !120)
!201 = !DILocation(line: 18, column: 64, scope: !120)
!202 = !DILocation(line: 18, column: 76, scope: !120)
!203 = !DILocation(line: 18, column: 62, scope: !120, atomGroup: 12, atomRank: 2)
!204 = !DILocation(line: 19, column: 1, scope: !120)
!205 = !DILocation(line: 19, column: 1, scope: !120, atomGroup: 12, atomRank: 1)
!206 = distinct !DISubprogram(name: "many", scope: !2, file: !2, line: 20, type: !207, scopeLine: 20, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !209, keyInstructions: true)
!207 = !DISubroutineType(types: !208)
!208 = !{!28, !28, !28, !28, !28, !28, !28, !28, !28}
!209 = !{!210, !211, !212, !213, !214, !215, !216, !217, !218}
!210 = !DILocalVariable(name: "a", arg: 1, scope: !206, file: !2, line: 20, type: !28)
!211 = !DILocalVariable(name: "b", arg: 2, scope: !206, file: !2, line: 20, type: !28)
!212 = !DILocalVariable(name: "c", arg: 3, scope: !206, file: !2, line: 20, type: !28)
!213 = !DILocalVariable(name: "d", arg: 4, scope: !206, file: !2, line: 20, type: !28)
!214 = !DILocalVariable(name: "e", arg: 5, scope: !206, file: !2, line: 20, type: !28)
!215 = !DILocalVariable(name: "f", arg: 6, scope: !206, file: !2, line: 20, type: !28)
!216 = !DILocalVariable(name: "g", arg: 7, scope: !206, file: !2, line: 20, type: !28)
!217 = !DILocalVariable(name: "h", arg: 8, scope: !206, file: !2, line: 20, type: !28)
!218 = !DILocalVariable(name: "t", scope: !206, file: !2, line: 21, type: !219, align: 1024)
!219 = !DICompositeType(tag: DW_TAG_array_type, baseType: !28, size: 256, elements: !220)
!220 = !{!221}
!221 = !DISubrange(count: 4)
!222 = !DILocation(line: 20, column: 49, scope: !206)
!223 = !DILocation(line: 20, column: 57, scope: !206)
!224 = !DILocation(line: 20, column: 65, scope: !206)
!225 = !DILocation(line: 20, column: 73, scope: !206)
!226 = !DILocation(line: 20, column: 81, scope: !206)
!227 = !DILocation(line: 20, column: 89, scope: !206)
!228 = !DILocation(line: 20, column: 97, scope: !206)
!229 = !DILocation(line: 20, column: 105, scope: !206)
!230 = !DILocation(line: 21, column: 3, scope: !206)
!231 = !DILocation(line: 21, column: 22, scope: !206)
!232 = !DILocation(line: 21, column: 30, scope: !206)
!233 = !DILocation(line: 21, column: 34, scope: !206)
!234 = !DILocation(line: 21, column: 32, scope: !206, atomGroup: 1, atomRank: 2)
!235 = !DILocation(line: 21, column: 29, scope: !206, atomGroup: 1, atomRank: 1)
!236 = !DILocation(line: 21, column: 29, scope: !206)
!237 = !DILocation(line: 21, column: 37, scope: !206)
!238 = !DILocation(line: 21, column: 41, scope: !206)
!239 = !DILocation(line: 21, column: 39, scope: !206, atomGroup: 1, atomRank: 2)
!240 = !DILocation(line: 21, column: 44, scope: !206)
!241 = !DILocation(line: 21, column: 48, scope: !206)
!242 = !DILocation(line: 21, column: 46, scope: !206, atomGroup: 1, atomRank: 2)
!243 = !DILocation(line: 21, column: 51, scope: !206)
!244 = !DILocation(line: 21, column: 55, scope: !206)
!245 = !DILocation(line: 21, column: 53, scope: !206, atomGroup: 1, atomRank: 2)
!246 = !DILocation(line: 22, column: 10, scope: !206)
!247 = !DILocation(line: 22, column: 17, scope: !206)
!248 = !DILocation(line: 22, column: 15, scope: !206)
!249 = !DILocation(line: 22, column: 24, scope: !206)
!250 = !DILocation(line: 22, column: 31, scope: !206)
!251 = !DILocation(line: 22, column: 29, scope: !206)
!252 = !DILocation(line: 22, column: 22, scope: !206)
!253 = !DILocation(line: 22, column: 44, scope: !206)
!254 = !DILocation(line: 22, column: 38, scope: !206)
!255 = !DILocation(line: 22, column: 36, scope: !206, atomGroup: 3, atomRank: 2)
!256 = !DILocation(line: 23, column: 1, scope: !206)
!257 = !DILocation(line: 22, column: 3, scope: !206, atomGroup: 3, atomRank: 1)
!258 = !DISubprogram(name: "printf", scope: !259, file: !259, line: 370, type: !260, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!259 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!260 = !DISubroutineType(types: !261)
!261 = !{!25, !262, null}
!262 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !263)
!263 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !264, size: 64)
!264 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!265 = distinct !DISubprogram(name: "check", scope: !2, file: !2, line: 4, type: !266, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !269, keyInstructions: true)
!266 = !DISubroutineType(types: !267)
!267 = !{!25, !268, !9}
!268 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!269 = !{!270, !271}
!270 = !DILocalVariable(name: "p", arg: 1, scope: !265, file: !2, line: 4, type: !268)
!271 = !DILocalVariable(name: "a", arg: 2, scope: !265, file: !2, line: 4, type: !9)
!272 = !{!273, !273, i64 0}
!273 = !{!"any pointer", !20, i64 0}
!274 = !DILocation(line: 4, column: 24, scope: !265)
!275 = !DILocation(line: 4, column: 41, scope: !265)
!276 = !DILocation(line: 4, column: 69, scope: !265)
!277 = !DILocation(line: 4, column: 54, scope: !265)
!278 = !DILocation(line: 4, column: 73, scope: !265)
!279 = !DILocation(line: 4, column: 71, scope: !265)
!280 = !DILocation(line: 4, column: 76, scope: !265, atomGroup: 1, atomRank: 3)
!281 = !DILocation(line: 4, column: 76, scope: !265, atomGroup: 1, atomRank: 2)
!282 = !DILocation(line: 4, column: 46, scope: !265, atomGroup: 1, atomRank: 1)
