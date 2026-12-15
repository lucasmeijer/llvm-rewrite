; @source: tests/e2e/src/memory/vla_stack.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/vla_stack.c'
source_filename = "tests/e2e/src/memory/vla_stack.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [19 x i8] c"%ld %d %ld %ld %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !25, !DIExpression(), !27)
  store i32 1, ptr %2, align 4, !dbg !27
  br label %3, !dbg !28

3:                                                ; preds = %20, %0
  %4 = load i32, ptr %2, align 4, !dbg !29
  %5 = icmp slt i32 %4, 40, !dbg !31
  br i1 %5, label %6, label %23, !dbg !32

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !33
  %8 = call i64 @sum_vla(i32 noundef %7), !dbg !34
  %9 = load i32, ptr %2, align 4, !dbg !35
  %10 = call i32 @aligned_vla(i32 noundef %9), !dbg !36
  %11 = load i32, ptr %2, align 4, !dbg !37
  %12 = call i64 @loop_vla(i32 noundef %11), !dbg !38
  %13 = load i32, ptr %2, align 4, !dbg !39
  %14 = call i64 @loop_alloca(i32 noundef %13), !dbg !40
  %15 = load i32, ptr %2, align 4, !dbg !41
  %16 = load i32, ptr %2, align 4, !dbg !42
  %17 = add nsw i32 %16, 2, !dbg !43
  %18 = call i32 @matrix(i32 noundef %15, i32 noundef %17), !dbg !44
  %19 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %8, i32 noundef %10, i64 noundef %12, i64 noundef %14, i32 noundef %18), !dbg !45
  br label %20, !dbg !45

20:                                               ; preds = %6
  %21 = load i32, ptr %2, align 4, !dbg !46
  %22 = add nsw i32 %21, 7, !dbg !46
  store i32 %22, ptr %2, align 4, !dbg !46
  br label %3, !dbg !47, !llvm.loop !48

23:                                               ; preds = %3
  ret i32 0, !dbg !51
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i64 @sum_vla(i32 noundef %0) #0 !dbg !52 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !55, !DIExpression(), !56)
  %5 = load i32, ptr %2, align 4, !dbg !57
  %6 = zext i32 %5 to i64, !dbg !58
  %7 = call ptr @llvm.stacksave.p0(), !dbg !58
  store ptr %7, ptr %3, align 8, !dbg !58
  %8 = alloca i64, i64 %6, align 16, !dbg !58
  store i64 %6, ptr %4, align 8, !dbg !58
    #dbg_declare(ptr %4, !59, !DIExpression(), !60)
    #dbg_declare(ptr %8, !61, !DIExpression(), !65)
  %9 = load i32, ptr %2, align 4, !dbg !66
  %10 = call i64 @fill(ptr noundef %8, i32 noundef %9, i32 noundef 3), !dbg !67
  %11 = load ptr, ptr %3, align 8, !dbg !68
  call void @llvm.stackrestore.p0(ptr %11), !dbg !68
  ret i64 %10, !dbg !68
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @aligned_vla(i32 noundef %0) #0 !dbg !69 {
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !72, !DIExpression(), !73)
  %9 = load i32, ptr %2, align 4, !dbg !74
  %10 = zext i32 %9 to i64, !dbg !75
  %11 = call ptr @llvm.stacksave.p0(), !dbg !75
  store ptr %11, ptr %3, align 8, !dbg !75
  %12 = alloca i8, i64 %10, align 16, !dbg !75
  store i64 %10, ptr %4, align 8, !dbg !75
    #dbg_declare(ptr %4, !76, !DIExpression(), !77)
    #dbg_declare(ptr %12, !78, !DIExpression(), !82)
    #dbg_declare(ptr %5, !83, !DIExpression(), !84)
  %13 = ptrtoint ptr %12 to i64, !dbg !85
  %14 = urem i64 %13, 16, !dbg !86
  %15 = icmp eq i64 %14, 0, !dbg !87
  %16 = zext i1 %15 to i32, !dbg !87
  store i32 %16, ptr %5, align 4, !dbg !84
    #dbg_declare(ptr %6, !88, !DIExpression(), !90)
  store i32 0, ptr %6, align 4, !dbg !90
  br label %17, !dbg !91

17:                                               ; preds = %28, %1
  %18 = load i32, ptr %6, align 4, !dbg !92
  %19 = load i32, ptr %2, align 4, !dbg !94
  %20 = icmp slt i32 %18, %19, !dbg !95
  br i1 %20, label %21, label %31, !dbg !96

21:                                               ; preds = %17
  %22 = load i32, ptr %6, align 4, !dbg !97
  %23 = xor i32 %22, 85, !dbg !98
  %24 = trunc i32 %23 to i8, !dbg !99
  %25 = load i32, ptr %6, align 4, !dbg !100
  %26 = sext i32 %25 to i64, !dbg !101
  %27 = getelementptr inbounds i8, ptr %12, i64 %26, !dbg !101
  store i8 %24, ptr %27, align 1, !dbg !102
  br label %28, !dbg !101

28:                                               ; preds = %21
  %29 = load i32, ptr %6, align 4, !dbg !103
  %30 = add nsw i32 %29, 1, !dbg !103
  store i32 %30, ptr %6, align 4, !dbg !103
  br label %17, !dbg !104, !llvm.loop !105

31:                                               ; preds = %17
    #dbg_declare(ptr %7, !107, !DIExpression(), !108)
  store i32 0, ptr %7, align 4, !dbg !108
    #dbg_declare(ptr %8, !109, !DIExpression(), !111)
  store i32 0, ptr %8, align 4, !dbg !111
  br label %32, !dbg !112

32:                                               ; preds = %44, %31
  %33 = load i32, ptr %8, align 4, !dbg !113
  %34 = load i32, ptr %2, align 4, !dbg !115
  %35 = icmp slt i32 %33, %34, !dbg !116
  br i1 %35, label %36, label %47, !dbg !117

36:                                               ; preds = %32
  %37 = load i32, ptr %8, align 4, !dbg !118
  %38 = sext i32 %37 to i64, !dbg !119
  %39 = getelementptr inbounds i8, ptr %12, i64 %38, !dbg !119
  %40 = load i8, ptr %39, align 1, !dbg !119
  %41 = sext i8 %40 to i32, !dbg !119
  %42 = load i32, ptr %7, align 4, !dbg !120
  %43 = add nsw i32 %42, %41, !dbg !120
  store i32 %43, ptr %7, align 4, !dbg !120
  br label %44, !dbg !121

44:                                               ; preds = %36
  %45 = load i32, ptr %8, align 4, !dbg !122
  %46 = add nsw i32 %45, 1, !dbg !122
  store i32 %46, ptr %8, align 4, !dbg !122
  br label %32, !dbg !123, !llvm.loop !124

47:                                               ; preds = %32
  %48 = load i32, ptr %5, align 4, !dbg !126
  %49 = mul nsw i32 %48, 100000, !dbg !127
  %50 = load i32, ptr %7, align 4, !dbg !128
  %51 = add nsw i32 %49, %50, !dbg !129
  %52 = load ptr, ptr %3, align 8, !dbg !130
  call void @llvm.stackrestore.p0(ptr %52), !dbg !130
  ret i32 %51, !dbg !130
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @loop_vla(i32 noundef %0) #0 !dbg !131 {
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca i64, align 8
  %9 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !132, !DIExpression(), !133)
    #dbg_declare(ptr %3, !134, !DIExpression(), !135)
  store i64 0, ptr %3, align 8, !dbg !135
    #dbg_declare(ptr %4, !136, !DIExpression(), !138)
  store i32 1, ptr %4, align 4, !dbg !138
  br label %10, !dbg !139

10:                                               ; preds = %71, %1
  %11 = load i32, ptr %4, align 4, !dbg !140
  %12 = load i32, ptr %2, align 4, !dbg !142
  %13 = icmp sle i32 %11, %12, !dbg !143
  br i1 %13, label %14, label %74, !dbg !144

14:                                               ; preds = %10
  %15 = load i32, ptr %4, align 4, !dbg !145
  %16 = mul nsw i32 %15, 3, !dbg !147
  %17 = zext i32 %16 to i64, !dbg !148
  %18 = call ptr @llvm.stacksave.p0(), !dbg !148
  store ptr %18, ptr %5, align 8, !dbg !148
  %19 = alloca i32, i64 %17, align 16, !dbg !148
  store i64 %17, ptr %6, align 8, !dbg !148
    #dbg_declare(ptr %6, !149, !DIExpression(), !150)
    #dbg_declare(ptr %19, !151, !DIExpression(), !155)
    #dbg_declare(ptr %7, !156, !DIExpression(), !158)
  store i32 0, ptr %7, align 4, !dbg !158
  br label %20, !dbg !159

20:                                               ; preds = %32, %14
  %21 = load i32, ptr %7, align 4, !dbg !160
  %22 = load i32, ptr %4, align 4, !dbg !162
  %23 = mul nsw i32 %22, 3, !dbg !163
  %24 = icmp slt i32 %21, %23, !dbg !164
  br i1 %24, label %25, label %35, !dbg !165

25:                                               ; preds = %20
  %26 = load i32, ptr %7, align 4, !dbg !166
  %27 = load i32, ptr %4, align 4, !dbg !167
  %28 = mul nsw i32 %26, %27, !dbg !168
  %29 = load i32, ptr %7, align 4, !dbg !169
  %30 = sext i32 %29 to i64, !dbg !170
  %31 = getelementptr inbounds i32, ptr %19, i64 %30, !dbg !170
  store i32 %28, ptr %31, align 4, !dbg !171
  br label %32, !dbg !170

32:                                               ; preds = %25
  %33 = load i32, ptr %7, align 4, !dbg !172
  %34 = add nsw i32 %33, 1, !dbg !172
  store i32 %34, ptr %7, align 4, !dbg !172
  br label %20, !dbg !173, !llvm.loop !174

35:                                               ; preds = %20
  %36 = load i32, ptr %4, align 4, !dbg !176
  %37 = zext i32 %36 to i64, !dbg !177
  %38 = alloca i16, i64 %37, align 16, !dbg !177
  store i64 %37, ptr %8, align 8, !dbg !177
    #dbg_declare(ptr %8, !178, !DIExpression(), !150)
    #dbg_declare(ptr %38, !179, !DIExpression(), !183)
    #dbg_declare(ptr %9, !184, !DIExpression(), !186)
  store i32 0, ptr %9, align 4, !dbg !186
  br label %39, !dbg !187

39:                                               ; preds = %50, %35
  %40 = load i32, ptr %9, align 4, !dbg !188
  %41 = load i32, ptr %4, align 4, !dbg !190
  %42 = icmp slt i32 %40, %41, !dbg !191
  br i1 %42, label %43, label %53, !dbg !192

43:                                               ; preds = %39
  %44 = load i32, ptr %9, align 4, !dbg !193
  %45 = mul nsw i32 %44, 5, !dbg !194
  %46 = trunc i32 %45 to i16, !dbg !195
  %47 = load i32, ptr %9, align 4, !dbg !196
  %48 = sext i32 %47 to i64, !dbg !197
  %49 = getelementptr inbounds i16, ptr %38, i64 %48, !dbg !197
  store i16 %46, ptr %49, align 2, !dbg !198
  br label %50, !dbg !197

50:                                               ; preds = %43
  %51 = load i32, ptr %9, align 4, !dbg !199
  %52 = add nsw i32 %51, 1, !dbg !199
  store i32 %52, ptr %9, align 4, !dbg !199
  br label %39, !dbg !200, !llvm.loop !201

53:                                               ; preds = %39
  %54 = load i32, ptr %4, align 4, !dbg !203
  %55 = mul nsw i32 %54, 3, !dbg !204
  %56 = sub nsw i32 %55, 1, !dbg !205
  %57 = sext i32 %56 to i64, !dbg !206
  %58 = getelementptr inbounds i32, ptr %19, i64 %57, !dbg !206
  %59 = load i32, ptr %58, align 4, !dbg !206
  %60 = load i32, ptr %4, align 4, !dbg !207
  %61 = sub nsw i32 %60, 1, !dbg !208
  %62 = sext i32 %61 to i64, !dbg !209
  %63 = getelementptr inbounds i16, ptr %38, i64 %62, !dbg !209
  %64 = load i16, ptr %63, align 2, !dbg !209
  %65 = sext i16 %64 to i32, !dbg !209
  %66 = add nsw i32 %59, %65, !dbg !210
  %67 = sext i32 %66 to i64, !dbg !206
  %68 = load i64, ptr %3, align 8, !dbg !211
  %69 = add nsw i64 %68, %67, !dbg !211
  store i64 %69, ptr %3, align 8, !dbg !211
  %70 = load ptr, ptr %5, align 8, !dbg !212
  call void @llvm.stackrestore.p0(ptr %70), !dbg !212
  br label %71, !dbg !213

71:                                               ; preds = %53
  %72 = load i32, ptr %4, align 4, !dbg !214
  %73 = add nsw i32 %72, 1, !dbg !214
  store i32 %73, ptr %4, align 4, !dbg !214
  br label %10, !dbg !215, !llvm.loop !216

74:                                               ; preds = %10
  %75 = load i64, ptr %3, align 8, !dbg !218
  ret i64 %75, !dbg !219
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @loop_alloca(i32 noundef %0) #0 !dbg !220 {
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !221, !DIExpression(), !222)
    #dbg_declare(ptr %3, !223, !DIExpression(), !224)
  store i64 0, ptr %3, align 8, !dbg !224
    #dbg_declare(ptr %4, !225, !DIExpression(), !227)
  store i32 1, ptr %4, align 4, !dbg !227
  br label %7, !dbg !228

7:                                                ; preds = %41, %1
  %8 = load i32, ptr %4, align 4, !dbg !229
  %9 = load i32, ptr %2, align 4, !dbg !231
  %10 = icmp sle i32 %8, %9, !dbg !232
  br i1 %10, label %11, label %44, !dbg !233

11:                                               ; preds = %7
    #dbg_declare(ptr %5, !234, !DIExpression(), !237)
  %12 = load i32, ptr %4, align 4, !dbg !238
  %13 = sext i32 %12 to i64, !dbg !238
  %14 = mul i64 4, %13, !dbg !239
  %15 = alloca i8, i64 %14, align 16, !dbg !240
  store ptr %15, ptr %5, align 8, !dbg !237
    #dbg_declare(ptr %6, !241, !DIExpression(), !243)
  store i32 0, ptr %6, align 4, !dbg !243
  br label %16, !dbg !244

16:                                               ; preds = %28, %11
  %17 = load i32, ptr %6, align 4, !dbg !245
  %18 = load i32, ptr %4, align 4, !dbg !247
  %19 = icmp slt i32 %17, %18, !dbg !248
  br i1 %19, label %20, label %31, !dbg !249

20:                                               ; preds = %16
  %21 = load i32, ptr %6, align 4, !dbg !250
  %22 = load i32, ptr %4, align 4, !dbg !251
  %23 = add nsw i32 %21, %22, !dbg !252
  %24 = load ptr, ptr %5, align 8, !dbg !253
  %25 = load i32, ptr %6, align 4, !dbg !254
  %26 = sext i32 %25 to i64, !dbg !253
  %27 = getelementptr inbounds i32, ptr %24, i64 %26, !dbg !253
  store i32 %23, ptr %27, align 4, !dbg !255
  br label %28, !dbg !253

28:                                               ; preds = %20
  %29 = load i32, ptr %6, align 4, !dbg !256
  %30 = add nsw i32 %29, 1, !dbg !256
  store i32 %30, ptr %6, align 4, !dbg !256
  br label %16, !dbg !257, !llvm.loop !258

31:                                               ; preds = %16
  %32 = load ptr, ptr %5, align 8, !dbg !260
  %33 = load i32, ptr %4, align 4, !dbg !261
  %34 = sub nsw i32 %33, 1, !dbg !262
  %35 = sext i32 %34 to i64, !dbg !260
  %36 = getelementptr inbounds i32, ptr %32, i64 %35, !dbg !260
  %37 = load i32, ptr %36, align 4, !dbg !260
  %38 = sext i32 %37 to i64, !dbg !260
  %39 = load i64, ptr %3, align 8, !dbg !263
  %40 = add nsw i64 %39, %38, !dbg !263
  store i64 %40, ptr %3, align 8, !dbg !263
  br label %41, !dbg !264

41:                                               ; preds = %31
  %42 = load i32, ptr %4, align 4, !dbg !265
  %43 = add nsw i32 %42, 1, !dbg !265
  store i32 %43, ptr %4, align 4, !dbg !265
  br label %7, !dbg !266, !llvm.loop !267

44:                                               ; preds = %7
  %45 = load i64, ptr %3, align 8, !dbg !269
  ret i64 %45, !dbg !270
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @matrix(i32 noundef %0, i32 noundef %1) #0 !dbg !271 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !274, !DIExpression(), !275)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !276, !DIExpression(), !277)
  %12 = load i32, ptr %3, align 4, !dbg !278
  %13 = zext i32 %12 to i64, !dbg !279
  %14 = load i32, ptr %4, align 4, !dbg !280
  %15 = zext i32 %14 to i64, !dbg !279
  %16 = call ptr @llvm.stacksave.p0(), !dbg !279
  store ptr %16, ptr %5, align 8, !dbg !279
  %17 = mul nuw i64 %13, %15, !dbg !279
  %18 = alloca i32, i64 %17, align 16, !dbg !279
  store i64 %13, ptr %6, align 8, !dbg !279
  store i64 %15, ptr %7, align 8, !dbg !279
    #dbg_declare(ptr %6, !281, !DIExpression(), !282)
    #dbg_declare(ptr %7, !283, !DIExpression(), !282)
    #dbg_declare(ptr %18, !284, !DIExpression(), !289)
    #dbg_declare(ptr %8, !290, !DIExpression(), !292)
  store i32 0, ptr %8, align 4, !dbg !292
  br label %19, !dbg !293

19:                                               ; preds = %45, %2
  %20 = load i32, ptr %8, align 4, !dbg !294
  %21 = load i32, ptr %3, align 4, !dbg !296
  %22 = icmp slt i32 %20, %21, !dbg !297
  br i1 %22, label %23, label %48, !dbg !298

23:                                               ; preds = %19
    #dbg_declare(ptr %9, !299, !DIExpression(), !301)
  store i32 0, ptr %9, align 4, !dbg !301
  br label %24, !dbg !302

24:                                               ; preds = %41, %23
  %25 = load i32, ptr %9, align 4, !dbg !303
  %26 = load i32, ptr %4, align 4, !dbg !305
  %27 = icmp slt i32 %25, %26, !dbg !306
  br i1 %27, label %28, label %44, !dbg !307

28:                                               ; preds = %24
  %29 = load i32, ptr %8, align 4, !dbg !308
  %30 = load i32, ptr %4, align 4, !dbg !309
  %31 = mul nsw i32 %29, %30, !dbg !310
  %32 = load i32, ptr %9, align 4, !dbg !311
  %33 = add nsw i32 %31, %32, !dbg !312
  %34 = load i32, ptr %8, align 4, !dbg !313
  %35 = sext i32 %34 to i64, !dbg !314
  %36 = mul nsw i64 %35, %15, !dbg !314
  %37 = getelementptr inbounds i32, ptr %18, i64 %36, !dbg !314
  %38 = load i32, ptr %9, align 4, !dbg !315
  %39 = sext i32 %38 to i64, !dbg !314
  %40 = getelementptr inbounds i32, ptr %37, i64 %39, !dbg !314
  store i32 %33, ptr %40, align 4, !dbg !316
  br label %41, !dbg !314

41:                                               ; preds = %28
  %42 = load i32, ptr %9, align 4, !dbg !317
  %43 = add nsw i32 %42, 1, !dbg !317
  store i32 %43, ptr %9, align 4, !dbg !317
  br label %24, !dbg !318, !llvm.loop !319

44:                                               ; preds = %24
  br label %45, !dbg !320

45:                                               ; preds = %44
  %46 = load i32, ptr %8, align 4, !dbg !321
  %47 = add nsw i32 %46, 1, !dbg !321
  store i32 %47, ptr %8, align 4, !dbg !321
  br label %19, !dbg !322, !llvm.loop !323

48:                                               ; preds = %19
    #dbg_declare(ptr %10, !325, !DIExpression(), !326)
  store i32 0, ptr %10, align 4, !dbg !326
    #dbg_declare(ptr %11, !327, !DIExpression(), !329)
  store i32 0, ptr %11, align 4, !dbg !329
  br label %49, !dbg !330

49:                                               ; preds = %69, %48
  %50 = load i32, ptr %11, align 4, !dbg !331
  %51 = load i32, ptr %3, align 4, !dbg !333
  %52 = icmp slt i32 %50, %51, !dbg !334
  br i1 %52, label %53, label %72, !dbg !335

53:                                               ; preds = %49
  %54 = load i32, ptr %11, align 4, !dbg !336
  %55 = sext i32 %54 to i64, !dbg !337
  %56 = mul nsw i64 %55, %15, !dbg !337
  %57 = getelementptr inbounds i32, ptr %18, i64 %56, !dbg !337
  %58 = load i32, ptr %4, align 4, !dbg !338
  %59 = sub nsw i32 %58, 1, !dbg !339
  %60 = load i32, ptr %11, align 4, !dbg !340
  %61 = load i32, ptr %4, align 4, !dbg !341
  %62 = srem i32 %60, %61, !dbg !342
  %63 = sub nsw i32 %59, %62, !dbg !343
  %64 = sext i32 %63 to i64, !dbg !337
  %65 = getelementptr inbounds i32, ptr %57, i64 %64, !dbg !337
  %66 = load i32, ptr %65, align 4, !dbg !337
  %67 = load i32, ptr %10, align 4, !dbg !344
  %68 = add nsw i32 %67, %66, !dbg !344
  store i32 %68, ptr %10, align 4, !dbg !344
  br label %69, !dbg !345

69:                                               ; preds = %53
  %70 = load i32, ptr %11, align 4, !dbg !346
  %71 = add nsw i32 %70, 1, !dbg !346
  store i32 %71, ptr %11, align 4, !dbg !346
  br label %49, !dbg !347, !llvm.loop !348

72:                                               ; preds = %49
  %73 = load i32, ptr %10, align 4, !dbg !350
  %74 = load ptr, ptr %5, align 8, !dbg !351
  call void @llvm.stackrestore.p0(ptr %74), !dbg !351
  ret i32 %73, !dbg !351
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #2

; Function Attrs: noinline nounwind uwtable
define internal i64 @fill(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !352 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !356, !DIExpression(), !357)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !358, !DIExpression(), !359)
  store i32 %2, ptr %6, align 4
    #dbg_declare(ptr %6, !360, !DIExpression(), !361)
    #dbg_declare(ptr %7, !362, !DIExpression(), !363)
  store i64 0, ptr %7, align 8, !dbg !363
    #dbg_declare(ptr %8, !364, !DIExpression(), !366)
  store i32 0, ptr %8, align 4, !dbg !366
  br label %9, !dbg !367

9:                                                ; preds = %30, %3
  %10 = load i32, ptr %8, align 4, !dbg !368
  %11 = load i32, ptr %5, align 4, !dbg !370
  %12 = icmp slt i32 %10, %11, !dbg !371
  br i1 %12, label %13, label %33, !dbg !372

13:                                               ; preds = %9
  %14 = load i32, ptr %8, align 4, !dbg !373
  %15 = sext i32 %14 to i64, !dbg !375
  %16 = load i32, ptr %6, align 4, !dbg !376
  %17 = sext i32 %16 to i64, !dbg !376
  %18 = mul nsw i64 %15, %17, !dbg !377
  %19 = load ptr, ptr %4, align 8, !dbg !378
  %20 = load i32, ptr %8, align 4, !dbg !379
  %21 = sext i32 %20 to i64, !dbg !378
  %22 = getelementptr inbounds i64, ptr %19, i64 %21, !dbg !378
  store i64 %18, ptr %22, align 8, !dbg !380
  %23 = load ptr, ptr %4, align 8, !dbg !381
  %24 = load i32, ptr %8, align 4, !dbg !382
  %25 = sext i32 %24 to i64, !dbg !381
  %26 = getelementptr inbounds i64, ptr %23, i64 %25, !dbg !381
  %27 = load i64, ptr %26, align 8, !dbg !381
  %28 = load i64, ptr %7, align 8, !dbg !383
  %29 = add nsw i64 %28, %27, !dbg !383
  store i64 %29, ptr %7, align 8, !dbg !383
  br label %30, !dbg !384

30:                                               ; preds = %13
  %31 = load i32, ptr %8, align 4, !dbg !385
  %32 = add nsw i32 %31, 1, !dbg !385
  store i32 %32, ptr %8, align 4, !dbg !385
  br label %9, !dbg !386, !llvm.loop !387

33:                                               ; preds = %9
  %34 = load i64, ptr %7, align 8, !dbg !389
  ret i64 %34, !dbg !390
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!13, !14, !15, !16, !17, !18}
!llvm.ident = !{!19}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 53, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/memory/vla_stack.c", directory: ".", checksumkind: CSK_MD5, checksum: "38cea3802eb1b10ab7360337a415e1ec")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 19)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !12, splitDebugInlining: false, nameTableKind: None)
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
!18 = !{i32 7, !"frame-pointer", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 52, type: !21, scopeLine: 52, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !{}
!25 = !DILocalVariable(name: "n", scope: !26, file: !2, line: 53, type: !23)
!26 = distinct !DILexicalBlock(scope: !20, file: !2, line: 53, column: 3)
!27 = !DILocation(line: 53, column: 12, scope: !26)
!28 = !DILocation(line: 53, column: 8, scope: !26)
!29 = !DILocation(line: 53, column: 19, scope: !30)
!30 = distinct !DILexicalBlock(scope: !26, file: !2, line: 53, column: 3)
!31 = !DILocation(line: 53, column: 21, scope: !30)
!32 = !DILocation(line: 53, column: 3, scope: !26)
!33 = !DILocation(line: 53, column: 73, scope: !30)
!34 = !DILocation(line: 53, column: 65, scope: !30)
!35 = !DILocation(line: 53, column: 89, scope: !30)
!36 = !DILocation(line: 53, column: 77, scope: !30)
!37 = !DILocation(line: 53, column: 102, scope: !30)
!38 = !DILocation(line: 53, column: 93, scope: !30)
!39 = !DILocation(line: 53, column: 118, scope: !30)
!40 = !DILocation(line: 53, column: 106, scope: !30)
!41 = !DILocation(line: 53, column: 129, scope: !30)
!42 = !DILocation(line: 53, column: 132, scope: !30)
!43 = !DILocation(line: 53, column: 134, scope: !30)
!44 = !DILocation(line: 53, column: 122, scope: !30)
!45 = !DILocation(line: 53, column: 35, scope: !30)
!46 = !DILocation(line: 53, column: 29, scope: !30)
!47 = !DILocation(line: 53, column: 3, scope: !30)
!48 = distinct !{!48, !32, !49, !50}
!49 = !DILocation(line: 53, column: 138, scope: !26)
!50 = !{!"llvm.loop.mustprogress"}
!51 = !DILocation(line: 54, column: 3, scope: !20)
!52 = distinct !DISubprogram(name: "sum_vla", scope: !2, file: !2, line: 8, type: !53, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !24)
!53 = !DISubroutineType(types: !54)
!54 = !{!9, !23}
!55 = !DILocalVariable(name: "n", arg: 1, scope: !52, file: !2, line: 8, type: !23)
!56 = !DILocation(line: 8, column: 25, scope: !52)
!57 = !DILocation(line: 9, column: 10, scope: !52)
!58 = !DILocation(line: 9, column: 3, scope: !52)
!59 = !DILocalVariable(name: "__vla_expr0", scope: !52, type: !10, flags: DIFlagArtificial)
!60 = !DILocation(line: 0, scope: !52)
!61 = !DILocalVariable(name: "v", scope: !52, file: !2, line: 9, type: !62)
!62 = !DICompositeType(tag: DW_TAG_array_type, baseType: !9, elements: !63)
!63 = !{!64}
!64 = !DISubrange(count: !59)
!65 = !DILocation(line: 9, column: 8, scope: !52)
!66 = !DILocation(line: 10, column: 18, scope: !52)
!67 = !DILocation(line: 10, column: 10, scope: !52)
!68 = !DILocation(line: 11, column: 1, scope: !52)
!69 = distinct !DISubprogram(name: "aligned_vla", scope: !2, file: !2, line: 13, type: !70, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !24)
!70 = !DISubroutineType(types: !71)
!71 = !{!23, !23}
!72 = !DILocalVariable(name: "n", arg: 1, scope: !69, file: !2, line: 13, type: !23)
!73 = !DILocation(line: 13, column: 28, scope: !69)
!74 = !DILocation(line: 14, column: 25, scope: !69)
!75 = !DILocation(line: 14, column: 3, scope: !69)
!76 = !DILocalVariable(name: "__vla_expr0", scope: !69, type: !10, flags: DIFlagArtificial)
!77 = !DILocation(line: 0, scope: !69)
!78 = !DILocalVariable(name: "buf", scope: !69, file: !2, line: 14, type: !79, align: 128)
!79 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, elements: !80)
!80 = !{!81}
!81 = !DISubrange(count: !76)
!82 = !DILocation(line: 14, column: 21, scope: !69)
!83 = !DILocalVariable(name: "ok", scope: !69, file: !2, line: 15, type: !23)
!84 = !DILocation(line: 15, column: 7, scope: !69)
!85 = !DILocation(line: 15, column: 13, scope: !69)
!86 = !DILocation(line: 15, column: 32, scope: !69)
!87 = !DILocation(line: 15, column: 38, scope: !69)
!88 = !DILocalVariable(name: "i", scope: !89, file: !2, line: 16, type: !23)
!89 = distinct !DILexicalBlock(scope: !69, file: !2, line: 16, column: 3)
!90 = !DILocation(line: 16, column: 12, scope: !89)
!91 = !DILocation(line: 16, column: 8, scope: !89)
!92 = !DILocation(line: 16, column: 19, scope: !93)
!93 = distinct !DILexicalBlock(scope: !89, file: !2, line: 16, column: 3)
!94 = !DILocation(line: 16, column: 23, scope: !93)
!95 = !DILocation(line: 16, column: 21, scope: !93)
!96 = !DILocation(line: 16, column: 3, scope: !89)
!97 = !DILocation(line: 16, column: 47, scope: !93)
!98 = !DILocation(line: 16, column: 49, scope: !93)
!99 = !DILocation(line: 16, column: 40, scope: !93)
!100 = !DILocation(line: 16, column: 35, scope: !93)
!101 = !DILocation(line: 16, column: 31, scope: !93)
!102 = !DILocation(line: 16, column: 38, scope: !93)
!103 = !DILocation(line: 16, column: 27, scope: !93)
!104 = !DILocation(line: 16, column: 3, scope: !93)
!105 = distinct !{!105, !96, !106, !50}
!106 = !DILocation(line: 16, column: 55, scope: !89)
!107 = !DILocalVariable(name: "s", scope: !69, file: !2, line: 17, type: !23)
!108 = !DILocation(line: 17, column: 7, scope: !69)
!109 = !DILocalVariable(name: "i", scope: !110, file: !2, line: 18, type: !23)
!110 = distinct !DILexicalBlock(scope: !69, file: !2, line: 18, column: 3)
!111 = !DILocation(line: 18, column: 12, scope: !110)
!112 = !DILocation(line: 18, column: 8, scope: !110)
!113 = !DILocation(line: 18, column: 19, scope: !114)
!114 = distinct !DILexicalBlock(scope: !110, file: !2, line: 18, column: 3)
!115 = !DILocation(line: 18, column: 23, scope: !114)
!116 = !DILocation(line: 18, column: 21, scope: !114)
!117 = !DILocation(line: 18, column: 3, scope: !110)
!118 = !DILocation(line: 18, column: 40, scope: !114)
!119 = !DILocation(line: 18, column: 36, scope: !114)
!120 = !DILocation(line: 18, column: 33, scope: !114)
!121 = !DILocation(line: 18, column: 31, scope: !114)
!122 = !DILocation(line: 18, column: 27, scope: !114)
!123 = !DILocation(line: 18, column: 3, scope: !114)
!124 = distinct !{!124, !117, !125, !50}
!125 = !DILocation(line: 18, column: 41, scope: !110)
!126 = !DILocation(line: 19, column: 10, scope: !69)
!127 = !DILocation(line: 19, column: 13, scope: !69)
!128 = !DILocation(line: 19, column: 24, scope: !69)
!129 = !DILocation(line: 19, column: 22, scope: !69)
!130 = !DILocation(line: 20, column: 1, scope: !69)
!131 = distinct !DISubprogram(name: "loop_vla", scope: !2, file: !2, line: 22, type: !53, scopeLine: 22, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !24)
!132 = !DILocalVariable(name: "iters", arg: 1, scope: !131, file: !2, line: 22, type: !23)
!133 = !DILocation(line: 22, column: 26, scope: !131)
!134 = !DILocalVariable(name: "total", scope: !131, file: !2, line: 23, type: !9)
!135 = !DILocation(line: 23, column: 8, scope: !131)
!136 = !DILocalVariable(name: "k", scope: !137, file: !2, line: 24, type: !23)
!137 = distinct !DILexicalBlock(scope: !131, file: !2, line: 24, column: 3)
!138 = !DILocation(line: 24, column: 12, scope: !137)
!139 = !DILocation(line: 24, column: 8, scope: !137)
!140 = !DILocation(line: 24, column: 19, scope: !141)
!141 = distinct !DILexicalBlock(scope: !137, file: !2, line: 24, column: 3)
!142 = !DILocation(line: 24, column: 24, scope: !141)
!143 = !DILocation(line: 24, column: 21, scope: !141)
!144 = !DILocation(line: 24, column: 3, scope: !137)
!145 = !DILocation(line: 25, column: 11, scope: !146)
!146 = distinct !DILexicalBlock(scope: !141, file: !2, line: 24, column: 36)
!147 = !DILocation(line: 25, column: 13, scope: !146)
!148 = !DILocation(line: 25, column: 5, scope: !146)
!149 = !DILocalVariable(name: "__vla_expr0", scope: !146, type: !10, flags: DIFlagArtificial)
!150 = !DILocation(line: 0, scope: !146)
!151 = !DILocalVariable(name: "m", scope: !146, file: !2, line: 25, type: !152)
!152 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, elements: !153)
!153 = !{!154}
!154 = !DISubrange(count: !149)
!155 = !DILocation(line: 25, column: 9, scope: !146)
!156 = !DILocalVariable(name: "i", scope: !157, file: !2, line: 26, type: !23)
!157 = distinct !DILexicalBlock(scope: !146, file: !2, line: 26, column: 5)
!158 = !DILocation(line: 26, column: 14, scope: !157)
!159 = !DILocation(line: 26, column: 10, scope: !157)
!160 = !DILocation(line: 26, column: 21, scope: !161)
!161 = distinct !DILexicalBlock(scope: !157, file: !2, line: 26, column: 5)
!162 = !DILocation(line: 26, column: 25, scope: !161)
!163 = !DILocation(line: 26, column: 27, scope: !161)
!164 = !DILocation(line: 26, column: 23, scope: !161)
!165 = !DILocation(line: 26, column: 5, scope: !157)
!166 = !DILocation(line: 26, column: 44, scope: !161)
!167 = !DILocation(line: 26, column: 48, scope: !161)
!168 = !DILocation(line: 26, column: 46, scope: !161)
!169 = !DILocation(line: 26, column: 39, scope: !161)
!170 = !DILocation(line: 26, column: 37, scope: !161)
!171 = !DILocation(line: 26, column: 42, scope: !161)
!172 = !DILocation(line: 26, column: 33, scope: !161)
!173 = !DILocation(line: 26, column: 5, scope: !161)
!174 = distinct !{!174, !165, !175, !50}
!175 = !DILocation(line: 26, column: 48, scope: !157)
!176 = !DILocation(line: 27, column: 13, scope: !146)
!177 = !DILocation(line: 27, column: 5, scope: !146)
!178 = !DILocalVariable(name: "__vla_expr1", scope: !146, type: !10, flags: DIFlagArtificial)
!179 = !DILocalVariable(name: "d", scope: !146, file: !2, line: 27, type: !180)
!180 = !DICompositeType(tag: DW_TAG_array_type, baseType: !11, elements: !181)
!181 = !{!182}
!182 = !DISubrange(count: !178)
!183 = !DILocation(line: 27, column: 11, scope: !146)
!184 = !DILocalVariable(name: "i", scope: !185, file: !2, line: 28, type: !23)
!185 = distinct !DILexicalBlock(scope: !146, file: !2, line: 28, column: 5)
!186 = !DILocation(line: 28, column: 14, scope: !185)
!187 = !DILocation(line: 28, column: 10, scope: !185)
!188 = !DILocation(line: 28, column: 21, scope: !189)
!189 = distinct !DILexicalBlock(scope: !185, file: !2, line: 28, column: 5)
!190 = !DILocation(line: 28, column: 25, scope: !189)
!191 = !DILocation(line: 28, column: 23, scope: !189)
!192 = !DILocation(line: 28, column: 5, scope: !185)
!193 = !DILocation(line: 28, column: 48, scope: !189)
!194 = !DILocation(line: 28, column: 50, scope: !189)
!195 = !DILocation(line: 28, column: 40, scope: !189)
!196 = !DILocation(line: 28, column: 35, scope: !189)
!197 = !DILocation(line: 28, column: 33, scope: !189)
!198 = !DILocation(line: 28, column: 38, scope: !189)
!199 = !DILocation(line: 28, column: 29, scope: !189)
!200 = !DILocation(line: 28, column: 5, scope: !189)
!201 = distinct !{!201, !192, !202, !50}
!202 = !DILocation(line: 28, column: 53, scope: !185)
!203 = !DILocation(line: 29, column: 16, scope: !146)
!204 = !DILocation(line: 29, column: 18, scope: !146)
!205 = !DILocation(line: 29, column: 22, scope: !146)
!206 = !DILocation(line: 29, column: 14, scope: !146)
!207 = !DILocation(line: 29, column: 31, scope: !146)
!208 = !DILocation(line: 29, column: 33, scope: !146)
!209 = !DILocation(line: 29, column: 29, scope: !146)
!210 = !DILocation(line: 29, column: 27, scope: !146)
!211 = !DILocation(line: 29, column: 11, scope: !146)
!212 = !DILocation(line: 30, column: 3, scope: !141)
!213 = !DILocation(line: 30, column: 3, scope: !146)
!214 = !DILocation(line: 24, column: 32, scope: !141)
!215 = !DILocation(line: 24, column: 3, scope: !141)
!216 = distinct !{!216, !144, !217, !50}
!217 = !DILocation(line: 30, column: 3, scope: !137)
!218 = !DILocation(line: 31, column: 10, scope: !131)
!219 = !DILocation(line: 31, column: 3, scope: !131)
!220 = distinct !DISubprogram(name: "loop_alloca", scope: !2, file: !2, line: 34, type: !53, scopeLine: 34, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !24)
!221 = !DILocalVariable(name: "n", arg: 1, scope: !220, file: !2, line: 34, type: !23)
!222 = !DILocation(line: 34, column: 29, scope: !220)
!223 = !DILocalVariable(name: "t", scope: !220, file: !2, line: 35, type: !9)
!224 = !DILocation(line: 35, column: 8, scope: !220)
!225 = !DILocalVariable(name: "i", scope: !226, file: !2, line: 36, type: !23)
!226 = distinct !DILexicalBlock(scope: !220, file: !2, line: 36, column: 3)
!227 = !DILocation(line: 36, column: 12, scope: !226)
!228 = !DILocation(line: 36, column: 8, scope: !226)
!229 = !DILocation(line: 36, column: 19, scope: !230)
!230 = distinct !DILexicalBlock(scope: !226, file: !2, line: 36, column: 3)
!231 = !DILocation(line: 36, column: 24, scope: !230)
!232 = !DILocation(line: 36, column: 21, scope: !230)
!233 = !DILocation(line: 36, column: 3, scope: !226)
!234 = !DILocalVariable(name: "p", scope: !235, file: !2, line: 37, type: !236)
!235 = distinct !DILexicalBlock(scope: !230, file: !2, line: 36, column: 32)
!236 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !23, size: 64)
!237 = !DILocation(line: 37, column: 10, scope: !235)
!238 = !DILocation(line: 37, column: 35, scope: !235)
!239 = !DILocation(line: 37, column: 33, scope: !235)
!240 = !DILocation(line: 37, column: 14, scope: !235)
!241 = !DILocalVariable(name: "j", scope: !242, file: !2, line: 38, type: !23)
!242 = distinct !DILexicalBlock(scope: !235, file: !2, line: 38, column: 5)
!243 = !DILocation(line: 38, column: 14, scope: !242)
!244 = !DILocation(line: 38, column: 10, scope: !242)
!245 = !DILocation(line: 38, column: 21, scope: !246)
!246 = distinct !DILexicalBlock(scope: !242, file: !2, line: 38, column: 5)
!247 = !DILocation(line: 38, column: 25, scope: !246)
!248 = !DILocation(line: 38, column: 23, scope: !246)
!249 = !DILocation(line: 38, column: 5, scope: !242)
!250 = !DILocation(line: 38, column: 40, scope: !246)
!251 = !DILocation(line: 38, column: 44, scope: !246)
!252 = !DILocation(line: 38, column: 42, scope: !246)
!253 = !DILocation(line: 38, column: 33, scope: !246)
!254 = !DILocation(line: 38, column: 35, scope: !246)
!255 = !DILocation(line: 38, column: 38, scope: !246)
!256 = !DILocation(line: 38, column: 29, scope: !246)
!257 = !DILocation(line: 38, column: 5, scope: !246)
!258 = distinct !{!258, !249, !259, !50}
!259 = !DILocation(line: 38, column: 44, scope: !242)
!260 = !DILocation(line: 39, column: 10, scope: !235)
!261 = !DILocation(line: 39, column: 12, scope: !235)
!262 = !DILocation(line: 39, column: 14, scope: !235)
!263 = !DILocation(line: 39, column: 7, scope: !235)
!264 = !DILocation(line: 40, column: 3, scope: !235)
!265 = !DILocation(line: 36, column: 28, scope: !230)
!266 = !DILocation(line: 36, column: 3, scope: !230)
!267 = distinct !{!267, !233, !268, !50}
!268 = !DILocation(line: 40, column: 3, scope: !226)
!269 = !DILocation(line: 41, column: 10, scope: !220)
!270 = !DILocation(line: 41, column: 3, scope: !220)
!271 = distinct !DISubprogram(name: "matrix", scope: !2, file: !2, line: 44, type: !272, scopeLine: 44, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !24)
!272 = !DISubroutineType(types: !273)
!273 = !{!23, !23, !23}
!274 = !DILocalVariable(name: "r", arg: 1, scope: !271, file: !2, line: 44, type: !23)
!275 = !DILocation(line: 44, column: 23, scope: !271)
!276 = !DILocalVariable(name: "c", arg: 2, scope: !271, file: !2, line: 44, type: !23)
!277 = !DILocation(line: 44, column: 30, scope: !271)
!278 = !DILocation(line: 45, column: 9, scope: !271)
!279 = !DILocation(line: 45, column: 3, scope: !271)
!280 = !DILocation(line: 45, column: 12, scope: !271)
!281 = !DILocalVariable(name: "__vla_expr0", scope: !271, type: !10, flags: DIFlagArtificial)
!282 = !DILocation(line: 0, scope: !271)
!283 = !DILocalVariable(name: "__vla_expr1", scope: !271, type: !10, flags: DIFlagArtificial)
!284 = !DILocalVariable(name: "m", scope: !271, file: !2, line: 45, type: !285)
!285 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, elements: !286)
!286 = !{!287, !288}
!287 = !DISubrange(count: !281)
!288 = !DISubrange(count: !283)
!289 = !DILocation(line: 45, column: 7, scope: !271)
!290 = !DILocalVariable(name: "i", scope: !291, file: !2, line: 46, type: !23)
!291 = distinct !DILexicalBlock(scope: !271, file: !2, line: 46, column: 3)
!292 = !DILocation(line: 46, column: 12, scope: !291)
!293 = !DILocation(line: 46, column: 8, scope: !291)
!294 = !DILocation(line: 46, column: 19, scope: !295)
!295 = distinct !DILexicalBlock(scope: !291, file: !2, line: 46, column: 3)
!296 = !DILocation(line: 46, column: 23, scope: !295)
!297 = !DILocation(line: 46, column: 21, scope: !295)
!298 = !DILocation(line: 46, column: 3, scope: !291)
!299 = !DILocalVariable(name: "j", scope: !300, file: !2, line: 46, type: !23)
!300 = distinct !DILexicalBlock(scope: !295, file: !2, line: 46, column: 31)
!301 = !DILocation(line: 46, column: 40, scope: !300)
!302 = !DILocation(line: 46, column: 36, scope: !300)
!303 = !DILocation(line: 46, column: 47, scope: !304)
!304 = distinct !DILexicalBlock(scope: !300, file: !2, line: 46, column: 31)
!305 = !DILocation(line: 46, column: 51, scope: !304)
!306 = !DILocation(line: 46, column: 49, scope: !304)
!307 = !DILocation(line: 46, column: 31, scope: !300)
!308 = !DILocation(line: 46, column: 69, scope: !304)
!309 = !DILocation(line: 46, column: 73, scope: !304)
!310 = !DILocation(line: 46, column: 71, scope: !304)
!311 = !DILocation(line: 46, column: 77, scope: !304)
!312 = !DILocation(line: 46, column: 75, scope: !304)
!313 = !DILocation(line: 46, column: 61, scope: !304)
!314 = !DILocation(line: 46, column: 59, scope: !304)
!315 = !DILocation(line: 46, column: 64, scope: !304)
!316 = !DILocation(line: 46, column: 67, scope: !304)
!317 = !DILocation(line: 46, column: 55, scope: !304)
!318 = !DILocation(line: 46, column: 31, scope: !304)
!319 = distinct !{!319, !307, !320, !50}
!320 = !DILocation(line: 46, column: 77, scope: !300)
!321 = !DILocation(line: 46, column: 27, scope: !295)
!322 = !DILocation(line: 46, column: 3, scope: !295)
!323 = distinct !{!323, !298, !324, !50}
!324 = !DILocation(line: 46, column: 77, scope: !291)
!325 = !DILocalVariable(name: "s", scope: !271, file: !2, line: 47, type: !23)
!326 = !DILocation(line: 47, column: 7, scope: !271)
!327 = !DILocalVariable(name: "i", scope: !328, file: !2, line: 48, type: !23)
!328 = distinct !DILexicalBlock(scope: !271, file: !2, line: 48, column: 3)
!329 = !DILocation(line: 48, column: 12, scope: !328)
!330 = !DILocation(line: 48, column: 8, scope: !328)
!331 = !DILocation(line: 48, column: 19, scope: !332)
!332 = distinct !DILexicalBlock(scope: !328, file: !2, line: 48, column: 3)
!333 = !DILocation(line: 48, column: 23, scope: !332)
!334 = !DILocation(line: 48, column: 21, scope: !332)
!335 = !DILocation(line: 48, column: 3, scope: !328)
!336 = !DILocation(line: 48, column: 38, scope: !332)
!337 = !DILocation(line: 48, column: 36, scope: !332)
!338 = !DILocation(line: 48, column: 41, scope: !332)
!339 = !DILocation(line: 48, column: 43, scope: !332)
!340 = !DILocation(line: 48, column: 49, scope: !332)
!341 = !DILocation(line: 48, column: 53, scope: !332)
!342 = !DILocation(line: 48, column: 51, scope: !332)
!343 = !DILocation(line: 48, column: 47, scope: !332)
!344 = !DILocation(line: 48, column: 33, scope: !332)
!345 = !DILocation(line: 48, column: 31, scope: !332)
!346 = !DILocation(line: 48, column: 27, scope: !332)
!347 = !DILocation(line: 48, column: 3, scope: !332)
!348 = distinct !{!348, !335, !349, !50}
!349 = !DILocation(line: 48, column: 54, scope: !328)
!350 = !DILocation(line: 49, column: 10, scope: !271)
!351 = !DILocation(line: 50, column: 1, scope: !271)
!352 = distinct !DISubprogram(name: "fill", scope: !2, file: !2, line: 6, type: !353, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !24)
!353 = !DISubroutineType(types: !354)
!354 = !{!9, !355, !23, !23}
!355 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !9, size: 64)
!356 = !DILocalVariable(name: "p", arg: 1, scope: !352, file: !2, line: 6, type: !355)
!357 = !DILocation(line: 6, column: 24, scope: !352)
!358 = !DILocalVariable(name: "n", arg: 2, scope: !352, file: !2, line: 6, type: !23)
!359 = !DILocation(line: 6, column: 31, scope: !352)
!360 = !DILocalVariable(name: "seed", arg: 3, scope: !352, file: !2, line: 6, type: !23)
!361 = !DILocation(line: 6, column: 38, scope: !352)
!362 = !DILocalVariable(name: "s", scope: !352, file: !2, line: 6, type: !9)
!363 = !DILocation(line: 6, column: 51, scope: !352)
!364 = !DILocalVariable(name: "i", scope: !365, file: !2, line: 6, type: !23)
!365 = distinct !DILexicalBlock(scope: !352, file: !2, line: 6, column: 58)
!366 = !DILocation(line: 6, column: 67, scope: !365)
!367 = !DILocation(line: 6, column: 63, scope: !365)
!368 = !DILocation(line: 6, column: 74, scope: !369)
!369 = distinct !DILexicalBlock(scope: !365, file: !2, line: 6, column: 58)
!370 = !DILocation(line: 6, column: 78, scope: !369)
!371 = !DILocation(line: 6, column: 76, scope: !369)
!372 = !DILocation(line: 6, column: 58, scope: !365)
!373 = !DILocation(line: 6, column: 101, scope: !374)
!374 = distinct !DILexicalBlock(scope: !369, file: !2, line: 6, column: 86)
!375 = !DILocation(line: 6, column: 95, scope: !374)
!376 = !DILocation(line: 6, column: 105, scope: !374)
!377 = !DILocation(line: 6, column: 103, scope: !374)
!378 = !DILocation(line: 6, column: 88, scope: !374)
!379 = !DILocation(line: 6, column: 90, scope: !374)
!380 = !DILocation(line: 6, column: 93, scope: !374)
!381 = !DILocation(line: 6, column: 116, scope: !374)
!382 = !DILocation(line: 6, column: 118, scope: !374)
!383 = !DILocation(line: 6, column: 113, scope: !374)
!384 = !DILocation(line: 6, column: 122, scope: !374)
!385 = !DILocation(line: 6, column: 82, scope: !369)
!386 = !DILocation(line: 6, column: 58, scope: !369)
!387 = distinct !{!387, !372, !388, !50}
!388 = !DILocation(line: 6, column: 122, scope: !365)
!389 = !DILocation(line: 6, column: 131, scope: !352)
!390 = !DILocation(line: 6, column: 124, scope: !352)
