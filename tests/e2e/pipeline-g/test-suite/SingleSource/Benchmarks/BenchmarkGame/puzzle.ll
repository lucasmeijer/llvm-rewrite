; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/puzzle.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/puzzle.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/puzzle.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@next = internal global i64 1, align 8, !dbg !0
@.str = private unnamed_addr constant [21 x i8] c"Found duplicate: %d\0A\00", align 1, !dbg !9

; Function Attrs: nounwind uwtable
define dso_local i32 @rand() #0 !dbg !27 {
  %1 = load i64, ptr @next, align 8, !dbg !30, !tbaa !31
  %2 = mul i64 %1, 1103515245, !dbg !33
  %3 = add i64 %2, 12345, !dbg !34
  store i64 %3, ptr @next, align 8, !dbg !35, !tbaa !31
  %4 = load i64, ptr @next, align 8, !dbg !36, !tbaa !31
  %5 = udiv i64 %4, 65536, !dbg !37
  %6 = trunc i64 %5 to i32, !dbg !38
  %7 = urem i32 %6, 32767, !dbg !39
  %8 = add i32 %7, 1, !dbg !40
  ret i32 %8, !dbg !41
}

; Function Attrs: nounwind uwtable
define dso_local void @srand(i32 noundef %0) #0 !dbg !42 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !47
    #dbg_declare(ptr %2, !46, !DIExpression(), !48)
  %3 = load i32, ptr %2, align 4, !dbg !49, !tbaa !47
  %4 = zext i32 %3 to i64, !dbg !50
  store i64 %4, ptr @next, align 8, !dbg !51, !tbaa !31
  ret void, !dbg !52
}

; Function Attrs: nounwind uwtable
define dso_local i32 @randInt(i32 noundef %0, i32 noundef %1) #0 !dbg !53 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !47
    #dbg_declare(ptr %3, !57, !DIExpression(), !61)
  store i32 %1, ptr %4, align 4, !tbaa !47
    #dbg_declare(ptr %4, !58, !DIExpression(), !62)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !63
    #dbg_declare(ptr %5, !59, !DIExpression(), !64)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !63
    #dbg_declare(ptr %6, !60, !DIExpression(), !65)
  %7 = load i32, ptr %4, align 4, !dbg !66, !tbaa !47
  %8 = load i32, ptr %3, align 4, !dbg !67, !tbaa !47
  %9 = sub nsw i32 %7, %8, !dbg !68
  %10 = add nsw i32 %9, 1, !dbg !69
  store i32 %10, ptr %6, align 4, !dbg !70, !tbaa !47
  %11 = load i32, ptr %6, align 4, !dbg !71, !tbaa !47
  %12 = sitofp i32 %11 to double, !dbg !71
  %13 = call i32 @rand() #5, !dbg !72
  %14 = sitofp i32 %13 to double, !dbg !72
  %15 = fdiv double %14, 3.276800e+04, !dbg !73
  %16 = fmul double %12, %15, !dbg !74
  %17 = fptosi double %16 to i32, !dbg !75
  store i32 %17, ptr %5, align 4, !dbg !76, !tbaa !47
  %18 = load i32, ptr %5, align 4, !dbg !77, !tbaa !47
  %19 = load i32, ptr %6, align 4, !dbg !78, !tbaa !47
  %20 = icmp eq i32 %18, %19, !dbg !79
  br i1 %20, label %21, label %26, !dbg !80

21:                                               ; preds = %2
  %22 = load i32, ptr %5, align 4, !dbg !81, !tbaa !47
  %23 = load i32, ptr %3, align 4, !dbg !82, !tbaa !47
  %24 = add nsw i32 %22, %23, !dbg !83
  %25 = sub nsw i32 %24, 1, !dbg !84
  br label %30, !dbg !85

26:                                               ; preds = %2
  %27 = load i32, ptr %5, align 4, !dbg !86, !tbaa !47
  %28 = load i32, ptr %3, align 4, !dbg !87, !tbaa !47
  %29 = add nsw i32 %27, %28, !dbg !88
  br label %30, !dbg !85

30:                                               ; preds = %26, %21
  %31 = phi i32 [ %25, %21 ], [ %29, %26 ], !dbg !89
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !90
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !90
  ret i32 %31, !dbg !91
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local void @shuffle(ptr noundef %0, i32 noundef %1) #0 !dbg !92 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i64, align 8
  %8 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !105
    #dbg_declare(ptr %3, !96, !DIExpression(), !108)
  store i32 %1, ptr %4, align 4, !tbaa !47
    #dbg_declare(ptr %4, !97, !DIExpression(), !109)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !110
    #dbg_declare(ptr %5, !98, !DIExpression(), !111)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !110
    #dbg_declare(ptr %6, !102, !DIExpression(), !112)
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !110
    #dbg_declare(ptr %7, !103, !DIExpression(), !113)
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !114
    #dbg_declare(ptr %8, !104, !DIExpression(), !115)
  %9 = load i32, ptr %4, align 4, !dbg !116, !tbaa !47
  %10 = sub nsw i32 %9, 1, !dbg !118
  %11 = sext i32 %10 to i64, !dbg !119
  store i64 %11, ptr %7, align 8, !dbg !120, !tbaa !121
  br label %12, !dbg !123

12:                                               ; preds = %51, %2
  %13 = load i64, ptr %7, align 8, !dbg !124, !tbaa !121
  %14 = icmp ugt i64 %13, 0, !dbg !126
  br i1 %14, label %15, label %54, !dbg !127

15:                                               ; preds = %12
  %16 = load i64, ptr %7, align 8, !dbg !128, !tbaa !121
  %17 = add i64 %16, 1, !dbg !130
  %18 = uitofp i64 %17 to double, !dbg !131
  %19 = call i32 @rand() #5, !dbg !132
  %20 = sitofp i32 %19 to double, !dbg !132
  %21 = fdiv double %20, 3.276800e+04, !dbg !133
  %22 = fmul double %18, %21, !dbg !134
  %23 = fptosi double %22 to i32, !dbg !135
  %24 = sext i32 %23 to i64, !dbg !136
  store i64 %24, ptr %6, align 8, !dbg !137, !tbaa !121
  %25 = load i64, ptr %6, align 8, !dbg !138, !tbaa !121
  %26 = load i64, ptr %7, align 8, !dbg !139, !tbaa !121
  %27 = add i64 %26, 1, !dbg !140
  %28 = icmp eq i64 %25, %27, !dbg !141
  br i1 %28, label %29, label %32, !dbg !142

29:                                               ; preds = %15
  %30 = load i64, ptr %6, align 8, !dbg !143, !tbaa !121
  %31 = sub i64 %30, 1, !dbg !144
  br label %34, !dbg !145

32:                                               ; preds = %15
  %33 = load i64, ptr %6, align 8, !dbg !146, !tbaa !121
  br label %34, !dbg !145

34:                                               ; preds = %32, %29
  %35 = phi i64 [ %31, %29 ], [ %33, %32 ], !dbg !147
  store i64 %35, ptr %5, align 8, !dbg !148, !tbaa !121
  %36 = load ptr, ptr %3, align 8, !dbg !149, !tbaa !105
  %37 = load i64, ptr %7, align 8, !dbg !150, !tbaa !121
  %38 = getelementptr inbounds nuw i32, ptr %36, i64 %37, !dbg !149
  %39 = load i32, ptr %38, align 4, !dbg !151, !tbaa !47
  store i32 %39, ptr %8, align 4, !dbg !152, !tbaa !47
  %40 = load ptr, ptr %3, align 8, !dbg !153, !tbaa !105
  %41 = load i64, ptr %5, align 8, !dbg !154, !tbaa !121
  %42 = getelementptr inbounds nuw i32, ptr %40, i64 %41, !dbg !153
  %43 = load i32, ptr %42, align 4, !dbg !155, !tbaa !47
  %44 = load ptr, ptr %3, align 8, !dbg !156, !tbaa !105
  %45 = load i64, ptr %7, align 8, !dbg !157, !tbaa !121
  %46 = getelementptr inbounds nuw i32, ptr %44, i64 %45, !dbg !156
  store i32 %43, ptr %46, align 4, !dbg !158, !tbaa !47
  %47 = load i32, ptr %8, align 4, !dbg !159, !tbaa !47
  %48 = load ptr, ptr %3, align 8, !dbg !160, !tbaa !105
  %49 = load i64, ptr %5, align 8, !dbg !161, !tbaa !121
  %50 = getelementptr inbounds nuw i32, ptr %48, i64 %49, !dbg !160
  store i32 %47, ptr %50, align 4, !dbg !162, !tbaa !47
  br label %51, !dbg !163

51:                                               ; preds = %34
  %52 = load i64, ptr %7, align 8, !dbg !164, !tbaa !121
  %53 = add i64 %52, -1, !dbg !165
  store i64 %53, ptr %7, align 8, !dbg !166, !tbaa !121
  br label %12, !dbg !167, !llvm.loop !168

54:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !172
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !172
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !172
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !172
  ret void, !dbg !173
}

; Function Attrs: nounwind uwtable
define dso_local ptr @createRandomArray(i32 noundef %0) #0 !dbg !174 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 %0, ptr %2, align 4, !tbaa !47
    #dbg_declare(ptr %2, !178, !DIExpression(), !182)
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !183
    #dbg_declare(ptr %3, !179, !DIExpression(), !184)
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !183
    #dbg_declare(ptr %4, !180, !DIExpression(), !185)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !186
    #dbg_declare(ptr %5, !181, !DIExpression(), !187)
  %6 = load i32, ptr %2, align 4, !dbg !188, !tbaa !47
  %7 = add nsw i32 %6, 1, !dbg !189
  store i32 %7, ptr %4, align 4, !dbg !190, !tbaa !47
  %8 = load i32, ptr %4, align 4, !dbg !191, !tbaa !47
  %9 = sext i32 %8 to i64, !dbg !191
  %10 = mul i64 %9, 4, !dbg !192
  %11 = call noalias ptr @malloc(i64 noundef %10) #6, !dbg !193
  store ptr %11, ptr %5, align 8, !dbg !194, !tbaa !105
  store i32 0, ptr %3, align 4, !dbg !195, !tbaa !47
  br label %12, !dbg !197

12:                                               ; preds = %22, %1
  %13 = load i32, ptr %3, align 4, !dbg !198, !tbaa !47
  %14 = load i32, ptr %4, align 4, !dbg !200, !tbaa !47
  %15 = icmp slt i32 %13, %14, !dbg !201
  br i1 %15, label %16, label %25, !dbg !202

16:                                               ; preds = %12
  %17 = load i32, ptr %3, align 4, !dbg !203, !tbaa !47
  %18 = load ptr, ptr %5, align 8, !dbg !204, !tbaa !105
  %19 = load i32, ptr %3, align 4, !dbg !205, !tbaa !47
  %20 = sext i32 %19 to i64, !dbg !204
  %21 = getelementptr inbounds i32, ptr %18, i64 %20, !dbg !204
  store i32 %17, ptr %21, align 4, !dbg !206, !tbaa !47
  br label %22, !dbg !207

22:                                               ; preds = %16
  %23 = load i32, ptr %3, align 4, !dbg !208, !tbaa !47
  %24 = add nsw i32 %23, 1, !dbg !209
  store i32 %24, ptr %3, align 4, !dbg !210, !tbaa !47
  br label %12, !dbg !211, !llvm.loop !212

25:                                               ; preds = %12
  %26 = load i32, ptr %2, align 4, !dbg !215, !tbaa !47
  %27 = call i32 @randInt(i32 noundef 1, i32 noundef %26), !dbg !216
  %28 = load ptr, ptr %5, align 8, !dbg !217, !tbaa !105
  %29 = getelementptr inbounds i32, ptr %28, i64 0, !dbg !217
  store i32 %27, ptr %29, align 4, !dbg !218, !tbaa !47
  %30 = load ptr, ptr %5, align 8, !dbg !219, !tbaa !105
  %31 = load i32, ptr %4, align 4, !dbg !220, !tbaa !47
  call void @shuffle(ptr noundef %30, i32 noundef %31), !dbg !221
  %32 = load ptr, ptr %5, align 8, !dbg !222, !tbaa !105
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !223
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !223
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !223
  ret ptr %32, !dbg !224
}

; Function Attrs: nounwind allocsize(0)
declare !dbg !225 noalias ptr @malloc(i64 noundef) #2

; Function Attrs: nounwind uwtable
define dso_local i32 @findDuplicate(ptr noundef %0, i32 noundef %1) #0 !dbg !230 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !105
    #dbg_declare(ptr %3, !234, !DIExpression(), !238)
  store i32 %1, ptr %4, align 4, !tbaa !47
    #dbg_declare(ptr %4, !235, !DIExpression(), !239)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !240
    #dbg_declare(ptr %5, !236, !DIExpression(), !241)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !242
    #dbg_declare(ptr %6, !237, !DIExpression(), !243)
  store i32 0, ptr %6, align 4, !dbg !244, !tbaa !47
  store i32 0, ptr %5, align 4, !dbg !245, !tbaa !47
  br label %7, !dbg !247

7:                                                ; preds = %22, %2
  %8 = load i32, ptr %5, align 4, !dbg !248, !tbaa !47
  %9 = load i32, ptr %4, align 4, !dbg !250, !tbaa !47
  %10 = icmp slt i32 %8, %9, !dbg !251
  br i1 %10, label %11, label %25, !dbg !252

11:                                               ; preds = %7
  %12 = load i32, ptr %6, align 4, !dbg !253, !tbaa !47
  %13 = load i32, ptr %5, align 4, !dbg !254, !tbaa !47
  %14 = add nsw i32 %13, 1, !dbg !255
  %15 = xor i32 %12, %14, !dbg !256
  %16 = load ptr, ptr %3, align 8, !dbg !257, !tbaa !105
  %17 = load i32, ptr %5, align 4, !dbg !258, !tbaa !47
  %18 = sext i32 %17 to i64, !dbg !257
  %19 = getelementptr inbounds i32, ptr %16, i64 %18, !dbg !257
  %20 = load i32, ptr %19, align 4, !dbg !257, !tbaa !47
  %21 = xor i32 %15, %20, !dbg !259
  store i32 %21, ptr %6, align 4, !dbg !260, !tbaa !47
  br label %22, !dbg !261

22:                                               ; preds = %11
  %23 = load i32, ptr %5, align 4, !dbg !262, !tbaa !47
  %24 = add nsw i32 %23, 1, !dbg !263
  store i32 %24, ptr %5, align 4, !dbg !264, !tbaa !47
  br label %7, !dbg !265, !llvm.loop !266

25:                                               ; preds = %7
  %26 = load i32, ptr %4, align 4, !dbg !269, !tbaa !47
  %27 = load i32, ptr %6, align 4, !dbg !270, !tbaa !47
  %28 = xor i32 %27, %26, !dbg !271
  store i32 %28, ptr %6, align 4, !dbg !272, !tbaa !47
  %29 = load i32, ptr %6, align 4, !dbg !273, !tbaa !47
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !274
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !274
  ret i32 %29, !dbg !275
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !276 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !282
    #dbg_declare(ptr %2, !278, !DIExpression(), !283)
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !282
    #dbg_declare(ptr %3, !279, !DIExpression(), !284)
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !282
    #dbg_declare(ptr %4, !280, !DIExpression(), !285)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !286
    #dbg_declare(ptr %5, !281, !DIExpression(), !287)
  call void @srand(i32 noundef 1) #5, !dbg !288
  store i32 0, ptr %2, align 4, !dbg !289, !tbaa !47
  br label %6, !dbg !291

6:                                                ; preds = %24, %0
  %7 = load i32, ptr %2, align 4, !dbg !292, !tbaa !47
  %8 = icmp slt i32 %7, 5, !dbg !294
  br i1 %8, label %9, label %27, !dbg !295

9:                                                ; preds = %6
  %10 = call ptr @createRandomArray(i32 noundef 500000), !dbg !296
  store ptr %10, ptr %5, align 8, !dbg !298, !tbaa !105
  store i32 0, ptr %3, align 4, !dbg !299, !tbaa !47
  br label %11, !dbg !301

11:                                               ; preds = %17, %9
  %12 = load i32, ptr %3, align 4, !dbg !302, !tbaa !47
  %13 = icmp slt i32 %12, 200, !dbg !304
  br i1 %13, label %14, label %20, !dbg !305

14:                                               ; preds = %11
  %15 = load ptr, ptr %5, align 8, !dbg !306, !tbaa !105
  %16 = call i32 @findDuplicate(ptr noundef %15, i32 noundef 500001), !dbg !307
  store i32 %16, ptr %4, align 4, !dbg !308, !tbaa !47
  br label %17, !dbg !309

17:                                               ; preds = %14
  %18 = load i32, ptr %3, align 4, !dbg !310, !tbaa !47
  %19 = add nsw i32 %18, 1, !dbg !311
  store i32 %19, ptr %3, align 4, !dbg !312, !tbaa !47
  br label %11, !dbg !313, !llvm.loop !314

20:                                               ; preds = %11
  %21 = load ptr, ptr %5, align 8, !dbg !317, !tbaa !105
  call void @free(ptr noundef %21) #5, !dbg !318
  %22 = load i32, ptr %4, align 4, !dbg !319, !tbaa !47
  %23 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %22), !dbg !320
  br label %24, !dbg !321

24:                                               ; preds = %20
  %25 = load i32, ptr %2, align 4, !dbg !322, !tbaa !47
  %26 = add nsw i32 %25, 1, !dbg !323
  store i32 %26, ptr %2, align 4, !dbg !324, !tbaa !47
  br label %6, !dbg !325, !llvm.loop !326

27:                                               ; preds = %6
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !329
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !329
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !329
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !329
  ret i32 0, !dbg !330
}

; Function Attrs: nounwind
declare !dbg !331 void @free(ptr noundef) #3

declare !dbg !334 i32 @printf(ptr noundef, ...) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind allocsize(0) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind allocsize(0) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!16, !17, !18, !19, !20}
!llvm.ident = !{!21}
!llvm.errno.tbaa = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "next", scope: !2, file: !3, line: 13, type: !15, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !8, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/puzzle.c", directory: ".", checksumkind: CSK_MD5, checksum: "491c94ca8577a4da560228ecb99f2abc")
!4 = !{!5, !6, !7}
!5 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!6 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!7 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !6, size: 64)
!8 = !{!9, !0}
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !3, line: 80, type: !11, isLocal: true, isDefinition: true)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 168, elements: !13)
!12 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!13 = !{!14}
!14 = !DISubrange(count: 21)
!15 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = !{!23, !24, i64 0}
!23 = !{!"__libc_errno", !24, i64 0}
!24 = !{!"int", !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C/C++ TBAA"}
!27 = distinct !DISubprogram(name: "rand", scope: !3, file: !3, line: 15, type: !28, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, keyInstructions: true)
!28 = !DISubroutineType(types: !29)
!29 = !{!6}
!30 = !DILocation(line: 16, column: 12, scope: !27)
!31 = !{!32, !32, i64 0}
!32 = !{!"long long", !25, i64 0}
!33 = !DILocation(line: 16, column: 17, scope: !27)
!34 = !DILocation(line: 16, column: 30, scope: !27, atomGroup: 1, atomRank: 2)
!35 = !DILocation(line: 16, column: 10, scope: !27, atomGroup: 1, atomRank: 1)
!36 = !DILocation(line: 17, column: 27, scope: !27)
!37 = !DILocation(line: 17, column: 32, scope: !27)
!38 = !DILocation(line: 17, column: 12, scope: !27)
!39 = !DILocation(line: 17, column: 41, scope: !27)
!40 = !DILocation(line: 17, column: 51, scope: !27, atomGroup: 2, atomRank: 2)
!41 = !DILocation(line: 17, column: 5, scope: !27, atomGroup: 2, atomRank: 1)
!42 = distinct !DISubprogram(name: "srand", scope: !3, file: !3, line: 20, type: !43, scopeLine: 20, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !45, keyInstructions: true)
!43 = !DISubroutineType(types: !44)
!44 = !{null, !5}
!45 = !{!46}
!46 = !DILocalVariable(name: "seed", arg: 1, scope: !42, file: !3, line: 20, type: !5)
!47 = !{!24, !24, i64 0}
!48 = !DILocation(line: 20, column: 26, scope: !42)
!49 = !DILocation(line: 21, column: 12, scope: !42, atomGroup: 1, atomRank: 3)
!50 = !DILocation(line: 21, column: 12, scope: !42, atomGroup: 1, atomRank: 2)
!51 = !DILocation(line: 21, column: 10, scope: !42, atomGroup: 1, atomRank: 1)
!52 = !DILocation(line: 22, column: 1, scope: !42, atomGroup: 2, atomRank: 1)
!53 = distinct !DISubprogram(name: "randInt", scope: !3, file: !3, line: 25, type: !54, scopeLine: 25, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !56, keyInstructions: true)
!54 = !DISubroutineType(types: !55)
!55 = !{!6, !6, !6}
!56 = !{!57, !58, !59, !60}
!57 = !DILocalVariable(name: "min", arg: 1, scope: !53, file: !3, line: 25, type: !6)
!58 = !DILocalVariable(name: "max", arg: 2, scope: !53, file: !3, line: 25, type: !6)
!59 = !DILocalVariable(name: "k", scope: !53, file: !3, line: 26, type: !6)
!60 = !DILocalVariable(name: "n", scope: !53, file: !3, line: 26, type: !6)
!61 = !DILocation(line: 25, column: 17, scope: !53)
!62 = !DILocation(line: 25, column: 26, scope: !53)
!63 = !DILocation(line: 26, column: 5, scope: !53)
!64 = !DILocation(line: 26, column: 9, scope: !53)
!65 = !DILocation(line: 26, column: 12, scope: !53)
!66 = !DILocation(line: 27, column: 10, scope: !53)
!67 = !DILocation(line: 27, column: 16, scope: !53)
!68 = !DILocation(line: 27, column: 14, scope: !53)
!69 = !DILocation(line: 27, column: 21, scope: !53, atomGroup: 1, atomRank: 2)
!70 = !DILocation(line: 27, column: 7, scope: !53, atomGroup: 1, atomRank: 1)
!71 = !DILocation(line: 28, column: 15, scope: !53)
!72 = !DILocation(line: 28, column: 20, scope: !53)
!73 = !DILocation(line: 28, column: 27, scope: !53)
!74 = !DILocation(line: 28, column: 17, scope: !53, atomGroup: 2, atomRank: 3)
!75 = !DILocation(line: 28, column: 9, scope: !53, atomGroup: 2, atomRank: 2)
!76 = !DILocation(line: 28, column: 7, scope: !53, atomGroup: 2, atomRank: 1)
!77 = !DILocation(line: 29, column: 13, scope: !53)
!78 = !DILocation(line: 29, column: 18, scope: !53)
!79 = !DILocation(line: 29, column: 15, scope: !53, atomGroup: 4, atomRank: 2)
!80 = !DILocation(line: 29, column: 12, scope: !53, atomGroup: 4, atomRank: 1)
!81 = !DILocation(line: 29, column: 23, scope: !53)
!82 = !DILocation(line: 29, column: 27, scope: !53)
!83 = !DILocation(line: 29, column: 25, scope: !53)
!84 = !DILocation(line: 29, column: 31, scope: !53)
!85 = !DILocation(line: 29, column: 12, scope: !53)
!86 = !DILocation(line: 29, column: 37, scope: !53)
!87 = !DILocation(line: 29, column: 41, scope: !53)
!88 = !DILocation(line: 29, column: 39, scope: !53)
!89 = !DILocation(line: 29, column: 12, scope: !53, atomGroup: 5, atomRank: 2)
!90 = !DILocation(line: 30, column: 1, scope: !53)
!91 = !DILocation(line: 29, column: 5, scope: !53, atomGroup: 5, atomRank: 1)
!92 = distinct !DISubprogram(name: "shuffle", scope: !3, file: !3, line: 32, type: !93, scopeLine: 32, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !95, keyInstructions: true)
!93 = !DISubroutineType(types: !94)
!94 = !{null, !7, !6}
!95 = !{!96, !97, !98, !102, !103, !104}
!96 = !DILocalVariable(name: "items", arg: 1, scope: !92, file: !3, line: 32, type: !7)
!97 = !DILocalVariable(name: "len", arg: 2, scope: !92, file: !3, line: 32, type: !6)
!98 = !DILocalVariable(name: "j", scope: !92, file: !3, line: 33, type: !99)
!99 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !100, line: 18, baseType: !101)
!100 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!101 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!102 = !DILocalVariable(name: "k", scope: !92, file: !3, line: 33, type: !99)
!103 = !DILocalVariable(name: "i", scope: !92, file: !3, line: 33, type: !99)
!104 = !DILocalVariable(name: "aux", scope: !92, file: !3, line: 34, type: !6)
!105 = !{!106, !106, i64 0}
!106 = !{!"p1 int", !107, i64 0}
!107 = !{!"any pointer", !25, i64 0}
!108 = !DILocation(line: 32, column: 19, scope: !92)
!109 = !DILocation(line: 32, column: 30, scope: !92)
!110 = !DILocation(line: 33, column: 5, scope: !92)
!111 = !DILocation(line: 33, column: 12, scope: !92)
!112 = !DILocation(line: 33, column: 15, scope: !92)
!113 = !DILocation(line: 33, column: 18, scope: !92)
!114 = !DILocation(line: 34, column: 5, scope: !92)
!115 = !DILocation(line: 34, column: 9, scope: !92)
!116 = !DILocation(line: 36, column: 13, scope: !117)
!117 = distinct !DILexicalBlock(scope: !92, file: !3, line: 36, column: 5)
!118 = !DILocation(line: 36, column: 16, scope: !117, atomGroup: 1, atomRank: 3)
!119 = !DILocation(line: 36, column: 13, scope: !117, atomGroup: 1, atomRank: 2)
!120 = !DILocation(line: 36, column: 11, scope: !117, atomGroup: 1, atomRank: 1)
!121 = !{!122, !122, i64 0}
!122 = !{!"long", !25, i64 0}
!123 = !DILocation(line: 36, column: 9, scope: !117)
!124 = !DILocation(line: 36, column: 20, scope: !125)
!125 = distinct !DILexicalBlock(scope: !117, file: !3, line: 36, column: 5)
!126 = !DILocation(line: 36, column: 22, scope: !125, atomGroup: 2, atomRank: 1)
!127 = !DILocation(line: 36, column: 5, scope: !117, atomGroup: 3, atomRank: 1)
!128 = !DILocation(line: 37, column: 20, scope: !129)
!129 = distinct !DILexicalBlock(scope: !125, file: !3, line: 36, column: 32)
!130 = !DILocation(line: 37, column: 22, scope: !129)
!131 = !DILocation(line: 37, column: 19, scope: !129)
!132 = !DILocation(line: 37, column: 30, scope: !129)
!133 = !DILocation(line: 37, column: 37, scope: !129)
!134 = !DILocation(line: 37, column: 27, scope: !129, atomGroup: 4, atomRank: 4)
!135 = !DILocation(line: 37, column: 13, scope: !129, atomGroup: 4, atomRank: 3)
!136 = !DILocation(line: 37, column: 13, scope: !129, atomGroup: 4, atomRank: 2)
!137 = !DILocation(line: 37, column: 11, scope: !129, atomGroup: 4, atomRank: 1)
!138 = !DILocation(line: 38, column: 14, scope: !129)
!139 = !DILocation(line: 38, column: 20, scope: !129)
!140 = !DILocation(line: 38, column: 22, scope: !129)
!141 = !DILocation(line: 38, column: 16, scope: !129, atomGroup: 6, atomRank: 2)
!142 = !DILocation(line: 38, column: 13, scope: !129, atomGroup: 6, atomRank: 1)
!143 = !DILocation(line: 38, column: 30, scope: !129)
!144 = !DILocation(line: 38, column: 32, scope: !129)
!145 = !DILocation(line: 38, column: 13, scope: !129)
!146 = !DILocation(line: 38, column: 38, scope: !129)
!147 = !DILocation(line: 38, column: 13, scope: !129, atomGroup: 5, atomRank: 2)
!148 = !DILocation(line: 38, column: 11, scope: !129, atomGroup: 5, atomRank: 1)
!149 = !DILocation(line: 40, column: 15, scope: !129)
!150 = !DILocation(line: 40, column: 21, scope: !129)
!151 = !DILocation(line: 40, column: 15, scope: !129, atomGroup: 7, atomRank: 2)
!152 = !DILocation(line: 40, column: 13, scope: !129, atomGroup: 7, atomRank: 1)
!153 = !DILocation(line: 41, column: 20, scope: !129)
!154 = !DILocation(line: 41, column: 26, scope: !129)
!155 = !DILocation(line: 41, column: 20, scope: !129, atomGroup: 8, atomRank: 2)
!156 = !DILocation(line: 41, column: 9, scope: !129)
!157 = !DILocation(line: 41, column: 15, scope: !129)
!158 = !DILocation(line: 41, column: 18, scope: !129, atomGroup: 8, atomRank: 1)
!159 = !DILocation(line: 42, column: 20, scope: !129, atomGroup: 9, atomRank: 2)
!160 = !DILocation(line: 42, column: 9, scope: !129)
!161 = !DILocation(line: 42, column: 15, scope: !129)
!162 = !DILocation(line: 42, column: 18, scope: !129, atomGroup: 9, atomRank: 1)
!163 = !DILocation(line: 43, column: 5, scope: !129, atomGroup: 11, atomRank: 1)
!164 = !DILocation(line: 36, column: 27, scope: !125)
!165 = !DILocation(line: 36, column: 27, scope: !125, atomGroup: 10, atomRank: 2)
!166 = !DILocation(line: 36, column: 27, scope: !125, atomGroup: 10, atomRank: 1)
!167 = !DILocation(line: 36, column: 5, scope: !125)
!168 = distinct !{!168, !169, !170, !171}
!169 = !DILocation(line: 36, column: 5, scope: !117)
!170 = !DILocation(line: 43, column: 5, scope: !117)
!171 = !{!"llvm.loop.mustprogress"}
!172 = !DILocation(line: 44, column: 1, scope: !92)
!173 = !DILocation(line: 44, column: 1, scope: !92, atomGroup: 12, atomRank: 1)
!174 = distinct !DISubprogram(name: "createRandomArray", scope: !3, file: !3, line: 46, type: !175, scopeLine: 46, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !177, keyInstructions: true)
!175 = !DISubroutineType(types: !176)
!176 = !{!7, !6}
!177 = !{!178, !179, !180, !181}
!178 = !DILocalVariable(name: "size", arg: 1, scope: !174, file: !3, line: 46, type: !6)
!179 = !DILocalVariable(name: "i", scope: !174, file: !3, line: 47, type: !6)
!180 = !DILocalVariable(name: "len", scope: !174, file: !3, line: 47, type: !6)
!181 = !DILocalVariable(name: "result", scope: !174, file: !3, line: 48, type: !7)
!182 = !DILocation(line: 46, column: 28, scope: !174)
!183 = !DILocation(line: 47, column: 5, scope: !174)
!184 = !DILocation(line: 47, column: 9, scope: !174)
!185 = !DILocation(line: 47, column: 12, scope: !174)
!186 = !DILocation(line: 48, column: 5, scope: !174)
!187 = !DILocation(line: 48, column: 10, scope: !174)
!188 = !DILocation(line: 50, column: 11, scope: !174)
!189 = !DILocation(line: 50, column: 16, scope: !174, atomGroup: 1, atomRank: 2)
!190 = !DILocation(line: 50, column: 9, scope: !174, atomGroup: 1, atomRank: 1)
!191 = !DILocation(line: 51, column: 27, scope: !174)
!192 = !DILocation(line: 51, column: 31, scope: !174)
!193 = !DILocation(line: 51, column: 20, scope: !174, atomGroup: 2, atomRank: 2)
!194 = !DILocation(line: 51, column: 12, scope: !174, atomGroup: 2, atomRank: 1)
!195 = !DILocation(line: 52, column: 12, scope: !196, atomGroup: 3, atomRank: 1)
!196 = distinct !DILexicalBlock(scope: !174, file: !3, line: 52, column: 5)
!197 = !DILocation(line: 52, column: 10, scope: !196)
!198 = !DILocation(line: 52, column: 17, scope: !199)
!199 = distinct !DILexicalBlock(scope: !196, file: !3, line: 52, column: 5)
!200 = !DILocation(line: 52, column: 21, scope: !199)
!201 = !DILocation(line: 52, column: 19, scope: !199, atomGroup: 4, atomRank: 1)
!202 = !DILocation(line: 52, column: 5, scope: !196, atomGroup: 5, atomRank: 1)
!203 = !DILocation(line: 53, column: 21, scope: !199, atomGroup: 6, atomRank: 2)
!204 = !DILocation(line: 53, column: 9, scope: !199)
!205 = !DILocation(line: 53, column: 16, scope: !199)
!206 = !DILocation(line: 53, column: 19, scope: !199, atomGroup: 6, atomRank: 1)
!207 = !DILocation(line: 53, column: 9, scope: !199, atomGroup: 8, atomRank: 1)
!208 = !DILocation(line: 52, column: 27, scope: !199)
!209 = !DILocation(line: 52, column: 27, scope: !199, atomGroup: 7, atomRank: 2)
!210 = !DILocation(line: 52, column: 27, scope: !199, atomGroup: 7, atomRank: 1)
!211 = !DILocation(line: 52, column: 5, scope: !199)
!212 = distinct !{!212, !213, !214, !171}
!213 = !DILocation(line: 52, column: 5, scope: !196)
!214 = !DILocation(line: 53, column: 21, scope: !196)
!215 = !DILocation(line: 54, column: 28, scope: !174)
!216 = !DILocation(line: 54, column: 17, scope: !174, atomGroup: 9, atomRank: 2)
!217 = !DILocation(line: 54, column: 5, scope: !174)
!218 = !DILocation(line: 54, column: 15, scope: !174, atomGroup: 9, atomRank: 1)
!219 = !DILocation(line: 55, column: 13, scope: !174)
!220 = !DILocation(line: 55, column: 21, scope: !174)
!221 = !DILocation(line: 55, column: 5, scope: !174)
!222 = !DILocation(line: 56, column: 12, scope: !174, atomGroup: 11, atomRank: 2)
!223 = !DILocation(line: 57, column: 1, scope: !174)
!224 = !DILocation(line: 56, column: 5, scope: !174, atomGroup: 11, atomRank: 1)
!225 = !DISubprogram(name: "malloc", scope: !226, file: !226, line: 676, type: !227, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!226 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!227 = !DISubroutineType(types: !228)
!228 = !{!229, !99}
!229 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!230 = distinct !DISubprogram(name: "findDuplicate", scope: !3, file: !3, line: 59, type: !231, scopeLine: 59, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !233, keyInstructions: true)
!231 = !DISubroutineType(types: !232)
!232 = !{!6, !7, !6}
!233 = !{!234, !235, !236, !237}
!234 = !DILocalVariable(name: "data", arg: 1, scope: !230, file: !3, line: 59, type: !7)
!235 = !DILocalVariable(name: "len", arg: 2, scope: !230, file: !3, line: 59, type: !6)
!236 = !DILocalVariable(name: "i", scope: !230, file: !3, line: 60, type: !6)
!237 = !DILocalVariable(name: "result", scope: !230, file: !3, line: 61, type: !6)
!238 = !DILocation(line: 59, column: 24, scope: !230)
!239 = !DILocation(line: 59, column: 34, scope: !230)
!240 = !DILocation(line: 60, column: 5, scope: !230)
!241 = !DILocation(line: 60, column: 9, scope: !230)
!242 = !DILocation(line: 61, column: 5, scope: !230)
!243 = !DILocation(line: 61, column: 9, scope: !230)
!244 = !DILocation(line: 61, column: 9, scope: !230, atomGroup: 1, atomRank: 1)
!245 = !DILocation(line: 63, column: 12, scope: !246, atomGroup: 2, atomRank: 1)
!246 = distinct !DILexicalBlock(scope: !230, file: !3, line: 63, column: 5)
!247 = !DILocation(line: 63, column: 10, scope: !246)
!248 = !DILocation(line: 63, column: 17, scope: !249)
!249 = distinct !DILexicalBlock(scope: !246, file: !3, line: 63, column: 5)
!250 = !DILocation(line: 63, column: 21, scope: !249)
!251 = !DILocation(line: 63, column: 19, scope: !249, atomGroup: 3, atomRank: 1)
!252 = !DILocation(line: 63, column: 5, scope: !246, atomGroup: 4, atomRank: 1)
!253 = !DILocation(line: 64, column: 18, scope: !249)
!254 = !DILocation(line: 64, column: 28, scope: !249)
!255 = !DILocation(line: 64, column: 30, scope: !249)
!256 = !DILocation(line: 64, column: 25, scope: !249)
!257 = !DILocation(line: 64, column: 37, scope: !249)
!258 = !DILocation(line: 64, column: 42, scope: !249)
!259 = !DILocation(line: 64, column: 35, scope: !249, atomGroup: 5, atomRank: 2)
!260 = !DILocation(line: 64, column: 16, scope: !249, atomGroup: 5, atomRank: 1)
!261 = !DILocation(line: 64, column: 9, scope: !249, atomGroup: 7, atomRank: 1)
!262 = !DILocation(line: 63, column: 27, scope: !249)
!263 = !DILocation(line: 63, column: 27, scope: !249, atomGroup: 6, atomRank: 2)
!264 = !DILocation(line: 63, column: 27, scope: !249, atomGroup: 6, atomRank: 1)
!265 = !DILocation(line: 63, column: 5, scope: !249)
!266 = distinct !{!266, !267, !268, !171}
!267 = !DILocation(line: 63, column: 5, scope: !246)
!268 = !DILocation(line: 64, column: 43, scope: !246)
!269 = !DILocation(line: 65, column: 15, scope: !230)
!270 = !DILocation(line: 65, column: 12, scope: !230)
!271 = !DILocation(line: 65, column: 12, scope: !230, atomGroup: 8, atomRank: 2)
!272 = !DILocation(line: 65, column: 12, scope: !230, atomGroup: 8, atomRank: 1)
!273 = !DILocation(line: 66, column: 12, scope: !230, atomGroup: 10, atomRank: 2)
!274 = !DILocation(line: 67, column: 1, scope: !230)
!275 = !DILocation(line: 66, column: 5, scope: !230, atomGroup: 10, atomRank: 1)
!276 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 69, type: !28, scopeLine: 69, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !277, keyInstructions: true)
!277 = !{!278, !279, !280, !281}
!278 = !DILocalVariable(name: "i", scope: !276, file: !3, line: 70, type: !6)
!279 = !DILocalVariable(name: "j", scope: !276, file: !3, line: 70, type: !6)
!280 = !DILocalVariable(name: "duplicate", scope: !276, file: !3, line: 70, type: !6)
!281 = !DILocalVariable(name: "rndArr", scope: !276, file: !3, line: 71, type: !7)
!282 = !DILocation(line: 70, column: 5, scope: !276)
!283 = !DILocation(line: 70, column: 9, scope: !276)
!284 = !DILocation(line: 70, column: 12, scope: !276)
!285 = !DILocation(line: 70, column: 15, scope: !276)
!286 = !DILocation(line: 71, column: 5, scope: !276)
!287 = !DILocation(line: 71, column: 10, scope: !276)
!288 = !DILocation(line: 73, column: 5, scope: !276)
!289 = !DILocation(line: 75, column: 9, scope: !290, atomGroup: 1, atomRank: 1)
!290 = distinct !DILexicalBlock(scope: !276, file: !3, line: 75, column: 2)
!291 = !DILocation(line: 75, column: 7, scope: !290)
!292 = !DILocation(line: 75, column: 14, scope: !293)
!293 = distinct !DILexicalBlock(scope: !290, file: !3, line: 75, column: 2)
!294 = !DILocation(line: 75, column: 16, scope: !293, atomGroup: 2, atomRank: 1)
!295 = !DILocation(line: 75, column: 2, scope: !290, atomGroup: 3, atomRank: 1)
!296 = !DILocation(line: 76, column: 12, scope: !297, atomGroup: 4, atomRank: 2)
!297 = distinct !DILexicalBlock(scope: !293, file: !3, line: 75, column: 32)
!298 = !DILocation(line: 76, column: 10, scope: !297, atomGroup: 4, atomRank: 1)
!299 = !DILocation(line: 77, column: 10, scope: !300, atomGroup: 5, atomRank: 1)
!300 = distinct !DILexicalBlock(scope: !297, file: !3, line: 77, column: 3)
!301 = !DILocation(line: 77, column: 8, scope: !300)
!302 = !DILocation(line: 77, column: 15, scope: !303)
!303 = distinct !DILexicalBlock(scope: !300, file: !3, line: 77, column: 3)
!304 = !DILocation(line: 77, column: 17, scope: !303, atomGroup: 6, atomRank: 1)
!305 = !DILocation(line: 77, column: 3, scope: !300, atomGroup: 7, atomRank: 1)
!306 = !DILocation(line: 78, column: 30, scope: !303)
!307 = !DILocation(line: 78, column: 16, scope: !303, atomGroup: 8, atomRank: 2)
!308 = !DILocation(line: 78, column: 14, scope: !303, atomGroup: 8, atomRank: 1)
!309 = !DILocation(line: 78, column: 4, scope: !303, atomGroup: 10, atomRank: 1)
!310 = !DILocation(line: 77, column: 29, scope: !303)
!311 = !DILocation(line: 77, column: 29, scope: !303, atomGroup: 9, atomRank: 2)
!312 = !DILocation(line: 77, column: 29, scope: !303, atomGroup: 9, atomRank: 1)
!313 = !DILocation(line: 77, column: 3, scope: !303)
!314 = distinct !{!314, !315, !316, !171}
!315 = !DILocation(line: 77, column: 3, scope: !300)
!316 = !DILocation(line: 78, column: 50, scope: !300)
!317 = !DILocation(line: 79, column: 8, scope: !297)
!318 = !DILocation(line: 79, column: 3, scope: !297)
!319 = !DILocation(line: 80, column: 35, scope: !297)
!320 = !DILocation(line: 80, column: 3, scope: !297)
!321 = !DILocation(line: 81, column: 2, scope: !297, atomGroup: 12, atomRank: 1)
!322 = !DILocation(line: 75, column: 28, scope: !293)
!323 = !DILocation(line: 75, column: 28, scope: !293, atomGroup: 11, atomRank: 2)
!324 = !DILocation(line: 75, column: 28, scope: !293, atomGroup: 11, atomRank: 1)
!325 = !DILocation(line: 75, column: 2, scope: !293)
!326 = distinct !{!326, !327, !328, !171}
!327 = !DILocation(line: 75, column: 2, scope: !290)
!328 = !DILocation(line: 81, column: 2, scope: !290)
!329 = !DILocation(line: 84, column: 1, scope: !276)
!330 = !DILocation(line: 83, column: 5, scope: !276, atomGroup: 14, atomRank: 1)
!331 = !DISubprogram(name: "free", scope: !226, file: !226, line: 691, type: !332, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!332 = !DISubroutineType(types: !333)
!333 = !{null, !229}
!334 = !DISubprogram(name: "printf", scope: !335, file: !335, line: 370, type: !336, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!335 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!336 = !DISubroutineType(types: !337)
!337 = !{!6, !338, null}
!338 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !339)
!339 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !340, size: 64)
!340 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !12)
