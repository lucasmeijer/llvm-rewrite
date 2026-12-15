; @source: tests/function/src/abi/varargs_int.c
; @llc: -O0
; @driver: tests/function/src/abi/varargs_int.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/varargs_int.c'
source_filename = "tests/function/src/abi/varargs_int.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @vsum_l(i32 noundef %0, ...) #0 !dbg !9 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !15, !DIExpression(), !16)
    #dbg_declare(ptr %3, !17, !DIExpression(), !32)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !33
  call void @llvm.va_start.p0(ptr %6), !dbg !33
    #dbg_declare(ptr %4, !34, !DIExpression(), !35)
  store i64 0, ptr %4, align 8, !dbg !35
    #dbg_declare(ptr %5, !36, !DIExpression(), !38)
  store i32 0, ptr %5, align 4, !dbg !38
  br label %7, !dbg !39

7:                                                ; preds = %31, %1
  %8 = load i32, ptr %5, align 4, !dbg !40
  %9 = load i32, ptr %2, align 4, !dbg !42
  %10 = icmp slt i32 %8, %9, !dbg !43
  br i1 %10, label %11, label %34, !dbg !44

11:                                               ; preds = %7
  %12 = load i64, ptr %4, align 8, !dbg !45
  %13 = mul nsw i64 %12, 3, !dbg !46
  %14 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !47
  %15 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %14, i32 0, i32 0, !dbg !47
  %16 = load i32, ptr %15, align 16, !dbg !47
  %17 = icmp ule i32 %16, 40, !dbg !47
  br i1 %17, label %18, label %23, !dbg !47

18:                                               ; preds = %11
  %19 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %14, i32 0, i32 3, !dbg !47
  %20 = load ptr, ptr %19, align 16, !dbg !47
  %21 = getelementptr i8, ptr %20, i32 %16, !dbg !47
  %22 = add i32 %16, 8, !dbg !47
  store i32 %22, ptr %15, align 16, !dbg !47
  br label %27, !dbg !47

23:                                               ; preds = %11
  %24 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %14, i32 0, i32 2, !dbg !47
  %25 = load ptr, ptr %24, align 8, !dbg !47
  %26 = getelementptr i8, ptr %25, i32 8, !dbg !47
  store ptr %26, ptr %24, align 8, !dbg !47
  br label %27, !dbg !47

27:                                               ; preds = %23, %18
  %28 = phi ptr [ %21, %18 ], [ %25, %23 ], !dbg !47
  %29 = load i64, ptr %28, align 8, !dbg !47
  %30 = add nsw i64 %13, %29, !dbg !48
  store i64 %30, ptr %4, align 8, !dbg !49
  br label %31, !dbg !50

31:                                               ; preds = %27
  %32 = load i32, ptr %5, align 4, !dbg !51
  %33 = add nsw i32 %32, 1, !dbg !51
  store i32 %33, ptr %5, align 4, !dbg !51
  br label %7, !dbg !52, !llvm.loop !53

34:                                               ; preds = %7
  %35 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !56
  call void @llvm.va_end.p0(ptr %35), !dbg !56
  %36 = load i64, ptr %4, align 8, !dbg !57
  ret i64 %36, !dbg !58
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @vmix(ptr noundef %0, ...) #0 !dbg !59 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !65, !DIExpression(), !66)
    #dbg_declare(ptr %3, !67, !DIExpression(), !68)
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !69
  call void @llvm.va_start.p0(ptr %7), !dbg !69
    #dbg_declare(ptr %4, !70, !DIExpression(), !71)
  store i64 0, ptr %4, align 8, !dbg !71
    #dbg_declare(ptr %5, !72, !DIExpression(), !74)
  %8 = load ptr, ptr %2, align 8, !dbg !75
  store ptr %8, ptr %5, align 8, !dbg !74
  br label %9, !dbg !76

9:                                                ; preds = %157, %1
  %10 = load ptr, ptr %5, align 8, !dbg !77
  %11 = load i8, ptr %10, align 1, !dbg !79
  %12 = icmp ne i8 %11, 0, !dbg !80
  br i1 %12, label %13, label %160, !dbg !80

13:                                               ; preds = %9
  %14 = load ptr, ptr %5, align 8, !dbg !81
  %15 = load i8, ptr %14, align 1, !dbg !84
  %16 = sext i8 %15 to i32, !dbg !84
  %17 = icmp eq i32 %16, 105, !dbg !85
  br i1 %17, label %18, label %39, !dbg !85

18:                                               ; preds = %13
  %19 = load i64, ptr %4, align 8, !dbg !86
  %20 = mul nsw i64 %19, 5, !dbg !87
  %21 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !88
  %22 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %21, i32 0, i32 0, !dbg !88
  %23 = load i32, ptr %22, align 16, !dbg !88
  %24 = icmp ule i32 %23, 40, !dbg !88
  br i1 %24, label %25, label %30, !dbg !88

25:                                               ; preds = %18
  %26 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %21, i32 0, i32 3, !dbg !88
  %27 = load ptr, ptr %26, align 16, !dbg !88
  %28 = getelementptr i8, ptr %27, i32 %23, !dbg !88
  %29 = add i32 %23, 8, !dbg !88
  store i32 %29, ptr %22, align 16, !dbg !88
  br label %34, !dbg !88

30:                                               ; preds = %18
  %31 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %21, i32 0, i32 2, !dbg !88
  %32 = load ptr, ptr %31, align 8, !dbg !88
  %33 = getelementptr i8, ptr %32, i32 8, !dbg !88
  store ptr %33, ptr %31, align 8, !dbg !88
  br label %34, !dbg !88

34:                                               ; preds = %30, %25
  %35 = phi ptr [ %28, %25 ], [ %32, %30 ], !dbg !88
  %36 = load i32, ptr %35, align 4, !dbg !88
  %37 = sext i32 %36 to i64, !dbg !88
  %38 = add nsw i64 %20, %37, !dbg !89
  store i64 %38, ptr %4, align 8, !dbg !90
  br label %156, !dbg !91

39:                                               ; preds = %13
  %40 = load ptr, ptr %5, align 8, !dbg !92
  %41 = load i8, ptr %40, align 1, !dbg !94
  %42 = sext i8 %41 to i32, !dbg !94
  %43 = icmp eq i32 %42, 117, !dbg !95
  br i1 %43, label %44, label %65, !dbg !95

44:                                               ; preds = %39
  %45 = load i64, ptr %4, align 8, !dbg !96
  %46 = mul nsw i64 %45, 5, !dbg !97
  %47 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !98
  %48 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %47, i32 0, i32 0, !dbg !98
  %49 = load i32, ptr %48, align 16, !dbg !98
  %50 = icmp ule i32 %49, 40, !dbg !98
  br i1 %50, label %51, label %56, !dbg !98

51:                                               ; preds = %44
  %52 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %47, i32 0, i32 3, !dbg !98
  %53 = load ptr, ptr %52, align 16, !dbg !98
  %54 = getelementptr i8, ptr %53, i32 %49, !dbg !98
  %55 = add i32 %49, 8, !dbg !98
  store i32 %55, ptr %48, align 16, !dbg !98
  br label %60, !dbg !98

56:                                               ; preds = %44
  %57 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %47, i32 0, i32 2, !dbg !98
  %58 = load ptr, ptr %57, align 8, !dbg !98
  %59 = getelementptr i8, ptr %58, i32 8, !dbg !98
  store ptr %59, ptr %57, align 8, !dbg !98
  br label %60, !dbg !98

60:                                               ; preds = %56, %51
  %61 = phi ptr [ %54, %51 ], [ %58, %56 ], !dbg !98
  %62 = load i32, ptr %61, align 4, !dbg !98
  %63 = zext i32 %62 to i64, !dbg !98
  %64 = add nsw i64 %46, %63, !dbg !99
  store i64 %64, ptr %4, align 8, !dbg !100
  br label %155, !dbg !101

65:                                               ; preds = %39
  %66 = load ptr, ptr %5, align 8, !dbg !102
  %67 = load i8, ptr %66, align 1, !dbg !104
  %68 = sext i8 %67 to i32, !dbg !104
  %69 = icmp eq i32 %68, 108, !dbg !105
  br i1 %69, label %70, label %90, !dbg !105

70:                                               ; preds = %65
  %71 = load i64, ptr %4, align 8, !dbg !106
  %72 = mul nsw i64 %71, 5, !dbg !107
  %73 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !108
  %74 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %73, i32 0, i32 0, !dbg !108
  %75 = load i32, ptr %74, align 16, !dbg !108
  %76 = icmp ule i32 %75, 40, !dbg !108
  br i1 %76, label %77, label %82, !dbg !108

77:                                               ; preds = %70
  %78 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %73, i32 0, i32 3, !dbg !108
  %79 = load ptr, ptr %78, align 16, !dbg !108
  %80 = getelementptr i8, ptr %79, i32 %75, !dbg !108
  %81 = add i32 %75, 8, !dbg !108
  store i32 %81, ptr %74, align 16, !dbg !108
  br label %86, !dbg !108

82:                                               ; preds = %70
  %83 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %73, i32 0, i32 2, !dbg !108
  %84 = load ptr, ptr %83, align 8, !dbg !108
  %85 = getelementptr i8, ptr %84, i32 8, !dbg !108
  store ptr %85, ptr %83, align 8, !dbg !108
  br label %86, !dbg !108

86:                                               ; preds = %82, %77
  %87 = phi ptr [ %80, %77 ], [ %84, %82 ], !dbg !108
  %88 = load i64, ptr %87, align 8, !dbg !108
  %89 = add nsw i64 %72, %88, !dbg !109
  store i64 %89, ptr %4, align 8, !dbg !110
  br label %154, !dbg !111

90:                                               ; preds = %65
  %91 = load ptr, ptr %5, align 8, !dbg !112
  %92 = load i8, ptr %91, align 1, !dbg !114
  %93 = sext i8 %92 to i32, !dbg !114
  %94 = icmp eq i32 %93, 112, !dbg !115
  br i1 %94, label %95, label %117, !dbg !115

95:                                               ; preds = %90
  %96 = load i64, ptr %4, align 8, !dbg !116
  %97 = mul nsw i64 %96, 5, !dbg !117
  %98 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !118
  %99 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %98, i32 0, i32 0, !dbg !118
  %100 = load i32, ptr %99, align 16, !dbg !118
  %101 = icmp ule i32 %100, 40, !dbg !118
  br i1 %101, label %102, label %107, !dbg !118

102:                                              ; preds = %95
  %103 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %98, i32 0, i32 3, !dbg !118
  %104 = load ptr, ptr %103, align 16, !dbg !118
  %105 = getelementptr i8, ptr %104, i32 %100, !dbg !118
  %106 = add i32 %100, 8, !dbg !118
  store i32 %106, ptr %99, align 16, !dbg !118
  br label %111, !dbg !118

107:                                              ; preds = %95
  %108 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %98, i32 0, i32 2, !dbg !118
  %109 = load ptr, ptr %108, align 8, !dbg !118
  %110 = getelementptr i8, ptr %109, i32 8, !dbg !118
  store ptr %110, ptr %108, align 8, !dbg !118
  br label %111, !dbg !118

111:                                              ; preds = %107, %102
  %112 = phi ptr [ %105, %102 ], [ %109, %107 ], !dbg !118
  %113 = load ptr, ptr %112, align 8, !dbg !118
  %114 = load i32, ptr %113, align 4, !dbg !119
  %115 = sext i32 %114 to i64, !dbg !119
  %116 = add nsw i64 %97, %115, !dbg !120
  store i64 %116, ptr %4, align 8, !dbg !121
  br label %153, !dbg !122

117:                                              ; preds = %90
  %118 = load ptr, ptr %5, align 8, !dbg !123
  %119 = load i8, ptr %118, align 1, !dbg !125
  %120 = sext i8 %119 to i32, !dbg !125
  %121 = icmp eq i32 %120, 115, !dbg !126
  br i1 %121, label %122, label %152, !dbg !126

122:                                              ; preds = %117
    #dbg_declare(ptr %6, !127, !DIExpression(), !129)
  %123 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !130
  %124 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %123, i32 0, i32 0, !dbg !130
  %125 = load i32, ptr %124, align 16, !dbg !130
  %126 = icmp ule i32 %125, 40, !dbg !130
  br i1 %126, label %127, label %132, !dbg !130

127:                                              ; preds = %122
  %128 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %123, i32 0, i32 3, !dbg !130
  %129 = load ptr, ptr %128, align 16, !dbg !130
  %130 = getelementptr i8, ptr %129, i32 %125, !dbg !130
  %131 = add i32 %125, 8, !dbg !130
  store i32 %131, ptr %124, align 16, !dbg !130
  br label %136, !dbg !130

132:                                              ; preds = %122
  %133 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %123, i32 0, i32 2, !dbg !130
  %134 = load ptr, ptr %133, align 8, !dbg !130
  %135 = getelementptr i8, ptr %134, i32 8, !dbg !130
  store ptr %135, ptr %133, align 8, !dbg !130
  br label %136, !dbg !130

136:                                              ; preds = %132, %127
  %137 = phi ptr [ %130, %127 ], [ %134, %132 ], !dbg !130
  %138 = load ptr, ptr %137, align 8, !dbg !130
  store ptr %138, ptr %6, align 8, !dbg !129
  br label %139, !dbg !131

139:                                              ; preds = %143, %136
  %140 = load ptr, ptr %6, align 8, !dbg !132
  %141 = load i8, ptr %140, align 1, !dbg !133
  %142 = icmp ne i8 %141, 0, !dbg !131
  br i1 %142, label %143, label %151, !dbg !131

143:                                              ; preds = %139
  %144 = load i64, ptr %4, align 8, !dbg !134
  %145 = mul nsw i64 %144, 5, !dbg !135
  %146 = load ptr, ptr %6, align 8, !dbg !136
  %147 = getelementptr inbounds nuw i8, ptr %146, i32 1, !dbg !136
  store ptr %147, ptr %6, align 8, !dbg !136
  %148 = load i8, ptr %146, align 1, !dbg !137
  %149 = sext i8 %148 to i64, !dbg !137
  %150 = add nsw i64 %145, %149, !dbg !138
  store i64 %150, ptr %4, align 8, !dbg !139
  br label %139, !dbg !131, !llvm.loop !140

151:                                              ; preds = %139
  br label %152, !dbg !141

152:                                              ; preds = %151, %117
  br label %153

153:                                              ; preds = %152, %111
  br label %154

154:                                              ; preds = %153, %86
  br label %155

155:                                              ; preds = %154, %60
  br label %156

156:                                              ; preds = %155, %34
  br label %157, !dbg !142

157:                                              ; preds = %156
  %158 = load ptr, ptr %5, align 8, !dbg !143
  %159 = getelementptr inbounds nuw i8, ptr %158, i32 1, !dbg !143
  store ptr %159, ptr %5, align 8, !dbg !143
  br label %9, !dbg !144, !llvm.loop !145

160:                                              ; preds = %9
  %161 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !147
  call void @llvm.va_end.p0(ptr %161), !dbg !147
  %162 = load i64, ptr %4, align 8, !dbg !148
  ret i64 %162, !dbg !149
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @vtwice(i32 noundef %0, ...) #0 !dbg !150 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca [1 x %struct.__va_list_tag], align 16
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !151, !DIExpression(), !152)
    #dbg_declare(ptr %3, !153, !DIExpression(), !154)
    #dbg_declare(ptr %4, !155, !DIExpression(), !156)
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !157
  call void @llvm.va_start.p0(ptr %9), !dbg !157
  %10 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !158
  %11 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !158
  call void @llvm.va_copy.p0(ptr %10, ptr %11), !dbg !158
    #dbg_declare(ptr %5, !159, !DIExpression(), !160)
  store i64 0, ptr %5, align 8, !dbg !160
    #dbg_declare(ptr %6, !161, !DIExpression(), !162)
  store i64 0, ptr %6, align 8, !dbg !162
    #dbg_declare(ptr %7, !163, !DIExpression(), !165)
  store i32 0, ptr %7, align 4, !dbg !165
  br label %12, !dbg !166

12:                                               ; preds = %35, %1
  %13 = load i32, ptr %7, align 4, !dbg !167
  %14 = load i32, ptr %2, align 4, !dbg !169
  %15 = icmp slt i32 %13, %14, !dbg !170
  br i1 %15, label %16, label %38, !dbg !171

16:                                               ; preds = %12
  %17 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !172
  %18 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %17, i32 0, i32 0, !dbg !172
  %19 = load i32, ptr %18, align 16, !dbg !172
  %20 = icmp ule i32 %19, 40, !dbg !172
  br i1 %20, label %21, label %26, !dbg !172

21:                                               ; preds = %16
  %22 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %17, i32 0, i32 3, !dbg !172
  %23 = load ptr, ptr %22, align 16, !dbg !172
  %24 = getelementptr i8, ptr %23, i32 %19, !dbg !172
  %25 = add i32 %19, 8, !dbg !172
  store i32 %25, ptr %18, align 16, !dbg !172
  br label %30, !dbg !172

26:                                               ; preds = %16
  %27 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %17, i32 0, i32 2, !dbg !172
  %28 = load ptr, ptr %27, align 8, !dbg !172
  %29 = getelementptr i8, ptr %28, i32 8, !dbg !172
  store ptr %29, ptr %27, align 8, !dbg !172
  br label %30, !dbg !172

30:                                               ; preds = %26, %21
  %31 = phi ptr [ %24, %21 ], [ %28, %26 ], !dbg !172
  %32 = load i64, ptr %31, align 8, !dbg !172
  %33 = load i64, ptr %5, align 8, !dbg !173
  %34 = add nsw i64 %33, %32, !dbg !173
  store i64 %34, ptr %5, align 8, !dbg !173
  br label %35, !dbg !174

35:                                               ; preds = %30
  %36 = load i32, ptr %7, align 4, !dbg !175
  %37 = add nsw i32 %36, 1, !dbg !175
  store i32 %37, ptr %7, align 4, !dbg !175
  br label %12, !dbg !176, !llvm.loop !177

38:                                               ; preds = %12
    #dbg_declare(ptr %8, !179, !DIExpression(), !181)
  store i32 0, ptr %8, align 4, !dbg !181
  br label %39, !dbg !182

39:                                               ; preds = %63, %38
  %40 = load i32, ptr %8, align 4, !dbg !183
  %41 = load i32, ptr %2, align 4, !dbg !185
  %42 = icmp slt i32 %40, %41, !dbg !186
  br i1 %42, label %43, label %66, !dbg !187

43:                                               ; preds = %39
  %44 = load i64, ptr %6, align 8, !dbg !188
  %45 = mul nsw i64 %44, 2, !dbg !189
  %46 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !190
  %47 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %46, i32 0, i32 0, !dbg !190
  %48 = load i32, ptr %47, align 16, !dbg !190
  %49 = icmp ule i32 %48, 40, !dbg !190
  br i1 %49, label %50, label %55, !dbg !190

50:                                               ; preds = %43
  %51 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %46, i32 0, i32 3, !dbg !190
  %52 = load ptr, ptr %51, align 16, !dbg !190
  %53 = getelementptr i8, ptr %52, i32 %48, !dbg !190
  %54 = add i32 %48, 8, !dbg !190
  store i32 %54, ptr %47, align 16, !dbg !190
  br label %59, !dbg !190

55:                                               ; preds = %43
  %56 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %46, i32 0, i32 2, !dbg !190
  %57 = load ptr, ptr %56, align 8, !dbg !190
  %58 = getelementptr i8, ptr %57, i32 8, !dbg !190
  store ptr %58, ptr %56, align 8, !dbg !190
  br label %59, !dbg !190

59:                                               ; preds = %55, %50
  %60 = phi ptr [ %53, %50 ], [ %57, %55 ], !dbg !190
  %61 = load i64, ptr %60, align 8, !dbg !190
  %62 = add nsw i64 %45, %61, !dbg !191
  store i64 %62, ptr %6, align 8, !dbg !192
  br label %63, !dbg !193

63:                                               ; preds = %59
  %64 = load i32, ptr %8, align 4, !dbg !194
  %65 = add nsw i32 %64, 1, !dbg !194
  store i32 %65, ptr %8, align 4, !dbg !194
  br label %39, !dbg !195, !llvm.loop !196

66:                                               ; preds = %39
  %67 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !198
  call void @llvm.va_end.p0(ptr %67), !dbg !198
  %68 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !199
  call void @llvm.va_end.p0(ptr %68), !dbg !199
  %69 = load i64, ptr %5, align 8, !dbg !200
  %70 = mul nsw i64 %69, 1000, !dbg !201
  %71 = load i64, ptr %6, align 8, !dbg !202
  %72 = add nsw i64 %70, %71, !dbg !203
  ret i64 %72, !dbg !204
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_copy.p0(ptr, ptr) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @vforward(i32 noundef %0, ...) #0 !dbg !205 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca i64, align 8
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !206, !DIExpression(), !207)
    #dbg_declare(ptr %3, !208, !DIExpression(), !209)
  %5 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !210
  call void @llvm.va_start.p0(ptr %5), !dbg !210
    #dbg_declare(ptr %4, !211, !DIExpression(), !212)
  %6 = load i32, ptr %2, align 4, !dbg !213
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !214
  %8 = call i64 @vinner(i32 noundef %6, ptr noundef %7), !dbg !215
  store i64 %8, ptr %4, align 8, !dbg !212
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !216
  call void @llvm.va_end.p0(ptr %9), !dbg !216
  %10 = load i64, ptr %4, align 8, !dbg !217
  ret i64 %10, !dbg !218
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @vinner(i32 noundef %0, ptr noundef %1) #0 !dbg !219 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i64, align 8
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !223, !DIExpression(), !224)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !225, !DIExpression(), !226)
    #dbg_declare(ptr %5, !227, !DIExpression(), !228)
  store i64 0, ptr %5, align 8, !dbg !228
    #dbg_declare(ptr %6, !229, !DIExpression(), !231)
  store i32 0, ptr %6, align 4, !dbg !231
  br label %7, !dbg !232

7:                                                ; preds = %33, %2
  %8 = load i32, ptr %6, align 4, !dbg !233
  %9 = load i32, ptr %3, align 4, !dbg !235
  %10 = icmp slt i32 %8, %9, !dbg !236
  br i1 %10, label %11, label %36, !dbg !237

11:                                               ; preds = %7
  %12 = load ptr, ptr %4, align 8, !dbg !238
  %13 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %12, i32 0, i32 0, !dbg !239
  %14 = load i32, ptr %13, align 8, !dbg !239
  %15 = icmp ule i32 %14, 40, !dbg !239
  br i1 %15, label %16, label %21, !dbg !239

16:                                               ; preds = %11
  %17 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %12, i32 0, i32 3, !dbg !239
  %18 = load ptr, ptr %17, align 8, !dbg !239
  %19 = getelementptr i8, ptr %18, i32 %14, !dbg !239
  %20 = add i32 %14, 8, !dbg !239
  store i32 %20, ptr %13, align 8, !dbg !239
  br label %25, !dbg !239

21:                                               ; preds = %11
  %22 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %12, i32 0, i32 2, !dbg !239
  %23 = load ptr, ptr %22, align 8, !dbg !239
  %24 = getelementptr i8, ptr %23, i32 8, !dbg !239
  store ptr %24, ptr %22, align 8, !dbg !239
  br label %25, !dbg !239

25:                                               ; preds = %21, %16
  %26 = phi ptr [ %19, %16 ], [ %23, %21 ], !dbg !239
  %27 = load i64, ptr %26, align 8, !dbg !239
  %28 = load i32, ptr %6, align 4, !dbg !240
  %29 = zext i32 %28 to i64, !dbg !241
  %30 = shl i64 %27, %29, !dbg !241
  %31 = load i64, ptr %5, align 8, !dbg !242
  %32 = xor i64 %31, %30, !dbg !242
  store i64 %32, ptr %5, align 8, !dbg !242
  br label %33, !dbg !243

33:                                               ; preds = %25
  %34 = load i32, ptr %6, align 4, !dbg !244
  %35 = add nsw i32 %34, 1, !dbg !244
  store i32 %35, ptr %6, align 4, !dbg !244
  br label %7, !dbg !245, !llvm.loop !246

36:                                               ; preds = %7
  %37 = load i64, ptr %5, align 8, !dbg !248
  ret i64 %37, !dbg !249
}

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @call_driver(ptr noundef %0) #0 !dbg !250 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !254, !DIExpression(), !255)
  %3 = load ptr, ptr %2, align 8, !dbg !256
  %4 = call i64 (i32, ...) %3(i32 noundef 3, i64 noundef 1, i64 noundef 2, i64 noundef 3), !dbg !256
  %5 = load ptr, ptr %2, align 8, !dbg !257
  %6 = call i64 (i32, ...) %5(i32 noundef 9, i64 noundef 1, i64 noundef 2, i64 noundef 3, i64 noundef 4, i64 noundef 5, i64 noundef 6, i64 noundef 7, i64 noundef 8, i64 noundef 9), !dbg !257
  %7 = add nsw i64 %4, %6, !dbg !258
  ret i64 %7, !dbg !259
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/varargs_int.c", directory: ".", checksumkind: CSK_MD5, checksum: "b47af935e21ae8e3414ad1385dfe714f")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "vsum_l", scope: !1, file: !1, line: 3, type: !10, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !14)
!10 = !DISubroutineType(types: !11)
!11 = !{!12, !13, null}
!12 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!13 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!14 = !{}
!15 = !DILocalVariable(name: "n", arg: 1, scope: !9, file: !1, line: 3, type: !13)
!16 = !DILocation(line: 3, column: 17, scope: !9)
!17 = !DILocalVariable(name: "ap", scope: !9, file: !1, line: 3, type: !18)
!18 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !19, line: 12, baseType: !20)
!19 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "7bd78a282b99fcfe41a9e3c566d14f7d")
!20 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !1, baseType: !21)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, size: 192, elements: !30)
!22 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !23)
!23 = !{!24, !26, !27, !29}
!24 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !22, file: !1, line: 3, baseType: !25, size: 32)
!25 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!26 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !22, file: !1, line: 3, baseType: !25, size: 32, offset: 32)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !22, file: !1, line: 3, baseType: !28, size: 64, offset: 64)
!28 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!29 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !22, file: !1, line: 3, baseType: !28, size: 64, offset: 128)
!30 = !{!31}
!31 = !DISubrange(count: 1)
!32 = !DILocation(line: 3, column: 35, scope: !9)
!33 = !DILocation(line: 3, column: 39, scope: !9)
!34 = !DILocalVariable(name: "s", scope: !9, file: !1, line: 3, type: !12)
!35 = !DILocation(line: 3, column: 61, scope: !9)
!36 = !DILocalVariable(name: "i", scope: !37, file: !1, line: 3, type: !13)
!37 = distinct !DILexicalBlock(scope: !9, file: !1, line: 3, column: 68)
!38 = !DILocation(line: 3, column: 77, scope: !37)
!39 = !DILocation(line: 3, column: 73, scope: !37)
!40 = !DILocation(line: 3, column: 84, scope: !41)
!41 = distinct !DILexicalBlock(scope: !37, file: !1, line: 3, column: 68)
!42 = !DILocation(line: 3, column: 88, scope: !41)
!43 = !DILocation(line: 3, column: 86, scope: !41)
!44 = !DILocation(line: 3, column: 68, scope: !37)
!45 = !DILocation(line: 3, column: 100, scope: !41)
!46 = !DILocation(line: 3, column: 102, scope: !41)
!47 = !DILocation(line: 3, column: 108, scope: !41)
!48 = !DILocation(line: 3, column: 106, scope: !41)
!49 = !DILocation(line: 3, column: 98, scope: !41)
!50 = !DILocation(line: 3, column: 96, scope: !41)
!51 = !DILocation(line: 3, column: 92, scope: !41)
!52 = !DILocation(line: 3, column: 68, scope: !41)
!53 = distinct !{!53, !44, !54, !55}
!54 = !DILocation(line: 3, column: 108, scope: !37)
!55 = !{!"llvm.loop.mustprogress"}
!56 = !DILocation(line: 3, column: 126, scope: !9)
!57 = !DILocation(line: 3, column: 145, scope: !9)
!58 = !DILocation(line: 3, column: 138, scope: !9)
!59 = distinct !DISubprogram(name: "vmix", scope: !1, file: !1, line: 4, type: !60, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !14)
!60 = !DISubroutineType(types: !61)
!61 = !{!12, !62, null}
!62 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !63, size: 64)
!63 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !64)
!64 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!65 = !DILocalVariable(name: "fmt", arg: 1, scope: !59, file: !1, line: 4, type: !62)
!66 = !DILocation(line: 4, column: 23, scope: !59)
!67 = !DILocalVariable(name: "ap", scope: !59, file: !1, line: 5, type: !18)
!68 = !DILocation(line: 5, column: 11, scope: !59)
!69 = !DILocation(line: 5, column: 15, scope: !59)
!70 = !DILocalVariable(name: "s", scope: !59, file: !1, line: 5, type: !12)
!71 = !DILocation(line: 5, column: 39, scope: !59)
!72 = !DILocalVariable(name: "p", scope: !73, file: !1, line: 6, type: !62)
!73 = distinct !DILexicalBlock(scope: !59, file: !1, line: 6, column: 3)
!74 = !DILocation(line: 6, column: 20, scope: !73)
!75 = !DILocation(line: 6, column: 24, scope: !73)
!76 = !DILocation(line: 6, column: 8, scope: !73)
!77 = !DILocation(line: 6, column: 30, scope: !78)
!78 = distinct !DILexicalBlock(scope: !73, file: !1, line: 6, column: 3)
!79 = !DILocation(line: 6, column: 29, scope: !78)
!80 = !DILocation(line: 6, column: 3, scope: !73)
!81 = !DILocation(line: 7, column: 10, scope: !82)
!82 = distinct !DILexicalBlock(scope: !83, file: !1, line: 7, column: 9)
!83 = distinct !DILexicalBlock(scope: !78, file: !1, line: 6, column: 38)
!84 = !DILocation(line: 7, column: 9, scope: !82)
!85 = !DILocation(line: 7, column: 12, scope: !82)
!86 = !DILocation(line: 7, column: 24, scope: !82)
!87 = !DILocation(line: 7, column: 26, scope: !82)
!88 = !DILocation(line: 7, column: 32, scope: !82)
!89 = !DILocation(line: 7, column: 30, scope: !82)
!90 = !DILocation(line: 7, column: 22, scope: !82)
!91 = !DILocation(line: 7, column: 20, scope: !82)
!92 = !DILocation(line: 8, column: 15, scope: !93)
!93 = distinct !DILexicalBlock(scope: !82, file: !1, line: 8, column: 14)
!94 = !DILocation(line: 8, column: 14, scope: !93)
!95 = !DILocation(line: 8, column: 17, scope: !93)
!96 = !DILocation(line: 8, column: 29, scope: !93)
!97 = !DILocation(line: 8, column: 31, scope: !93)
!98 = !DILocation(line: 8, column: 37, scope: !93)
!99 = !DILocation(line: 8, column: 35, scope: !93)
!100 = !DILocation(line: 8, column: 27, scope: !93)
!101 = !DILocation(line: 8, column: 25, scope: !93)
!102 = !DILocation(line: 9, column: 15, scope: !103)
!103 = distinct !DILexicalBlock(scope: !93, file: !1, line: 9, column: 14)
!104 = !DILocation(line: 9, column: 14, scope: !103)
!105 = !DILocation(line: 9, column: 17, scope: !103)
!106 = !DILocation(line: 9, column: 29, scope: !103)
!107 = !DILocation(line: 9, column: 31, scope: !103)
!108 = !DILocation(line: 9, column: 37, scope: !103)
!109 = !DILocation(line: 9, column: 35, scope: !103)
!110 = !DILocation(line: 9, column: 27, scope: !103)
!111 = !DILocation(line: 9, column: 25, scope: !103)
!112 = !DILocation(line: 10, column: 15, scope: !113)
!113 = distinct !DILexicalBlock(scope: !103, file: !1, line: 10, column: 14)
!114 = !DILocation(line: 10, column: 14, scope: !113)
!115 = !DILocation(line: 10, column: 17, scope: !113)
!116 = !DILocation(line: 10, column: 29, scope: !113)
!117 = !DILocation(line: 10, column: 31, scope: !113)
!118 = !DILocation(line: 10, column: 38, scope: !113)
!119 = !DILocation(line: 10, column: 37, scope: !113)
!120 = !DILocation(line: 10, column: 35, scope: !113)
!121 = !DILocation(line: 10, column: 27, scope: !113)
!122 = !DILocation(line: 10, column: 25, scope: !113)
!123 = !DILocation(line: 11, column: 15, scope: !124)
!124 = distinct !DILexicalBlock(scope: !113, file: !1, line: 11, column: 14)
!125 = !DILocation(line: 11, column: 14, scope: !124)
!126 = !DILocation(line: 11, column: 17, scope: !124)
!127 = !DILocalVariable(name: "q", scope: !128, file: !1, line: 11, type: !62)
!128 = distinct !DILexicalBlock(scope: !124, file: !1, line: 11, column: 25)
!129 = !DILocation(line: 11, column: 39, scope: !128)
!130 = !DILocation(line: 11, column: 43, scope: !128)
!131 = !DILocation(line: 11, column: 69, scope: !128)
!132 = !DILocation(line: 11, column: 77, scope: !128)
!133 = !DILocation(line: 11, column: 76, scope: !128)
!134 = !DILocation(line: 11, column: 84, scope: !128)
!135 = !DILocation(line: 11, column: 86, scope: !128)
!136 = !DILocation(line: 11, column: 94, scope: !128)
!137 = !DILocation(line: 11, column: 92, scope: !128)
!138 = !DILocation(line: 11, column: 90, scope: !128)
!139 = !DILocation(line: 11, column: 82, scope: !128)
!140 = distinct !{!140, !131, !136, !55}
!141 = !DILocation(line: 11, column: 98, scope: !128)
!142 = !DILocation(line: 12, column: 3, scope: !83)
!143 = !DILocation(line: 6, column: 34, scope: !78)
!144 = !DILocation(line: 6, column: 3, scope: !78)
!145 = distinct !{!145, !80, !146, !55}
!146 = !DILocation(line: 12, column: 3, scope: !73)
!147 = !DILocation(line: 13, column: 3, scope: !59)
!148 = !DILocation(line: 13, column: 22, scope: !59)
!149 = !DILocation(line: 13, column: 15, scope: !59)
!150 = distinct !DISubprogram(name: "vtwice", scope: !1, file: !1, line: 16, type: !10, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !14)
!151 = !DILocalVariable(name: "n", arg: 1, scope: !150, file: !1, line: 16, type: !13)
!152 = !DILocation(line: 16, column: 17, scope: !150)
!153 = !DILocalVariable(name: "ap", scope: !150, file: !1, line: 17, type: !18)
!154 = !DILocation(line: 17, column: 11, scope: !150)
!155 = !DILocalVariable(name: "aq", scope: !150, file: !1, line: 17, type: !18)
!156 = !DILocation(line: 17, column: 15, scope: !150)
!157 = !DILocation(line: 17, column: 19, scope: !150)
!158 = !DILocation(line: 17, column: 36, scope: !150)
!159 = !DILocalVariable(name: "a", scope: !150, file: !1, line: 18, type: !12)
!160 = !DILocation(line: 18, column: 8, scope: !150)
!161 = !DILocalVariable(name: "b", scope: !150, file: !1, line: 18, type: !12)
!162 = !DILocation(line: 18, column: 15, scope: !150)
!163 = !DILocalVariable(name: "i", scope: !164, file: !1, line: 19, type: !13)
!164 = distinct !DILexicalBlock(scope: !150, file: !1, line: 19, column: 3)
!165 = !DILocation(line: 19, column: 12, scope: !164)
!166 = !DILocation(line: 19, column: 8, scope: !164)
!167 = !DILocation(line: 19, column: 19, scope: !168)
!168 = distinct !DILexicalBlock(scope: !164, file: !1, line: 19, column: 3)
!169 = !DILocation(line: 19, column: 23, scope: !168)
!170 = !DILocation(line: 19, column: 21, scope: !168)
!171 = !DILocation(line: 19, column: 3, scope: !164)
!172 = !DILocation(line: 19, column: 36, scope: !168)
!173 = !DILocation(line: 19, column: 33, scope: !168)
!174 = !DILocation(line: 19, column: 31, scope: !168)
!175 = !DILocation(line: 19, column: 27, scope: !168)
!176 = !DILocation(line: 19, column: 3, scope: !168)
!177 = distinct !{!177, !171, !178, !55}
!178 = !DILocation(line: 19, column: 36, scope: !164)
!179 = !DILocalVariable(name: "i", scope: !180, file: !1, line: 20, type: !13)
!180 = distinct !DILexicalBlock(scope: !150, file: !1, line: 20, column: 3)
!181 = !DILocation(line: 20, column: 12, scope: !180)
!182 = !DILocation(line: 20, column: 8, scope: !180)
!183 = !DILocation(line: 20, column: 19, scope: !184)
!184 = distinct !DILexicalBlock(scope: !180, file: !1, line: 20, column: 3)
!185 = !DILocation(line: 20, column: 23, scope: !184)
!186 = !DILocation(line: 20, column: 21, scope: !184)
!187 = !DILocation(line: 20, column: 3, scope: !180)
!188 = !DILocation(line: 20, column: 35, scope: !184)
!189 = !DILocation(line: 20, column: 37, scope: !184)
!190 = !DILocation(line: 20, column: 43, scope: !184)
!191 = !DILocation(line: 20, column: 41, scope: !184)
!192 = !DILocation(line: 20, column: 33, scope: !184)
!193 = !DILocation(line: 20, column: 31, scope: !184)
!194 = !DILocation(line: 20, column: 27, scope: !184)
!195 = !DILocation(line: 20, column: 3, scope: !184)
!196 = distinct !{!196, !187, !197, !55}
!197 = !DILocation(line: 20, column: 43, scope: !180)
!198 = !DILocation(line: 21, column: 3, scope: !150)
!199 = !DILocation(line: 21, column: 15, scope: !150)
!200 = !DILocation(line: 21, column: 34, scope: !150)
!201 = !DILocation(line: 21, column: 36, scope: !150)
!202 = !DILocation(line: 21, column: 45, scope: !150)
!203 = !DILocation(line: 21, column: 43, scope: !150)
!204 = !DILocation(line: 21, column: 27, scope: !150)
!205 = distinct !DISubprogram(name: "vforward", scope: !1, file: !1, line: 25, type: !10, scopeLine: 25, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !14)
!206 = !DILocalVariable(name: "n", arg: 1, scope: !205, file: !1, line: 25, type: !13)
!207 = !DILocation(line: 25, column: 19, scope: !205)
!208 = !DILocalVariable(name: "ap", scope: !205, file: !1, line: 25, type: !18)
!209 = !DILocation(line: 25, column: 37, scope: !205)
!210 = !DILocation(line: 25, column: 41, scope: !205)
!211 = !DILocalVariable(name: "r", scope: !205, file: !1, line: 25, type: !12)
!212 = !DILocation(line: 25, column: 63, scope: !205)
!213 = !DILocation(line: 25, column: 74, scope: !205)
!214 = !DILocation(line: 25, column: 77, scope: !205)
!215 = !DILocation(line: 25, column: 67, scope: !205)
!216 = !DILocation(line: 25, column: 82, scope: !205)
!217 = !DILocation(line: 25, column: 101, scope: !205)
!218 = !DILocation(line: 25, column: 94, scope: !205)
!219 = distinct !DISubprogram(name: "vinner", scope: !1, file: !1, line: 24, type: !220, scopeLine: 24, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !0, retainedNodes: !14)
!220 = !DISubroutineType(types: !221)
!221 = !{!12, !13, !222}
!222 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !22, size: 64)
!223 = !DILocalVariable(name: "n", arg: 1, scope: !219, file: !1, line: 24, type: !13)
!224 = !DILocation(line: 24, column: 24, scope: !219)
!225 = !DILocalVariable(name: "ap", arg: 2, scope: !219, file: !1, line: 24, type: !222)
!226 = !DILocation(line: 24, column: 35, scope: !219)
!227 = !DILocalVariable(name: "s", scope: !219, file: !1, line: 24, type: !12)
!228 = !DILocation(line: 24, column: 46, scope: !219)
!229 = !DILocalVariable(name: "i", scope: !230, file: !1, line: 24, type: !13)
!230 = distinct !DILexicalBlock(scope: !219, file: !1, line: 24, column: 53)
!231 = !DILocation(line: 24, column: 62, scope: !230)
!232 = !DILocation(line: 24, column: 58, scope: !230)
!233 = !DILocation(line: 24, column: 69, scope: !234)
!234 = distinct !DILexicalBlock(scope: !230, file: !1, line: 24, column: 53)
!235 = !DILocation(line: 24, column: 73, scope: !234)
!236 = !DILocation(line: 24, column: 71, scope: !234)
!237 = !DILocation(line: 24, column: 53, scope: !230)
!238 = !DILocation(line: 24, column: 93, scope: !234)
!239 = !DILocation(line: 24, column: 86, scope: !234)
!240 = !DILocation(line: 24, column: 106, scope: !234)
!241 = !DILocation(line: 24, column: 103, scope: !234)
!242 = !DILocation(line: 24, column: 83, scope: !234)
!243 = !DILocation(line: 24, column: 81, scope: !234)
!244 = !DILocation(line: 24, column: 77, scope: !234)
!245 = !DILocation(line: 24, column: 53, scope: !234)
!246 = distinct !{!246, !237, !247, !55}
!247 = !DILocation(line: 24, column: 106, scope: !230)
!248 = !DILocation(line: 24, column: 116, scope: !219)
!249 = !DILocation(line: 24, column: 109, scope: !219)
!250 = distinct !DISubprogram(name: "call_driver", scope: !1, file: !1, line: 27, type: !251, scopeLine: 27, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !14)
!251 = !DISubroutineType(types: !252)
!252 = !{!12, !253}
!253 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!254 = !DILocalVariable(name: "f", arg: 1, scope: !250, file: !1, line: 27, type: !253)
!255 = !DILocation(line: 27, column: 25, scope: !250)
!256 = !DILocation(line: 27, column: 48, scope: !250)
!257 = !DILocation(line: 27, column: 67, scope: !250)
!258 = !DILocation(line: 27, column: 65, scope: !250)
!259 = !DILocation(line: 27, column: 41, scope: !250)
