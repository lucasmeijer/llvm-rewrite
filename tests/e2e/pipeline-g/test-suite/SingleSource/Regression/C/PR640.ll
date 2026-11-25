; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/PR640.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/PR640.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/PR640.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

@.str = private unnamed_addr constant [7 x i8] c"ERROR\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"All done.\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !25 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !34
    #dbg_declare(ptr %4, !32, !DIExpression(), !35)
  store ptr %1, ptr %5, align 8, !tbaa !36
    #dbg_declare(ptr %5, !33, !DIExpression(), !40)
  %6 = call i32 @test_stdarg(i32 noundef 1), !dbg !41
  %7 = icmp ne i32 %6, 1, !dbg !43
  br i1 %7, label %8, label %10, !dbg !44

8:                                                ; preds = %2
  %9 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !45
  store i32 1, ptr %3, align 4, !dbg !47
  br label %12, !dbg !47

10:                                               ; preds = %2
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !48
  store i32 0, ptr %3, align 4, !dbg !49
  br label %12, !dbg !49

12:                                               ; preds = %10, %8
  %13 = load i32, ptr %3, align 4, !dbg !50
  ret i32 %13, !dbg !51
}

; Function Attrs: nounwind uwtable
define internal i32 @test_stdarg(i32 noundef %0) #0 !dbg !52 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !34
    #dbg_declare(ptr %3, !56, !DIExpression(), !59)
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !60
    #dbg_declare(ptr %4, !57, !DIExpression(), !61)
  store i8 1, ptr %4, align 1, !dbg !62, !tbaa !63
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !60
    #dbg_declare(ptr %5, !58, !DIExpression(), !64)
  store i8 2, ptr %5, align 1, !dbg !65, !tbaa !63
  %7 = load i8, ptr %4, align 1, !dbg !66, !tbaa !63
  %8 = sext i8 %7 to i32, !dbg !66
  %9 = load i8, ptr %5, align 1, !dbg !68, !tbaa !63
  %10 = sext i8 %9 to i32, !dbg !68
  %11 = call i32 (ptr, ...) @test_stdarg_va(ptr noundef %3, i32 noundef %8, i64 noundef 1981891429, i32 noundef %10, ptr noundef %3), !dbg !69
  %12 = icmp ne i32 %11, 1, !dbg !70
  br i1 %12, label %13, label %14, !dbg !71

13:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !72
  store i32 1, ptr %6, align 4
  br label %25, !dbg !72

14:                                               ; preds = %1
  %15 = load i8, ptr %4, align 1, !dbg !73, !tbaa !63
  %16 = sext i8 %15 to i32, !dbg !73
  %17 = load i8, ptr %5, align 1, !dbg !75, !tbaa !63
  %18 = sext i8 %17 to i32, !dbg !75
  %19 = call i32 (ptr, ...) @test_stdarg_builtin_va(ptr noundef %3, i32 noundef %16, i64 noundef 1981891433, i32 noundef %18, ptr noundef %3), !dbg !76
  %20 = icmp ne i32 %19, 1, !dbg !77
  br i1 %20, label %21, label %22, !dbg !78

21:                                               ; preds = %14
  store i32 0, ptr %2, align 4, !dbg !79
  store i32 1, ptr %6, align 4
  br label %25, !dbg !79

22:                                               ; preds = %14
  %23 = load i32, ptr %3, align 4, !dbg !80, !tbaa !34
  %24 = and i32 %23, 1, !dbg !81
  store i32 %24, ptr %2, align 4, !dbg !82
  store i32 1, ptr %6, align 4
  br label %25, !dbg !82

25:                                               ; preds = %22, %21, %13
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !83
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !83
  %26 = load i32, ptr %2, align 4, !dbg !84
  ret i32 %26, !dbg !85
}

declare !dbg !86 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nounwind uwtable
define internal i32 @test_stdarg_va(ptr noundef %0, ...) #0 !dbg !93 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !119
    #dbg_declare(ptr %2, !98, !DIExpression(), !120)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !121
    #dbg_declare(ptr %3, !99, !DIExpression(), !122)
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !123
    #dbg_declare(ptr %4, !114, !DIExpression(), !124)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !125
    #dbg_declare(ptr %5, !116, !DIExpression(), !126)
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !125
    #dbg_declare(ptr %6, !117, !DIExpression(), !127)
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !128
    #dbg_declare(ptr %7, !118, !DIExpression(), !129)
  %8 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !130
  call void @llvm.va_start.p0(ptr %8), !dbg !130
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !131
  %10 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 0, !dbg !131
  %11 = load i32, ptr %10, align 16, !dbg !131
  %12 = icmp ule i32 %11, 40, !dbg !131
  br i1 %12, label %13, label %18, !dbg !131

13:                                               ; preds = %1
  %14 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 3, !dbg !131
  %15 = load ptr, ptr %14, align 16, !dbg !131
  %16 = getelementptr i8, ptr %15, i32 %11, !dbg !131
  %17 = add i32 %11, 8, !dbg !131
  store i32 %17, ptr %10, align 16, !dbg !131
  br label %22, !dbg !131

18:                                               ; preds = %1
  %19 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 2, !dbg !131
  %20 = load ptr, ptr %19, align 8, !dbg !131
  %21 = getelementptr i8, ptr %20, i32 8, !dbg !131
  store ptr %21, ptr %19, align 8, !dbg !131
  br label %22, !dbg !131

22:                                               ; preds = %18, %13
  %23 = phi ptr [ %16, %13 ], [ %20, %18 ], !dbg !131
  %24 = load i32, ptr %23, align 4, !dbg !132, !tbaa !34
  store i32 %24, ptr %5, align 4, !dbg !133, !tbaa !34
  %25 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !134
  %26 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 0, !dbg !134
  %27 = load i32, ptr %26, align 16, !dbg !134
  %28 = icmp ule i32 %27, 40, !dbg !134
  br i1 %28, label %29, label %34, !dbg !134

29:                                               ; preds = %22
  %30 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 3, !dbg !134
  %31 = load ptr, ptr %30, align 16, !dbg !134
  %32 = getelementptr i8, ptr %31, i32 %27, !dbg !134
  %33 = add i32 %27, 8, !dbg !134
  store i32 %33, ptr %26, align 16, !dbg !134
  br label %38, !dbg !134

34:                                               ; preds = %22
  %35 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 2, !dbg !134
  %36 = load ptr, ptr %35, align 8, !dbg !134
  %37 = getelementptr i8, ptr %36, i32 8, !dbg !134
  store ptr %37, ptr %35, align 8, !dbg !134
  br label %38, !dbg !134

38:                                               ; preds = %34, %29
  %39 = phi ptr [ %32, %29 ], [ %36, %34 ], !dbg !134
  %40 = load i64, ptr %39, align 8, !dbg !135, !tbaa !136
  store i64 %40, ptr %4, align 8, !dbg !138, !tbaa !136
  %41 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !139
  %42 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 0, !dbg !139
  %43 = load i32, ptr %42, align 16, !dbg !139
  %44 = icmp ule i32 %43, 40, !dbg !139
  br i1 %44, label %45, label %50, !dbg !139

45:                                               ; preds = %38
  %46 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 3, !dbg !139
  %47 = load ptr, ptr %46, align 16, !dbg !139
  %48 = getelementptr i8, ptr %47, i32 %43, !dbg !139
  %49 = add i32 %43, 8, !dbg !139
  store i32 %49, ptr %42, align 16, !dbg !139
  br label %54, !dbg !139

50:                                               ; preds = %38
  %51 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 2, !dbg !139
  %52 = load ptr, ptr %51, align 8, !dbg !139
  %53 = getelementptr i8, ptr %52, i32 8, !dbg !139
  store ptr %53, ptr %51, align 8, !dbg !139
  br label %54, !dbg !139

54:                                               ; preds = %50, %45
  %55 = phi ptr [ %48, %45 ], [ %52, %50 ], !dbg !139
  %56 = load i32, ptr %55, align 4, !dbg !140, !tbaa !34
  store i32 %56, ptr %6, align 4, !dbg !141, !tbaa !34
  %57 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !142
  %58 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 0, !dbg !142
  %59 = load i32, ptr %58, align 16, !dbg !142
  %60 = icmp ule i32 %59, 40, !dbg !142
  br i1 %60, label %61, label %66, !dbg !142

61:                                               ; preds = %54
  %62 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 3, !dbg !142
  %63 = load ptr, ptr %62, align 16, !dbg !142
  %64 = getelementptr i8, ptr %63, i32 %59, !dbg !142
  %65 = add i32 %59, 8, !dbg !142
  store i32 %65, ptr %58, align 16, !dbg !142
  br label %70, !dbg !142

66:                                               ; preds = %54
  %67 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 2, !dbg !142
  %68 = load ptr, ptr %67, align 8, !dbg !142
  %69 = getelementptr i8, ptr %68, i32 8, !dbg !142
  store ptr %69, ptr %67, align 8, !dbg !142
  br label %70, !dbg !142

70:                                               ; preds = %66, %61
  %71 = phi ptr [ %64, %61 ], [ %68, %66 ], !dbg !142
  %72 = load ptr, ptr %71, align 8, !dbg !143, !tbaa !119
  store ptr %72, ptr %7, align 8, !dbg !144, !tbaa !119
  %73 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !145
  call void @llvm.va_end.p0(ptr %73), !dbg !145
  %74 = load ptr, ptr %2, align 8, !dbg !146, !tbaa !119
  %75 = load ptr, ptr %7, align 8, !dbg !147, !tbaa !119
  %76 = icmp eq ptr %74, %75, !dbg !148
  br i1 %76, label %77, label %86, !dbg !149

77:                                               ; preds = %70
  %78 = load i32, ptr %5, align 4, !dbg !150, !tbaa !34
  %79 = icmp eq i32 %78, 1, !dbg !151
  br i1 %79, label %80, label %86, !dbg !152

80:                                               ; preds = %77
  %81 = load i64, ptr %4, align 8, !dbg !153, !tbaa !136
  %82 = icmp eq i64 %81, 1981891429, !dbg !154
  br i1 %82, label %83, label %86, !dbg !155

83:                                               ; preds = %80
  %84 = load i32, ptr %6, align 4, !dbg !156, !tbaa !34
  %85 = icmp eq i32 %84, 2, !dbg !157
  br label %86

86:                                               ; preds = %83, %80, %77, %70
  %87 = phi i1 [ false, %80 ], [ false, %77 ], [ false, %70 ], [ %85, %83 ], !dbg !158
  %88 = zext i1 %87 to i32, !dbg !159
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !160
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !160
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !160
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !160
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !160
  ret i32 %88, !dbg !161
}

; Function Attrs: nounwind uwtable
define internal i32 @test_stdarg_builtin_va(ptr noundef %0, ...) #0 !dbg !162 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !119
    #dbg_declare(ptr %2, !164, !DIExpression(), !170)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !171
    #dbg_declare(ptr %3, !165, !DIExpression(), !172)
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !173
    #dbg_declare(ptr %4, !166, !DIExpression(), !174)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !175
    #dbg_declare(ptr %5, !167, !DIExpression(), !176)
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !175
    #dbg_declare(ptr %6, !168, !DIExpression(), !177)
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !178
    #dbg_declare(ptr %7, !169, !DIExpression(), !179)
  %8 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !180
  call void @llvm.va_start.p0(ptr %8), !dbg !180
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !181
  %10 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 0, !dbg !181
  %11 = load i32, ptr %10, align 16, !dbg !181
  %12 = icmp ule i32 %11, 40, !dbg !181
  br i1 %12, label %13, label %18, !dbg !181

13:                                               ; preds = %1
  %14 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 3, !dbg !181
  %15 = load ptr, ptr %14, align 16, !dbg !181
  %16 = getelementptr i8, ptr %15, i32 %11, !dbg !181
  %17 = add i32 %11, 8, !dbg !181
  store i32 %17, ptr %10, align 16, !dbg !181
  br label %22, !dbg !181

18:                                               ; preds = %1
  %19 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 2, !dbg !181
  %20 = load ptr, ptr %19, align 8, !dbg !181
  %21 = getelementptr i8, ptr %20, i32 8, !dbg !181
  store ptr %21, ptr %19, align 8, !dbg !181
  br label %22, !dbg !181

22:                                               ; preds = %18, %13
  %23 = phi ptr [ %16, %13 ], [ %20, %18 ], !dbg !181
  %24 = load i32, ptr %23, align 4, !dbg !182, !tbaa !34
  store i32 %24, ptr %5, align 4, !dbg !183, !tbaa !34
  %25 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !184
  %26 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 0, !dbg !184
  %27 = load i32, ptr %26, align 16, !dbg !184
  %28 = icmp ule i32 %27, 40, !dbg !184
  br i1 %28, label %29, label %34, !dbg !184

29:                                               ; preds = %22
  %30 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 3, !dbg !184
  %31 = load ptr, ptr %30, align 16, !dbg !184
  %32 = getelementptr i8, ptr %31, i32 %27, !dbg !184
  %33 = add i32 %27, 8, !dbg !184
  store i32 %33, ptr %26, align 16, !dbg !184
  br label %38, !dbg !184

34:                                               ; preds = %22
  %35 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 2, !dbg !184
  %36 = load ptr, ptr %35, align 8, !dbg !184
  %37 = getelementptr i8, ptr %36, i32 8, !dbg !184
  store ptr %37, ptr %35, align 8, !dbg !184
  br label %38, !dbg !184

38:                                               ; preds = %34, %29
  %39 = phi ptr [ %32, %29 ], [ %36, %34 ], !dbg !184
  %40 = load i64, ptr %39, align 8, !dbg !185, !tbaa !136
  store i64 %40, ptr %4, align 8, !dbg !186, !tbaa !136
  %41 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !187
  %42 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 0, !dbg !187
  %43 = load i32, ptr %42, align 16, !dbg !187
  %44 = icmp ule i32 %43, 40, !dbg !187
  br i1 %44, label %45, label %50, !dbg !187

45:                                               ; preds = %38
  %46 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 3, !dbg !187
  %47 = load ptr, ptr %46, align 16, !dbg !187
  %48 = getelementptr i8, ptr %47, i32 %43, !dbg !187
  %49 = add i32 %43, 8, !dbg !187
  store i32 %49, ptr %42, align 16, !dbg !187
  br label %54, !dbg !187

50:                                               ; preds = %38
  %51 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 2, !dbg !187
  %52 = load ptr, ptr %51, align 8, !dbg !187
  %53 = getelementptr i8, ptr %52, i32 8, !dbg !187
  store ptr %53, ptr %51, align 8, !dbg !187
  br label %54, !dbg !187

54:                                               ; preds = %50, %45
  %55 = phi ptr [ %48, %45 ], [ %52, %50 ], !dbg !187
  %56 = load i32, ptr %55, align 4, !dbg !188, !tbaa !34
  store i32 %56, ptr %6, align 4, !dbg !189, !tbaa !34
  %57 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !190
  %58 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 0, !dbg !190
  %59 = load i32, ptr %58, align 16, !dbg !190
  %60 = icmp ule i32 %59, 40, !dbg !190
  br i1 %60, label %61, label %66, !dbg !190

61:                                               ; preds = %54
  %62 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 3, !dbg !190
  %63 = load ptr, ptr %62, align 16, !dbg !190
  %64 = getelementptr i8, ptr %63, i32 %59, !dbg !190
  %65 = add i32 %59, 8, !dbg !190
  store i32 %65, ptr %58, align 16, !dbg !190
  br label %70, !dbg !190

66:                                               ; preds = %54
  %67 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 2, !dbg !190
  %68 = load ptr, ptr %67, align 8, !dbg !190
  %69 = getelementptr i8, ptr %68, i32 8, !dbg !190
  store ptr %69, ptr %67, align 8, !dbg !190
  br label %70, !dbg !190

70:                                               ; preds = %66, %61
  %71 = phi ptr [ %64, %61 ], [ %68, %66 ], !dbg !190
  %72 = load ptr, ptr %71, align 8, !dbg !191, !tbaa !119
  store ptr %72, ptr %7, align 8, !dbg !192, !tbaa !119
  %73 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !193
  call void @llvm.va_end.p0(ptr %73), !dbg !193
  %74 = load ptr, ptr %2, align 8, !dbg !194, !tbaa !119
  %75 = load ptr, ptr %7, align 8, !dbg !195, !tbaa !119
  %76 = icmp eq ptr %74, %75, !dbg !196
  br i1 %76, label %77, label %86, !dbg !197

77:                                               ; preds = %70
  %78 = load i32, ptr %5, align 4, !dbg !198, !tbaa !34
  %79 = icmp eq i32 %78, 1, !dbg !199
  br i1 %79, label %80, label %86, !dbg !200

80:                                               ; preds = %77
  %81 = load i64, ptr %4, align 8, !dbg !201, !tbaa !136
  %82 = icmp eq i64 %81, 1981891433, !dbg !202
  br i1 %82, label %83, label %86, !dbg !203

83:                                               ; preds = %80
  %84 = load i32, ptr %6, align 4, !dbg !204, !tbaa !34
  %85 = icmp eq i32 %84, 2, !dbg !205
  br label %86

86:                                               ; preds = %83, %80, %77, %70
  %87 = phi i1 [ false, %80 ], [ false, %77 ], [ false, %70 ], [ %85, %83 ], !dbg !206
  %88 = zext i1 %87 to i32, !dbg !207
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !208
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !208
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !208
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !208
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !208
  ret i32 %88, !dbg !209
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nocallback nofree nosync nounwind willreturn }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 56, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/PR640.c", directory: ".", checksumkind: CSK_MD5, checksum: "c669c0b91fe47d7a90c34fcc0538aafa")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 59, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 11)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 53, type: !26, scopeLine: 54, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !31, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{!28, !28, !29}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !30, size: 64)
!30 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!31 = !{!32, !33}
!32 = !DILocalVariable(name: "argc", arg: 1, scope: !25, file: !2, line: 53, type: !28)
!33 = !DILocalVariable(name: "argv", arg: 2, scope: !25, file: !2, line: 53, type: !29)
!34 = !{!22, !22, i64 0}
!35 = !DILocation(line: 53, column: 14, scope: !25)
!36 = !{!37, !37, i64 0}
!37 = !{!"p2 omnipotent char", !38, i64 0}
!38 = !{!"any p2 pointer", !39, i64 0}
!39 = !{!"any pointer", !23, i64 0}
!40 = !DILocation(line: 53, column: 27, scope: !25)
!41 = !DILocation(line: 55, column: 9, scope: !42)
!42 = distinct !DILexicalBlock(scope: !25, file: !2, line: 55, column: 9)
!43 = !DILocation(line: 55, column: 24, scope: !42, atomGroup: 1, atomRank: 2)
!44 = !DILocation(line: 55, column: 24, scope: !42, atomGroup: 1, atomRank: 1)
!45 = !DILocation(line: 56, column: 9, scope: !46)
!46 = distinct !DILexicalBlock(scope: !42, file: !2, line: 55, column: 30)
!47 = !DILocation(line: 57, column: 9, scope: !46, atomGroup: 2, atomRank: 1)
!48 = !DILocation(line: 59, column: 5, scope: !25)
!49 = !DILocation(line: 60, column: 5, scope: !25, atomGroup: 3, atomRank: 1)
!50 = !DILocation(line: 61, column: 1, scope: !25, atomGroup: 4, atomRank: 2)
!51 = !DILocation(line: 61, column: 1, scope: !25, atomGroup: 4, atomRank: 1)
!52 = distinct !DISubprogram(name: "test_stdarg", scope: !2, file: !2, line: 39, type: !53, scopeLine: 40, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !55, keyInstructions: true)
!53 = !DISubroutineType(types: !54)
!54 = !{!28, !28}
!55 = !{!56, !57, !58}
!56 = !DILocalVariable(name: "r", arg: 1, scope: !52, file: !2, line: 39, type: !28)
!57 = !DILocalVariable(name: "c1", scope: !52, file: !2, line: 41, type: !4)
!58 = !DILocalVariable(name: "c2", scope: !52, file: !2, line: 41, type: !4)
!59 = !DILocation(line: 39, column: 28, scope: !52)
!60 = !DILocation(line: 41, column: 5, scope: !52)
!61 = !DILocation(line: 41, column: 10, scope: !52)
!62 = !DILocation(line: 41, column: 10, scope: !52, atomGroup: 1, atomRank: 1)
!63 = !{!23, !23, i64 0}
!64 = !DILocation(line: 41, column: 18, scope: !52)
!65 = !DILocation(line: 41, column: 18, scope: !52, atomGroup: 2, atomRank: 1)
!66 = !DILocation(line: 42, column: 28, scope: !67)
!67 = distinct !DILexicalBlock(scope: !52, file: !2, line: 42, column: 9)
!68 = !DILocation(line: 42, column: 46, scope: !67)
!69 = !DILocation(line: 42, column: 9, scope: !67)
!70 = !DILocation(line: 42, column: 54, scope: !67, atomGroup: 3, atomRank: 2)
!71 = !DILocation(line: 42, column: 54, scope: !67, atomGroup: 3, atomRank: 1)
!72 = !DILocation(line: 43, column: 9, scope: !67, atomGroup: 4, atomRank: 1)
!73 = !DILocation(line: 46, column: 36, scope: !74)
!74 = distinct !DILexicalBlock(scope: !52, file: !2, line: 46, column: 9)
!75 = !DILocation(line: 46, column: 54, scope: !74)
!76 = !DILocation(line: 46, column: 9, scope: !74)
!77 = !DILocation(line: 46, column: 62, scope: !74, atomGroup: 5, atomRank: 2)
!78 = !DILocation(line: 46, column: 62, scope: !74, atomGroup: 5, atomRank: 1)
!79 = !DILocation(line: 47, column: 9, scope: !74, atomGroup: 6, atomRank: 1)
!80 = !DILocation(line: 49, column: 12, scope: !52)
!81 = !DILocation(line: 49, column: 14, scope: !52, atomGroup: 7, atomRank: 2)
!82 = !DILocation(line: 49, column: 5, scope: !52, atomGroup: 7, atomRank: 1)
!83 = !DILocation(line: 50, column: 1, scope: !52)
!84 = !DILocation(line: 50, column: 1, scope: !52, atomGroup: 8, atomRank: 2)
!85 = !DILocation(line: 50, column: 1, scope: !52, atomGroup: 8, atomRank: 1)
!86 = !DISubprogram(name: "printf", scope: !87, file: !87, line: 370, type: !88, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!87 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!88 = !DISubroutineType(types: !89)
!89 = !{!28, !90, null}
!90 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !91)
!91 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !92, size: 64)
!92 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!93 = distinct !DISubprogram(name: "test_stdarg_va", scope: !2, file: !2, line: 4, type: !94, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !97, keyInstructions: true)
!94 = !DISubroutineType(types: !95)
!95 = !{!28, !96, null}
!96 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!97 = !{!98, !99, !114, !116, !117, !118}
!98 = !DILocalVariable(name: "p1", arg: 1, scope: !93, file: !2, line: 4, type: !96)
!99 = !DILocalVariable(name: "ap", scope: !93, file: !2, line: 6, type: !100)
!100 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !87, line: 57, baseType: !101)
!101 = !DIDerivedType(tag: DW_TAG_typedef, name: "__gnuc_va_list", file: !102, line: 12, baseType: !103)
!102 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg___gnuc_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "edb3f2eab991638e4dc94f6e55e3530f")
!103 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !2, baseType: !104)
!104 = !DICompositeType(tag: DW_TAG_array_type, baseType: !105, size: 192, elements: !112)
!105 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !106)
!106 = !{!107, !109, !110, !111}
!107 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !105, file: !2, line: 6, baseType: !108, size: 32)
!108 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!109 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !105, file: !2, line: 6, baseType: !108, size: 32, offset: 32)
!110 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !105, file: !2, line: 6, baseType: !96, size: 64, offset: 64)
!111 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !105, file: !2, line: 6, baseType: !96, size: 64, offset: 128)
!112 = !{!113}
!113 = !DISubrange(count: 1)
!114 = !DILocalVariable(name: "l", scope: !93, file: !2, line: 7, type: !115)
!115 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!116 = !DILocalVariable(name: "i1", scope: !93, file: !2, line: 8, type: !28)
!117 = !DILocalVariable(name: "i2", scope: !93, file: !2, line: 8, type: !28)
!118 = !DILocalVariable(name: "p2", scope: !93, file: !2, line: 9, type: !96)
!119 = !{!39, !39, i64 0}
!120 = !DILocation(line: 4, column: 33, scope: !93)
!121 = !DILocation(line: 6, column: 5, scope: !93)
!122 = !DILocation(line: 6, column: 13, scope: !93)
!123 = !DILocation(line: 7, column: 5, scope: !93)
!124 = !DILocation(line: 7, column: 19, scope: !93)
!125 = !DILocation(line: 8, column: 5, scope: !93)
!126 = !DILocation(line: 8, column: 9, scope: !93)
!127 = !DILocation(line: 8, column: 13, scope: !93)
!128 = !DILocation(line: 9, column: 5, scope: !93)
!129 = !DILocation(line: 9, column: 11, scope: !93)
!130 = !DILocation(line: 10, column: 5, scope: !93)
!131 = !DILocation(line: 11, column: 10, scope: !93)
!132 = !DILocation(line: 11, column: 10, scope: !93, atomGroup: 1, atomRank: 2)
!133 = !DILocation(line: 11, column: 8, scope: !93, atomGroup: 1, atomRank: 1)
!134 = !DILocation(line: 12, column: 9, scope: !93)
!135 = !DILocation(line: 12, column: 9, scope: !93, atomGroup: 2, atomRank: 2)
!136 = !{!137, !137, i64 0}
!137 = !{!"long", !23, i64 0}
!138 = !DILocation(line: 12, column: 7, scope: !93, atomGroup: 2, atomRank: 1)
!139 = !DILocation(line: 13, column: 10, scope: !93)
!140 = !DILocation(line: 13, column: 10, scope: !93, atomGroup: 3, atomRank: 2)
!141 = !DILocation(line: 13, column: 8, scope: !93, atomGroup: 3, atomRank: 1)
!142 = !DILocation(line: 14, column: 10, scope: !93)
!143 = !DILocation(line: 14, column: 10, scope: !93, atomGroup: 4, atomRank: 2)
!144 = !DILocation(line: 14, column: 8, scope: !93, atomGroup: 4, atomRank: 1)
!145 = !DILocation(line: 15, column: 5, scope: !93)
!146 = !DILocation(line: 16, column: 12, scope: !93)
!147 = !DILocation(line: 16, column: 18, scope: !93)
!148 = !DILocation(line: 16, column: 15, scope: !93, atomGroup: 6, atomRank: 2)
!149 = !DILocation(line: 16, column: 21, scope: !93, atomGroup: 6, atomRank: 1)
!150 = !DILocation(line: 16, column: 24, scope: !93)
!151 = !DILocation(line: 16, column: 27, scope: !93, atomGroup: 7, atomRank: 2)
!152 = !DILocation(line: 16, column: 32, scope: !93, atomGroup: 7, atomRank: 1)
!153 = !DILocation(line: 16, column: 35, scope: !93)
!154 = !DILocation(line: 16, column: 37, scope: !93, atomGroup: 8, atomRank: 2)
!155 = !DILocation(line: 16, column: 53, scope: !93, atomGroup: 8, atomRank: 1)
!156 = !DILocation(line: 16, column: 56, scope: !93)
!157 = !DILocation(line: 16, column: 59, scope: !93)
!158 = !DILocation(line: 0, scope: !93)
!159 = !DILocation(line: 16, column: 53, scope: !93, atomGroup: 9, atomRank: 2)
!160 = !DILocation(line: 17, column: 1, scope: !93)
!161 = !DILocation(line: 16, column: 5, scope: !93, atomGroup: 9, atomRank: 1)
!162 = distinct !DISubprogram(name: "test_stdarg_builtin_va", scope: !2, file: !2, line: 22, type: !94, scopeLine: 23, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !163, keyInstructions: true)
!163 = !{!164, !165, !166, !167, !168, !169}
!164 = !DILocalVariable(name: "p1", arg: 1, scope: !162, file: !2, line: 22, type: !96)
!165 = !DILocalVariable(name: "ap", scope: !162, file: !2, line: 24, type: !103)
!166 = !DILocalVariable(name: "l", scope: !162, file: !2, line: 25, type: !115)
!167 = !DILocalVariable(name: "i1", scope: !162, file: !2, line: 26, type: !28)
!168 = !DILocalVariable(name: "i2", scope: !162, file: !2, line: 26, type: !28)
!169 = !DILocalVariable(name: "p2", scope: !162, file: !2, line: 27, type: !96)
!170 = !DILocation(line: 22, column: 41, scope: !162)
!171 = !DILocation(line: 24, column: 5, scope: !162)
!172 = !DILocation(line: 24, column: 23, scope: !162)
!173 = !DILocation(line: 25, column: 5, scope: !162)
!174 = !DILocation(line: 25, column: 19, scope: !162)
!175 = !DILocation(line: 26, column: 5, scope: !162)
!176 = !DILocation(line: 26, column: 9, scope: !162)
!177 = !DILocation(line: 26, column: 13, scope: !162)
!178 = !DILocation(line: 27, column: 5, scope: !162)
!179 = !DILocation(line: 27, column: 11, scope: !162)
!180 = !DILocation(line: 28, column: 5, scope: !162)
!181 = !DILocation(line: 29, column: 10, scope: !162)
!182 = !DILocation(line: 29, column: 10, scope: !162, atomGroup: 1, atomRank: 2)
!183 = !DILocation(line: 29, column: 8, scope: !162, atomGroup: 1, atomRank: 1)
!184 = !DILocation(line: 30, column: 9, scope: !162)
!185 = !DILocation(line: 30, column: 9, scope: !162, atomGroup: 2, atomRank: 2)
!186 = !DILocation(line: 30, column: 7, scope: !162, atomGroup: 2, atomRank: 1)
!187 = !DILocation(line: 31, column: 10, scope: !162)
!188 = !DILocation(line: 31, column: 10, scope: !162, atomGroup: 3, atomRank: 2)
!189 = !DILocation(line: 31, column: 8, scope: !162, atomGroup: 3, atomRank: 1)
!190 = !DILocation(line: 32, column: 10, scope: !162)
!191 = !DILocation(line: 32, column: 10, scope: !162, atomGroup: 4, atomRank: 2)
!192 = !DILocation(line: 32, column: 8, scope: !162, atomGroup: 4, atomRank: 1)
!193 = !DILocation(line: 33, column: 5, scope: !162)
!194 = !DILocation(line: 34, column: 12, scope: !162)
!195 = !DILocation(line: 34, column: 18, scope: !162)
!196 = !DILocation(line: 34, column: 15, scope: !162, atomGroup: 6, atomRank: 2)
!197 = !DILocation(line: 34, column: 21, scope: !162, atomGroup: 6, atomRank: 1)
!198 = !DILocation(line: 34, column: 24, scope: !162)
!199 = !DILocation(line: 34, column: 27, scope: !162, atomGroup: 7, atomRank: 2)
!200 = !DILocation(line: 34, column: 32, scope: !162, atomGroup: 7, atomRank: 1)
!201 = !DILocation(line: 34, column: 35, scope: !162)
!202 = !DILocation(line: 34, column: 37, scope: !162, atomGroup: 8, atomRank: 2)
!203 = !DILocation(line: 34, column: 53, scope: !162, atomGroup: 8, atomRank: 1)
!204 = !DILocation(line: 34, column: 56, scope: !162)
!205 = !DILocation(line: 34, column: 59, scope: !162)
!206 = !DILocation(line: 0, scope: !162)
!207 = !DILocation(line: 34, column: 53, scope: !162, atomGroup: 9, atomRank: 2)
!208 = !DILocation(line: 35, column: 1, scope: !162)
!209 = !DILocation(line: 34, column: 5, scope: !162, atomGroup: 9, atomRank: 1)
