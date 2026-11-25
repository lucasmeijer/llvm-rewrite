; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-11-VaListArg.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-11-VaListArg.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-11-VaListArg.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.DWordS_struct = type { i32, i8 }
%struct.QuadWordS_struct = type { i32, double }
%struct.LargeS_struct = type { i32, double, ptr, i32 }
%struct.__va_list_tag = type { i32, i32, ptr, ptr }

@.str = private unnamed_addr constant [11 x i8] c"string %s\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [8 x i8] c"int %d\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [11 x i8] c"double %f\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [16 x i8] c"long long %lld\0A\00", align 1, !dbg !14
@.str.4 = private unnamed_addr constant [9 x i8] c"char %c\0A\00", align 1, !dbg !19
@.str.5 = private unnamed_addr constant [18 x i8] c"DWord { %d, %c }\0A\00", align 1, !dbg !24
@.str.6 = private unnamed_addr constant [21 x i8] c"QuadWord { %d, %f }\0A\00", align 1, !dbg !29
@.str.7 = private unnamed_addr constant [29 x i8] c"LargeS { %d, %f, 0x%d, %d }\0A\00", align 1, !dbg !34
@__const.main.dw = private unnamed_addr constant { i32, i8, [3 x i8] } { i32 18, i8 97, [3 x i8] zeroinitializer }, align 4
@__const.main.qw = private unnamed_addr constant { i32, [4 x i8], double } { i32 19, [4 x i8] zeroinitializer, double 2.000000e+01 }, align 8
@.str.8 = private unnamed_addr constant [11 x i8] c"ssiciiiiis\00", align 1, !dbg !39
@.str.9 = private unnamed_addr constant [4 x i8] c"abc\00", align 1, !dbg !41
@.str.10 = private unnamed_addr constant [4 x i8] c"def\00", align 1, !dbg !46
@.str.11 = private unnamed_addr constant [14 x i8] c"10 args done!\00", align 1, !dbg !48
@.str.12 = private unnamed_addr constant [5 x i8] c"ddil\00", align 1, !dbg !53
@.str.13 = private unnamed_addr constant [4 x i8] c"DQL\00", align 1, !dbg !58

; Function Attrs: noinline nounwind uwtable
define dso_local void @test(ptr noundef %0, ptr noundef %1) #0 !dbg !71 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i8, align 1
  %7 = alloca ptr, align 8
  %8 = alloca %struct.DWordS_struct, align 4
  %9 = alloca %struct.QuadWordS_struct, align 8
  %10 = alloca %struct.LargeS_struct, align 8
  %11 = alloca %struct.QuadWordS_struct, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !85, !DIExpression(), !86)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !87, !DIExpression(), !88)
    #dbg_declare(ptr %5, !89, !DIExpression(), !91)
    #dbg_declare(ptr %6, !92, !DIExpression(), !93)
    #dbg_declare(ptr %7, !94, !DIExpression(), !95)
    #dbg_declare(ptr %8, !96, !DIExpression(), !102)
    #dbg_declare(ptr %9, !103, !DIExpression(), !110)
    #dbg_declare(ptr %10, !111, !DIExpression(), !120)
  br label %12, !dbg !121

12:                                               ; preds = %185, %2
  %13 = load ptr, ptr %3, align 8, !dbg !122
  %14 = load i8, ptr %13, align 1, !dbg !123
  %15 = icmp ne i8 %14, 0, !dbg !121
  br i1 %15, label %16, label %186, !dbg !121

16:                                               ; preds = %12
  %17 = load ptr, ptr %3, align 8, !dbg !124
  %18 = getelementptr inbounds nuw i8, ptr %17, i32 1, !dbg !124
  store ptr %18, ptr %3, align 8, !dbg !124
  %19 = load i8, ptr %17, align 1, !dbg !125
  %20 = sext i8 %19 to i32, !dbg !125
  switch i32 %20, label %185 [
    i32 115, label %21
    i32 105, label %40
    i32 100, label %59
    i32 108, label %77
    i32 99, label %95
    i32 68, label %116
    i32 81, label %138
    i32 76, label %169
  ], !dbg !126

21:                                               ; preds = %16
  %22 = load ptr, ptr %4, align 8, !dbg !127
  %23 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %22, i32 0, i32 0, !dbg !129
  %24 = load i32, ptr %23, align 8, !dbg !129
  %25 = icmp ule i32 %24, 40, !dbg !129
  br i1 %25, label %26, label %31, !dbg !129

26:                                               ; preds = %21
  %27 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %22, i32 0, i32 3, !dbg !129
  %28 = load ptr, ptr %27, align 8, !dbg !129
  %29 = getelementptr i8, ptr %28, i32 %24, !dbg !129
  %30 = add i32 %24, 8, !dbg !129
  store i32 %30, ptr %23, align 8, !dbg !129
  br label %35, !dbg !129

31:                                               ; preds = %21
  %32 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %22, i32 0, i32 2, !dbg !129
  %33 = load ptr, ptr %32, align 8, !dbg !129
  %34 = getelementptr i8, ptr %33, i32 8, !dbg !129
  store ptr %34, ptr %32, align 8, !dbg !129
  br label %35, !dbg !129

35:                                               ; preds = %31, %26
  %36 = phi ptr [ %29, %26 ], [ %33, %31 ], !dbg !129
  %37 = load ptr, ptr %36, align 8, !dbg !129
  store ptr %37, ptr %7, align 8, !dbg !130
  %38 = load ptr, ptr %7, align 8, !dbg !131
  %39 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef %38), !dbg !132
  br label %185, !dbg !133

40:                                               ; preds = %16
  %41 = load ptr, ptr %4, align 8, !dbg !134
  %42 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 0, !dbg !135
  %43 = load i32, ptr %42, align 8, !dbg !135
  %44 = icmp ule i32 %43, 40, !dbg !135
  br i1 %44, label %45, label %50, !dbg !135

45:                                               ; preds = %40
  %46 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 3, !dbg !135
  %47 = load ptr, ptr %46, align 8, !dbg !135
  %48 = getelementptr i8, ptr %47, i32 %43, !dbg !135
  %49 = add i32 %43, 8, !dbg !135
  store i32 %49, ptr %42, align 8, !dbg !135
  br label %54, !dbg !135

50:                                               ; preds = %40
  %51 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 2, !dbg !135
  %52 = load ptr, ptr %51, align 8, !dbg !135
  %53 = getelementptr i8, ptr %52, i32 8, !dbg !135
  store ptr %53, ptr %51, align 8, !dbg !135
  br label %54, !dbg !135

54:                                               ; preds = %50, %45
  %55 = phi ptr [ %48, %45 ], [ %52, %50 ], !dbg !135
  %56 = load i32, ptr %55, align 4, !dbg !135
  store i32 %56, ptr %5, align 4, !dbg !136
  %57 = load i32, ptr %5, align 4, !dbg !137
  %58 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %57), !dbg !138
  br label %185, !dbg !139

59:                                               ; preds = %16
  %60 = load ptr, ptr %4, align 8, !dbg !140
  %61 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %60, i32 0, i32 1, !dbg !141
  %62 = load i32, ptr %61, align 4, !dbg !141
  %63 = icmp ule i32 %62, 160, !dbg !141
  br i1 %63, label %64, label %69, !dbg !141

64:                                               ; preds = %59
  %65 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %60, i32 0, i32 3, !dbg !141
  %66 = load ptr, ptr %65, align 8, !dbg !141
  %67 = getelementptr i8, ptr %66, i32 %62, !dbg !141
  %68 = add i32 %62, 16, !dbg !141
  store i32 %68, ptr %61, align 4, !dbg !141
  br label %73, !dbg !141

69:                                               ; preds = %59
  %70 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %60, i32 0, i32 2, !dbg !141
  %71 = load ptr, ptr %70, align 8, !dbg !141
  %72 = getelementptr i8, ptr %71, i32 8, !dbg !141
  store ptr %72, ptr %70, align 8, !dbg !141
  br label %73, !dbg !141

73:                                               ; preds = %69, %64
  %74 = phi ptr [ %67, %64 ], [ %71, %69 ], !dbg !141
  %75 = load double, ptr %74, align 8, !dbg !141
  %76 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %75), !dbg !142
  br label %185, !dbg !143

77:                                               ; preds = %16
  %78 = load ptr, ptr %4, align 8, !dbg !144
  %79 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %78, i32 0, i32 0, !dbg !145
  %80 = load i32, ptr %79, align 8, !dbg !145
  %81 = icmp ule i32 %80, 40, !dbg !145
  br i1 %81, label %82, label %87, !dbg !145

82:                                               ; preds = %77
  %83 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %78, i32 0, i32 3, !dbg !145
  %84 = load ptr, ptr %83, align 8, !dbg !145
  %85 = getelementptr i8, ptr %84, i32 %80, !dbg !145
  %86 = add i32 %80, 8, !dbg !145
  store i32 %86, ptr %79, align 8, !dbg !145
  br label %91, !dbg !145

87:                                               ; preds = %77
  %88 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %78, i32 0, i32 2, !dbg !145
  %89 = load ptr, ptr %88, align 8, !dbg !145
  %90 = getelementptr i8, ptr %89, i32 8, !dbg !145
  store ptr %90, ptr %88, align 8, !dbg !145
  br label %91, !dbg !145

91:                                               ; preds = %87, %82
  %92 = phi ptr [ %85, %82 ], [ %89, %87 ], !dbg !145
  %93 = load i64, ptr %92, align 8, !dbg !145
  %94 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %93), !dbg !146
  br label %185, !dbg !147

95:                                               ; preds = %16
  %96 = load ptr, ptr %4, align 8, !dbg !148
  %97 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %96, i32 0, i32 0, !dbg !149
  %98 = load i32, ptr %97, align 8, !dbg !149
  %99 = icmp ule i32 %98, 40, !dbg !149
  br i1 %99, label %100, label %105, !dbg !149

100:                                              ; preds = %95
  %101 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %96, i32 0, i32 3, !dbg !149
  %102 = load ptr, ptr %101, align 8, !dbg !149
  %103 = getelementptr i8, ptr %102, i32 %98, !dbg !149
  %104 = add i32 %98, 8, !dbg !149
  store i32 %104, ptr %97, align 8, !dbg !149
  br label %109, !dbg !149

105:                                              ; preds = %95
  %106 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %96, i32 0, i32 2, !dbg !149
  %107 = load ptr, ptr %106, align 8, !dbg !149
  %108 = getelementptr i8, ptr %107, i32 8, !dbg !149
  store ptr %108, ptr %106, align 8, !dbg !149
  br label %109, !dbg !149

109:                                              ; preds = %105, %100
  %110 = phi ptr [ %103, %100 ], [ %107, %105 ], !dbg !149
  %111 = load i32, ptr %110, align 4, !dbg !149
  %112 = trunc i32 %111 to i8, !dbg !150
  store i8 %112, ptr %6, align 1, !dbg !151
  %113 = load i8, ptr %6, align 1, !dbg !152
  %114 = sext i8 %113 to i32, !dbg !152
  %115 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %114), !dbg !153
  br label %185, !dbg !154

116:                                              ; preds = %16
  %117 = load ptr, ptr %4, align 8, !dbg !155
  %118 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %117, i32 0, i32 0, !dbg !156
  %119 = load i32, ptr %118, align 8, !dbg !156
  %120 = icmp ule i32 %119, 40, !dbg !156
  br i1 %120, label %121, label %126, !dbg !156

121:                                              ; preds = %116
  %122 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %117, i32 0, i32 3, !dbg !156
  %123 = load ptr, ptr %122, align 8, !dbg !156
  %124 = getelementptr i8, ptr %123, i32 %119, !dbg !156
  %125 = add i32 %119, 8, !dbg !156
  store i32 %125, ptr %118, align 8, !dbg !156
  br label %130, !dbg !156

126:                                              ; preds = %116
  %127 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %117, i32 0, i32 2, !dbg !156
  %128 = load ptr, ptr %127, align 8, !dbg !156
  %129 = getelementptr i8, ptr %128, i32 8, !dbg !156
  store ptr %129, ptr %127, align 8, !dbg !156
  br label %130, !dbg !156

130:                                              ; preds = %126, %121
  %131 = phi ptr [ %124, %121 ], [ %128, %126 ], !dbg !156
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %8, ptr align 4 %131, i64 8, i1 false), !dbg !156
  %132 = getelementptr inbounds nuw %struct.DWordS_struct, ptr %8, i32 0, i32 0, !dbg !157
  %133 = load i32, ptr %132, align 4, !dbg !157
  %134 = getelementptr inbounds nuw %struct.DWordS_struct, ptr %8, i32 0, i32 1, !dbg !158
  %135 = load i8, ptr %134, align 4, !dbg !158
  %136 = sext i8 %135 to i32, !dbg !159
  %137 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %133, i32 noundef %136), !dbg !160
  br label %185, !dbg !161

138:                                              ; preds = %16
  %139 = load ptr, ptr %4, align 8, !dbg !162
  %140 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %139, i32 0, i32 0, !dbg !163
  %141 = load i32, ptr %140, align 8, !dbg !163
  %142 = icmp ule i32 %141, 40, !dbg !163
  %143 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %139, i32 0, i32 1, !dbg !163
  %144 = load i32, ptr %143, align 4, !dbg !163
  %145 = icmp ule i32 %144, 160, !dbg !163
  %146 = and i1 %142, %145, !dbg !163
  br i1 %146, label %147, label %158, !dbg !163

147:                                              ; preds = %138
  %148 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %139, i32 0, i32 3, !dbg !163
  %149 = load ptr, ptr %148, align 8, !dbg !163
  %150 = getelementptr i8, ptr %149, i32 %141, !dbg !163
  %151 = getelementptr i8, ptr %149, i32 %144, !dbg !163
  %152 = load i32, ptr %150, align 4, !dbg !163
  %153 = getelementptr inbounds nuw { i32, double }, ptr %11, i32 0, i32 0, !dbg !163
  store i32 %152, ptr %153, align 8, !dbg !163
  %154 = load double, ptr %151, align 8, !dbg !163
  %155 = getelementptr inbounds nuw { i32, double }, ptr %11, i32 0, i32 1, !dbg !163
  store double %154, ptr %155, align 8, !dbg !163
  %156 = add i32 %141, 8, !dbg !163
  store i32 %156, ptr %140, align 8, !dbg !163
  %157 = add i32 %144, 16, !dbg !163
  store i32 %157, ptr %143, align 4, !dbg !163
  br label %162, !dbg !163

158:                                              ; preds = %138
  %159 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %139, i32 0, i32 2, !dbg !163
  %160 = load ptr, ptr %159, align 8, !dbg !163
  %161 = getelementptr i8, ptr %160, i32 16, !dbg !163
  store ptr %161, ptr %159, align 8, !dbg !163
  br label %162, !dbg !163

162:                                              ; preds = %158, %147
  %163 = phi ptr [ %11, %147 ], [ %160, %158 ], !dbg !163
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %9, ptr align 8 %163, i64 16, i1 false), !dbg !163
  %164 = getelementptr inbounds nuw %struct.QuadWordS_struct, ptr %9, i32 0, i32 0, !dbg !164
  %165 = load i32, ptr %164, align 8, !dbg !164
  %166 = getelementptr inbounds nuw %struct.QuadWordS_struct, ptr %9, i32 0, i32 1, !dbg !165
  %167 = load double, ptr %166, align 8, !dbg !165
  %168 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %165, double noundef %167), !dbg !166
  br label %185, !dbg !167

169:                                              ; preds = %16
  %170 = load ptr, ptr %4, align 8, !dbg !168
  %171 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %170, i32 0, i32 2, !dbg !169
  %172 = load ptr, ptr %171, align 8, !dbg !169
  %173 = getelementptr i8, ptr %172, i32 32, !dbg !169
  store ptr %173, ptr %171, align 8, !dbg !169
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %10, ptr align 8 %172, i64 32, i1 false), !dbg !169
  %174 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 0, !dbg !170
  %175 = load i32, ptr %174, align 8, !dbg !170
  %176 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 1, !dbg !171
  %177 = load double, ptr %176, align 8, !dbg !171
  %178 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 2, !dbg !172
  %179 = load ptr, ptr %178, align 8, !dbg !172
  %180 = icmp ne ptr %179, null, !dbg !173
  %181 = zext i1 %180 to i32, !dbg !173
  %182 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 3, !dbg !174
  %183 = load i32, ptr %182, align 8, !dbg !174
  %184 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %175, double noundef %177, i32 noundef %181, i32 noundef %183), !dbg !175
  br label %185, !dbg !176

185:                                              ; preds = %16, %169, %162, %130, %109, %91, %73, %54, %35
  br label %12, !dbg !121, !llvm.loop !177

186:                                              ; preds = %12
  %187 = load ptr, ptr %4, align 8, !dbg !180
  call void @llvm.va_end.p0(ptr %187), !dbg !181
  ret void, !dbg !182
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #3

; Function Attrs: noinline nounwind uwtable
define dso_local void @testVaListArg(ptr noundef %0, ...) #0 !dbg !183 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !186, !DIExpression(), !187)
    #dbg_declare(ptr %3, !188, !DIExpression(), !195)
  %4 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !196
  call void @llvm.va_start.p0(ptr %4), !dbg !196
  %5 = load ptr, ptr %2, align 8, !dbg !197
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !198
  call void @test(ptr noundef %5, ptr noundef %6), !dbg !199
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !200
  call void @llvm.va_end.p0(ptr %7), !dbg !200
  ret void, !dbg !201
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #3

; Function Attrs: noinline nounwind uwtable
define dso_local void @testVaCopyArg(ptr noundef %0, ...) #0 !dbg !202 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca [1 x %struct.__va_list_tag], align 16
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !203, !DIExpression(), !204)
    #dbg_declare(ptr %3, !205, !DIExpression(), !206)
    #dbg_declare(ptr %4, !207, !DIExpression(), !208)
  %5 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !209
  call void @llvm.va_start.p0(ptr %5), !dbg !209
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !210
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !210
  call void @llvm.va_copy.p0(ptr %6, ptr %7), !dbg !210
  %8 = load ptr, ptr %2, align 8, !dbg !211
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !212
  call void @test(ptr noundef %8, ptr noundef %9), !dbg !213
  %10 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !214
  call void @llvm.va_end.p0(ptr %10), !dbg !214
  %11 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !215
  call void @llvm.va_end.p0(ptr %11), !dbg !215
  ret void, !dbg !216
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_copy.p0(ptr, ptr) #3

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !217 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.DWordS_struct, align 4
  %3 = alloca %struct.QuadWordS_struct, align 8
  %4 = alloca %struct.LargeS_struct, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !220, !DIExpression(), !221)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %2, ptr align 4 @__const.main.dw, i64 8, i1 false), !dbg !221
    #dbg_declare(ptr %3, !222, !DIExpression(), !223)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %3, ptr align 8 @__const.main.qw, i64 16, i1 false), !dbg !223
    #dbg_declare(ptr %4, !224, !DIExpression(), !225)
  %5 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 0, !dbg !226
  store i32 21, ptr %5, align 8, !dbg !226
  %6 = getelementptr i8, ptr %4, i64 4, !dbg !226
  call void @llvm.memset.p0.i64(ptr align 4 %6, i8 0, i64 4, i1 false), !dbg !226
  %7 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 1, !dbg !226
  store double 2.200000e+01, ptr %7, align 8, !dbg !226
  %8 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 2, !dbg !226
  store ptr %2, ptr %8, align 8, !dbg !226
  %9 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 3, !dbg !226
  store i32 23, ptr %9, align 8, !dbg !226
  %10 = getelementptr i8, ptr %4, i64 28, !dbg !226
  call void @llvm.memset.p0.i64(ptr align 4 %10, i8 0, i64 4, i1 false), !dbg !226
  call void (ptr, ...) @testVaListArg(ptr noundef @.str.8, ptr noundef @.str.9, ptr noundef @.str.10, i32 noundef -123, i32 noundef 97, i32 noundef 123, i32 noundef 6, i32 noundef 7, i32 noundef 8, i32 noundef 9, ptr noundef @.str.11), !dbg !227
  call void (ptr, ...) @testVaCopyArg(ptr noundef @.str.8, ptr noundef @.str.9, ptr noundef @.str.10, i32 noundef -123, i32 noundef 97, i32 noundef 123, i32 noundef 6, i32 noundef 7, i32 noundef 8, i32 noundef 9, ptr noundef @.str.11), !dbg !228
  call void (ptr, ...) @testVaListArg(ptr noundef @.str.12, double noundef 1.000000e+00, double noundef 2.000000e+00, i32 noundef 32764, i64 noundef 12345677823423), !dbg !229
  call void (ptr, ...) @testVaCopyArg(ptr noundef @.str.12, double noundef 1.000000e+00, double noundef 2.000000e+00, i32 noundef 32764, i64 noundef 12345677823423), !dbg !230
  %11 = load i64, ptr %2, align 4, !dbg !231
  %12 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 0, !dbg !231
  %13 = load i32, ptr %12, align 8, !dbg !231
  %14 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 1, !dbg !231
  %15 = load double, ptr %14, align 8, !dbg !231
  call void (ptr, ...) @testVaListArg(ptr noundef @.str.13, i64 %11, i32 %13, double %15, ptr noundef byval(%struct.LargeS_struct) align 8 %4), !dbg !231
  %16 = load i64, ptr %2, align 4, !dbg !232
  %17 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 0, !dbg !232
  %18 = load i32, ptr %17, align 8, !dbg !232
  %19 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 1, !dbg !232
  %20 = load double, ptr %19, align 8, !dbg !232
  call void (ptr, ...) @testVaCopyArg(ptr noundef @.str.13, i64 %16, i32 %18, double %20, ptr noundef byval(%struct.LargeS_struct) align 8 %4), !dbg !232
  ret i32 0, !dbg !233
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nocallback nofree nosync nounwind willreturn }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }

!llvm.dbg.cu = !{!60}
!llvm.module.flags = !{!64, !65, !66, !67, !68, !69}
!llvm.ident = !{!70}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 29, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-11-VaListArg.c", directory: ".", checksumkind: CSK_MD5, checksum: "14202fa20a91d74d99564baa6a055555")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 33, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 8)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 36, type: !3, isLocal: true, isDefinition: true)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !2, line: 39, type: !16, isLocal: true, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 16)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(scope: null, file: !2, line: 45, type: !21, isLocal: true, isDefinition: true)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 72, elements: !22)
!22 = !{!23}
!23 = !DISubrange(count: 9)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 49, type: !26, isLocal: true, isDefinition: true)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 144, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 18)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(scope: null, file: !2, line: 53, type: !31, isLocal: true, isDefinition: true)
!31 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !32)
!32 = !{!33}
!33 = !DISubrange(count: 21)
!34 = !DIGlobalVariableExpression(var: !35, expr: !DIExpression())
!35 = distinct !DIGlobalVariable(scope: null, file: !2, line: 57, type: !36, isLocal: true, isDefinition: true)
!36 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 232, elements: !37)
!37 = !{!38}
!38 = !DISubrange(count: 29)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(scope: null, file: !2, line: 84, type: !3, isLocal: true, isDefinition: true)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(scope: null, file: !2, line: 84, type: !43, isLocal: true, isDefinition: true)
!43 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !44)
!44 = !{!45}
!45 = !DISubrange(count: 4)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(scope: null, file: !2, line: 84, type: !43, isLocal: true, isDefinition: true)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(scope: null, file: !2, line: 84, type: !50, isLocal: true, isDefinition: true)
!50 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !51)
!51 = !{!52}
!52 = !DISubrange(count: 14)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(scope: null, file: !2, line: 88, type: !55, isLocal: true, isDefinition: true)
!55 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !56)
!56 = !{!57}
!57 = !DISubrange(count: 5)
!58 = !DIGlobalVariableExpression(var: !59, expr: !DIExpression())
!59 = distinct !DIGlobalVariable(scope: null, file: !2, line: 92, type: !43, isLocal: true, isDefinition: true)
!60 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !61, globals: !63, splitDebugInlining: false, nameTableKind: None)
!61 = !{!4, !62}
!62 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!63 = !{!0, !7, !12, !14, !19, !24, !29, !34, !39, !41, !46, !48, !53, !58}
!64 = !{i32 7, !"Dwarf Version", i32 5}
!65 = !{i32 2, !"Debug Info Version", i32 3}
!66 = !{i32 8, !"PIC Level", i32 2}
!67 = !{i32 7, !"PIE Level", i32 2}
!68 = !{i32 7, !"uwtable", i32 2}
!69 = !{i32 7, !"frame-pointer", i32 2}
!70 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!71 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 18, type: !72, scopeLine: 18, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !60, retainedNodes: !84)
!72 = !DISubroutineType(types: !73)
!73 = !{null, !74, !75}
!74 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!75 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !76, size: 64)
!76 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !77)
!77 = !{!78, !80, !81, !83}
!78 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !76, file: !2, baseType: !79, size: 32)
!79 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!80 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !76, file: !2, baseType: !79, size: 32, offset: 32)
!81 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !76, file: !2, baseType: !82, size: 64, offset: 64)
!82 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!83 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !76, file: !2, baseType: !82, size: 64, offset: 128)
!84 = !{}
!85 = !DILocalVariable(name: "fmt", arg: 1, scope: !71, file: !2, line: 18, type: !74)
!86 = !DILocation(line: 18, column: 17, scope: !71)
!87 = !DILocalVariable(name: "ap", arg: 2, scope: !71, file: !2, line: 18, type: !75)
!88 = !DILocation(line: 18, column: 30, scope: !71)
!89 = !DILocalVariable(name: "d", scope: !71, file: !2, line: 19, type: !90)
!90 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!91 = !DILocation(line: 19, column: 7, scope: !71)
!92 = !DILocalVariable(name: "c", scope: !71, file: !2, line: 20, type: !4)
!93 = !DILocation(line: 20, column: 8, scope: !71)
!94 = !DILocalVariable(name: "s", scope: !71, file: !2, line: 20, type: !74)
!95 = !DILocation(line: 20, column: 12, scope: !71)
!96 = !DILocalVariable(name: "dw", scope: !71, file: !2, line: 21, type: !97)
!97 = !DIDerivedType(tag: DW_TAG_typedef, name: "DWordS", file: !2, line: 9, baseType: !98)
!98 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "DWordS_struct", file: !2, line: 9, size: 64, elements: !99)
!99 = !{!100, !101}
!100 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !98, file: !2, line: 9, baseType: !90, size: 32)
!101 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !98, file: !2, line: 9, baseType: !4, size: 8, offset: 32)
!102 = !DILocation(line: 21, column: 10, scope: !71)
!103 = !DILocalVariable(name: "qw", scope: !71, file: !2, line: 22, type: !104)
!104 = !DIDerivedType(tag: DW_TAG_typedef, name: "QuadWordS", file: !2, line: 12, baseType: !105)
!105 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "QuadWordS_struct", file: !2, line: 12, size: 128, elements: !106)
!106 = !{!107, !108}
!107 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !105, file: !2, line: 12, baseType: !90, size: 32)
!108 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !105, file: !2, line: 12, baseType: !109, size: 64, offset: 64)
!109 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!110 = !DILocation(line: 22, column: 13, scope: !71)
!111 = !DILocalVariable(name: "ls", scope: !71, file: !2, line: 23, type: !112)
!112 = !DIDerivedType(tag: DW_TAG_typedef, name: "LargeS", file: !2, line: 16, baseType: !113)
!113 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "LargeS_struct", file: !2, line: 16, size: 256, elements: !114)
!114 = !{!115, !116, !117, !119}
!115 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !113, file: !2, line: 16, baseType: !90, size: 32)
!116 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !113, file: !2, line: 16, baseType: !109, size: 64, offset: 64)
!117 = !DIDerivedType(tag: DW_TAG_member, name: "ptr", scope: !113, file: !2, line: 16, baseType: !118, size: 64, offset: 128)
!118 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !97, size: 64)
!119 = !DIDerivedType(tag: DW_TAG_member, name: "j", scope: !113, file: !2, line: 16, baseType: !90, size: 32, offset: 192)
!120 = !DILocation(line: 23, column: 10, scope: !71)
!121 = !DILocation(line: 25, column: 3, scope: !71)
!122 = !DILocation(line: 25, column: 11, scope: !71)
!123 = !DILocation(line: 25, column: 10, scope: !71)
!124 = !DILocation(line: 26, column: 16, scope: !71)
!125 = !DILocation(line: 26, column: 12, scope: !71)
!126 = !DILocation(line: 26, column: 5, scope: !71)
!127 = !DILocation(line: 28, column: 18, scope: !128)
!128 = distinct !DILexicalBlock(scope: !71, file: !2, line: 26, column: 20)
!129 = !DILocation(line: 28, column: 11, scope: !128)
!130 = !DILocation(line: 28, column: 9, scope: !128)
!131 = !DILocation(line: 29, column: 29, scope: !128)
!132 = !DILocation(line: 29, column: 7, scope: !128)
!133 = !DILocation(line: 30, column: 7, scope: !128)
!134 = !DILocation(line: 32, column: 18, scope: !128)
!135 = !DILocation(line: 32, column: 11, scope: !128)
!136 = !DILocation(line: 32, column: 9, scope: !128)
!137 = !DILocation(line: 33, column: 26, scope: !128)
!138 = !DILocation(line: 33, column: 7, scope: !128)
!139 = !DILocation(line: 34, column: 7, scope: !128)
!140 = !DILocation(line: 36, column: 36, scope: !128)
!141 = !DILocation(line: 36, column: 29, scope: !128)
!142 = !DILocation(line: 36, column: 7, scope: !128)
!143 = !DILocation(line: 37, column: 7, scope: !128)
!144 = !DILocation(line: 39, column: 41, scope: !128)
!145 = !DILocation(line: 39, column: 34, scope: !128)
!146 = !DILocation(line: 39, column: 7, scope: !128)
!147 = !DILocation(line: 40, column: 7, scope: !128)
!148 = !DILocation(line: 44, column: 25, scope: !128)
!149 = !DILocation(line: 44, column: 18, scope: !128)
!150 = !DILocation(line: 44, column: 11, scope: !128)
!151 = !DILocation(line: 44, column: 9, scope: !128)
!152 = !DILocation(line: 45, column: 27, scope: !128)
!153 = !DILocation(line: 45, column: 7, scope: !128)
!154 = !DILocation(line: 46, column: 7, scope: !128)
!155 = !DILocation(line: 48, column: 19, scope: !128)
!156 = !DILocation(line: 48, column: 12, scope: !128)
!157 = !DILocation(line: 49, column: 39, scope: !128)
!158 = !DILocation(line: 49, column: 45, scope: !128)
!159 = !DILocation(line: 49, column: 42, scope: !128)
!160 = !DILocation(line: 49, column: 7, scope: !128)
!161 = !DILocation(line: 50, column: 7, scope: !128)
!162 = !DILocation(line: 52, column: 19, scope: !128)
!163 = !DILocation(line: 52, column: 12, scope: !128)
!164 = !DILocation(line: 53, column: 42, scope: !128)
!165 = !DILocation(line: 53, column: 48, scope: !128)
!166 = !DILocation(line: 53, column: 7, scope: !128)
!167 = !DILocation(line: 54, column: 7, scope: !128)
!168 = !DILocation(line: 56, column: 19, scope: !128)
!169 = !DILocation(line: 56, column: 12, scope: !128)
!170 = !DILocation(line: 57, column: 50, scope: !128)
!171 = !DILocation(line: 57, column: 56, scope: !128)
!172 = !DILocation(line: 57, column: 62, scope: !128)
!173 = !DILocation(line: 57, column: 66, scope: !128)
!174 = !DILocation(line: 57, column: 75, scope: !128)
!175 = !DILocation(line: 57, column: 7, scope: !128)
!176 = !DILocation(line: 58, column: 7, scope: !128)
!177 = distinct !{!177, !121, !178, !179}
!178 = !DILocation(line: 59, column: 5, scope: !71)
!179 = !{!"llvm.loop.mustprogress"}
!180 = !DILocation(line: 60, column: 10, scope: !71)
!181 = !DILocation(line: 60, column: 3, scope: !71)
!182 = !DILocation(line: 61, column: 1, scope: !71)
!183 = distinct !DISubprogram(name: "testVaListArg", scope: !2, file: !2, line: 63, type: !184, scopeLine: 63, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !60, retainedNodes: !84)
!184 = !DISubroutineType(types: !185)
!185 = !{null, !74, null}
!186 = !DILocalVariable(name: "fmt", arg: 1, scope: !183, file: !2, line: 63, type: !74)
!187 = !DILocation(line: 63, column: 26, scope: !183)
!188 = !DILocalVariable(name: "ap", scope: !183, file: !2, line: 64, type: !189)
!189 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !190, line: 12, baseType: !191)
!190 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "7bd78a282b99fcfe41a9e3c566d14f7d")
!191 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !2, baseType: !192)
!192 = !DICompositeType(tag: DW_TAG_array_type, baseType: !76, size: 192, elements: !193)
!193 = !{!194}
!194 = !DISubrange(count: 1)
!195 = !DILocation(line: 64, column: 11, scope: !183)
!196 = !DILocation(line: 65, column: 3, scope: !183)
!197 = !DILocation(line: 66, column: 8, scope: !183)
!198 = !DILocation(line: 66, column: 13, scope: !183)
!199 = !DILocation(line: 66, column: 3, scope: !183)
!200 = !DILocation(line: 67, column: 3, scope: !183)
!201 = !DILocation(line: 68, column: 1, scope: !183)
!202 = distinct !DISubprogram(name: "testVaCopyArg", scope: !2, file: !2, line: 70, type: !184, scopeLine: 70, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !60, retainedNodes: !84)
!203 = !DILocalVariable(name: "fmt", arg: 1, scope: !202, file: !2, line: 70, type: !74)
!204 = !DILocation(line: 70, column: 26, scope: !202)
!205 = !DILocalVariable(name: "ap", scope: !202, file: !2, line: 71, type: !189)
!206 = !DILocation(line: 71, column: 11, scope: !202)
!207 = !DILocalVariable(name: "aq", scope: !202, file: !2, line: 71, type: !189)
!208 = !DILocation(line: 71, column: 15, scope: !202)
!209 = !DILocation(line: 72, column: 3, scope: !202)
!210 = !DILocation(line: 73, column: 3, scope: !202)
!211 = !DILocation(line: 74, column: 8, scope: !202)
!212 = !DILocation(line: 74, column: 13, scope: !202)
!213 = !DILocation(line: 74, column: 3, scope: !202)
!214 = !DILocation(line: 75, column: 3, scope: !202)
!215 = !DILocation(line: 76, column: 3, scope: !202)
!216 = !DILocation(line: 77, column: 1, scope: !202)
!217 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 79, type: !218, scopeLine: 79, spFlags: DISPFlagDefinition, unit: !60, retainedNodes: !84)
!218 = !DISubroutineType(types: !219)
!219 = !{!90}
!220 = !DILocalVariable(name: "dw", scope: !217, file: !2, line: 80, type: !97)
!221 = !DILocation(line: 80, column: 10, scope: !217)
!222 = !DILocalVariable(name: "qw", scope: !217, file: !2, line: 81, type: !104)
!223 = !DILocation(line: 81, column: 13, scope: !217)
!224 = !DILocalVariable(name: "ls", scope: !217, file: !2, line: 82, type: !112)
!225 = !DILocation(line: 82, column: 10, scope: !217)
!226 = !DILocation(line: 82, column: 15, scope: !217)
!227 = !DILocation(line: 84, column: 3, scope: !217)
!228 = !DILocation(line: 85, column: 3, scope: !217)
!229 = !DILocation(line: 88, column: 3, scope: !217)
!230 = !DILocation(line: 89, column: 3, scope: !217)
!231 = !DILocation(line: 92, column: 3, scope: !217)
!232 = !DILocation(line: 93, column: 3, scope: !217)
!233 = !DILocation(line: 95, column: 3, scope: !217)
