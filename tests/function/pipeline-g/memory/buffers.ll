; @source: tests/function/src/memory/buffers.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/memory/buffers.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/memory/buffers.c'
source_filename = "tests/function/src/memory/buffers.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.pair = type { i32, i64 }

; Function Attrs: nounwind uwtable
define dso_local void @reverse(ptr noundef %0, i64 noundef %1) #0 !dbg !13 {
  %3 = alloca ptr, align 8
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !30
    #dbg_declare(ptr %3, !22, !DIExpression(), !33)
  store i64 %1, ptr %4, align 8, !tbaa !34
    #dbg_declare(ptr %4, !23, !DIExpression(), !36)
  call void @llvm.lifetime.start.p0(ptr %5) #2, !dbg !37
    #dbg_declare(ptr %5, !24, !DIExpression(), !38)
  store i64 0, ptr %5, align 8, !dbg !39, !tbaa !34
  call void @llvm.lifetime.start.p0(ptr %6) #2, !dbg !37
    #dbg_declare(ptr %6, !26, !DIExpression(), !40)
  %8 = load i64, ptr %4, align 8, !dbg !41, !tbaa !34
  %9 = icmp ne i64 %8, 0, !dbg !42
  br i1 %9, label %10, label %13, !dbg !43

10:                                               ; preds = %2
  %11 = load i64, ptr %4, align 8, !dbg !44, !tbaa !34
  %12 = sub i64 %11, 1, !dbg !45
  br label %14, !dbg !41

13:                                               ; preds = %2
  br label %14, !dbg !41

14:                                               ; preds = %13, %10
  %15 = phi i64 [ %12, %10 ], [ 0, %13 ], !dbg !46
  store i64 %15, ptr %6, align 8, !dbg !47, !tbaa !34
  br label %16, !dbg !37

16:                                               ; preds = %37, %14
  %17 = load i64, ptr %5, align 8, !dbg !48, !tbaa !34
  %18 = load i64, ptr %6, align 8, !dbg !49, !tbaa !34
  %19 = icmp ult i64 %17, %18, !dbg !50
  br i1 %19, label %21, label %20, !dbg !51

20:                                               ; preds = %16
  call void @llvm.lifetime.end.p0(ptr %6) #2, !dbg !52
  call void @llvm.lifetime.end.p0(ptr %5) #2, !dbg !52
  br label %42

21:                                               ; preds = %16
  call void @llvm.lifetime.start.p0(ptr %7) #2, !dbg !53
    #dbg_declare(ptr %7, !27, !DIExpression(), !54)
  %22 = load ptr, ptr %3, align 8, !dbg !55, !tbaa !30
  %23 = load i64, ptr %5, align 8, !dbg !56, !tbaa !34
  %24 = getelementptr inbounds nuw i32, ptr %22, i64 %23, !dbg !55
  %25 = load i32, ptr %24, align 4, !dbg !57, !tbaa !58
  store i32 %25, ptr %7, align 4, !dbg !59, !tbaa !58
  %26 = load ptr, ptr %3, align 8, !dbg !60, !tbaa !30
  %27 = load i64, ptr %6, align 8, !dbg !61, !tbaa !34
  %28 = getelementptr inbounds nuw i32, ptr %26, i64 %27, !dbg !60
  %29 = load i32, ptr %28, align 4, !dbg !62, !tbaa !58
  %30 = load ptr, ptr %3, align 8, !dbg !63, !tbaa !30
  %31 = load i64, ptr %5, align 8, !dbg !64, !tbaa !34
  %32 = getelementptr inbounds nuw i32, ptr %30, i64 %31, !dbg !63
  store i32 %29, ptr %32, align 4, !dbg !65, !tbaa !58
  %33 = load i32, ptr %7, align 4, !dbg !66, !tbaa !58
  %34 = load ptr, ptr %3, align 8, !dbg !67, !tbaa !30
  %35 = load i64, ptr %6, align 8, !dbg !68, !tbaa !34
  %36 = getelementptr inbounds nuw i32, ptr %34, i64 %35, !dbg !67
  store i32 %33, ptr %36, align 4, !dbg !69, !tbaa !58
  call void @llvm.lifetime.end.p0(ptr %7) #2, !dbg !70
  br label %37, !dbg !71

37:                                               ; preds = %21
  %38 = load i64, ptr %5, align 8, !dbg !72, !tbaa !34
  %39 = add i64 %38, 1, !dbg !73
  store i64 %39, ptr %5, align 8, !dbg !74, !tbaa !34
  %40 = load i64, ptr %6, align 8, !dbg !75, !tbaa !34
  %41 = add i64 %40, -1, !dbg !76
  store i64 %41, ptr %6, align 8, !dbg !77, !tbaa !34
  br label %16, !dbg !52, !llvm.loop !78

42:                                               ; preds = %20
  ret void, !dbg !82
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i64 @dot(ptr noundef %0, ptr noundef %1, i32 noundef %2) #0 !dbg !83 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i64, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !97
    #dbg_declare(ptr %4, !91, !DIExpression(), !99)
  store ptr %1, ptr %5, align 8, !tbaa !97
    #dbg_declare(ptr %5, !92, !DIExpression(), !100)
  store i32 %2, ptr %6, align 4, !tbaa !58
    #dbg_declare(ptr %6, !93, !DIExpression(), !101)
  call void @llvm.lifetime.start.p0(ptr %7) #2, !dbg !102
    #dbg_declare(ptr %7, !94, !DIExpression(), !103)
  store i64 0, ptr %7, align 8, !dbg !104, !tbaa !34
  call void @llvm.lifetime.start.p0(ptr %8) #2, !dbg !105
    #dbg_declare(ptr %8, !95, !DIExpression(), !106)
  store i32 0, ptr %8, align 4, !dbg !107, !tbaa !58
  br label %9, !dbg !105

9:                                                ; preds = %31, %3
  %10 = load i32, ptr %8, align 4, !dbg !108, !tbaa !58
  %11 = load i32, ptr %6, align 4, !dbg !110, !tbaa !58
  %12 = icmp slt i32 %10, %11, !dbg !111
  br i1 %12, label %14, label %13, !dbg !112

13:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %8) #2, !dbg !113
  br label %34

14:                                               ; preds = %9
  %15 = load ptr, ptr %4, align 8, !dbg !114, !tbaa !97
  %16 = load i32, ptr %8, align 4, !dbg !115, !tbaa !58
  %17 = sext i32 %16 to i64, !dbg !114
  %18 = getelementptr inbounds i16, ptr %15, i64 %17, !dbg !114
  %19 = load i16, ptr %18, align 2, !dbg !114, !tbaa !116
  %20 = sext i16 %19 to i32, !dbg !114
  %21 = load ptr, ptr %5, align 8, !dbg !118, !tbaa !97
  %22 = load i32, ptr %8, align 4, !dbg !119, !tbaa !58
  %23 = sext i32 %22 to i64, !dbg !118
  %24 = getelementptr inbounds i16, ptr %21, i64 %23, !dbg !118
  %25 = load i16, ptr %24, align 2, !dbg !118, !tbaa !116
  %26 = sext i16 %25 to i32, !dbg !118
  %27 = mul nsw i32 %20, %26, !dbg !120
  %28 = sext i32 %27 to i64, !dbg !114
  %29 = load i64, ptr %7, align 8, !dbg !121, !tbaa !34
  %30 = add nsw i64 %29, %28, !dbg !122
  store i64 %30, ptr %7, align 8, !dbg !123, !tbaa !34
  br label %31, !dbg !124

31:                                               ; preds = %14
  %32 = load i32, ptr %8, align 4, !dbg !125, !tbaa !58
  %33 = add nsw i32 %32, 1, !dbg !126
  store i32 %33, ptr %8, align 4, !dbg !127, !tbaa !58
  br label %9, !dbg !113, !llvm.loop !128

34:                                               ; preds = %13
  %35 = load i64, ptr %7, align 8, !dbg !131, !tbaa !34
  call void @llvm.lifetime.end.p0(ptr %7) #2, !dbg !132
  ret i64 %35, !dbg !133
}

; Function Attrs: nounwind uwtable
define dso_local void @prefix_sum(ptr noundef %0, i32 noundef %1) #0 !dbg !134 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !144
    #dbg_declare(ptr %3, !140, !DIExpression(), !146)
  store i32 %1, ptr %4, align 4, !tbaa !58
    #dbg_declare(ptr %4, !141, !DIExpression(), !147)
  call void @llvm.lifetime.start.p0(ptr %5) #2, !dbg !148
    #dbg_declare(ptr %5, !142, !DIExpression(), !149)
  store i32 1, ptr %5, align 4, !dbg !150, !tbaa !58
  br label %6, !dbg !148

6:                                                ; preds = %24, %2
  %7 = load i32, ptr %5, align 4, !dbg !151, !tbaa !58
  %8 = load i32, ptr %4, align 4, !dbg !153, !tbaa !58
  %9 = icmp slt i32 %7, %8, !dbg !154
  br i1 %9, label %11, label %10, !dbg !155

10:                                               ; preds = %6
  call void @llvm.lifetime.end.p0(ptr %5) #2, !dbg !156
  br label %27

11:                                               ; preds = %6
  %12 = load ptr, ptr %3, align 8, !dbg !157, !tbaa !144
  %13 = load i32, ptr %5, align 4, !dbg !158, !tbaa !58
  %14 = sub nsw i32 %13, 1, !dbg !159
  %15 = sext i32 %14 to i64, !dbg !157
  %16 = getelementptr inbounds double, ptr %12, i64 %15, !dbg !157
  %17 = load double, ptr %16, align 8, !dbg !157, !tbaa !160
  %18 = load ptr, ptr %3, align 8, !dbg !162, !tbaa !144
  %19 = load i32, ptr %5, align 4, !dbg !163, !tbaa !58
  %20 = sext i32 %19 to i64, !dbg !162
  %21 = getelementptr inbounds double, ptr %18, i64 %20, !dbg !162
  %22 = load double, ptr %21, align 8, !dbg !164, !tbaa !160
  %23 = fadd double %22, %17, !dbg !165
  store double %23, ptr %21, align 8, !dbg !166, !tbaa !160
  br label %24, !dbg !167

24:                                               ; preds = %11
  %25 = load i32, ptr %5, align 4, !dbg !168, !tbaa !58
  %26 = add nsw i32 %25, 1, !dbg !169
  store i32 %26, ptr %5, align 4, !dbg !170, !tbaa !58
  br label %6, !dbg !156, !llvm.loop !171

27:                                               ; preds = %10
  ret void, !dbg !174
}

; Function Attrs: nounwind uwtable
define dso_local i64 @count_byte(ptr noundef %0, i64 noundef %1, i8 noundef zeroext %2) #0 !dbg !175 {
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i8, align 1
  %7 = alloca i64, align 8
  store ptr %0, ptr %4, align 8, !tbaa !186
    #dbg_declare(ptr %4, !182, !DIExpression(), !188)
  store i64 %1, ptr %5, align 8, !tbaa !34
    #dbg_declare(ptr %5, !183, !DIExpression(), !189)
  store i8 %2, ptr %6, align 1, !tbaa !190
    #dbg_declare(ptr %6, !184, !DIExpression(), !191)
  call void @llvm.lifetime.start.p0(ptr %7) #2, !dbg !192
    #dbg_declare(ptr %7, !185, !DIExpression(), !193)
  store i64 0, ptr %7, align 8, !dbg !194, !tbaa !34
  br label %8, !dbg !195

8:                                                ; preds = %12, %3
  %9 = load i64, ptr %5, align 8, !dbg !196, !tbaa !34
  %10 = add i64 %9, -1, !dbg !197
  store i64 %10, ptr %5, align 8, !dbg !198, !tbaa !34
  %11 = icmp ne i64 %9, 0, !dbg !199
  br i1 %11, label %12, label %24, !dbg !200

12:                                               ; preds = %8
  %13 = load ptr, ptr %4, align 8, !dbg !201, !tbaa !186
  %14 = getelementptr inbounds nuw i8, ptr %13, i32 1, !dbg !202
  store ptr %14, ptr %4, align 8, !dbg !203, !tbaa !186
  %15 = load i8, ptr %13, align 1, !dbg !204, !tbaa !190
  %16 = zext i8 %15 to i32, !dbg !204
  %17 = load i8, ptr %6, align 1, !dbg !205, !tbaa !190
  %18 = zext i8 %17 to i32, !dbg !205
  %19 = icmp eq i32 %16, %18, !dbg !206
  %20 = zext i1 %19 to i32, !dbg !206
  %21 = sext i32 %20 to i64, !dbg !204
  %22 = load i64, ptr %7, align 8, !dbg !207, !tbaa !34
  %23 = add i64 %22, %21, !dbg !208
  store i64 %23, ptr %7, align 8, !dbg !209, !tbaa !34
  br label %8, !dbg !195, !llvm.loop !210

24:                                               ; preds = %8
  %25 = load i64, ptr %7, align 8, !dbg !211, !tbaa !34
  call void @llvm.lifetime.end.p0(ptr %7) #2, !dbg !212
  ret i64 %25, !dbg !213
}

; Function Attrs: nounwind uwtable
define dso_local void @transpose4(ptr noundef %0) #0 !dbg !214 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca float, align 4
  store ptr %0, ptr %2, align 8, !tbaa !232
    #dbg_declare(ptr %2, !223, !DIExpression(), !234)
  call void @llvm.lifetime.start.p0(ptr %3) #2, !dbg !235
    #dbg_declare(ptr %3, !224, !DIExpression(), !236)
  store i32 0, ptr %3, align 4, !dbg !237, !tbaa !58
  br label %7, !dbg !235

7:                                                ; preds = %54, %1
  %8 = load i32, ptr %3, align 4, !dbg !238, !tbaa !58
  %9 = icmp slt i32 %8, 4, !dbg !239
  br i1 %9, label %11, label %10, !dbg !240

10:                                               ; preds = %7
  store i32 2, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %3) #2, !dbg !241
  br label %57

11:                                               ; preds = %7
  call void @llvm.lifetime.start.p0(ptr %5) #2, !dbg !242
    #dbg_declare(ptr %5, !226, !DIExpression(), !243)
  %12 = load i32, ptr %3, align 4, !dbg !244, !tbaa !58
  %13 = add nsw i32 %12, 1, !dbg !245
  store i32 %13, ptr %5, align 4, !dbg !246, !tbaa !58
  br label %14, !dbg !242

14:                                               ; preds = %50, %11
  %15 = load i32, ptr %5, align 4, !dbg !247, !tbaa !58
  %16 = icmp slt i32 %15, 4, !dbg !248
  br i1 %16, label %18, label %17, !dbg !249

17:                                               ; preds = %14
  store i32 5, ptr %4, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #2, !dbg !250
  br label %53

18:                                               ; preds = %14
  call void @llvm.lifetime.start.p0(ptr %6) #2, !dbg !251
    #dbg_declare(ptr %6, !229, !DIExpression(), !252)
  %19 = load ptr, ptr %2, align 8, !dbg !253, !tbaa !232
  %20 = load i32, ptr %3, align 4, !dbg !254, !tbaa !58
  %21 = sext i32 %20 to i64, !dbg !253
  %22 = getelementptr inbounds [4 x float], ptr %19, i64 %21, !dbg !253
  %23 = load i32, ptr %5, align 4, !dbg !255, !tbaa !58
  %24 = sext i32 %23 to i64, !dbg !253
  %25 = getelementptr inbounds [4 x float], ptr %22, i64 0, i64 %24, !dbg !253
  %26 = load float, ptr %25, align 4, !dbg !256, !tbaa !257
  store float %26, ptr %6, align 4, !dbg !259, !tbaa !257
  %27 = load ptr, ptr %2, align 8, !dbg !260, !tbaa !232
  %28 = load i32, ptr %5, align 4, !dbg !261, !tbaa !58
  %29 = sext i32 %28 to i64, !dbg !260
  %30 = getelementptr inbounds [4 x float], ptr %27, i64 %29, !dbg !260
  %31 = load i32, ptr %3, align 4, !dbg !262, !tbaa !58
  %32 = sext i32 %31 to i64, !dbg !260
  %33 = getelementptr inbounds [4 x float], ptr %30, i64 0, i64 %32, !dbg !260
  %34 = load float, ptr %33, align 4, !dbg !263, !tbaa !257
  %35 = load ptr, ptr %2, align 8, !dbg !264, !tbaa !232
  %36 = load i32, ptr %3, align 4, !dbg !265, !tbaa !58
  %37 = sext i32 %36 to i64, !dbg !264
  %38 = getelementptr inbounds [4 x float], ptr %35, i64 %37, !dbg !264
  %39 = load i32, ptr %5, align 4, !dbg !266, !tbaa !58
  %40 = sext i32 %39 to i64, !dbg !264
  %41 = getelementptr inbounds [4 x float], ptr %38, i64 0, i64 %40, !dbg !264
  store float %34, ptr %41, align 4, !dbg !267, !tbaa !257
  %42 = load float, ptr %6, align 4, !dbg !268, !tbaa !257
  %43 = load ptr, ptr %2, align 8, !dbg !269, !tbaa !232
  %44 = load i32, ptr %5, align 4, !dbg !270, !tbaa !58
  %45 = sext i32 %44 to i64, !dbg !269
  %46 = getelementptr inbounds [4 x float], ptr %43, i64 %45, !dbg !269
  %47 = load i32, ptr %3, align 4, !dbg !271, !tbaa !58
  %48 = sext i32 %47 to i64, !dbg !269
  %49 = getelementptr inbounds [4 x float], ptr %46, i64 0, i64 %48, !dbg !269
  store float %42, ptr %49, align 4, !dbg !272, !tbaa !257
  call void @llvm.lifetime.end.p0(ptr %6) #2, !dbg !273
  br label %50, !dbg !274

50:                                               ; preds = %18
  %51 = load i32, ptr %5, align 4, !dbg !275, !tbaa !58
  %52 = add nsw i32 %51, 1, !dbg !276
  store i32 %52, ptr %5, align 4, !dbg !277, !tbaa !58
  br label %14, !dbg !250, !llvm.loop !278

53:                                               ; preds = %17
  br label %54, !dbg !281

54:                                               ; preds = %53
  %55 = load i32, ptr %3, align 4, !dbg !282, !tbaa !58
  %56 = add nsw i32 %55, 1, !dbg !283
  store i32 %56, ptr %3, align 4, !dbg !284, !tbaa !58
  br label %7, !dbg !241, !llvm.loop !285

57:                                               ; preds = %10
  ret void, !dbg !288
}

; Function Attrs: nounwind uwtable
define dso_local i64 @find(ptr noundef %0, i32 noundef %1, i32 noundef %2) #0 !dbg !289 {
  %4 = alloca i64, align 8
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  store ptr %0, ptr %5, align 8, !tbaa !304
    #dbg_declare(ptr %5, !299, !DIExpression(), !306)
  store i32 %1, ptr %6, align 4, !tbaa !58
    #dbg_declare(ptr %6, !300, !DIExpression(), !307)
  store i32 %2, ptr %7, align 4, !tbaa !58
    #dbg_declare(ptr %7, !301, !DIExpression(), !308)
  call void @llvm.lifetime.start.p0(ptr %8) #2, !dbg !309
    #dbg_declare(ptr %8, !302, !DIExpression(), !310)
  store i32 0, ptr %8, align 4, !dbg !311, !tbaa !58
  br label %10, !dbg !309

10:                                               ; preds = %32, %3
  %11 = load i32, ptr %8, align 4, !dbg !312, !tbaa !58
  %12 = load i32, ptr %6, align 4, !dbg !314, !tbaa !58
  %13 = icmp slt i32 %11, %12, !dbg !315
  br i1 %13, label %15, label %14, !dbg !316

14:                                               ; preds = %10
  store i32 2, ptr %9, align 4
  br label %35, !dbg !317

15:                                               ; preds = %10
  %16 = load ptr, ptr %5, align 8, !dbg !318, !tbaa !304
  %17 = load i32, ptr %8, align 4, !dbg !320, !tbaa !58
  %18 = sext i32 %17 to i64, !dbg !318
  %19 = getelementptr inbounds %struct.pair, ptr %16, i64 %18, !dbg !318
  %20 = getelementptr inbounds nuw %struct.pair, ptr %19, i32 0, i32 0, !dbg !321
  %21 = load i32, ptr %20, align 8, !dbg !321, !tbaa !322
  %22 = load i32, ptr %7, align 4, !dbg !324, !tbaa !58
  %23 = icmp eq i32 %21, %22, !dbg !325
  br i1 %23, label %24, label %31, !dbg !326

24:                                               ; preds = %15
  %25 = load ptr, ptr %5, align 8, !dbg !327, !tbaa !304
  %26 = load i32, ptr %8, align 4, !dbg !328, !tbaa !58
  %27 = sext i32 %26 to i64, !dbg !327
  %28 = getelementptr inbounds %struct.pair, ptr %25, i64 %27, !dbg !327
  %29 = getelementptr inbounds nuw %struct.pair, ptr %28, i32 0, i32 1, !dbg !329
  %30 = load i64, ptr %29, align 8, !dbg !330, !tbaa !331
  store i64 %30, ptr %4, align 8, !dbg !332
  store i32 1, ptr %9, align 4
  br label %35, !dbg !332

31:                                               ; preds = %15
  br label %32, !dbg !333

32:                                               ; preds = %31
  %33 = load i32, ptr %8, align 4, !dbg !334, !tbaa !58
  %34 = add nsw i32 %33, 1, !dbg !335
  store i32 %34, ptr %8, align 4, !dbg !336, !tbaa !58
  br label %10, !dbg !337, !llvm.loop !338

35:                                               ; preds = %24, %14
  call void @llvm.lifetime.end.p0(ptr %8) #2, !dbg !337
  %36 = load i32, ptr %9, align 4
  switch i32 %36, label %40 [
    i32 2, label %37
    i32 1, label %38
  ]

37:                                               ; preds = %35
  store i64 -1, ptr %4, align 8, !dbg !340
  br label %38, !dbg !340

38:                                               ; preds = %37, %35
  %39 = load i64, ptr %4, align 8, !dbg !341
  ret i64 %39, !dbg !342

40:                                               ; preds = %35
  unreachable
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/memory/buffers.c", directory: ".", checksumkind: CSK_MD5, checksum: "8285d6ed30acbee4c2c0fba744e80745")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!8 = !{!9, !10, i64 0}
!9 = !{!"__libc_errno", !10, i64 0}
!10 = !{!"int", !11, i64 0}
!11 = !{!"omnipotent char", !12, i64 0}
!12 = !{!"Simple C/C++ TBAA"}
!13 = distinct !DISubprogram(name: "reverse", scope: !1, file: !1, line: 2, type: !14, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !21, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{null, !16, !18}
!16 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !17, size: 64)
!17 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!18 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !19, line: 18, baseType: !20)
!19 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!20 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!21 = !{!22, !23, !24, !26, !27}
!22 = !DILocalVariable(name: "a", arg: 1, scope: !13, file: !1, line: 2, type: !16)
!23 = !DILocalVariable(name: "n", arg: 2, scope: !13, file: !1, line: 2, type: !18)
!24 = !DILocalVariable(name: "i", scope: !25, file: !1, line: 2, type: !18)
!25 = distinct !DILexicalBlock(scope: !13, file: !1, line: 2, column: 34)
!26 = !DILocalVariable(name: "j", scope: !25, file: !1, line: 2, type: !18)
!27 = !DILocalVariable(name: "t", scope: !28, file: !1, line: 2, type: !17)
!28 = distinct !DILexicalBlock(scope: !29, file: !1, line: 2, column: 89)
!29 = distinct !DILexicalBlock(scope: !25, file: !1, line: 2, column: 34)
!30 = !{!31, !31, i64 0}
!31 = !{!"p1 int", !32, i64 0}
!32 = !{!"any pointer", !11, i64 0}
!33 = !DILocation(line: 2, column: 19, scope: !13)
!34 = !{!35, !35, i64 0}
!35 = !{!"long", !11, i64 0}
!36 = !DILocation(line: 2, column: 29, scope: !13)
!37 = !DILocation(line: 2, column: 39, scope: !25)
!38 = !DILocation(line: 2, column: 46, scope: !25)
!39 = !DILocation(line: 2, column: 46, scope: !25, atomGroup: 1, atomRank: 1)
!40 = !DILocation(line: 2, column: 53, scope: !25)
!41 = !DILocation(line: 2, column: 57, scope: !25)
!42 = !DILocation(line: 2, column: 57, scope: !25, atomGroup: 3, atomRank: 2)
!43 = !DILocation(line: 2, column: 57, scope: !25, atomGroup: 3, atomRank: 1)
!44 = !DILocation(line: 2, column: 61, scope: !25)
!45 = !DILocation(line: 2, column: 63, scope: !25)
!46 = !DILocation(line: 2, column: 57, scope: !25, atomGroup: 2, atomRank: 2)
!47 = !DILocation(line: 2, column: 53, scope: !25, atomGroup: 2, atomRank: 1)
!48 = !DILocation(line: 2, column: 72, scope: !29)
!49 = !DILocation(line: 2, column: 76, scope: !29)
!50 = !DILocation(line: 2, column: 74, scope: !29, atomGroup: 4, atomRank: 1)
!51 = !DILocation(line: 2, column: 34, scope: !25, atomGroup: 5, atomRank: 1)
!52 = !DILocation(line: 2, column: 34, scope: !29)
!53 = !DILocation(line: 2, column: 91, scope: !28)
!54 = !DILocation(line: 2, column: 95, scope: !28)
!55 = !DILocation(line: 2, column: 99, scope: !28)
!56 = !DILocation(line: 2, column: 101, scope: !28)
!57 = !DILocation(line: 2, column: 99, scope: !28, atomGroup: 6, atomRank: 2)
!58 = !{!10, !10, i64 0}
!59 = !DILocation(line: 2, column: 95, scope: !28, atomGroup: 6, atomRank: 1)
!60 = !DILocation(line: 2, column: 112, scope: !28)
!61 = !DILocation(line: 2, column: 114, scope: !28)
!62 = !DILocation(line: 2, column: 112, scope: !28, atomGroup: 7, atomRank: 2)
!63 = !DILocation(line: 2, column: 105, scope: !28)
!64 = !DILocation(line: 2, column: 107, scope: !28)
!65 = !DILocation(line: 2, column: 110, scope: !28, atomGroup: 7, atomRank: 1)
!66 = !DILocation(line: 2, column: 125, scope: !28, atomGroup: 8, atomRank: 2)
!67 = !DILocation(line: 2, column: 118, scope: !28)
!68 = !DILocation(line: 2, column: 120, scope: !28)
!69 = !DILocation(line: 2, column: 123, scope: !28, atomGroup: 8, atomRank: 1)
!70 = !DILocation(line: 2, column: 128, scope: !29)
!71 = !DILocation(line: 2, column: 128, scope: !28, atomGroup: 11, atomRank: 1)
!72 = !DILocation(line: 2, column: 80, scope: !29)
!73 = !DILocation(line: 2, column: 80, scope: !29, atomGroup: 9, atomRank: 2)
!74 = !DILocation(line: 2, column: 80, scope: !29, atomGroup: 9, atomRank: 1)
!75 = !DILocation(line: 2, column: 85, scope: !29)
!76 = !DILocation(line: 2, column: 85, scope: !29, atomGroup: 10, atomRank: 2)
!77 = !DILocation(line: 2, column: 85, scope: !29, atomGroup: 10, atomRank: 1)
!78 = distinct !{!78, !79, !80, !81}
!79 = !DILocation(line: 2, column: 34, scope: !25)
!80 = !DILocation(line: 2, column: 128, scope: !25)
!81 = !{!"llvm.loop.mustprogress"}
!82 = !DILocation(line: 2, column: 130, scope: !13, atomGroup: 12, atomRank: 1)
!83 = distinct !DISubprogram(name: "dot", scope: !1, file: !1, line: 3, type: !84, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !90, keyInstructions: true)
!84 = !DISubroutineType(types: !85)
!85 = !{!86, !87, !87, !17}
!86 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!87 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !88, size: 64)
!88 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !89)
!89 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!90 = !{!91, !92, !93, !94, !95}
!91 = !DILocalVariable(name: "a", arg: 1, scope: !83, file: !1, line: 3, type: !87)
!92 = !DILocalVariable(name: "b", arg: 2, scope: !83, file: !1, line: 3, type: !87)
!93 = !DILocalVariable(name: "n", arg: 3, scope: !83, file: !1, line: 3, type: !17)
!94 = !DILocalVariable(name: "s", scope: !83, file: !1, line: 3, type: !86)
!95 = !DILocalVariable(name: "i", scope: !96, file: !1, line: 3, type: !17)
!96 = distinct !DILexicalBlock(scope: !83, file: !1, line: 3, column: 63)
!97 = !{!98, !98, i64 0}
!98 = !{!"p1 short", !32, i64 0}
!99 = !DILocation(line: 3, column: 23, scope: !83)
!100 = !DILocation(line: 3, column: 39, scope: !83)
!101 = !DILocation(line: 3, column: 46, scope: !83)
!102 = !DILocation(line: 3, column: 51, scope: !83)
!103 = !DILocation(line: 3, column: 56, scope: !83)
!104 = !DILocation(line: 3, column: 56, scope: !83, atomGroup: 1, atomRank: 1)
!105 = !DILocation(line: 3, column: 68, scope: !96)
!106 = !DILocation(line: 3, column: 72, scope: !96)
!107 = !DILocation(line: 3, column: 72, scope: !96, atomGroup: 2, atomRank: 1)
!108 = !DILocation(line: 3, column: 79, scope: !109)
!109 = distinct !DILexicalBlock(scope: !96, file: !1, line: 3, column: 63)
!110 = !DILocation(line: 3, column: 83, scope: !109)
!111 = !DILocation(line: 3, column: 81, scope: !109, atomGroup: 3, atomRank: 1)
!112 = !DILocation(line: 3, column: 63, scope: !96, atomGroup: 4, atomRank: 1)
!113 = !DILocation(line: 3, column: 63, scope: !109)
!114 = !DILocation(line: 3, column: 96, scope: !109)
!115 = !DILocation(line: 3, column: 98, scope: !109)
!116 = !{!117, !117, i64 0}
!117 = !{!"short", !11, i64 0}
!118 = !DILocation(line: 3, column: 103, scope: !109)
!119 = !DILocation(line: 3, column: 105, scope: !109)
!120 = !DILocation(line: 3, column: 101, scope: !109)
!121 = !DILocation(line: 3, column: 93, scope: !109)
!122 = !DILocation(line: 3, column: 93, scope: !109, atomGroup: 5, atomRank: 2)
!123 = !DILocation(line: 3, column: 93, scope: !109, atomGroup: 5, atomRank: 1)
!124 = !DILocation(line: 3, column: 91, scope: !109, atomGroup: 7, atomRank: 1)
!125 = !DILocation(line: 3, column: 87, scope: !109)
!126 = !DILocation(line: 3, column: 87, scope: !109, atomGroup: 6, atomRank: 2)
!127 = !DILocation(line: 3, column: 87, scope: !109, atomGroup: 6, atomRank: 1)
!128 = distinct !{!128, !129, !130, !81}
!129 = !DILocation(line: 3, column: 63, scope: !96)
!130 = !DILocation(line: 3, column: 106, scope: !96)
!131 = !DILocation(line: 3, column: 116, scope: !83, atomGroup: 9, atomRank: 2)
!132 = !DILocation(line: 3, column: 119, scope: !83)
!133 = !DILocation(line: 3, column: 109, scope: !83, atomGroup: 9, atomRank: 1)
!134 = distinct !DISubprogram(name: "prefix_sum", scope: !1, file: !1, line: 4, type: !135, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !139, keyInstructions: true)
!135 = !DISubroutineType(types: !136)
!136 = !{null, !137, !17}
!137 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !138, size: 64)
!138 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!139 = !{!140, !141, !142}
!140 = !DILocalVariable(name: "a", arg: 1, scope: !134, file: !1, line: 4, type: !137)
!141 = !DILocalVariable(name: "n", arg: 2, scope: !134, file: !1, line: 4, type: !17)
!142 = !DILocalVariable(name: "i", scope: !143, file: !1, line: 4, type: !17)
!143 = distinct !DILexicalBlock(scope: !134, file: !1, line: 4, column: 37)
!144 = !{!145, !145, i64 0}
!145 = !{!"p1 double", !32, i64 0}
!146 = !DILocation(line: 4, column: 25, scope: !134)
!147 = !DILocation(line: 4, column: 32, scope: !134)
!148 = !DILocation(line: 4, column: 42, scope: !143)
!149 = !DILocation(line: 4, column: 46, scope: !143)
!150 = !DILocation(line: 4, column: 46, scope: !143, atomGroup: 1, atomRank: 1)
!151 = !DILocation(line: 4, column: 53, scope: !152)
!152 = distinct !DILexicalBlock(scope: !143, file: !1, line: 4, column: 37)
!153 = !DILocation(line: 4, column: 57, scope: !152)
!154 = !DILocation(line: 4, column: 55, scope: !152, atomGroup: 2, atomRank: 1)
!155 = !DILocation(line: 4, column: 37, scope: !143, atomGroup: 3, atomRank: 1)
!156 = !DILocation(line: 4, column: 37, scope: !152)
!157 = !DILocation(line: 4, column: 73, scope: !152)
!158 = !DILocation(line: 4, column: 75, scope: !152)
!159 = !DILocation(line: 4, column: 77, scope: !152)
!160 = !{!161, !161, i64 0}
!161 = !{!"double", !11, i64 0}
!162 = !DILocation(line: 4, column: 65, scope: !152)
!163 = !DILocation(line: 4, column: 67, scope: !152)
!164 = !DILocation(line: 4, column: 70, scope: !152)
!165 = !DILocation(line: 4, column: 70, scope: !152, atomGroup: 4, atomRank: 2)
!166 = !DILocation(line: 4, column: 70, scope: !152, atomGroup: 4, atomRank: 1)
!167 = !DILocation(line: 4, column: 65, scope: !152, atomGroup: 6, atomRank: 1)
!168 = !DILocation(line: 4, column: 61, scope: !152)
!169 = !DILocation(line: 4, column: 61, scope: !152, atomGroup: 5, atomRank: 2)
!170 = !DILocation(line: 4, column: 61, scope: !152, atomGroup: 5, atomRank: 1)
!171 = distinct !{!171, !172, !173, !81}
!172 = !DILocation(line: 4, column: 37, scope: !143)
!173 = !DILocation(line: 4, column: 80, scope: !143)
!174 = !DILocation(line: 4, column: 83, scope: !134, atomGroup: 7, atomRank: 1)
!175 = distinct !DISubprogram(name: "count_byte", scope: !1, file: !1, line: 5, type: !176, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !181, keyInstructions: true)
!176 = !DISubroutineType(types: !177)
!177 = !{!18, !178, !18, !180}
!178 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !179, size: 64)
!179 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !180)
!180 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!181 = !{!182, !183, !184, !185}
!182 = !DILocalVariable(name: "p", arg: 1, scope: !175, file: !1, line: 5, type: !178)
!183 = !DILocalVariable(name: "n", arg: 2, scope: !175, file: !1, line: 5, type: !18)
!184 = !DILocalVariable(name: "c", arg: 3, scope: !175, file: !1, line: 5, type: !180)
!185 = !DILocalVariable(name: "k", scope: !175, file: !1, line: 5, type: !18)
!186 = !{!187, !187, i64 0}
!187 = !{!"p1 omnipotent char", !32, i64 0}
!188 = !DILocation(line: 5, column: 40, scope: !175)
!189 = !DILocation(line: 5, column: 50, scope: !175)
!190 = !{!11, !11, i64 0}
!191 = !DILocation(line: 5, column: 67, scope: !175)
!192 = !DILocation(line: 5, column: 72, scope: !175)
!193 = !DILocation(line: 5, column: 79, scope: !175)
!194 = !DILocation(line: 5, column: 79, scope: !175, atomGroup: 1, atomRank: 1)
!195 = !DILocation(line: 5, column: 86, scope: !175)
!196 = !DILocation(line: 5, column: 94, scope: !175)
!197 = !DILocation(line: 5, column: 94, scope: !175, atomGroup: 2, atomRank: 2)
!198 = !DILocation(line: 5, column: 94, scope: !175, atomGroup: 2, atomRank: 1)
!199 = !DILocation(line: 5, column: 86, scope: !175, atomGroup: 3, atomRank: 1)
!200 = !DILocation(line: 5, column: 86, scope: !175, atomGroup: 4, atomRank: 1)
!201 = !DILocation(line: 5, column: 105, scope: !175)
!202 = !DILocation(line: 5, column: 105, scope: !175, atomGroup: 6, atomRank: 2)
!203 = !DILocation(line: 5, column: 105, scope: !175, atomGroup: 6, atomRank: 1)
!204 = !DILocation(line: 5, column: 103, scope: !175)
!205 = !DILocation(line: 5, column: 111, scope: !175)
!206 = !DILocation(line: 5, column: 108, scope: !175)
!207 = !DILocation(line: 5, column: 100, scope: !175)
!208 = !DILocation(line: 5, column: 100, scope: !175, atomGroup: 5, atomRank: 2)
!209 = !DILocation(line: 5, column: 100, scope: !175, atomGroup: 5, atomRank: 1)
!210 = distinct !{!210, !195, !205, !81}
!211 = !DILocation(line: 5, column: 121, scope: !175, atomGroup: 8, atomRank: 2)
!212 = !DILocation(line: 5, column: 124, scope: !175)
!213 = !DILocation(line: 5, column: 114, scope: !175, atomGroup: 8, atomRank: 1)
!214 = distinct !DISubprogram(name: "transpose4", scope: !1, file: !1, line: 6, type: !215, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !222, keyInstructions: true)
!215 = !DISubroutineType(types: !216)
!216 = !{null, !217}
!217 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !218, size: 64)
!218 = !DICompositeType(tag: DW_TAG_array_type, baseType: !219, size: 128, elements: !220)
!219 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!220 = !{!221}
!221 = !DISubrange(count: 4)
!222 = !{!223, !224, !226, !229}
!223 = !DILocalVariable(name: "m", arg: 1, scope: !214, file: !1, line: 6, type: !217)
!224 = !DILocalVariable(name: "i", scope: !225, file: !1, line: 6, type: !17)
!225 = distinct !DILexicalBlock(scope: !214, file: !1, line: 6, column: 34)
!226 = !DILocalVariable(name: "j", scope: !227, file: !1, line: 6, type: !17)
!227 = distinct !DILexicalBlock(scope: !228, file: !1, line: 6, column: 62)
!228 = distinct !DILexicalBlock(scope: !225, file: !1, line: 6, column: 34)
!229 = !DILocalVariable(name: "t", scope: !230, file: !1, line: 6, type: !219)
!230 = distinct !DILexicalBlock(scope: !231, file: !1, line: 6, column: 94)
!231 = distinct !DILexicalBlock(scope: !227, file: !1, line: 6, column: 62)
!232 = !{!233, !233, i64 0}
!233 = !{!"p1 float", !32, i64 0}
!234 = !DILocation(line: 6, column: 23, scope: !214)
!235 = !DILocation(line: 6, column: 39, scope: !225)
!236 = !DILocation(line: 6, column: 43, scope: !225)
!237 = !DILocation(line: 6, column: 43, scope: !225, atomGroup: 1, atomRank: 1)
!238 = !DILocation(line: 6, column: 50, scope: !228)
!239 = !DILocation(line: 6, column: 52, scope: !228, atomGroup: 2, atomRank: 1)
!240 = !DILocation(line: 6, column: 34, scope: !225, atomGroup: 3, atomRank: 1)
!241 = !DILocation(line: 6, column: 34, scope: !228)
!242 = !DILocation(line: 6, column: 67, scope: !227)
!243 = !DILocation(line: 6, column: 71, scope: !227)
!244 = !DILocation(line: 6, column: 75, scope: !227)
!245 = !DILocation(line: 6, column: 77, scope: !227, atomGroup: 4, atomRank: 2)
!246 = !DILocation(line: 6, column: 71, scope: !227, atomGroup: 4, atomRank: 1)
!247 = !DILocation(line: 6, column: 82, scope: !231)
!248 = !DILocation(line: 6, column: 84, scope: !231, atomGroup: 5, atomRank: 1)
!249 = !DILocation(line: 6, column: 62, scope: !227, atomGroup: 6, atomRank: 1)
!250 = !DILocation(line: 6, column: 62, scope: !231)
!251 = !DILocation(line: 6, column: 96, scope: !230)
!252 = !DILocation(line: 6, column: 102, scope: !230)
!253 = !DILocation(line: 6, column: 106, scope: !230)
!254 = !DILocation(line: 6, column: 108, scope: !230)
!255 = !DILocation(line: 6, column: 111, scope: !230)
!256 = !DILocation(line: 6, column: 106, scope: !230, atomGroup: 7, atomRank: 2)
!257 = !{!258, !258, i64 0}
!258 = !{!"float", !11, i64 0}
!259 = !DILocation(line: 6, column: 102, scope: !230, atomGroup: 7, atomRank: 1)
!260 = !DILocation(line: 6, column: 125, scope: !230)
!261 = !DILocation(line: 6, column: 127, scope: !230)
!262 = !DILocation(line: 6, column: 130, scope: !230)
!263 = !DILocation(line: 6, column: 125, scope: !230, atomGroup: 8, atomRank: 2)
!264 = !DILocation(line: 6, column: 115, scope: !230)
!265 = !DILocation(line: 6, column: 117, scope: !230)
!266 = !DILocation(line: 6, column: 120, scope: !230)
!267 = !DILocation(line: 6, column: 123, scope: !230, atomGroup: 8, atomRank: 1)
!268 = !DILocation(line: 6, column: 144, scope: !230, atomGroup: 9, atomRank: 2)
!269 = !DILocation(line: 6, column: 134, scope: !230)
!270 = !DILocation(line: 6, column: 136, scope: !230)
!271 = !DILocation(line: 6, column: 139, scope: !230)
!272 = !DILocation(line: 6, column: 142, scope: !230, atomGroup: 9, atomRank: 1)
!273 = !DILocation(line: 6, column: 147, scope: !231)
!274 = !DILocation(line: 6, column: 147, scope: !230, atomGroup: 11, atomRank: 1)
!275 = !DILocation(line: 6, column: 90, scope: !231)
!276 = !DILocation(line: 6, column: 90, scope: !231, atomGroup: 10, atomRank: 2)
!277 = !DILocation(line: 6, column: 90, scope: !231, atomGroup: 10, atomRank: 1)
!278 = distinct !{!278, !279, !280, !81}
!279 = !DILocation(line: 6, column: 62, scope: !227)
!280 = !DILocation(line: 6, column: 147, scope: !227)
!281 = !DILocation(line: 6, column: 147, scope: !227, atomGroup: 13, atomRank: 1)
!282 = !DILocation(line: 6, column: 58, scope: !228)
!283 = !DILocation(line: 6, column: 58, scope: !228, atomGroup: 12, atomRank: 2)
!284 = !DILocation(line: 6, column: 58, scope: !228, atomGroup: 12, atomRank: 1)
!285 = distinct !{!285, !286, !287, !81}
!286 = !DILocation(line: 6, column: 34, scope: !225)
!287 = !DILocation(line: 6, column: 147, scope: !225)
!288 = !DILocation(line: 6, column: 149, scope: !214, atomGroup: 14, atomRank: 1)
!289 = distinct !DISubprogram(name: "find", scope: !1, file: !1, line: 8, type: !290, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !298, keyInstructions: true)
!290 = !DISubroutineType(types: !291)
!291 = !{!86, !292, !17, !17}
!292 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !293, size: 64)
!293 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !294)
!294 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "pair", file: !1, line: 7, size: 128, elements: !295)
!295 = !{!296, !297}
!296 = !DIDerivedType(tag: DW_TAG_member, name: "key", scope: !294, file: !1, line: 7, baseType: !17, size: 32)
!297 = !DIDerivedType(tag: DW_TAG_member, name: "val", scope: !294, file: !1, line: 7, baseType: !86, size: 64, offset: 64)
!298 = !{!299, !300, !301, !302}
!299 = !DILocalVariable(name: "ps", arg: 1, scope: !289, file: !1, line: 8, type: !292)
!300 = !DILocalVariable(name: "n", arg: 2, scope: !289, file: !1, line: 8, type: !17)
!301 = !DILocalVariable(name: "key", arg: 3, scope: !289, file: !1, line: 8, type: !17)
!302 = !DILocalVariable(name: "i", scope: !303, file: !1, line: 8, type: !17)
!303 = distinct !DILexicalBlock(scope: !289, file: !1, line: 8, column: 52)
!304 = !{!305, !305, i64 0}
!305 = !{!"p1 _ZTS4pair", !32, i64 0}
!306 = !DILocation(line: 8, column: 30, scope: !289)
!307 = !DILocation(line: 8, column: 38, scope: !289)
!308 = !DILocation(line: 8, column: 45, scope: !289)
!309 = !DILocation(line: 8, column: 57, scope: !303)
!310 = !DILocation(line: 8, column: 61, scope: !303)
!311 = !DILocation(line: 8, column: 61, scope: !303, atomGroup: 1, atomRank: 1)
!312 = !DILocation(line: 8, column: 68, scope: !313)
!313 = distinct !DILexicalBlock(scope: !303, file: !1, line: 8, column: 52)
!314 = !DILocation(line: 8, column: 72, scope: !313)
!315 = !DILocation(line: 8, column: 70, scope: !313, atomGroup: 2, atomRank: 1)
!316 = !DILocation(line: 8, column: 52, scope: !303, atomGroup: 3, atomRank: 1)
!317 = !DILocation(line: 8, column: 52, scope: !303)
!318 = !DILocation(line: 8, column: 84, scope: !319)
!319 = distinct !DILexicalBlock(scope: !313, file: !1, line: 8, column: 84)
!320 = !DILocation(line: 8, column: 87, scope: !319)
!321 = !DILocation(line: 8, column: 90, scope: !319)
!322 = !{!323, !10, i64 0}
!323 = !{!"pair", !10, i64 0, !35, i64 8}
!324 = !DILocation(line: 8, column: 97, scope: !319)
!325 = !DILocation(line: 8, column: 94, scope: !319, atomGroup: 4, atomRank: 2)
!326 = !DILocation(line: 8, column: 94, scope: !319, atomGroup: 4, atomRank: 1)
!327 = !DILocation(line: 8, column: 109, scope: !319)
!328 = !DILocation(line: 8, column: 112, scope: !319)
!329 = !DILocation(line: 8, column: 115, scope: !319)
!330 = !DILocation(line: 8, column: 115, scope: !319, atomGroup: 5, atomRank: 2)
!331 = !{!323, !35, i64 8}
!332 = !DILocation(line: 8, column: 102, scope: !319, atomGroup: 5, atomRank: 1)
!333 = !DILocation(line: 8, column: 97, scope: !319, atomGroup: 7, atomRank: 1)
!334 = !DILocation(line: 8, column: 76, scope: !313)
!335 = !DILocation(line: 8, column: 76, scope: !313, atomGroup: 6, atomRank: 2)
!336 = !DILocation(line: 8, column: 76, scope: !313, atomGroup: 6, atomRank: 1)
!337 = !DILocation(line: 8, column: 52, scope: !313)
!338 = distinct !{!338, !317, !339, !81}
!339 = !DILocation(line: 8, column: 115, scope: !303)
!340 = !DILocation(line: 8, column: 120, scope: !289, atomGroup: 8, atomRank: 1)
!341 = !DILocation(line: 8, column: 131, scope: !289, atomGroup: 9, atomRank: 2)
!342 = !DILocation(line: 8, column: 131, scope: !289, atomGroup: 9, atomRank: 1)
