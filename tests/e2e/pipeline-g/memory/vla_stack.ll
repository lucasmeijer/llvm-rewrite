; @source: tests/e2e/src/memory/vla_stack.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/vla_stack.c'
source_filename = "tests/e2e/src/memory/vla_stack.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [19 x i8] c"%ld %d %ld %ld %d\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !24 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !31
    #dbg_declare(ptr %2, !29, !DIExpression(), !32)
  store i32 1, ptr %2, align 4, !dbg !33, !tbaa !34
  br label %3, !dbg !31

3:                                                ; preds = %21, %0
  %4 = load i32, ptr %2, align 4, !dbg !35, !tbaa !34
  %5 = icmp slt i32 %4, 40, !dbg !37
  br i1 %5, label %7, label %6, !dbg !38

6:                                                ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !39
  br label %24

7:                                                ; preds = %3
  %8 = load i32, ptr %2, align 4, !dbg !40, !tbaa !34
  %9 = call i64 @sum_vla(i32 noundef %8), !dbg !41
  %10 = load i32, ptr %2, align 4, !dbg !42, !tbaa !34
  %11 = call i32 @aligned_vla(i32 noundef %10), !dbg !43
  %12 = load i32, ptr %2, align 4, !dbg !44, !tbaa !34
  %13 = call i64 @loop_vla(i32 noundef %12), !dbg !45
  %14 = load i32, ptr %2, align 4, !dbg !46, !tbaa !34
  %15 = call i64 @loop_alloca(i32 noundef %14), !dbg !47
  %16 = load i32, ptr %2, align 4, !dbg !48, !tbaa !34
  %17 = load i32, ptr %2, align 4, !dbg !49, !tbaa !34
  %18 = add nsw i32 %17, 2, !dbg !50
  %19 = call i32 @matrix(i32 noundef %16, i32 noundef %18), !dbg !51
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %9, i32 noundef %11, i64 noundef %13, i64 noundef %15, i32 noundef %19), !dbg !52
  br label %21, !dbg !53

21:                                               ; preds = %7
  %22 = load i32, ptr %2, align 4, !dbg !54, !tbaa !34
  %23 = add nsw i32 %22, 7, !dbg !55
  store i32 %23, ptr %2, align 4, !dbg !56, !tbaa !34
  br label %3, !dbg !39, !llvm.loop !57

24:                                               ; preds = %6
  ret i32 0, !dbg !61
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !62 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal i64 @sum_vla(i32 noundef %0) #0 !dbg !69 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  store i32 %0, ptr %2, align 4, !tbaa !34
    #dbg_declare(ptr %2, !73, !DIExpression(), !79)
  %5 = load i32, ptr %2, align 4, !dbg !80, !tbaa !34
  %6 = zext i32 %5 to i64, !dbg !81
  %7 = call ptr @llvm.stacksave.p0(), !dbg !81
  store ptr %7, ptr %3, align 8, !dbg !81
  %8 = alloca i64, i64 %6, align 16, !dbg !81
  store i64 %6, ptr %4, align 8, !dbg !81
    #dbg_declare(ptr %4, !74, !DIExpression(), !82)
    #dbg_declare(ptr %8, !75, !DIExpression(), !83)
  %9 = load i32, ptr %2, align 4, !dbg !84, !tbaa !34
  %10 = call i64 @fill(ptr noundef %8, i32 noundef %9, i32 noundef 3), !dbg !85
  %11 = load ptr, ptr %3, align 8, !dbg !86
  call void @llvm.stackrestore.p0(ptr %11), !dbg !86
  ret i64 %10, !dbg !87
}

; Function Attrs: nounwind uwtable
define internal i32 @aligned_vla(i32 noundef %0) #0 !dbg !88 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !34
    #dbg_declare(ptr %2, !92, !DIExpression(), !104)
  %9 = load i32, ptr %2, align 4, !dbg !105, !tbaa !34
  %10 = zext i32 %9 to i64, !dbg !106
  %11 = call ptr @llvm.stacksave.p0(), !dbg !106
  store ptr %11, ptr %3, align 8, !dbg !106
  %12 = alloca i8, i64 %10, align 16, !dbg !106
  store i64 %10, ptr %4, align 8, !dbg !106
    #dbg_declare(ptr %4, !93, !DIExpression(), !107)
    #dbg_declare(ptr %12, !94, !DIExpression(), !108)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !109
    #dbg_declare(ptr %5, !98, !DIExpression(), !110)
  %13 = ptrtoint ptr %12 to i64, !dbg !111
  %14 = urem i64 %13, 16, !dbg !112
  %15 = icmp eq i64 %14, 0, !dbg !113
  %16 = zext i1 %15 to i32, !dbg !114
  store i32 %16, ptr %5, align 4, !dbg !115, !tbaa !34
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !116
    #dbg_declare(ptr %6, !99, !DIExpression(), !117)
  store i32 0, ptr %6, align 4, !dbg !118, !tbaa !34
  br label %17, !dbg !116

17:                                               ; preds = %29, %1
  %18 = load i32, ptr %6, align 4, !dbg !119, !tbaa !34
  %19 = load i32, ptr %2, align 4, !dbg !121, !tbaa !34
  %20 = icmp slt i32 %18, %19, !dbg !122
  br i1 %20, label %22, label %21, !dbg !123

21:                                               ; preds = %17
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !124
  br label %32

22:                                               ; preds = %17
  %23 = load i32, ptr %6, align 4, !dbg !125, !tbaa !34
  %24 = xor i32 %23, 85, !dbg !126
  %25 = trunc i32 %24 to i8, !dbg !127
  %26 = load i32, ptr %6, align 4, !dbg !128, !tbaa !34
  %27 = sext i32 %26 to i64, !dbg !129
  %28 = getelementptr inbounds i8, ptr %12, i64 %27, !dbg !129
  store i8 %25, ptr %28, align 1, !dbg !130, !tbaa !131
  br label %29, !dbg !132

29:                                               ; preds = %22
  %30 = load i32, ptr %6, align 4, !dbg !133, !tbaa !34
  %31 = add nsw i32 %30, 1, !dbg !134
  store i32 %31, ptr %6, align 4, !dbg !135, !tbaa !34
  br label %17, !dbg !124, !llvm.loop !136

32:                                               ; preds = %21
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !139
    #dbg_declare(ptr %7, !101, !DIExpression(), !140)
  store i32 0, ptr %7, align 4, !dbg !141, !tbaa !34
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !142
    #dbg_declare(ptr %8, !102, !DIExpression(), !143)
  store i32 0, ptr %8, align 4, !dbg !144, !tbaa !34
  br label %33, !dbg !142

33:                                               ; preds = %46, %32
  %34 = load i32, ptr %8, align 4, !dbg !145, !tbaa !34
  %35 = load i32, ptr %2, align 4, !dbg !147, !tbaa !34
  %36 = icmp slt i32 %34, %35, !dbg !148
  br i1 %36, label %38, label %37, !dbg !149

37:                                               ; preds = %33
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !150
  br label %49

38:                                               ; preds = %33
  %39 = load i32, ptr %8, align 4, !dbg !151, !tbaa !34
  %40 = sext i32 %39 to i64, !dbg !152
  %41 = getelementptr inbounds i8, ptr %12, i64 %40, !dbg !152
  %42 = load i8, ptr %41, align 1, !dbg !152, !tbaa !131
  %43 = sext i8 %42 to i32, !dbg !152
  %44 = load i32, ptr %7, align 4, !dbg !153, !tbaa !34
  %45 = add nsw i32 %44, %43, !dbg !154
  store i32 %45, ptr %7, align 4, !dbg !155, !tbaa !34
  br label %46, !dbg !156

46:                                               ; preds = %38
  %47 = load i32, ptr %8, align 4, !dbg !157, !tbaa !34
  %48 = add nsw i32 %47, 1, !dbg !158
  store i32 %48, ptr %8, align 4, !dbg !159, !tbaa !34
  br label %33, !dbg !150, !llvm.loop !160

49:                                               ; preds = %37
  %50 = load i32, ptr %5, align 4, !dbg !163, !tbaa !34
  %51 = mul nsw i32 %50, 100000, !dbg !164
  %52 = load i32, ptr %7, align 4, !dbg !165, !tbaa !34
  %53 = add nsw i32 %51, %52, !dbg !166
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !167
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !167
  %54 = load ptr, ptr %3, align 8, !dbg !167
  call void @llvm.stackrestore.p0(ptr %54), !dbg !167
  ret i32 %53, !dbg !168
}

; Function Attrs: nounwind uwtable
define internal i64 @loop_vla(i32 noundef %0) #0 !dbg !169 {
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca i64, align 8
  %8 = alloca i32, align 4
  %9 = alloca i64, align 8
  %10 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !34
    #dbg_declare(ptr %2, !171, !DIExpression(), !191)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !192
    #dbg_declare(ptr %3, !172, !DIExpression(), !193)
  store i64 0, ptr %3, align 8, !dbg !194, !tbaa !195
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !197
    #dbg_declare(ptr %4, !173, !DIExpression(), !198)
  store i32 1, ptr %4, align 4, !dbg !199, !tbaa !34
  br label %11, !dbg !197

11:                                               ; preds = %75, %1
  %12 = load i32, ptr %4, align 4, !dbg !200, !tbaa !34
  %13 = load i32, ptr %2, align 4, !dbg !201, !tbaa !34
  %14 = icmp sle i32 %12, %13, !dbg !202
  br i1 %14, label %16, label %15, !dbg !203

15:                                               ; preds = %11
  store i32 2, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !204
  br label %78

16:                                               ; preds = %11
  %17 = load i32, ptr %4, align 4, !dbg !205, !tbaa !34
  %18 = mul nsw i32 %17, 3, !dbg !206
  %19 = zext i32 %18 to i64, !dbg !207
  %20 = call ptr @llvm.stacksave.p0(), !dbg !207
  store ptr %20, ptr %6, align 8, !dbg !207
  %21 = alloca i32, i64 %19, align 16, !dbg !207
  store i64 %19, ptr %7, align 8, !dbg !207
    #dbg_declare(ptr %7, !175, !DIExpression(), !208)
    #dbg_declare(ptr %21, !178, !DIExpression(), !209)
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !210
    #dbg_declare(ptr %8, !182, !DIExpression(), !211)
  store i32 0, ptr %8, align 4, !dbg !212, !tbaa !34
  br label %22, !dbg !210

22:                                               ; preds = %35, %16
  %23 = load i32, ptr %8, align 4, !dbg !213, !tbaa !34
  %24 = load i32, ptr %4, align 4, !dbg !215, !tbaa !34
  %25 = mul nsw i32 %24, 3, !dbg !216
  %26 = icmp slt i32 %23, %25, !dbg !217
  br i1 %26, label %28, label %27, !dbg !218

27:                                               ; preds = %22
  store i32 5, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !219
  br label %38

28:                                               ; preds = %22
  %29 = load i32, ptr %8, align 4, !dbg !220, !tbaa !34
  %30 = load i32, ptr %4, align 4, !dbg !221, !tbaa !34
  %31 = mul nsw i32 %29, %30, !dbg !222
  %32 = load i32, ptr %8, align 4, !dbg !223, !tbaa !34
  %33 = sext i32 %32 to i64, !dbg !224
  %34 = getelementptr inbounds i32, ptr %21, i64 %33, !dbg !224
  store i32 %31, ptr %34, align 4, !dbg !225, !tbaa !34
  br label %35, !dbg !226

35:                                               ; preds = %28
  %36 = load i32, ptr %8, align 4, !dbg !227, !tbaa !34
  %37 = add nsw i32 %36, 1, !dbg !228
  store i32 %37, ptr %8, align 4, !dbg !229, !tbaa !34
  br label %22, !dbg !219, !llvm.loop !230

38:                                               ; preds = %27
  %39 = load i32, ptr %4, align 4, !dbg !233, !tbaa !34
  %40 = zext i32 %39 to i64, !dbg !234
  %41 = alloca i16, i64 %40, align 16, !dbg !234
  store i64 %40, ptr %9, align 8, !dbg !234
    #dbg_declare(ptr %9, !184, !DIExpression(), !208)
    #dbg_declare(ptr %41, !185, !DIExpression(), !235)
  call void @llvm.lifetime.start.p0(ptr %10) #4, !dbg !236
    #dbg_declare(ptr %10, !189, !DIExpression(), !237)
  store i32 0, ptr %10, align 4, !dbg !238, !tbaa !34
  br label %42, !dbg !236

42:                                               ; preds = %54, %38
  %43 = load i32, ptr %10, align 4, !dbg !239, !tbaa !34
  %44 = load i32, ptr %4, align 4, !dbg !241, !tbaa !34
  %45 = icmp slt i32 %43, %44, !dbg !242
  br i1 %45, label %47, label %46, !dbg !243

46:                                               ; preds = %42
  store i32 8, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %10) #4, !dbg !244
  br label %57

47:                                               ; preds = %42
  %48 = load i32, ptr %10, align 4, !dbg !245, !tbaa !34
  %49 = mul nsw i32 %48, 5, !dbg !246
  %50 = trunc i32 %49 to i16, !dbg !247
  %51 = load i32, ptr %10, align 4, !dbg !248, !tbaa !34
  %52 = sext i32 %51 to i64, !dbg !249
  %53 = getelementptr inbounds i16, ptr %41, i64 %52, !dbg !249
  store i16 %50, ptr %53, align 2, !dbg !250, !tbaa !251
  br label %54, !dbg !253

54:                                               ; preds = %47
  %55 = load i32, ptr %10, align 4, !dbg !254, !tbaa !34
  %56 = add nsw i32 %55, 1, !dbg !255
  store i32 %56, ptr %10, align 4, !dbg !256, !tbaa !34
  br label %42, !dbg !244, !llvm.loop !257

57:                                               ; preds = %46
  %58 = load i32, ptr %4, align 4, !dbg !260, !tbaa !34
  %59 = mul nsw i32 %58, 3, !dbg !261
  %60 = sub nsw i32 %59, 1, !dbg !262
  %61 = sext i32 %60 to i64, !dbg !263
  %62 = getelementptr inbounds i32, ptr %21, i64 %61, !dbg !263
  %63 = load i32, ptr %62, align 4, !dbg !263, !tbaa !34
  %64 = load i32, ptr %4, align 4, !dbg !264, !tbaa !34
  %65 = sub nsw i32 %64, 1, !dbg !265
  %66 = sext i32 %65 to i64, !dbg !266
  %67 = getelementptr inbounds i16, ptr %41, i64 %66, !dbg !266
  %68 = load i16, ptr %67, align 2, !dbg !266, !tbaa !251
  %69 = sext i16 %68 to i32, !dbg !266
  %70 = add nsw i32 %63, %69, !dbg !267
  %71 = sext i32 %70 to i64, !dbg !263
  %72 = load i64, ptr %3, align 8, !dbg !268, !tbaa !195
  %73 = add nsw i64 %72, %71, !dbg !269
  store i64 %73, ptr %3, align 8, !dbg !270, !tbaa !195
  %74 = load ptr, ptr %6, align 8, !dbg !271
  call void @llvm.stackrestore.p0(ptr %74), !dbg !271
  br label %75, !dbg !272

75:                                               ; preds = %57
  %76 = load i32, ptr %4, align 4, !dbg !273, !tbaa !34
  %77 = add nsw i32 %76, 1, !dbg !274
  store i32 %77, ptr %4, align 4, !dbg !275, !tbaa !34
  br label %11, !dbg !204, !llvm.loop !276

78:                                               ; preds = %15
  %79 = load i64, ptr %3, align 8, !dbg !279, !tbaa !195
  store i32 1, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !280
  ret i64 %79, !dbg !281
}

; Function Attrs: nounwind uwtable
define internal i64 @loop_alloca(i32 noundef %0) #0 !dbg !282 {
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !34
    #dbg_declare(ptr %2, !284, !DIExpression(), !294)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !295
    #dbg_declare(ptr %3, !285, !DIExpression(), !296)
  store i64 0, ptr %3, align 8, !dbg !297, !tbaa !195
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !298
    #dbg_declare(ptr %4, !286, !DIExpression(), !299)
  store i32 1, ptr %4, align 4, !dbg !300, !tbaa !34
  br label %8, !dbg !298

8:                                                ; preds = %44, %1
  %9 = load i32, ptr %4, align 4, !dbg !301, !tbaa !34
  %10 = load i32, ptr %2, align 4, !dbg !302, !tbaa !34
  %11 = icmp sle i32 %9, %10, !dbg !303
  br i1 %11, label %13, label %12, !dbg !304

12:                                               ; preds = %8
  store i32 2, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !305
  br label %47

13:                                               ; preds = %8
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !306
    #dbg_declare(ptr %6, !288, !DIExpression(), !307)
  %14 = load i32, ptr %4, align 4, !dbg !308, !tbaa !34
  %15 = sext i32 %14 to i64, !dbg !308
  %16 = mul i64 4, %15, !dbg !309
  %17 = alloca i8, i64 %16, align 16, !dbg !310
  store ptr %17, ptr %6, align 8, !dbg !311, !tbaa !312
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !315
    #dbg_declare(ptr %7, !292, !DIExpression(), !316)
  store i32 0, ptr %7, align 4, !dbg !317, !tbaa !34
  br label %18, !dbg !315

18:                                               ; preds = %31, %13
  %19 = load i32, ptr %7, align 4, !dbg !318, !tbaa !34
  %20 = load i32, ptr %4, align 4, !dbg !320, !tbaa !34
  %21 = icmp slt i32 %19, %20, !dbg !321
  br i1 %21, label %23, label %22, !dbg !322

22:                                               ; preds = %18
  store i32 5, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !323
  br label %34

23:                                               ; preds = %18
  %24 = load i32, ptr %7, align 4, !dbg !324, !tbaa !34
  %25 = load i32, ptr %4, align 4, !dbg !325, !tbaa !34
  %26 = add nsw i32 %24, %25, !dbg !326
  %27 = load ptr, ptr %6, align 8, !dbg !327, !tbaa !312
  %28 = load i32, ptr %7, align 4, !dbg !328, !tbaa !34
  %29 = sext i32 %28 to i64, !dbg !327
  %30 = getelementptr inbounds i32, ptr %27, i64 %29, !dbg !327
  store i32 %26, ptr %30, align 4, !dbg !329, !tbaa !34
  br label %31, !dbg !330

31:                                               ; preds = %23
  %32 = load i32, ptr %7, align 4, !dbg !331, !tbaa !34
  %33 = add nsw i32 %32, 1, !dbg !332
  store i32 %33, ptr %7, align 4, !dbg !333, !tbaa !34
  br label %18, !dbg !323, !llvm.loop !334

34:                                               ; preds = %22
  %35 = load ptr, ptr %6, align 8, !dbg !337, !tbaa !312
  %36 = load i32, ptr %4, align 4, !dbg !338, !tbaa !34
  %37 = sub nsw i32 %36, 1, !dbg !339
  %38 = sext i32 %37 to i64, !dbg !337
  %39 = getelementptr inbounds i32, ptr %35, i64 %38, !dbg !337
  %40 = load i32, ptr %39, align 4, !dbg !337, !tbaa !34
  %41 = sext i32 %40 to i64, !dbg !337
  %42 = load i64, ptr %3, align 8, !dbg !340, !tbaa !195
  %43 = add nsw i64 %42, %41, !dbg !341
  store i64 %43, ptr %3, align 8, !dbg !342, !tbaa !195
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !343
  br label %44, !dbg !344

44:                                               ; preds = %34
  %45 = load i32, ptr %4, align 4, !dbg !345, !tbaa !34
  %46 = add nsw i32 %45, 1, !dbg !346
  store i32 %46, ptr %4, align 4, !dbg !347, !tbaa !34
  br label %8, !dbg !305, !llvm.loop !348

47:                                               ; preds = %12
  %48 = load i64, ptr %3, align 8, !dbg !351, !tbaa !195
  store i32 1, ptr %5, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !352
  ret i64 %48, !dbg !353
}

; Function Attrs: nounwind uwtable
define internal i32 @matrix(i32 noundef %0, i32 noundef %1) #0 !dbg !354 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !34
    #dbg_declare(ptr %3, !358, !DIExpression(), !375)
  store i32 %1, ptr %4, align 4, !tbaa !34
    #dbg_declare(ptr %4, !359, !DIExpression(), !376)
  %13 = load i32, ptr %3, align 4, !dbg !377, !tbaa !34
  %14 = zext i32 %13 to i64, !dbg !378
  %15 = load i32, ptr %4, align 4, !dbg !379, !tbaa !34
  %16 = zext i32 %15 to i64, !dbg !378
  %17 = call ptr @llvm.stacksave.p0(), !dbg !378
  store ptr %17, ptr %5, align 8, !dbg !378
  %18 = mul nuw i64 %14, %16, !dbg !378
  %19 = alloca i32, i64 %18, align 16, !dbg !378
  store i64 %14, ptr %6, align 8, !dbg !378
  store i64 %16, ptr %7, align 8, !dbg !378
    #dbg_declare(ptr %6, !360, !DIExpression(), !380)
    #dbg_declare(ptr %7, !361, !DIExpression(), !380)
    #dbg_declare(ptr %19, !362, !DIExpression(), !381)
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !382
    #dbg_declare(ptr %8, !367, !DIExpression(), !383)
  store i32 0, ptr %8, align 4, !dbg !384, !tbaa !34
  br label %20, !dbg !382

20:                                               ; preds = %48, %2
  %21 = load i32, ptr %8, align 4, !dbg !385, !tbaa !34
  %22 = load i32, ptr %3, align 4, !dbg !386, !tbaa !34
  %23 = icmp slt i32 %21, %22, !dbg !387
  br i1 %23, label %25, label %24, !dbg !388

24:                                               ; preds = %20
  store i32 2, ptr %9, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !389
  br label %51

25:                                               ; preds = %20
  call void @llvm.lifetime.start.p0(ptr %10) #4, !dbg !390
    #dbg_declare(ptr %10, !369, !DIExpression(), !391)
  store i32 0, ptr %10, align 4, !dbg !392, !tbaa !34
  br label %26, !dbg !390

26:                                               ; preds = %44, %25
  %27 = load i32, ptr %10, align 4, !dbg !393, !tbaa !34
  %28 = load i32, ptr %4, align 4, !dbg !395, !tbaa !34
  %29 = icmp slt i32 %27, %28, !dbg !396
  br i1 %29, label %31, label %30, !dbg !397

30:                                               ; preds = %26
  store i32 5, ptr %9, align 4
  call void @llvm.lifetime.end.p0(ptr %10) #4, !dbg !398
  br label %47

31:                                               ; preds = %26
  %32 = load i32, ptr %8, align 4, !dbg !399, !tbaa !34
  %33 = load i32, ptr %4, align 4, !dbg !400, !tbaa !34
  %34 = mul nsw i32 %32, %33, !dbg !401
  %35 = load i32, ptr %10, align 4, !dbg !402, !tbaa !34
  %36 = add nsw i32 %34, %35, !dbg !403
  %37 = load i32, ptr %8, align 4, !dbg !404, !tbaa !34
  %38 = sext i32 %37 to i64, !dbg !405
  %39 = mul nsw i64 %38, %16, !dbg !405
  %40 = getelementptr inbounds i32, ptr %19, i64 %39, !dbg !405
  %41 = load i32, ptr %10, align 4, !dbg !406, !tbaa !34
  %42 = sext i32 %41 to i64, !dbg !405
  %43 = getelementptr inbounds i32, ptr %40, i64 %42, !dbg !405
  store i32 %36, ptr %43, align 4, !dbg !407, !tbaa !34
  br label %44, !dbg !408

44:                                               ; preds = %31
  %45 = load i32, ptr %10, align 4, !dbg !409, !tbaa !34
  %46 = add nsw i32 %45, 1, !dbg !410
  store i32 %46, ptr %10, align 4, !dbg !411, !tbaa !34
  br label %26, !dbg !398, !llvm.loop !412

47:                                               ; preds = %30
  br label %48, !dbg !415

48:                                               ; preds = %47
  %49 = load i32, ptr %8, align 4, !dbg !416, !tbaa !34
  %50 = add nsw i32 %49, 1, !dbg !417
  store i32 %50, ptr %8, align 4, !dbg !418, !tbaa !34
  br label %20, !dbg !389, !llvm.loop !419

51:                                               ; preds = %24
  call void @llvm.lifetime.start.p0(ptr %11) #4, !dbg !422
    #dbg_declare(ptr %11, !372, !DIExpression(), !423)
  store i32 0, ptr %11, align 4, !dbg !424, !tbaa !34
  call void @llvm.lifetime.start.p0(ptr %12) #4, !dbg !425
    #dbg_declare(ptr %12, !373, !DIExpression(), !426)
  store i32 0, ptr %12, align 4, !dbg !427, !tbaa !34
  br label %52, !dbg !425

52:                                               ; preds = %73, %51
  %53 = load i32, ptr %12, align 4, !dbg !428, !tbaa !34
  %54 = load i32, ptr %3, align 4, !dbg !430, !tbaa !34
  %55 = icmp slt i32 %53, %54, !dbg !431
  br i1 %55, label %57, label %56, !dbg !432

56:                                               ; preds = %52
  store i32 8, ptr %9, align 4
  call void @llvm.lifetime.end.p0(ptr %12) #4, !dbg !433
  br label %76

57:                                               ; preds = %52
  %58 = load i32, ptr %12, align 4, !dbg !434, !tbaa !34
  %59 = sext i32 %58 to i64, !dbg !435
  %60 = mul nsw i64 %59, %16, !dbg !435
  %61 = getelementptr inbounds i32, ptr %19, i64 %60, !dbg !435
  %62 = load i32, ptr %4, align 4, !dbg !436, !tbaa !34
  %63 = sub nsw i32 %62, 1, !dbg !437
  %64 = load i32, ptr %12, align 4, !dbg !438, !tbaa !34
  %65 = load i32, ptr %4, align 4, !dbg !439, !tbaa !34
  %66 = srem i32 %64, %65, !dbg !440
  %67 = sub nsw i32 %63, %66, !dbg !441
  %68 = sext i32 %67 to i64, !dbg !435
  %69 = getelementptr inbounds i32, ptr %61, i64 %68, !dbg !435
  %70 = load i32, ptr %69, align 4, !dbg !435, !tbaa !34
  %71 = load i32, ptr %11, align 4, !dbg !442, !tbaa !34
  %72 = add nsw i32 %71, %70, !dbg !443
  store i32 %72, ptr %11, align 4, !dbg !444, !tbaa !34
  br label %73, !dbg !445

73:                                               ; preds = %57
  %74 = load i32, ptr %12, align 4, !dbg !446, !tbaa !34
  %75 = add nsw i32 %74, 1, !dbg !447
  store i32 %75, ptr %12, align 4, !dbg !448, !tbaa !34
  br label %52, !dbg !433, !llvm.loop !449

76:                                               ; preds = %56
  %77 = load i32, ptr %11, align 4, !dbg !452, !tbaa !34
  store i32 1, ptr %9, align 4
  call void @llvm.lifetime.end.p0(ptr %11) #4, !dbg !453
  %78 = load ptr, ptr %5, align 8, !dbg !453
  call void @llvm.stackrestore.p0(ptr %78), !dbg !453
  ret i32 %77, !dbg !454
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #3

; Function Attrs: nounwind uwtable
define internal i64 @fill(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !455 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !466
    #dbg_declare(ptr %4, !460, !DIExpression(), !468)
  store i32 %1, ptr %5, align 4, !tbaa !34
    #dbg_declare(ptr %5, !461, !DIExpression(), !469)
  store i32 %2, ptr %6, align 4, !tbaa !34
    #dbg_declare(ptr %6, !462, !DIExpression(), !470)
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !471
    #dbg_declare(ptr %7, !463, !DIExpression(), !472)
  store i64 0, ptr %7, align 8, !dbg !473, !tbaa !195
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !474
    #dbg_declare(ptr %8, !464, !DIExpression(), !475)
  store i32 0, ptr %8, align 4, !dbg !476, !tbaa !34
  br label %9, !dbg !474

9:                                                ; preds = %31, %3
  %10 = load i32, ptr %8, align 4, !dbg !477, !tbaa !34
  %11 = load i32, ptr %5, align 4, !dbg !479, !tbaa !34
  %12 = icmp slt i32 %10, %11, !dbg !480
  br i1 %12, label %14, label %13, !dbg !481

13:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !482
  br label %34

14:                                               ; preds = %9
  %15 = load i32, ptr %8, align 4, !dbg !483, !tbaa !34
  %16 = sext i32 %15 to i64, !dbg !485
  %17 = load i32, ptr %6, align 4, !dbg !486, !tbaa !34
  %18 = sext i32 %17 to i64, !dbg !486
  %19 = mul nsw i64 %16, %18, !dbg !487
  %20 = load ptr, ptr %4, align 8, !dbg !488, !tbaa !466
  %21 = load i32, ptr %8, align 4, !dbg !489, !tbaa !34
  %22 = sext i32 %21 to i64, !dbg !488
  %23 = getelementptr inbounds i64, ptr %20, i64 %22, !dbg !488
  store i64 %19, ptr %23, align 8, !dbg !490, !tbaa !195
  %24 = load ptr, ptr %4, align 8, !dbg !491, !tbaa !466
  %25 = load i32, ptr %8, align 4, !dbg !492, !tbaa !34
  %26 = sext i32 %25 to i64, !dbg !491
  %27 = getelementptr inbounds i64, ptr %24, i64 %26, !dbg !491
  %28 = load i64, ptr %27, align 8, !dbg !491, !tbaa !195
  %29 = load i64, ptr %7, align 8, !dbg !493, !tbaa !195
  %30 = add nsw i64 %29, %28, !dbg !494
  store i64 %30, ptr %7, align 8, !dbg !495, !tbaa !195
  br label %31, !dbg !496

31:                                               ; preds = %14
  %32 = load i32, ptr %8, align 4, !dbg !497, !tbaa !34
  %33 = add nsw i32 %32, 1, !dbg !498
  store i32 %33, ptr %8, align 4, !dbg !499, !tbaa !34
  br label %9, !dbg !482, !llvm.loop !500

34:                                               ; preds = %13
  %35 = load i64, ptr %7, align 8, !dbg !503, !tbaa !195
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !504
  ret i64 %35, !dbg !505
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!13, !14, !15, !16, !17}
!llvm.ident = !{!18}
!llvm.errno.tbaa = !{!19}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 53, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/memory/vla_stack.c", directory: ".", checksumkind: CSK_MD5, checksum: "38cea3802eb1b10ab7360337a415e1ec")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 19)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !12, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10, !4, !11}
!9 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!10 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!11 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!12 = !{!0}
!13 = !{i32 7, !"Dwarf Version", i32 5}
!14 = !{i32 2, !"Debug Info Version", i32 3}
!15 = !{i32 8, !"PIC Level", i32 2}
!16 = !{i32 7, !"PIE Level", i32 2}
!17 = !{i32 7, !"uwtable", i32 2}
!18 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!19 = !{!20, !21, i64 0}
!20 = !{!"__libc_errno", !21, i64 0}
!21 = !{!"int", !22, i64 0}
!22 = !{!"omnipotent char", !23, i64 0}
!23 = !{!"Simple C/C++ TBAA"}
!24 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 52, type: !25, scopeLine: 52, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !28, keyInstructions: true)
!25 = !DISubroutineType(types: !26)
!26 = !{!27}
!27 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!28 = !{!29}
!29 = !DILocalVariable(name: "n", scope: !30, file: !2, line: 53, type: !27)
!30 = distinct !DILexicalBlock(scope: !24, file: !2, line: 53, column: 3)
!31 = !DILocation(line: 53, column: 8, scope: !30)
!32 = !DILocation(line: 53, column: 12, scope: !30)
!33 = !DILocation(line: 53, column: 12, scope: !30, atomGroup: 1, atomRank: 1)
!34 = !{!21, !21, i64 0}
!35 = !DILocation(line: 53, column: 19, scope: !36)
!36 = distinct !DILexicalBlock(scope: !30, file: !2, line: 53, column: 3)
!37 = !DILocation(line: 53, column: 21, scope: !36, atomGroup: 2, atomRank: 1)
!38 = !DILocation(line: 53, column: 3, scope: !30, atomGroup: 3, atomRank: 1)
!39 = !DILocation(line: 53, column: 3, scope: !36)
!40 = !DILocation(line: 53, column: 73, scope: !36)
!41 = !DILocation(line: 53, column: 65, scope: !36)
!42 = !DILocation(line: 53, column: 89, scope: !36)
!43 = !DILocation(line: 53, column: 77, scope: !36)
!44 = !DILocation(line: 53, column: 102, scope: !36)
!45 = !DILocation(line: 53, column: 93, scope: !36)
!46 = !DILocation(line: 53, column: 118, scope: !36)
!47 = !DILocation(line: 53, column: 106, scope: !36)
!48 = !DILocation(line: 53, column: 129, scope: !36)
!49 = !DILocation(line: 53, column: 132, scope: !36)
!50 = !DILocation(line: 53, column: 134, scope: !36)
!51 = !DILocation(line: 53, column: 122, scope: !36)
!52 = !DILocation(line: 53, column: 35, scope: !36)
!53 = !DILocation(line: 53, column: 35, scope: !36, atomGroup: 5, atomRank: 1)
!54 = !DILocation(line: 53, column: 29, scope: !36)
!55 = !DILocation(line: 53, column: 29, scope: !36, atomGroup: 4, atomRank: 2)
!56 = !DILocation(line: 53, column: 29, scope: !36, atomGroup: 4, atomRank: 1)
!57 = distinct !{!57, !58, !59, !60}
!58 = !DILocation(line: 53, column: 3, scope: !30)
!59 = !DILocation(line: 53, column: 138, scope: !30)
!60 = !{!"llvm.loop.mustprogress"}
!61 = !DILocation(line: 54, column: 3, scope: !24, atomGroup: 6, atomRank: 1)
!62 = !DISubprogram(name: "printf", scope: !63, file: !63, line: 370, type: !64, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!63 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!64 = !DISubroutineType(types: !65)
!65 = !{!27, !66, null}
!66 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !67)
!67 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !68, size: 64)
!68 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!69 = distinct !DISubprogram(name: "sum_vla", scope: !2, file: !2, line: 8, type: !70, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !72, keyInstructions: true)
!70 = !DISubroutineType(types: !71)
!71 = !{!9, !27}
!72 = !{!73, !74, !75}
!73 = !DILocalVariable(name: "n", arg: 1, scope: !69, file: !2, line: 8, type: !27)
!74 = !DILocalVariable(name: "__vla_expr0", scope: !69, type: !10, flags: DIFlagArtificial)
!75 = !DILocalVariable(name: "v", scope: !69, file: !2, line: 9, type: !76)
!76 = !DICompositeType(tag: DW_TAG_array_type, baseType: !9, elements: !77)
!77 = !{!78}
!78 = !DISubrange(count: !74)
!79 = !DILocation(line: 8, column: 25, scope: !69)
!80 = !DILocation(line: 9, column: 10, scope: !69)
!81 = !DILocation(line: 9, column: 3, scope: !69)
!82 = !DILocation(line: 0, scope: !69)
!83 = !DILocation(line: 9, column: 8, scope: !69)
!84 = !DILocation(line: 10, column: 18, scope: !69)
!85 = !DILocation(line: 10, column: 10, scope: !69, atomGroup: 2, atomRank: 2)
!86 = !DILocation(line: 11, column: 1, scope: !69)
!87 = !DILocation(line: 11, column: 1, scope: !69, atomGroup: 2, atomRank: 1)
!88 = distinct !DISubprogram(name: "aligned_vla", scope: !2, file: !2, line: 13, type: !89, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !91, keyInstructions: true)
!89 = !DISubroutineType(types: !90)
!90 = !{!27, !27}
!91 = !{!92, !93, !94, !98, !99, !101, !102}
!92 = !DILocalVariable(name: "n", arg: 1, scope: !88, file: !2, line: 13, type: !27)
!93 = !DILocalVariable(name: "__vla_expr0", scope: !88, type: !10, flags: DIFlagArtificial)
!94 = !DILocalVariable(name: "buf", scope: !88, file: !2, line: 14, type: !95, align: 128)
!95 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, elements: !96)
!96 = !{!97}
!97 = !DISubrange(count: !93)
!98 = !DILocalVariable(name: "ok", scope: !88, file: !2, line: 15, type: !27)
!99 = !DILocalVariable(name: "i", scope: !100, file: !2, line: 16, type: !27)
!100 = distinct !DILexicalBlock(scope: !88, file: !2, line: 16, column: 3)
!101 = !DILocalVariable(name: "s", scope: !88, file: !2, line: 17, type: !27)
!102 = !DILocalVariable(name: "i", scope: !103, file: !2, line: 18, type: !27)
!103 = distinct !DILexicalBlock(scope: !88, file: !2, line: 18, column: 3)
!104 = !DILocation(line: 13, column: 28, scope: !88)
!105 = !DILocation(line: 14, column: 25, scope: !88)
!106 = !DILocation(line: 14, column: 3, scope: !88)
!107 = !DILocation(line: 0, scope: !88)
!108 = !DILocation(line: 14, column: 21, scope: !88)
!109 = !DILocation(line: 15, column: 3, scope: !88)
!110 = !DILocation(line: 15, column: 7, scope: !88)
!111 = !DILocation(line: 15, column: 13, scope: !88)
!112 = !DILocation(line: 15, column: 32, scope: !88)
!113 = !DILocation(line: 15, column: 38, scope: !88, atomGroup: 1, atomRank: 3)
!114 = !DILocation(line: 15, column: 38, scope: !88, atomGroup: 1, atomRank: 2)
!115 = !DILocation(line: 15, column: 7, scope: !88, atomGroup: 1, atomRank: 1)
!116 = !DILocation(line: 16, column: 8, scope: !100)
!117 = !DILocation(line: 16, column: 12, scope: !100)
!118 = !DILocation(line: 16, column: 12, scope: !100, atomGroup: 2, atomRank: 1)
!119 = !DILocation(line: 16, column: 19, scope: !120)
!120 = distinct !DILexicalBlock(scope: !100, file: !2, line: 16, column: 3)
!121 = !DILocation(line: 16, column: 23, scope: !120)
!122 = !DILocation(line: 16, column: 21, scope: !120, atomGroup: 3, atomRank: 1)
!123 = !DILocation(line: 16, column: 3, scope: !100, atomGroup: 4, atomRank: 1)
!124 = !DILocation(line: 16, column: 3, scope: !120)
!125 = !DILocation(line: 16, column: 47, scope: !120)
!126 = !DILocation(line: 16, column: 49, scope: !120, atomGroup: 5, atomRank: 3)
!127 = !DILocation(line: 16, column: 40, scope: !120, atomGroup: 5, atomRank: 2)
!128 = !DILocation(line: 16, column: 35, scope: !120)
!129 = !DILocation(line: 16, column: 31, scope: !120)
!130 = !DILocation(line: 16, column: 38, scope: !120, atomGroup: 5, atomRank: 1)
!131 = !{!22, !22, i64 0}
!132 = !DILocation(line: 16, column: 31, scope: !120, atomGroup: 7, atomRank: 1)
!133 = !DILocation(line: 16, column: 27, scope: !120)
!134 = !DILocation(line: 16, column: 27, scope: !120, atomGroup: 6, atomRank: 2)
!135 = !DILocation(line: 16, column: 27, scope: !120, atomGroup: 6, atomRank: 1)
!136 = distinct !{!136, !137, !138, !60}
!137 = !DILocation(line: 16, column: 3, scope: !100)
!138 = !DILocation(line: 16, column: 55, scope: !100)
!139 = !DILocation(line: 17, column: 3, scope: !88)
!140 = !DILocation(line: 17, column: 7, scope: !88)
!141 = !DILocation(line: 17, column: 7, scope: !88, atomGroup: 8, atomRank: 1)
!142 = !DILocation(line: 18, column: 8, scope: !103)
!143 = !DILocation(line: 18, column: 12, scope: !103)
!144 = !DILocation(line: 18, column: 12, scope: !103, atomGroup: 9, atomRank: 1)
!145 = !DILocation(line: 18, column: 19, scope: !146)
!146 = distinct !DILexicalBlock(scope: !103, file: !2, line: 18, column: 3)
!147 = !DILocation(line: 18, column: 23, scope: !146)
!148 = !DILocation(line: 18, column: 21, scope: !146, atomGroup: 10, atomRank: 1)
!149 = !DILocation(line: 18, column: 3, scope: !103, atomGroup: 11, atomRank: 1)
!150 = !DILocation(line: 18, column: 3, scope: !146)
!151 = !DILocation(line: 18, column: 40, scope: !146)
!152 = !DILocation(line: 18, column: 36, scope: !146)
!153 = !DILocation(line: 18, column: 33, scope: !146)
!154 = !DILocation(line: 18, column: 33, scope: !146, atomGroup: 12, atomRank: 2)
!155 = !DILocation(line: 18, column: 33, scope: !146, atomGroup: 12, atomRank: 1)
!156 = !DILocation(line: 18, column: 31, scope: !146, atomGroup: 14, atomRank: 1)
!157 = !DILocation(line: 18, column: 27, scope: !146)
!158 = !DILocation(line: 18, column: 27, scope: !146, atomGroup: 13, atomRank: 2)
!159 = !DILocation(line: 18, column: 27, scope: !146, atomGroup: 13, atomRank: 1)
!160 = distinct !{!160, !161, !162, !60}
!161 = !DILocation(line: 18, column: 3, scope: !103)
!162 = !DILocation(line: 18, column: 41, scope: !103)
!163 = !DILocation(line: 19, column: 10, scope: !88)
!164 = !DILocation(line: 19, column: 13, scope: !88)
!165 = !DILocation(line: 19, column: 24, scope: !88)
!166 = !DILocation(line: 19, column: 22, scope: !88, atomGroup: 16, atomRank: 2)
!167 = !DILocation(line: 20, column: 1, scope: !88)
!168 = !DILocation(line: 20, column: 1, scope: !88, atomGroup: 16, atomRank: 1)
!169 = distinct !DISubprogram(name: "loop_vla", scope: !2, file: !2, line: 22, type: !70, scopeLine: 22, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !170, keyInstructions: true)
!170 = !{!171, !172, !173, !175, !178, !182, !184, !185, !189}
!171 = !DILocalVariable(name: "iters", arg: 1, scope: !169, file: !2, line: 22, type: !27)
!172 = !DILocalVariable(name: "total", scope: !169, file: !2, line: 23, type: !9)
!173 = !DILocalVariable(name: "k", scope: !174, file: !2, line: 24, type: !27)
!174 = distinct !DILexicalBlock(scope: !169, file: !2, line: 24, column: 3)
!175 = !DILocalVariable(name: "__vla_expr0", scope: !176, type: !10, flags: DIFlagArtificial)
!176 = distinct !DILexicalBlock(scope: !177, file: !2, line: 24, column: 36)
!177 = distinct !DILexicalBlock(scope: !174, file: !2, line: 24, column: 3)
!178 = !DILocalVariable(name: "m", scope: !176, file: !2, line: 25, type: !179)
!179 = !DICompositeType(tag: DW_TAG_array_type, baseType: !27, elements: !180)
!180 = !{!181}
!181 = !DISubrange(count: !175)
!182 = !DILocalVariable(name: "i", scope: !183, file: !2, line: 26, type: !27)
!183 = distinct !DILexicalBlock(scope: !176, file: !2, line: 26, column: 5)
!184 = !DILocalVariable(name: "__vla_expr1", scope: !176, type: !10, flags: DIFlagArtificial)
!185 = !DILocalVariable(name: "d", scope: !176, file: !2, line: 27, type: !186)
!186 = !DICompositeType(tag: DW_TAG_array_type, baseType: !11, elements: !187)
!187 = !{!188}
!188 = !DISubrange(count: !184)
!189 = !DILocalVariable(name: "i", scope: !190, file: !2, line: 28, type: !27)
!190 = distinct !DILexicalBlock(scope: !176, file: !2, line: 28, column: 5)
!191 = !DILocation(line: 22, column: 26, scope: !169)
!192 = !DILocation(line: 23, column: 3, scope: !169)
!193 = !DILocation(line: 23, column: 8, scope: !169)
!194 = !DILocation(line: 23, column: 8, scope: !169, atomGroup: 1, atomRank: 1)
!195 = !{!196, !196, i64 0}
!196 = !{!"long", !22, i64 0}
!197 = !DILocation(line: 24, column: 8, scope: !174)
!198 = !DILocation(line: 24, column: 12, scope: !174)
!199 = !DILocation(line: 24, column: 12, scope: !174, atomGroup: 2, atomRank: 1)
!200 = !DILocation(line: 24, column: 19, scope: !177)
!201 = !DILocation(line: 24, column: 24, scope: !177)
!202 = !DILocation(line: 24, column: 21, scope: !177, atomGroup: 3, atomRank: 1)
!203 = !DILocation(line: 24, column: 3, scope: !174, atomGroup: 4, atomRank: 1)
!204 = !DILocation(line: 24, column: 3, scope: !177)
!205 = !DILocation(line: 25, column: 11, scope: !176)
!206 = !DILocation(line: 25, column: 13, scope: !176)
!207 = !DILocation(line: 25, column: 5, scope: !176)
!208 = !DILocation(line: 0, scope: !176)
!209 = !DILocation(line: 25, column: 9, scope: !176)
!210 = !DILocation(line: 26, column: 10, scope: !183)
!211 = !DILocation(line: 26, column: 14, scope: !183)
!212 = !DILocation(line: 26, column: 14, scope: !183, atomGroup: 5, atomRank: 1)
!213 = !DILocation(line: 26, column: 21, scope: !214)
!214 = distinct !DILexicalBlock(scope: !183, file: !2, line: 26, column: 5)
!215 = !DILocation(line: 26, column: 25, scope: !214)
!216 = !DILocation(line: 26, column: 27, scope: !214)
!217 = !DILocation(line: 26, column: 23, scope: !214, atomGroup: 6, atomRank: 1)
!218 = !DILocation(line: 26, column: 5, scope: !183, atomGroup: 7, atomRank: 1)
!219 = !DILocation(line: 26, column: 5, scope: !214)
!220 = !DILocation(line: 26, column: 44, scope: !214)
!221 = !DILocation(line: 26, column: 48, scope: !214)
!222 = !DILocation(line: 26, column: 46, scope: !214, atomGroup: 8, atomRank: 2)
!223 = !DILocation(line: 26, column: 39, scope: !214)
!224 = !DILocation(line: 26, column: 37, scope: !214)
!225 = !DILocation(line: 26, column: 42, scope: !214, atomGroup: 8, atomRank: 1)
!226 = !DILocation(line: 26, column: 37, scope: !214, atomGroup: 10, atomRank: 1)
!227 = !DILocation(line: 26, column: 33, scope: !214)
!228 = !DILocation(line: 26, column: 33, scope: !214, atomGroup: 9, atomRank: 2)
!229 = !DILocation(line: 26, column: 33, scope: !214, atomGroup: 9, atomRank: 1)
!230 = distinct !{!230, !231, !232, !60}
!231 = !DILocation(line: 26, column: 5, scope: !183)
!232 = !DILocation(line: 26, column: 48, scope: !183)
!233 = !DILocation(line: 27, column: 13, scope: !176)
!234 = !DILocation(line: 27, column: 5, scope: !176)
!235 = !DILocation(line: 27, column: 11, scope: !176)
!236 = !DILocation(line: 28, column: 10, scope: !190)
!237 = !DILocation(line: 28, column: 14, scope: !190)
!238 = !DILocation(line: 28, column: 14, scope: !190, atomGroup: 11, atomRank: 1)
!239 = !DILocation(line: 28, column: 21, scope: !240)
!240 = distinct !DILexicalBlock(scope: !190, file: !2, line: 28, column: 5)
!241 = !DILocation(line: 28, column: 25, scope: !240)
!242 = !DILocation(line: 28, column: 23, scope: !240, atomGroup: 12, atomRank: 1)
!243 = !DILocation(line: 28, column: 5, scope: !190, atomGroup: 13, atomRank: 1)
!244 = !DILocation(line: 28, column: 5, scope: !240)
!245 = !DILocation(line: 28, column: 48, scope: !240)
!246 = !DILocation(line: 28, column: 50, scope: !240, atomGroup: 14, atomRank: 3)
!247 = !DILocation(line: 28, column: 40, scope: !240, atomGroup: 14, atomRank: 2)
!248 = !DILocation(line: 28, column: 35, scope: !240)
!249 = !DILocation(line: 28, column: 33, scope: !240)
!250 = !DILocation(line: 28, column: 38, scope: !240, atomGroup: 14, atomRank: 1)
!251 = !{!252, !252, i64 0}
!252 = !{!"short", !22, i64 0}
!253 = !DILocation(line: 28, column: 33, scope: !240, atomGroup: 16, atomRank: 1)
!254 = !DILocation(line: 28, column: 29, scope: !240)
!255 = !DILocation(line: 28, column: 29, scope: !240, atomGroup: 15, atomRank: 2)
!256 = !DILocation(line: 28, column: 29, scope: !240, atomGroup: 15, atomRank: 1)
!257 = distinct !{!257, !258, !259, !60}
!258 = !DILocation(line: 28, column: 5, scope: !190)
!259 = !DILocation(line: 28, column: 53, scope: !190)
!260 = !DILocation(line: 29, column: 16, scope: !176)
!261 = !DILocation(line: 29, column: 18, scope: !176)
!262 = !DILocation(line: 29, column: 22, scope: !176)
!263 = !DILocation(line: 29, column: 14, scope: !176)
!264 = !DILocation(line: 29, column: 31, scope: !176)
!265 = !DILocation(line: 29, column: 33, scope: !176)
!266 = !DILocation(line: 29, column: 29, scope: !176)
!267 = !DILocation(line: 29, column: 27, scope: !176)
!268 = !DILocation(line: 29, column: 11, scope: !176)
!269 = !DILocation(line: 29, column: 11, scope: !176, atomGroup: 17, atomRank: 2)
!270 = !DILocation(line: 29, column: 11, scope: !176, atomGroup: 17, atomRank: 1)
!271 = !DILocation(line: 30, column: 3, scope: !177)
!272 = !DILocation(line: 30, column: 3, scope: !176, atomGroup: 19, atomRank: 1)
!273 = !DILocation(line: 24, column: 32, scope: !177)
!274 = !DILocation(line: 24, column: 32, scope: !177, atomGroup: 18, atomRank: 2)
!275 = !DILocation(line: 24, column: 32, scope: !177, atomGroup: 18, atomRank: 1)
!276 = distinct !{!276, !277, !278, !60}
!277 = !DILocation(line: 24, column: 3, scope: !174)
!278 = !DILocation(line: 30, column: 3, scope: !174)
!279 = !DILocation(line: 31, column: 10, scope: !169, atomGroup: 21, atomRank: 2)
!280 = !DILocation(line: 32, column: 1, scope: !169)
!281 = !DILocation(line: 31, column: 3, scope: !169, atomGroup: 21, atomRank: 1)
!282 = distinct !DISubprogram(name: "loop_alloca", scope: !2, file: !2, line: 34, type: !70, scopeLine: 34, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !283, keyInstructions: true)
!283 = !{!284, !285, !286, !288, !292}
!284 = !DILocalVariable(name: "n", arg: 1, scope: !282, file: !2, line: 34, type: !27)
!285 = !DILocalVariable(name: "t", scope: !282, file: !2, line: 35, type: !9)
!286 = !DILocalVariable(name: "i", scope: !287, file: !2, line: 36, type: !27)
!287 = distinct !DILexicalBlock(scope: !282, file: !2, line: 36, column: 3)
!288 = !DILocalVariable(name: "p", scope: !289, file: !2, line: 37, type: !291)
!289 = distinct !DILexicalBlock(scope: !290, file: !2, line: 36, column: 32)
!290 = distinct !DILexicalBlock(scope: !287, file: !2, line: 36, column: 3)
!291 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !27, size: 64)
!292 = !DILocalVariable(name: "j", scope: !293, file: !2, line: 38, type: !27)
!293 = distinct !DILexicalBlock(scope: !289, file: !2, line: 38, column: 5)
!294 = !DILocation(line: 34, column: 29, scope: !282)
!295 = !DILocation(line: 35, column: 3, scope: !282)
!296 = !DILocation(line: 35, column: 8, scope: !282)
!297 = !DILocation(line: 35, column: 8, scope: !282, atomGroup: 1, atomRank: 1)
!298 = !DILocation(line: 36, column: 8, scope: !287)
!299 = !DILocation(line: 36, column: 12, scope: !287)
!300 = !DILocation(line: 36, column: 12, scope: !287, atomGroup: 2, atomRank: 1)
!301 = !DILocation(line: 36, column: 19, scope: !290)
!302 = !DILocation(line: 36, column: 24, scope: !290)
!303 = !DILocation(line: 36, column: 21, scope: !290, atomGroup: 3, atomRank: 1)
!304 = !DILocation(line: 36, column: 3, scope: !287, atomGroup: 4, atomRank: 1)
!305 = !DILocation(line: 36, column: 3, scope: !290)
!306 = !DILocation(line: 37, column: 5, scope: !289)
!307 = !DILocation(line: 37, column: 10, scope: !289)
!308 = !DILocation(line: 37, column: 35, scope: !289)
!309 = !DILocation(line: 37, column: 33, scope: !289)
!310 = !DILocation(line: 37, column: 14, scope: !289, atomGroup: 5, atomRank: 2)
!311 = !DILocation(line: 37, column: 10, scope: !289, atomGroup: 5, atomRank: 1)
!312 = !{!313, !313, i64 0}
!313 = !{!"p1 int", !314, i64 0}
!314 = !{!"any pointer", !22, i64 0}
!315 = !DILocation(line: 38, column: 10, scope: !293)
!316 = !DILocation(line: 38, column: 14, scope: !293)
!317 = !DILocation(line: 38, column: 14, scope: !293, atomGroup: 6, atomRank: 1)
!318 = !DILocation(line: 38, column: 21, scope: !319)
!319 = distinct !DILexicalBlock(scope: !293, file: !2, line: 38, column: 5)
!320 = !DILocation(line: 38, column: 25, scope: !319)
!321 = !DILocation(line: 38, column: 23, scope: !319, atomGroup: 7, atomRank: 1)
!322 = !DILocation(line: 38, column: 5, scope: !293, atomGroup: 8, atomRank: 1)
!323 = !DILocation(line: 38, column: 5, scope: !319)
!324 = !DILocation(line: 38, column: 40, scope: !319)
!325 = !DILocation(line: 38, column: 44, scope: !319)
!326 = !DILocation(line: 38, column: 42, scope: !319, atomGroup: 9, atomRank: 2)
!327 = !DILocation(line: 38, column: 33, scope: !319)
!328 = !DILocation(line: 38, column: 35, scope: !319)
!329 = !DILocation(line: 38, column: 38, scope: !319, atomGroup: 9, atomRank: 1)
!330 = !DILocation(line: 38, column: 33, scope: !319, atomGroup: 11, atomRank: 1)
!331 = !DILocation(line: 38, column: 29, scope: !319)
!332 = !DILocation(line: 38, column: 29, scope: !319, atomGroup: 10, atomRank: 2)
!333 = !DILocation(line: 38, column: 29, scope: !319, atomGroup: 10, atomRank: 1)
!334 = distinct !{!334, !335, !336, !60}
!335 = !DILocation(line: 38, column: 5, scope: !293)
!336 = !DILocation(line: 38, column: 44, scope: !293)
!337 = !DILocation(line: 39, column: 10, scope: !289)
!338 = !DILocation(line: 39, column: 12, scope: !289)
!339 = !DILocation(line: 39, column: 14, scope: !289)
!340 = !DILocation(line: 39, column: 7, scope: !289)
!341 = !DILocation(line: 39, column: 7, scope: !289, atomGroup: 12, atomRank: 2)
!342 = !DILocation(line: 39, column: 7, scope: !289, atomGroup: 12, atomRank: 1)
!343 = !DILocation(line: 40, column: 3, scope: !290)
!344 = !DILocation(line: 40, column: 3, scope: !289, atomGroup: 14, atomRank: 1)
!345 = !DILocation(line: 36, column: 28, scope: !290)
!346 = !DILocation(line: 36, column: 28, scope: !290, atomGroup: 13, atomRank: 2)
!347 = !DILocation(line: 36, column: 28, scope: !290, atomGroup: 13, atomRank: 1)
!348 = distinct !{!348, !349, !350, !60}
!349 = !DILocation(line: 36, column: 3, scope: !287)
!350 = !DILocation(line: 40, column: 3, scope: !287)
!351 = !DILocation(line: 41, column: 10, scope: !282, atomGroup: 16, atomRank: 2)
!352 = !DILocation(line: 42, column: 1, scope: !282)
!353 = !DILocation(line: 41, column: 3, scope: !282, atomGroup: 16, atomRank: 1)
!354 = distinct !DISubprogram(name: "matrix", scope: !2, file: !2, line: 44, type: !355, scopeLine: 44, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !357, keyInstructions: true)
!355 = !DISubroutineType(types: !356)
!356 = !{!27, !27, !27}
!357 = !{!358, !359, !360, !361, !362, !367, !369, !372, !373}
!358 = !DILocalVariable(name: "r", arg: 1, scope: !354, file: !2, line: 44, type: !27)
!359 = !DILocalVariable(name: "c", arg: 2, scope: !354, file: !2, line: 44, type: !27)
!360 = !DILocalVariable(name: "__vla_expr0", scope: !354, type: !10, flags: DIFlagArtificial)
!361 = !DILocalVariable(name: "__vla_expr1", scope: !354, type: !10, flags: DIFlagArtificial)
!362 = !DILocalVariable(name: "m", scope: !354, file: !2, line: 45, type: !363)
!363 = !DICompositeType(tag: DW_TAG_array_type, baseType: !27, elements: !364)
!364 = !{!365, !366}
!365 = !DISubrange(count: !360)
!366 = !DISubrange(count: !361)
!367 = !DILocalVariable(name: "i", scope: !368, file: !2, line: 46, type: !27)
!368 = distinct !DILexicalBlock(scope: !354, file: !2, line: 46, column: 3)
!369 = !DILocalVariable(name: "j", scope: !370, file: !2, line: 46, type: !27)
!370 = distinct !DILexicalBlock(scope: !371, file: !2, line: 46, column: 31)
!371 = distinct !DILexicalBlock(scope: !368, file: !2, line: 46, column: 3)
!372 = !DILocalVariable(name: "s", scope: !354, file: !2, line: 47, type: !27)
!373 = !DILocalVariable(name: "i", scope: !374, file: !2, line: 48, type: !27)
!374 = distinct !DILexicalBlock(scope: !354, file: !2, line: 48, column: 3)
!375 = !DILocation(line: 44, column: 23, scope: !354)
!376 = !DILocation(line: 44, column: 30, scope: !354)
!377 = !DILocation(line: 45, column: 9, scope: !354)
!378 = !DILocation(line: 45, column: 3, scope: !354)
!379 = !DILocation(line: 45, column: 12, scope: !354)
!380 = !DILocation(line: 0, scope: !354)
!381 = !DILocation(line: 45, column: 7, scope: !354)
!382 = !DILocation(line: 46, column: 8, scope: !368)
!383 = !DILocation(line: 46, column: 12, scope: !368)
!384 = !DILocation(line: 46, column: 12, scope: !368, atomGroup: 1, atomRank: 1)
!385 = !DILocation(line: 46, column: 19, scope: !371)
!386 = !DILocation(line: 46, column: 23, scope: !371)
!387 = !DILocation(line: 46, column: 21, scope: !371, atomGroup: 2, atomRank: 1)
!388 = !DILocation(line: 46, column: 3, scope: !368, atomGroup: 3, atomRank: 1)
!389 = !DILocation(line: 46, column: 3, scope: !371)
!390 = !DILocation(line: 46, column: 36, scope: !370)
!391 = !DILocation(line: 46, column: 40, scope: !370)
!392 = !DILocation(line: 46, column: 40, scope: !370, atomGroup: 4, atomRank: 1)
!393 = !DILocation(line: 46, column: 47, scope: !394)
!394 = distinct !DILexicalBlock(scope: !370, file: !2, line: 46, column: 31)
!395 = !DILocation(line: 46, column: 51, scope: !394)
!396 = !DILocation(line: 46, column: 49, scope: !394, atomGroup: 5, atomRank: 1)
!397 = !DILocation(line: 46, column: 31, scope: !370, atomGroup: 6, atomRank: 1)
!398 = !DILocation(line: 46, column: 31, scope: !394)
!399 = !DILocation(line: 46, column: 69, scope: !394)
!400 = !DILocation(line: 46, column: 73, scope: !394)
!401 = !DILocation(line: 46, column: 71, scope: !394)
!402 = !DILocation(line: 46, column: 77, scope: !394)
!403 = !DILocation(line: 46, column: 75, scope: !394, atomGroup: 7, atomRank: 2)
!404 = !DILocation(line: 46, column: 61, scope: !394)
!405 = !DILocation(line: 46, column: 59, scope: !394)
!406 = !DILocation(line: 46, column: 64, scope: !394)
!407 = !DILocation(line: 46, column: 67, scope: !394, atomGroup: 7, atomRank: 1)
!408 = !DILocation(line: 46, column: 59, scope: !394, atomGroup: 9, atomRank: 1)
!409 = !DILocation(line: 46, column: 55, scope: !394)
!410 = !DILocation(line: 46, column: 55, scope: !394, atomGroup: 8, atomRank: 2)
!411 = !DILocation(line: 46, column: 55, scope: !394, atomGroup: 8, atomRank: 1)
!412 = distinct !{!412, !413, !414, !60}
!413 = !DILocation(line: 46, column: 31, scope: !370)
!414 = !DILocation(line: 46, column: 77, scope: !370)
!415 = !DILocation(line: 46, column: 77, scope: !370, atomGroup: 11, atomRank: 1)
!416 = !DILocation(line: 46, column: 27, scope: !371)
!417 = !DILocation(line: 46, column: 27, scope: !371, atomGroup: 10, atomRank: 2)
!418 = !DILocation(line: 46, column: 27, scope: !371, atomGroup: 10, atomRank: 1)
!419 = distinct !{!419, !420, !421, !60}
!420 = !DILocation(line: 46, column: 3, scope: !368)
!421 = !DILocation(line: 46, column: 77, scope: !368)
!422 = !DILocation(line: 47, column: 3, scope: !354)
!423 = !DILocation(line: 47, column: 7, scope: !354)
!424 = !DILocation(line: 47, column: 7, scope: !354, atomGroup: 12, atomRank: 1)
!425 = !DILocation(line: 48, column: 8, scope: !374)
!426 = !DILocation(line: 48, column: 12, scope: !374)
!427 = !DILocation(line: 48, column: 12, scope: !374, atomGroup: 13, atomRank: 1)
!428 = !DILocation(line: 48, column: 19, scope: !429)
!429 = distinct !DILexicalBlock(scope: !374, file: !2, line: 48, column: 3)
!430 = !DILocation(line: 48, column: 23, scope: !429)
!431 = !DILocation(line: 48, column: 21, scope: !429, atomGroup: 14, atomRank: 1)
!432 = !DILocation(line: 48, column: 3, scope: !374, atomGroup: 15, atomRank: 1)
!433 = !DILocation(line: 48, column: 3, scope: !429)
!434 = !DILocation(line: 48, column: 38, scope: !429)
!435 = !DILocation(line: 48, column: 36, scope: !429)
!436 = !DILocation(line: 48, column: 41, scope: !429)
!437 = !DILocation(line: 48, column: 43, scope: !429)
!438 = !DILocation(line: 48, column: 49, scope: !429)
!439 = !DILocation(line: 48, column: 53, scope: !429)
!440 = !DILocation(line: 48, column: 51, scope: !429)
!441 = !DILocation(line: 48, column: 47, scope: !429)
!442 = !DILocation(line: 48, column: 33, scope: !429)
!443 = !DILocation(line: 48, column: 33, scope: !429, atomGroup: 16, atomRank: 2)
!444 = !DILocation(line: 48, column: 33, scope: !429, atomGroup: 16, atomRank: 1)
!445 = !DILocation(line: 48, column: 31, scope: !429, atomGroup: 18, atomRank: 1)
!446 = !DILocation(line: 48, column: 27, scope: !429)
!447 = !DILocation(line: 48, column: 27, scope: !429, atomGroup: 17, atomRank: 2)
!448 = !DILocation(line: 48, column: 27, scope: !429, atomGroup: 17, atomRank: 1)
!449 = distinct !{!449, !450, !451, !60}
!450 = !DILocation(line: 48, column: 3, scope: !374)
!451 = !DILocation(line: 48, column: 54, scope: !374)
!452 = !DILocation(line: 49, column: 10, scope: !354, atomGroup: 20, atomRank: 2)
!453 = !DILocation(line: 50, column: 1, scope: !354)
!454 = !DILocation(line: 50, column: 1, scope: !354, atomGroup: 20, atomRank: 1)
!455 = distinct !DISubprogram(name: "fill", scope: !2, file: !2, line: 6, type: !456, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !459, keyInstructions: true)
!456 = !DISubroutineType(types: !457)
!457 = !{!9, !458, !27, !27}
!458 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !9, size: 64)
!459 = !{!460, !461, !462, !463, !464}
!460 = !DILocalVariable(name: "p", arg: 1, scope: !455, file: !2, line: 6, type: !458)
!461 = !DILocalVariable(name: "n", arg: 2, scope: !455, file: !2, line: 6, type: !27)
!462 = !DILocalVariable(name: "seed", arg: 3, scope: !455, file: !2, line: 6, type: !27)
!463 = !DILocalVariable(name: "s", scope: !455, file: !2, line: 6, type: !9)
!464 = !DILocalVariable(name: "i", scope: !465, file: !2, line: 6, type: !27)
!465 = distinct !DILexicalBlock(scope: !455, file: !2, line: 6, column: 58)
!466 = !{!467, !467, i64 0}
!467 = !{!"p1 long", !314, i64 0}
!468 = !DILocation(line: 6, column: 24, scope: !455)
!469 = !DILocation(line: 6, column: 31, scope: !455)
!470 = !DILocation(line: 6, column: 38, scope: !455)
!471 = !DILocation(line: 6, column: 46, scope: !455)
!472 = !DILocation(line: 6, column: 51, scope: !455)
!473 = !DILocation(line: 6, column: 51, scope: !455, atomGroup: 1, atomRank: 1)
!474 = !DILocation(line: 6, column: 63, scope: !465)
!475 = !DILocation(line: 6, column: 67, scope: !465)
!476 = !DILocation(line: 6, column: 67, scope: !465, atomGroup: 2, atomRank: 1)
!477 = !DILocation(line: 6, column: 74, scope: !478)
!478 = distinct !DILexicalBlock(scope: !465, file: !2, line: 6, column: 58)
!479 = !DILocation(line: 6, column: 78, scope: !478)
!480 = !DILocation(line: 6, column: 76, scope: !478, atomGroup: 3, atomRank: 1)
!481 = !DILocation(line: 6, column: 58, scope: !465, atomGroup: 4, atomRank: 1)
!482 = !DILocation(line: 6, column: 58, scope: !478)
!483 = !DILocation(line: 6, column: 101, scope: !484)
!484 = distinct !DILexicalBlock(scope: !478, file: !2, line: 6, column: 86)
!485 = !DILocation(line: 6, column: 95, scope: !484)
!486 = !DILocation(line: 6, column: 105, scope: !484)
!487 = !DILocation(line: 6, column: 103, scope: !484, atomGroup: 5, atomRank: 2)
!488 = !DILocation(line: 6, column: 88, scope: !484)
!489 = !DILocation(line: 6, column: 90, scope: !484)
!490 = !DILocation(line: 6, column: 93, scope: !484, atomGroup: 5, atomRank: 1)
!491 = !DILocation(line: 6, column: 116, scope: !484)
!492 = !DILocation(line: 6, column: 118, scope: !484)
!493 = !DILocation(line: 6, column: 113, scope: !484)
!494 = !DILocation(line: 6, column: 113, scope: !484, atomGroup: 6, atomRank: 2)
!495 = !DILocation(line: 6, column: 113, scope: !484, atomGroup: 6, atomRank: 1)
!496 = !DILocation(line: 6, column: 122, scope: !484, atomGroup: 8, atomRank: 1)
!497 = !DILocation(line: 6, column: 82, scope: !478)
!498 = !DILocation(line: 6, column: 82, scope: !478, atomGroup: 7, atomRank: 2)
!499 = !DILocation(line: 6, column: 82, scope: !478, atomGroup: 7, atomRank: 1)
!500 = distinct !{!500, !501, !502, !60}
!501 = !DILocation(line: 6, column: 58, scope: !465)
!502 = !DILocation(line: 6, column: 122, scope: !465)
!503 = !DILocation(line: 6, column: 131, scope: !455, atomGroup: 10, atomRank: 2)
!504 = !DILocation(line: 6, column: 134, scope: !455)
!505 = !DILocation(line: 6, column: 124, scope: !455, atomGroup: 10, atomRank: 1)
