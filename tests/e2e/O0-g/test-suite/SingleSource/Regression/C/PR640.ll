; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/PR640.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/PR640.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/PR640.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

@.str = private unnamed_addr constant [7 x i8] c"ERROR\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"All done.\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !21 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !28, !DIExpression(), !29)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !30, !DIExpression(), !31)
  %6 = call i32 @test_stdarg(i32 noundef 1), !dbg !32
  %7 = icmp ne i32 %6, 1, !dbg !34
  br i1 %7, label %8, label %10, !dbg !34

8:                                                ; preds = %2
  %9 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !35
  store i32 1, ptr %3, align 4, !dbg !37
  br label %12, !dbg !37

10:                                               ; preds = %2
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str.1), !dbg !38
  store i32 0, ptr %3, align 4, !dbg !39
  br label %12, !dbg !39

12:                                               ; preds = %10, %8
  %13 = load i32, ptr %3, align 4, !dbg !40
  ret i32 %13, !dbg !40
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @test_stdarg(i32 noundef %0) #0 !dbg !41 {
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i8, align 1
  %5 = alloca i8, align 1
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !44, !DIExpression(), !45)
    #dbg_declare(ptr %4, !46, !DIExpression(), !47)
  store i8 1, ptr %4, align 1, !dbg !47
    #dbg_declare(ptr %5, !48, !DIExpression(), !49)
  store i8 2, ptr %5, align 1, !dbg !49
  %6 = load i8, ptr %4, align 1, !dbg !50
  %7 = sext i8 %6 to i32, !dbg !50
  %8 = load i8, ptr %5, align 1, !dbg !52
  %9 = sext i8 %8 to i32, !dbg !52
  %10 = call i32 (ptr, ...) @test_stdarg_va(ptr noundef %3, i32 noundef %7, i64 noundef 1981891429, i32 noundef %9, ptr noundef %3), !dbg !53
  %11 = icmp ne i32 %10, 1, !dbg !54
  br i1 %11, label %12, label %13, !dbg !54

12:                                               ; preds = %1
  store i32 0, ptr %2, align 4, !dbg !55
  br label %24, !dbg !55

13:                                               ; preds = %1
  %14 = load i8, ptr %4, align 1, !dbg !56
  %15 = sext i8 %14 to i32, !dbg !56
  %16 = load i8, ptr %5, align 1, !dbg !58
  %17 = sext i8 %16 to i32, !dbg !58
  %18 = call i32 (ptr, ...) @test_stdarg_builtin_va(ptr noundef %3, i32 noundef %15, i64 noundef 1981891433, i32 noundef %17, ptr noundef %3), !dbg !59
  %19 = icmp ne i32 %18, 1, !dbg !60
  br i1 %19, label %20, label %21, !dbg !60

20:                                               ; preds = %13
  store i32 0, ptr %2, align 4, !dbg !61
  br label %24, !dbg !61

21:                                               ; preds = %13
  %22 = load i32, ptr %3, align 4, !dbg !62
  %23 = and i32 %22, 1, !dbg !63
  store i32 %23, ptr %2, align 4, !dbg !64
  br label %24, !dbg !64

24:                                               ; preds = %21, %20, %12
  %25 = load i32, ptr %2, align 4, !dbg !65
  ret i32 %25, !dbg !65
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @test_stdarg_va(ptr noundef %0, ...) #0 !dbg !66 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !70, !DIExpression(), !71)
    #dbg_declare(ptr %3, !72, !DIExpression(), !88)
    #dbg_declare(ptr %4, !89, !DIExpression(), !91)
    #dbg_declare(ptr %5, !92, !DIExpression(), !93)
    #dbg_declare(ptr %6, !94, !DIExpression(), !95)
    #dbg_declare(ptr %7, !96, !DIExpression(), !97)
  %8 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !98
  call void @llvm.va_start.p0(ptr %8), !dbg !98
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !99
  %10 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 0, !dbg !99
  %11 = load i32, ptr %10, align 16, !dbg !99
  %12 = icmp ule i32 %11, 40, !dbg !99
  br i1 %12, label %13, label %18, !dbg !99

13:                                               ; preds = %1
  %14 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 3, !dbg !99
  %15 = load ptr, ptr %14, align 16, !dbg !99
  %16 = getelementptr i8, ptr %15, i32 %11, !dbg !99
  %17 = add i32 %11, 8, !dbg !99
  store i32 %17, ptr %10, align 16, !dbg !99
  br label %22, !dbg !99

18:                                               ; preds = %1
  %19 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 2, !dbg !99
  %20 = load ptr, ptr %19, align 8, !dbg !99
  %21 = getelementptr i8, ptr %20, i32 8, !dbg !99
  store ptr %21, ptr %19, align 8, !dbg !99
  br label %22, !dbg !99

22:                                               ; preds = %18, %13
  %23 = phi ptr [ %16, %13 ], [ %20, %18 ], !dbg !99
  %24 = load i32, ptr %23, align 4, !dbg !99
  store i32 %24, ptr %5, align 4, !dbg !100
  %25 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !101
  %26 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 0, !dbg !101
  %27 = load i32, ptr %26, align 16, !dbg !101
  %28 = icmp ule i32 %27, 40, !dbg !101
  br i1 %28, label %29, label %34, !dbg !101

29:                                               ; preds = %22
  %30 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 3, !dbg !101
  %31 = load ptr, ptr %30, align 16, !dbg !101
  %32 = getelementptr i8, ptr %31, i32 %27, !dbg !101
  %33 = add i32 %27, 8, !dbg !101
  store i32 %33, ptr %26, align 16, !dbg !101
  br label %38, !dbg !101

34:                                               ; preds = %22
  %35 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 2, !dbg !101
  %36 = load ptr, ptr %35, align 8, !dbg !101
  %37 = getelementptr i8, ptr %36, i32 8, !dbg !101
  store ptr %37, ptr %35, align 8, !dbg !101
  br label %38, !dbg !101

38:                                               ; preds = %34, %29
  %39 = phi ptr [ %32, %29 ], [ %36, %34 ], !dbg !101
  %40 = load i64, ptr %39, align 8, !dbg !101
  store i64 %40, ptr %4, align 8, !dbg !102
  %41 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !103
  %42 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 0, !dbg !103
  %43 = load i32, ptr %42, align 16, !dbg !103
  %44 = icmp ule i32 %43, 40, !dbg !103
  br i1 %44, label %45, label %50, !dbg !103

45:                                               ; preds = %38
  %46 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 3, !dbg !103
  %47 = load ptr, ptr %46, align 16, !dbg !103
  %48 = getelementptr i8, ptr %47, i32 %43, !dbg !103
  %49 = add i32 %43, 8, !dbg !103
  store i32 %49, ptr %42, align 16, !dbg !103
  br label %54, !dbg !103

50:                                               ; preds = %38
  %51 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 2, !dbg !103
  %52 = load ptr, ptr %51, align 8, !dbg !103
  %53 = getelementptr i8, ptr %52, i32 8, !dbg !103
  store ptr %53, ptr %51, align 8, !dbg !103
  br label %54, !dbg !103

54:                                               ; preds = %50, %45
  %55 = phi ptr [ %48, %45 ], [ %52, %50 ], !dbg !103
  %56 = load i32, ptr %55, align 4, !dbg !103
  store i32 %56, ptr %6, align 4, !dbg !104
  %57 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !105
  %58 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 0, !dbg !105
  %59 = load i32, ptr %58, align 16, !dbg !105
  %60 = icmp ule i32 %59, 40, !dbg !105
  br i1 %60, label %61, label %66, !dbg !105

61:                                               ; preds = %54
  %62 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 3, !dbg !105
  %63 = load ptr, ptr %62, align 16, !dbg !105
  %64 = getelementptr i8, ptr %63, i32 %59, !dbg !105
  %65 = add i32 %59, 8, !dbg !105
  store i32 %65, ptr %58, align 16, !dbg !105
  br label %70, !dbg !105

66:                                               ; preds = %54
  %67 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %57, i32 0, i32 2, !dbg !105
  %68 = load ptr, ptr %67, align 8, !dbg !105
  %69 = getelementptr i8, ptr %68, i32 8, !dbg !105
  store ptr %69, ptr %67, align 8, !dbg !105
  br label %70, !dbg !105

70:                                               ; preds = %66, %61
  %71 = phi ptr [ %64, %61 ], [ %68, %66 ], !dbg !105
  %72 = load ptr, ptr %71, align 8, !dbg !105
  store ptr %72, ptr %7, align 8, !dbg !106
  %73 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !107
  call void @llvm.va_end.p0(ptr %73), !dbg !107
  %74 = load ptr, ptr %2, align 8, !dbg !108
  %75 = load ptr, ptr %7, align 8, !dbg !109
  %76 = icmp eq ptr %74, %75, !dbg !110
  br i1 %76, label %77, label %86, !dbg !111

77:                                               ; preds = %70
  %78 = load i32, ptr %5, align 4, !dbg !112
  %79 = icmp eq i32 %78, 1, !dbg !113
  br i1 %79, label %80, label %86, !dbg !114

80:                                               ; preds = %77
  %81 = load i64, ptr %4, align 8, !dbg !115
  %82 = icmp eq i64 %81, 1981891429, !dbg !116
  br i1 %82, label %83, label %86, !dbg !117

83:                                               ; preds = %80
  %84 = load i32, ptr %6, align 4, !dbg !118
  %85 = icmp eq i32 %84, 2, !dbg !119
  br label %86

86:                                               ; preds = %83, %80, %77, %70
  %87 = phi i1 [ false, %80 ], [ false, %77 ], [ false, %70 ], [ %85, %83 ], !dbg !120
  %88 = zext i1 %87 to i32, !dbg !117
  ret i32 %88, !dbg !121
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @test_stdarg_builtin_va(ptr noundef %0, ...) #0 !dbg !122 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !123, !DIExpression(), !124)
    #dbg_declare(ptr %3, !125, !DIExpression(), !126)
    #dbg_declare(ptr %4, !127, !DIExpression(), !128)
    #dbg_declare(ptr %5, !129, !DIExpression(), !130)
    #dbg_declare(ptr %6, !131, !DIExpression(), !132)
    #dbg_declare(ptr %7, !133, !DIExpression(), !134)
  %8 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !135
  call void @llvm.va_start.p0(ptr %8), !dbg !135
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !136
  %10 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 0, !dbg !136
  %11 = load i32, ptr %10, align 16, !dbg !136
  %12 = icmp ule i32 %11, 40, !dbg !136
  br i1 %12, label %13, label %18, !dbg !136

13:                                               ; preds = %1
  %14 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 3, !dbg !136
  %15 = load ptr, ptr %14, align 16, !dbg !136
  %16 = getelementptr i8, ptr %15, i32 %11, !dbg !136
  %17 = add i32 %11, 8, !dbg !136
  store i32 %17, ptr %10, align 16, !dbg !136
  br label %22, !dbg !136

18:                                               ; preds = %1
  %19 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %9, i32 0, i32 2, !dbg !136
  %20 = load ptr, ptr %19, align 8, !dbg !136
  %21 = getelementptr i8, ptr %20, i32 8, !dbg !136
  store ptr %21, ptr %19, align 8, !dbg !136
  br label %22, !dbg !136

22:                                               ; preds = %18, %13
  %23 = phi ptr [ %16, %13 ], [ %20, %18 ], !dbg !136
  %24 = load i32, ptr %23, align 4, !dbg !136
  store i32 %24, ptr %5, align 4, !dbg !137
  %25 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !138
  %26 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 0, !dbg !138
  %27 = load i32, ptr %26, align 16, !dbg !138
  %28 = icmp ule i32 %27, 40, !dbg !138
  br i1 %28, label %29, label %34, !dbg !138

29:                                               ; preds = %22
  %30 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 3, !dbg !138
  %31 = load ptr, ptr %30, align 16, !dbg !138
  %32 = getelementptr i8, ptr %31, i32 %27, !dbg !138
  %33 = add i32 %27, 8, !dbg !138
  store i32 %33, ptr %26, align 16, !dbg !138
  br label %38, !dbg !138

34:                                               ; preds = %22
  %35 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %25, i32 0, i32 2, !dbg !138
  %36 = load ptr, ptr %35, align 8, !dbg !138
  %37 = getelementptr i8, ptr %36, i32 8, !dbg !138
  store ptr %37, ptr %35, align 8, !dbg !138
  br label %38, !dbg !138

38:                                               ; preds = %34, %29
  %39 = phi ptr [ %32, %29 ], [ %36, %34 ], !dbg !138
  %40 = load i64, ptr %39, align 8, !dbg !138
  store i64 %40, ptr %4, align 8, !dbg !139
  %41 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !140
  %42 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 0, !dbg !140
  %43 = load i32, ptr %42, align 16, !dbg !140
  %44 = icmp ule i32 %43, 40, !dbg !140
  br i1 %44, label %45, label %50, !dbg !140

45:                                               ; preds = %38
  %46 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 3, !dbg !140
  %47 = load ptr, ptr %46, align 16, !dbg !140
  %48 = getelementptr i8, ptr %47, i32 %43, !dbg !140
  %49 = add i32 %43, 8, !dbg !140
  store i32 %49, ptr %42, align 16, !dbg !140
  br label %54, !dbg !140

50:                                               ; preds = %38
  %51 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 2, !dbg !140
  %52 = load ptr, ptr %51, align 8, !dbg !140
  %53 = getelementptr i8, ptr %52, i32 8, !dbg !140
  store ptr %53, ptr %51, align 8, !dbg !140
  br label %54, !dbg !140

54:                                               ; preds = %50, %45
  %55 = phi ptr [ %48, %45 ], [ %52, %50 ], !dbg !140
  %56 = load i32, ptr %55, align 4, !dbg !140
  store i32 %56, ptr %6, align 4, !dbg !141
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
  %72 = load ptr, ptr %71, align 8, !dbg !142
  store ptr %72, ptr %7, align 8, !dbg !143
  %73 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !144
  call void @llvm.va_end.p0(ptr %73), !dbg !144
  %74 = load ptr, ptr %2, align 8, !dbg !145
  %75 = load ptr, ptr %7, align 8, !dbg !146
  %76 = icmp eq ptr %74, %75, !dbg !147
  br i1 %76, label %77, label %86, !dbg !148

77:                                               ; preds = %70
  %78 = load i32, ptr %5, align 4, !dbg !149
  %79 = icmp eq i32 %78, 1, !dbg !150
  br i1 %79, label %80, label %86, !dbg !151

80:                                               ; preds = %77
  %81 = load i64, ptr %4, align 8, !dbg !152
  %82 = icmp eq i64 %81, 1981891433, !dbg !153
  br i1 %82, label %83, label %86, !dbg !154

83:                                               ; preds = %80
  %84 = load i32, ptr %6, align 4, !dbg !155
  %85 = icmp eq i32 %84, 2, !dbg !156
  br label %86

86:                                               ; preds = %83, %80, %77, %70
  %87 = phi i1 [ false, %80 ], [ false, %77 ], [ false, %70 ], [ %85, %83 ], !dbg !157
  %88 = zext i1 %87 to i32, !dbg !154
  ret i32 %88, !dbg !158
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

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
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 53, type: !22, scopeLine: 54, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !27)
!22 = !DISubroutineType(types: !23)
!23 = !{!24, !24, !25}
!24 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !26, size: 64)
!26 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!27 = !{}
!28 = !DILocalVariable(name: "argc", arg: 1, scope: !21, file: !2, line: 53, type: !24)
!29 = !DILocation(line: 53, column: 14, scope: !21)
!30 = !DILocalVariable(name: "argv", arg: 2, scope: !21, file: !2, line: 53, type: !25)
!31 = !DILocation(line: 53, column: 27, scope: !21)
!32 = !DILocation(line: 55, column: 9, scope: !33)
!33 = distinct !DILexicalBlock(scope: !21, file: !2, line: 55, column: 9)
!34 = !DILocation(line: 55, column: 24, scope: !33)
!35 = !DILocation(line: 56, column: 9, scope: !36)
!36 = distinct !DILexicalBlock(scope: !33, file: !2, line: 55, column: 30)
!37 = !DILocation(line: 57, column: 9, scope: !36)
!38 = !DILocation(line: 59, column: 5, scope: !21)
!39 = !DILocation(line: 60, column: 5, scope: !21)
!40 = !DILocation(line: 61, column: 1, scope: !21)
!41 = distinct !DISubprogram(name: "test_stdarg", scope: !2, file: !2, line: 39, type: !42, scopeLine: 40, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !27)
!42 = !DISubroutineType(types: !43)
!43 = !{!24, !24}
!44 = !DILocalVariable(name: "r", arg: 1, scope: !41, file: !2, line: 39, type: !24)
!45 = !DILocation(line: 39, column: 28, scope: !41)
!46 = !DILocalVariable(name: "c1", scope: !41, file: !2, line: 41, type: !4)
!47 = !DILocation(line: 41, column: 10, scope: !41)
!48 = !DILocalVariable(name: "c2", scope: !41, file: !2, line: 41, type: !4)
!49 = !DILocation(line: 41, column: 18, scope: !41)
!50 = !DILocation(line: 42, column: 28, scope: !51)
!51 = distinct !DILexicalBlock(scope: !41, file: !2, line: 42, column: 9)
!52 = !DILocation(line: 42, column: 46, scope: !51)
!53 = !DILocation(line: 42, column: 9, scope: !51)
!54 = !DILocation(line: 42, column: 54, scope: !51)
!55 = !DILocation(line: 43, column: 9, scope: !51)
!56 = !DILocation(line: 46, column: 36, scope: !57)
!57 = distinct !DILexicalBlock(scope: !41, file: !2, line: 46, column: 9)
!58 = !DILocation(line: 46, column: 54, scope: !57)
!59 = !DILocation(line: 46, column: 9, scope: !57)
!60 = !DILocation(line: 46, column: 62, scope: !57)
!61 = !DILocation(line: 47, column: 9, scope: !57)
!62 = !DILocation(line: 49, column: 12, scope: !41)
!63 = !DILocation(line: 49, column: 14, scope: !41)
!64 = !DILocation(line: 49, column: 5, scope: !41)
!65 = !DILocation(line: 50, column: 1, scope: !41)
!66 = distinct !DISubprogram(name: "test_stdarg_va", scope: !2, file: !2, line: 4, type: !67, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !27)
!67 = !DISubroutineType(types: !68)
!68 = !{!24, !69, null}
!69 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!70 = !DILocalVariable(name: "p1", arg: 1, scope: !66, file: !2, line: 4, type: !69)
!71 = !DILocation(line: 4, column: 33, scope: !66)
!72 = !DILocalVariable(name: "ap", scope: !66, file: !2, line: 6, type: !73)
!73 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !74, line: 57, baseType: !75)
!74 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!75 = !DIDerivedType(tag: DW_TAG_typedef, name: "__gnuc_va_list", file: !76, line: 12, baseType: !77)
!76 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg___gnuc_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "edb3f2eab991638e4dc94f6e55e3530f")
!77 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !2, baseType: !78)
!78 = !DICompositeType(tag: DW_TAG_array_type, baseType: !79, size: 192, elements: !86)
!79 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !80)
!80 = !{!81, !83, !84, !85}
!81 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !79, file: !2, line: 6, baseType: !82, size: 32)
!82 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!83 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !79, file: !2, line: 6, baseType: !82, size: 32, offset: 32)
!84 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !79, file: !2, line: 6, baseType: !69, size: 64, offset: 64)
!85 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !79, file: !2, line: 6, baseType: !69, size: 64, offset: 128)
!86 = !{!87}
!87 = !DISubrange(count: 1)
!88 = !DILocation(line: 6, column: 13, scope: !66)
!89 = !DILocalVariable(name: "l", scope: !66, file: !2, line: 7, type: !90)
!90 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!91 = !DILocation(line: 7, column: 19, scope: !66)
!92 = !DILocalVariable(name: "i1", scope: !66, file: !2, line: 8, type: !24)
!93 = !DILocation(line: 8, column: 9, scope: !66)
!94 = !DILocalVariable(name: "i2", scope: !66, file: !2, line: 8, type: !24)
!95 = !DILocation(line: 8, column: 13, scope: !66)
!96 = !DILocalVariable(name: "p2", scope: !66, file: !2, line: 9, type: !69)
!97 = !DILocation(line: 9, column: 11, scope: !66)
!98 = !DILocation(line: 10, column: 5, scope: !66)
!99 = !DILocation(line: 11, column: 10, scope: !66)
!100 = !DILocation(line: 11, column: 8, scope: !66)
!101 = !DILocation(line: 12, column: 9, scope: !66)
!102 = !DILocation(line: 12, column: 7, scope: !66)
!103 = !DILocation(line: 13, column: 10, scope: !66)
!104 = !DILocation(line: 13, column: 8, scope: !66)
!105 = !DILocation(line: 14, column: 10, scope: !66)
!106 = !DILocation(line: 14, column: 8, scope: !66)
!107 = !DILocation(line: 15, column: 5, scope: !66)
!108 = !DILocation(line: 16, column: 12, scope: !66)
!109 = !DILocation(line: 16, column: 18, scope: !66)
!110 = !DILocation(line: 16, column: 15, scope: !66)
!111 = !DILocation(line: 16, column: 21, scope: !66)
!112 = !DILocation(line: 16, column: 24, scope: !66)
!113 = !DILocation(line: 16, column: 27, scope: !66)
!114 = !DILocation(line: 16, column: 32, scope: !66)
!115 = !DILocation(line: 16, column: 35, scope: !66)
!116 = !DILocation(line: 16, column: 37, scope: !66)
!117 = !DILocation(line: 16, column: 53, scope: !66)
!118 = !DILocation(line: 16, column: 56, scope: !66)
!119 = !DILocation(line: 16, column: 59, scope: !66)
!120 = !DILocation(line: 0, scope: !66)
!121 = !DILocation(line: 16, column: 5, scope: !66)
!122 = distinct !DISubprogram(name: "test_stdarg_builtin_va", scope: !2, file: !2, line: 22, type: !67, scopeLine: 23, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !27)
!123 = !DILocalVariable(name: "p1", arg: 1, scope: !122, file: !2, line: 22, type: !69)
!124 = !DILocation(line: 22, column: 41, scope: !122)
!125 = !DILocalVariable(name: "ap", scope: !122, file: !2, line: 24, type: !77)
!126 = !DILocation(line: 24, column: 23, scope: !122)
!127 = !DILocalVariable(name: "l", scope: !122, file: !2, line: 25, type: !90)
!128 = !DILocation(line: 25, column: 19, scope: !122)
!129 = !DILocalVariable(name: "i1", scope: !122, file: !2, line: 26, type: !24)
!130 = !DILocation(line: 26, column: 9, scope: !122)
!131 = !DILocalVariable(name: "i2", scope: !122, file: !2, line: 26, type: !24)
!132 = !DILocation(line: 26, column: 13, scope: !122)
!133 = !DILocalVariable(name: "p2", scope: !122, file: !2, line: 27, type: !69)
!134 = !DILocation(line: 27, column: 11, scope: !122)
!135 = !DILocation(line: 28, column: 5, scope: !122)
!136 = !DILocation(line: 29, column: 10, scope: !122)
!137 = !DILocation(line: 29, column: 8, scope: !122)
!138 = !DILocation(line: 30, column: 9, scope: !122)
!139 = !DILocation(line: 30, column: 7, scope: !122)
!140 = !DILocation(line: 31, column: 10, scope: !122)
!141 = !DILocation(line: 31, column: 8, scope: !122)
!142 = !DILocation(line: 32, column: 10, scope: !122)
!143 = !DILocation(line: 32, column: 8, scope: !122)
!144 = !DILocation(line: 33, column: 5, scope: !122)
!145 = !DILocation(line: 34, column: 12, scope: !122)
!146 = !DILocation(line: 34, column: 18, scope: !122)
!147 = !DILocation(line: 34, column: 15, scope: !122)
!148 = !DILocation(line: 34, column: 21, scope: !122)
!149 = !DILocation(line: 34, column: 24, scope: !122)
!150 = !DILocation(line: 34, column: 27, scope: !122)
!151 = !DILocation(line: 34, column: 32, scope: !122)
!152 = !DILocation(line: 34, column: 35, scope: !122)
!153 = !DILocation(line: 34, column: 37, scope: !122)
!154 = !DILocation(line: 34, column: 53, scope: !122)
!155 = !DILocation(line: 34, column: 56, scope: !122)
!156 = !DILocation(line: 34, column: 59, scope: !122)
!157 = !DILocation(line: 0, scope: !122)
!158 = !DILocation(line: 34, column: 5, scope: !122)
