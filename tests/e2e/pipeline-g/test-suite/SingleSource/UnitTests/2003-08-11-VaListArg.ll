; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-11-VaListArg.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local void @test(ptr noundef %0, ptr noundef %1) #0 !dbg !75 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i8, align 1
  %7 = alloca ptr, align 8
  %8 = alloca %struct.DWordS_struct, align 4
  %9 = alloca %struct.QuadWordS_struct, align 8
  %10 = alloca %struct.LargeS_struct, align 8
  %11 = alloca %struct.QuadWordS_struct, align 8
  store ptr %0, ptr %3, align 8, !tbaa !117
    #dbg_declare(ptr %3, !89, !DIExpression(), !120)
  store ptr %1, ptr %4, align 8, !tbaa !121
    #dbg_declare(ptr %4, !90, !DIExpression(), !123)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !124
    #dbg_declare(ptr %5, !91, !DIExpression(), !125)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !126
    #dbg_declare(ptr %6, !93, !DIExpression(), !127)
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !126
    #dbg_declare(ptr %7, !94, !DIExpression(), !128)
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !129
    #dbg_declare(ptr %8, !95, !DIExpression(), !130)
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !131
    #dbg_declare(ptr %9, !101, !DIExpression(), !132)
  call void @llvm.lifetime.start.p0(ptr %10) #5, !dbg !133
    #dbg_declare(ptr %10, !108, !DIExpression(), !134)
  br label %12, !dbg !135

12:                                               ; preds = %185, %2
  %13 = load ptr, ptr %3, align 8, !dbg !136, !tbaa !117
  %14 = load i8, ptr %13, align 1, !dbg !137, !tbaa !138
  %15 = icmp ne i8 %14, 0, !dbg !139
  br i1 %15, label %16, label %186, !dbg !140

16:                                               ; preds = %12
  %17 = load ptr, ptr %3, align 8, !dbg !141, !tbaa !117
  %18 = getelementptr inbounds nuw i8, ptr %17, i32 1, !dbg !142
  store ptr %18, ptr %3, align 8, !dbg !143, !tbaa !117
  %19 = load i8, ptr %17, align 1, !dbg !144, !tbaa !138
  %20 = sext i8 %19 to i32, !dbg !145
  switch i32 %20, label %185 [
    i32 115, label %21
    i32 105, label %40
    i32 100, label %59
    i32 108, label %77
    i32 99, label %95
    i32 68, label %116
    i32 81, label %138
    i32 76, label %169
  ], !dbg !146

21:                                               ; preds = %16
  %22 = load ptr, ptr %4, align 8, !dbg !147, !tbaa !121
  %23 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %22, i32 0, i32 0, !dbg !149
  %24 = load i32, ptr %23, align 8, !dbg !149
  %25 = icmp ule i32 %24, 40, !dbg !149
  br i1 %25, label %26, label %31, !dbg !149

26:                                               ; preds = %21
  %27 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %22, i32 0, i32 3, !dbg !149
  %28 = load ptr, ptr %27, align 8, !dbg !149
  %29 = getelementptr i8, ptr %28, i32 %24, !dbg !149
  %30 = add i32 %24, 8, !dbg !149
  store i32 %30, ptr %23, align 8, !dbg !149
  br label %35, !dbg !149

31:                                               ; preds = %21
  %32 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %22, i32 0, i32 2, !dbg !149
  %33 = load ptr, ptr %32, align 8, !dbg !149
  %34 = getelementptr i8, ptr %33, i32 8, !dbg !149
  store ptr %34, ptr %32, align 8, !dbg !149
  br label %35, !dbg !149

35:                                               ; preds = %31, %26
  %36 = phi ptr [ %29, %26 ], [ %33, %31 ], !dbg !149
  %37 = load ptr, ptr %36, align 8, !dbg !150, !tbaa !117
  store ptr %37, ptr %7, align 8, !dbg !151, !tbaa !117
  %38 = load ptr, ptr %7, align 8, !dbg !152, !tbaa !117
  %39 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef %38), !dbg !153
  br label %185, !dbg !154

40:                                               ; preds = %16
  %41 = load ptr, ptr %4, align 8, !dbg !155, !tbaa !121
  %42 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 0, !dbg !156
  %43 = load i32, ptr %42, align 8, !dbg !156
  %44 = icmp ule i32 %43, 40, !dbg !156
  br i1 %44, label %45, label %50, !dbg !156

45:                                               ; preds = %40
  %46 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 3, !dbg !156
  %47 = load ptr, ptr %46, align 8, !dbg !156
  %48 = getelementptr i8, ptr %47, i32 %43, !dbg !156
  %49 = add i32 %43, 8, !dbg !156
  store i32 %49, ptr %42, align 8, !dbg !156
  br label %54, !dbg !156

50:                                               ; preds = %40
  %51 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %41, i32 0, i32 2, !dbg !156
  %52 = load ptr, ptr %51, align 8, !dbg !156
  %53 = getelementptr i8, ptr %52, i32 8, !dbg !156
  store ptr %53, ptr %51, align 8, !dbg !156
  br label %54, !dbg !156

54:                                               ; preds = %50, %45
  %55 = phi ptr [ %48, %45 ], [ %52, %50 ], !dbg !156
  %56 = load i32, ptr %55, align 4, !dbg !157, !tbaa !158
  store i32 %56, ptr %5, align 4, !dbg !159, !tbaa !158
  %57 = load i32, ptr %5, align 4, !dbg !160, !tbaa !158
  %58 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %57), !dbg !161
  br label %185, !dbg !162

59:                                               ; preds = %16
  %60 = load ptr, ptr %4, align 8, !dbg !163, !tbaa !121
  %61 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %60, i32 0, i32 1, !dbg !164
  %62 = load i32, ptr %61, align 4, !dbg !164
  %63 = icmp ule i32 %62, 160, !dbg !164
  br i1 %63, label %64, label %69, !dbg !164

64:                                               ; preds = %59
  %65 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %60, i32 0, i32 3, !dbg !164
  %66 = load ptr, ptr %65, align 8, !dbg !164
  %67 = getelementptr i8, ptr %66, i32 %62, !dbg !164
  %68 = add i32 %62, 16, !dbg !164
  store i32 %68, ptr %61, align 4, !dbg !164
  br label %73, !dbg !164

69:                                               ; preds = %59
  %70 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %60, i32 0, i32 2, !dbg !164
  %71 = load ptr, ptr %70, align 8, !dbg !164
  %72 = getelementptr i8, ptr %71, i32 8, !dbg !164
  store ptr %72, ptr %70, align 8, !dbg !164
  br label %73, !dbg !164

73:                                               ; preds = %69, %64
  %74 = phi ptr [ %67, %64 ], [ %71, %69 ], !dbg !164
  %75 = load double, ptr %74, align 8, !dbg !164, !tbaa !165
  %76 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %75), !dbg !167
  br label %185, !dbg !168

77:                                               ; preds = %16
  %78 = load ptr, ptr %4, align 8, !dbg !169, !tbaa !121
  %79 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %78, i32 0, i32 0, !dbg !170
  %80 = load i32, ptr %79, align 8, !dbg !170
  %81 = icmp ule i32 %80, 40, !dbg !170
  br i1 %81, label %82, label %87, !dbg !170

82:                                               ; preds = %77
  %83 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %78, i32 0, i32 3, !dbg !170
  %84 = load ptr, ptr %83, align 8, !dbg !170
  %85 = getelementptr i8, ptr %84, i32 %80, !dbg !170
  %86 = add i32 %80, 8, !dbg !170
  store i32 %86, ptr %79, align 8, !dbg !170
  br label %91, !dbg !170

87:                                               ; preds = %77
  %88 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %78, i32 0, i32 2, !dbg !170
  %89 = load ptr, ptr %88, align 8, !dbg !170
  %90 = getelementptr i8, ptr %89, i32 8, !dbg !170
  store ptr %90, ptr %88, align 8, !dbg !170
  br label %91, !dbg !170

91:                                               ; preds = %87, %82
  %92 = phi ptr [ %85, %82 ], [ %89, %87 ], !dbg !170
  %93 = load i64, ptr %92, align 8, !dbg !170, !tbaa !171
  %94 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %93), !dbg !173
  br label %185, !dbg !174

95:                                               ; preds = %16
  %96 = load ptr, ptr %4, align 8, !dbg !175, !tbaa !121
  %97 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %96, i32 0, i32 0, !dbg !176
  %98 = load i32, ptr %97, align 8, !dbg !176
  %99 = icmp ule i32 %98, 40, !dbg !176
  br i1 %99, label %100, label %105, !dbg !176

100:                                              ; preds = %95
  %101 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %96, i32 0, i32 3, !dbg !176
  %102 = load ptr, ptr %101, align 8, !dbg !176
  %103 = getelementptr i8, ptr %102, i32 %98, !dbg !176
  %104 = add i32 %98, 8, !dbg !176
  store i32 %104, ptr %97, align 8, !dbg !176
  br label %109, !dbg !176

105:                                              ; preds = %95
  %106 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %96, i32 0, i32 2, !dbg !176
  %107 = load ptr, ptr %106, align 8, !dbg !176
  %108 = getelementptr i8, ptr %107, i32 8, !dbg !176
  store ptr %108, ptr %106, align 8, !dbg !176
  br label %109, !dbg !176

109:                                              ; preds = %105, %100
  %110 = phi ptr [ %103, %100 ], [ %107, %105 ], !dbg !176
  %111 = load i32, ptr %110, align 4, !dbg !177, !tbaa !158
  %112 = trunc i32 %111 to i8, !dbg !178
  store i8 %112, ptr %6, align 1, !dbg !179, !tbaa !138
  %113 = load i8, ptr %6, align 1, !dbg !180, !tbaa !138
  %114 = sext i8 %113 to i32, !dbg !180
  %115 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %114), !dbg !181
  br label %185, !dbg !182

116:                                              ; preds = %16
  %117 = load ptr, ptr %4, align 8, !dbg !183, !tbaa !121
  %118 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %117, i32 0, i32 0, !dbg !184
  %119 = load i32, ptr %118, align 8, !dbg !184
  %120 = icmp ule i32 %119, 40, !dbg !184
  br i1 %120, label %121, label %126, !dbg !184

121:                                              ; preds = %116
  %122 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %117, i32 0, i32 3, !dbg !184
  %123 = load ptr, ptr %122, align 8, !dbg !184
  %124 = getelementptr i8, ptr %123, i32 %119, !dbg !184
  %125 = add i32 %119, 8, !dbg !184
  store i32 %125, ptr %118, align 8, !dbg !184
  br label %130, !dbg !184

126:                                              ; preds = %116
  %127 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %117, i32 0, i32 2, !dbg !184
  %128 = load ptr, ptr %127, align 8, !dbg !184
  %129 = getelementptr i8, ptr %128, i32 8, !dbg !184
  store ptr %129, ptr %127, align 8, !dbg !184
  br label %130, !dbg !184

130:                                              ; preds = %126, %121
  %131 = phi ptr [ %124, %121 ], [ %128, %126 ], !dbg !184
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %8, ptr align 4 %131, i64 8, i1 false), !dbg !185, !tbaa.struct !186
  %132 = getelementptr inbounds nuw %struct.DWordS_struct, ptr %8, i32 0, i32 0, !dbg !187
  %133 = load i32, ptr %132, align 4, !dbg !187, !tbaa !188
  %134 = getelementptr inbounds nuw %struct.DWordS_struct, ptr %8, i32 0, i32 1, !dbg !190
  %135 = load i8, ptr %134, align 4, !dbg !190, !tbaa !191
  %136 = sext i8 %135 to i32, !dbg !192
  %137 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %133, i32 noundef %136), !dbg !193
  br label %185, !dbg !194

138:                                              ; preds = %16
  %139 = load ptr, ptr %4, align 8, !dbg !195, !tbaa !121
  %140 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %139, i32 0, i32 0, !dbg !196
  %141 = load i32, ptr %140, align 8, !dbg !196
  %142 = icmp ule i32 %141, 40, !dbg !196
  %143 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %139, i32 0, i32 1, !dbg !196
  %144 = load i32, ptr %143, align 4, !dbg !196
  %145 = icmp ule i32 %144, 160, !dbg !196
  %146 = and i1 %142, %145, !dbg !196
  br i1 %146, label %147, label %158, !dbg !196

147:                                              ; preds = %138
  %148 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %139, i32 0, i32 3, !dbg !196
  %149 = load ptr, ptr %148, align 8, !dbg !196
  %150 = getelementptr i8, ptr %149, i32 %141, !dbg !196
  %151 = getelementptr i8, ptr %149, i32 %144, !dbg !196
  %152 = load i32, ptr %150, align 4, !dbg !196
  %153 = getelementptr inbounds nuw { i32, double }, ptr %11, i32 0, i32 0, !dbg !196
  store i32 %152, ptr %153, align 8, !dbg !196
  %154 = load double, ptr %151, align 8, !dbg !196
  %155 = getelementptr inbounds nuw { i32, double }, ptr %11, i32 0, i32 1, !dbg !196
  store double %154, ptr %155, align 8, !dbg !196
  %156 = add i32 %141, 8, !dbg !196
  store i32 %156, ptr %140, align 8, !dbg !196
  %157 = add i32 %144, 16, !dbg !196
  store i32 %157, ptr %143, align 4, !dbg !196
  br label %162, !dbg !196

158:                                              ; preds = %138
  %159 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %139, i32 0, i32 2, !dbg !196
  %160 = load ptr, ptr %159, align 8, !dbg !196
  %161 = getelementptr i8, ptr %160, i32 16, !dbg !196
  store ptr %161, ptr %159, align 8, !dbg !196
  br label %162, !dbg !196

162:                                              ; preds = %158, %147
  %163 = phi ptr [ %11, %147 ], [ %160, %158 ], !dbg !196
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %9, ptr align 8 %163, i64 16, i1 false), !dbg !197, !tbaa.struct !198
  %164 = getelementptr inbounds nuw %struct.QuadWordS_struct, ptr %9, i32 0, i32 0, !dbg !199
  %165 = load i32, ptr %164, align 8, !dbg !199, !tbaa !200
  %166 = getelementptr inbounds nuw %struct.QuadWordS_struct, ptr %9, i32 0, i32 1, !dbg !202
  %167 = load double, ptr %166, align 8, !dbg !202, !tbaa !203
  %168 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %165, double noundef %167), !dbg !204
  br label %185, !dbg !205

169:                                              ; preds = %16
  %170 = load ptr, ptr %4, align 8, !dbg !206, !tbaa !121
  %171 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %170, i32 0, i32 2, !dbg !207
  %172 = load ptr, ptr %171, align 8, !dbg !207
  %173 = getelementptr i8, ptr %172, i32 32, !dbg !207
  store ptr %173, ptr %171, align 8, !dbg !207
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %10, ptr align 8 %172, i64 32, i1 false), !dbg !208, !tbaa.struct !209
  %174 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 0, !dbg !212
  %175 = load i32, ptr %174, align 8, !dbg !212, !tbaa !213
  %176 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 1, !dbg !215
  %177 = load double, ptr %176, align 8, !dbg !215, !tbaa !216
  %178 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 2, !dbg !217
  %179 = load ptr, ptr %178, align 8, !dbg !217, !tbaa !218
  %180 = icmp ne ptr %179, null, !dbg !219
  %181 = zext i1 %180 to i32, !dbg !219
  %182 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 3, !dbg !220
  %183 = load i32, ptr %182, align 8, !dbg !220, !tbaa !221
  %184 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %175, double noundef %177, i32 noundef %181, i32 noundef %183), !dbg !222
  br label %185, !dbg !223

185:                                              ; preds = %16, %169, %162, %130, %109, %91, %73, %54, %35
  br label %12, !dbg !135, !llvm.loop !224

186:                                              ; preds = %12
  %187 = load ptr, ptr %4, align 8, !dbg !227, !tbaa !121
  call void @llvm.va_end.p0(ptr %187), !dbg !228
  call void @llvm.lifetime.end.p0(ptr %10) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !229
  ret void, !dbg !230
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !231 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local void @testVaListArg(ptr noundef %0, ...) #0 !dbg !238 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  store ptr %0, ptr %2, align 8, !tbaa !117
    #dbg_declare(ptr %2, !242, !DIExpression(), !250)
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !251
    #dbg_declare(ptr %3, !243, !DIExpression(), !252)
  %4 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !253
  call void @llvm.va_start.p0(ptr %4), !dbg !253
  %5 = load ptr, ptr %2, align 8, !dbg !254, !tbaa !117
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !255
  call void @test(ptr noundef %5, ptr noundef %6), !dbg !256
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !257
  call void @llvm.va_end.p0(ptr %7), !dbg !257
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !258
  ret void, !dbg !259
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #3

; Function Attrs: nounwind uwtable
define dso_local void @testVaCopyArg(ptr noundef %0, ...) #0 !dbg !260 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca [1 x %struct.__va_list_tag], align 16
  store ptr %0, ptr %2, align 8, !tbaa !117
    #dbg_declare(ptr %2, !262, !DIExpression(), !265)
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !266
    #dbg_declare(ptr %3, !263, !DIExpression(), !267)
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !266
    #dbg_declare(ptr %4, !264, !DIExpression(), !268)
  %5 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !269
  call void @llvm.va_start.p0(ptr %5), !dbg !269
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !270
  %7 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !270
  call void @llvm.va_copy.p0(ptr %6, ptr %7), !dbg !270
  %8 = load ptr, ptr %2, align 8, !dbg !271, !tbaa !117
  %9 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !272
  call void @test(ptr noundef %8, ptr noundef %9), !dbg !273
  %10 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !274
  call void @llvm.va_end.p0(ptr %10), !dbg !274
  %11 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !275
  call void @llvm.va_end.p0(ptr %11), !dbg !275
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !276
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !276
  ret void, !dbg !277
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_copy.p0(ptr, ptr) #3

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !278 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.DWordS_struct, align 4
  %3 = alloca %struct.QuadWordS_struct, align 8
  %4 = alloca %struct.LargeS_struct, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !285
    #dbg_declare(ptr %2, !282, !DIExpression(), !286)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %2, ptr align 4 @__const.main.dw, i64 8, i1 false), !dbg !287
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !288
    #dbg_declare(ptr %3, !283, !DIExpression(), !289)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %3, ptr align 8 @__const.main.qw, i64 16, i1 false), !dbg !290
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !291
    #dbg_declare(ptr %4, !284, !DIExpression(), !292)
  %5 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 0, !dbg !293
  store i32 21, ptr %5, align 8, !dbg !294, !tbaa !213
  %6 = getelementptr i8, ptr %4, i64 4, !dbg !293
  call void @llvm.memset.p0.i64(ptr align 4 %6, i8 0, i64 4, i1 false), !dbg !293
  %7 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 1, !dbg !293
  store double 2.200000e+01, ptr %7, align 8, !dbg !294, !tbaa !216
  %8 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 2, !dbg !293
  store ptr %2, ptr %8, align 8, !dbg !294, !tbaa !218
  %9 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 3, !dbg !293
  store i32 23, ptr %9, align 8, !dbg !294, !tbaa !221
  %10 = getelementptr i8, ptr %4, i64 28, !dbg !293
  call void @llvm.memset.p0.i64(ptr align 4 %10, i8 0, i64 4, i1 false), !dbg !293
  call void (ptr, ...) @testVaListArg(ptr noundef @.str.8, ptr noundef @.str.9, ptr noundef @.str.10, i32 noundef -123, i32 noundef 97, i32 noundef 123, i32 noundef 6, i32 noundef 7, i32 noundef 8, i32 noundef 9, ptr noundef @.str.11), !dbg !295
  call void (ptr, ...) @testVaCopyArg(ptr noundef @.str.8, ptr noundef @.str.9, ptr noundef @.str.10, i32 noundef -123, i32 noundef 97, i32 noundef 123, i32 noundef 6, i32 noundef 7, i32 noundef 8, i32 noundef 9, ptr noundef @.str.11), !dbg !296
  call void (ptr, ...) @testVaListArg(ptr noundef @.str.12, double noundef 1.000000e+00, double noundef 2.000000e+00, i32 noundef 32764, i64 noundef 12345677823423), !dbg !297
  call void (ptr, ...) @testVaCopyArg(ptr noundef @.str.12, double noundef 1.000000e+00, double noundef 2.000000e+00, i32 noundef 32764, i64 noundef 12345677823423), !dbg !298
  %11 = load i64, ptr %2, align 4, !dbg !299
  %12 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 0, !dbg !299
  %13 = load i32, ptr %12, align 8, !dbg !299
  %14 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 1, !dbg !299
  %15 = load double, ptr %14, align 8, !dbg !299
  call void (ptr, ...) @testVaListArg(ptr noundef @.str.13, i64 %11, i32 %13, double %15, ptr noundef byval(%struct.LargeS_struct) align 8 %4), !dbg !299
  %16 = load i64, ptr %2, align 4, !dbg !300
  %17 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 0, !dbg !300
  %18 = load i32, ptr %17, align 8, !dbg !300
  %19 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 1, !dbg !300
  %20 = load double, ptr %19, align 8, !dbg !300
  call void (ptr, ...) @testVaCopyArg(ptr noundef @.str.13, i64 %16, i32 %18, double %20, ptr noundef byval(%struct.LargeS_struct) align 8 %4), !dbg !300
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !301
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !301
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !301
  ret i32 0, !dbg !302
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!60}
!llvm.module.flags = !{!64, !65, !66, !67, !68}
!llvm.ident = !{!69}
!llvm.errno.tbaa = !{!70}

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
!60 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !61, globals: !63, splitDebugInlining: false, nameTableKind: None)
!61 = !{!4, !62}
!62 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!63 = !{!0, !7, !12, !14, !19, !24, !29, !34, !39, !41, !46, !48, !53, !58}
!64 = !{i32 7, !"Dwarf Version", i32 5}
!65 = !{i32 2, !"Debug Info Version", i32 3}
!66 = !{i32 8, !"PIC Level", i32 2}
!67 = !{i32 7, !"PIE Level", i32 2}
!68 = !{i32 7, !"uwtable", i32 2}
!69 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!70 = !{!71, !72, i64 0}
!71 = !{!"__libc_errno", !72, i64 0}
!72 = !{!"int", !73, i64 0}
!73 = !{!"omnipotent char", !74, i64 0}
!74 = !{!"Simple C/C++ TBAA"}
!75 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 18, type: !76, scopeLine: 18, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !60, retainedNodes: !88, keyInstructions: true)
!76 = !DISubroutineType(types: !77)
!77 = !{null, !78, !79}
!78 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!79 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !80, size: 64)
!80 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !81)
!81 = !{!82, !84, !85, !87}
!82 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !80, file: !2, baseType: !83, size: 32)
!83 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!84 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !80, file: !2, baseType: !83, size: 32, offset: 32)
!85 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !80, file: !2, baseType: !86, size: 64, offset: 64)
!86 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!87 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !80, file: !2, baseType: !86, size: 64, offset: 128)
!88 = !{!89, !90, !91, !93, !94, !95, !101, !108}
!89 = !DILocalVariable(name: "fmt", arg: 1, scope: !75, file: !2, line: 18, type: !78)
!90 = !DILocalVariable(name: "ap", arg: 2, scope: !75, file: !2, line: 18, type: !79)
!91 = !DILocalVariable(name: "d", scope: !75, file: !2, line: 19, type: !92)
!92 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!93 = !DILocalVariable(name: "c", scope: !75, file: !2, line: 20, type: !4)
!94 = !DILocalVariable(name: "s", scope: !75, file: !2, line: 20, type: !78)
!95 = !DILocalVariable(name: "dw", scope: !75, file: !2, line: 21, type: !96)
!96 = !DIDerivedType(tag: DW_TAG_typedef, name: "DWordS", file: !2, line: 9, baseType: !97)
!97 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "DWordS_struct", file: !2, line: 9, size: 64, elements: !98)
!98 = !{!99, !100}
!99 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !97, file: !2, line: 9, baseType: !92, size: 32)
!100 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !97, file: !2, line: 9, baseType: !4, size: 8, offset: 32)
!101 = !DILocalVariable(name: "qw", scope: !75, file: !2, line: 22, type: !102)
!102 = !DIDerivedType(tag: DW_TAG_typedef, name: "QuadWordS", file: !2, line: 12, baseType: !103)
!103 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "QuadWordS_struct", file: !2, line: 12, size: 128, elements: !104)
!104 = !{!105, !106}
!105 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !103, file: !2, line: 12, baseType: !92, size: 32)
!106 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !103, file: !2, line: 12, baseType: !107, size: 64, offset: 64)
!107 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!108 = !DILocalVariable(name: "ls", scope: !75, file: !2, line: 23, type: !109)
!109 = !DIDerivedType(tag: DW_TAG_typedef, name: "LargeS", file: !2, line: 16, baseType: !110)
!110 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "LargeS_struct", file: !2, line: 16, size: 256, elements: !111)
!111 = !{!112, !113, !114, !116}
!112 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !110, file: !2, line: 16, baseType: !92, size: 32)
!113 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !110, file: !2, line: 16, baseType: !107, size: 64, offset: 64)
!114 = !DIDerivedType(tag: DW_TAG_member, name: "ptr", scope: !110, file: !2, line: 16, baseType: !115, size: 64, offset: 128)
!115 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !96, size: 64)
!116 = !DIDerivedType(tag: DW_TAG_member, name: "j", scope: !110, file: !2, line: 16, baseType: !92, size: 32, offset: 192)
!117 = !{!118, !118, i64 0}
!118 = !{!"p1 omnipotent char", !119, i64 0}
!119 = !{!"any pointer", !73, i64 0}
!120 = !DILocation(line: 18, column: 17, scope: !75)
!121 = !{!122, !122, i64 0}
!122 = !{!"p1 _ZTS13__va_list_tag", !119, i64 0}
!123 = !DILocation(line: 18, column: 30, scope: !75)
!124 = !DILocation(line: 19, column: 3, scope: !75)
!125 = !DILocation(line: 19, column: 7, scope: !75)
!126 = !DILocation(line: 20, column: 3, scope: !75)
!127 = !DILocation(line: 20, column: 8, scope: !75)
!128 = !DILocation(line: 20, column: 12, scope: !75)
!129 = !DILocation(line: 21, column: 3, scope: !75)
!130 = !DILocation(line: 21, column: 10, scope: !75)
!131 = !DILocation(line: 22, column: 3, scope: !75)
!132 = !DILocation(line: 22, column: 13, scope: !75)
!133 = !DILocation(line: 23, column: 3, scope: !75)
!134 = !DILocation(line: 23, column: 10, scope: !75)
!135 = !DILocation(line: 25, column: 3, scope: !75)
!136 = !DILocation(line: 25, column: 11, scope: !75)
!137 = !DILocation(line: 25, column: 10, scope: !75)
!138 = !{!73, !73, i64 0}
!139 = !DILocation(line: 25, column: 3, scope: !75, atomGroup: 1, atomRank: 1)
!140 = !DILocation(line: 25, column: 3, scope: !75, atomGroup: 2, atomRank: 1)
!141 = !DILocation(line: 26, column: 16, scope: !75)
!142 = !DILocation(line: 26, column: 16, scope: !75, atomGroup: 3, atomRank: 2)
!143 = !DILocation(line: 26, column: 16, scope: !75, atomGroup: 3, atomRank: 1)
!144 = !DILocation(line: 26, column: 12, scope: !75, atomGroup: 4, atomRank: 3)
!145 = !DILocation(line: 26, column: 12, scope: !75, atomGroup: 4, atomRank: 2)
!146 = !DILocation(line: 26, column: 5, scope: !75, atomGroup: 4, atomRank: 1)
!147 = !DILocation(line: 28, column: 18, scope: !148)
!148 = distinct !DILexicalBlock(scope: !75, file: !2, line: 26, column: 20)
!149 = !DILocation(line: 28, column: 11, scope: !148)
!150 = !DILocation(line: 28, column: 11, scope: !148, atomGroup: 5, atomRank: 2)
!151 = !DILocation(line: 28, column: 9, scope: !148, atomGroup: 5, atomRank: 1)
!152 = !DILocation(line: 29, column: 29, scope: !148)
!153 = !DILocation(line: 29, column: 7, scope: !148)
!154 = !DILocation(line: 30, column: 7, scope: !148, atomGroup: 6, atomRank: 1)
!155 = !DILocation(line: 32, column: 18, scope: !148)
!156 = !DILocation(line: 32, column: 11, scope: !148)
!157 = !DILocation(line: 32, column: 11, scope: !148, atomGroup: 7, atomRank: 2)
!158 = !{!72, !72, i64 0}
!159 = !DILocation(line: 32, column: 9, scope: !148, atomGroup: 7, atomRank: 1)
!160 = !DILocation(line: 33, column: 26, scope: !148)
!161 = !DILocation(line: 33, column: 7, scope: !148)
!162 = !DILocation(line: 34, column: 7, scope: !148, atomGroup: 8, atomRank: 1)
!163 = !DILocation(line: 36, column: 36, scope: !148)
!164 = !DILocation(line: 36, column: 29, scope: !148)
!165 = !{!166, !166, i64 0}
!166 = !{!"double", !73, i64 0}
!167 = !DILocation(line: 36, column: 7, scope: !148)
!168 = !DILocation(line: 37, column: 7, scope: !148, atomGroup: 9, atomRank: 1)
!169 = !DILocation(line: 39, column: 41, scope: !148)
!170 = !DILocation(line: 39, column: 34, scope: !148)
!171 = !{!172, !172, i64 0}
!172 = !{!"long long", !73, i64 0}
!173 = !DILocation(line: 39, column: 7, scope: !148)
!174 = !DILocation(line: 40, column: 7, scope: !148, atomGroup: 10, atomRank: 1)
!175 = !DILocation(line: 44, column: 25, scope: !148)
!176 = !DILocation(line: 44, column: 18, scope: !148)
!177 = !DILocation(line: 44, column: 18, scope: !148, atomGroup: 11, atomRank: 3)
!178 = !DILocation(line: 44, column: 11, scope: !148, atomGroup: 11, atomRank: 2)
!179 = !DILocation(line: 44, column: 9, scope: !148, atomGroup: 11, atomRank: 1)
!180 = !DILocation(line: 45, column: 27, scope: !148)
!181 = !DILocation(line: 45, column: 7, scope: !148)
!182 = !DILocation(line: 46, column: 7, scope: !148, atomGroup: 12, atomRank: 1)
!183 = !DILocation(line: 48, column: 19, scope: !148)
!184 = !DILocation(line: 48, column: 12, scope: !148)
!185 = !DILocation(line: 48, column: 12, scope: !148, atomGroup: 13, atomRank: 1)
!186 = !{i64 0, i64 4, !158, i64 4, i64 1, !138}
!187 = !DILocation(line: 49, column: 39, scope: !148)
!188 = !{!189, !72, i64 0}
!189 = !{!"DWordS_struct", !72, i64 0, !73, i64 4}
!190 = !DILocation(line: 49, column: 45, scope: !148)
!191 = !{!189, !73, i64 4}
!192 = !DILocation(line: 49, column: 42, scope: !148)
!193 = !DILocation(line: 49, column: 7, scope: !148)
!194 = !DILocation(line: 50, column: 7, scope: !148, atomGroup: 14, atomRank: 1)
!195 = !DILocation(line: 52, column: 19, scope: !148)
!196 = !DILocation(line: 52, column: 12, scope: !148)
!197 = !DILocation(line: 52, column: 12, scope: !148, atomGroup: 15, atomRank: 1)
!198 = !{i64 0, i64 4, !158, i64 8, i64 8, !165}
!199 = !DILocation(line: 53, column: 42, scope: !148)
!200 = !{!201, !72, i64 0}
!201 = !{!"QuadWordS_struct", !72, i64 0, !166, i64 8}
!202 = !DILocation(line: 53, column: 48, scope: !148)
!203 = !{!201, !166, i64 8}
!204 = !DILocation(line: 53, column: 7, scope: !148)
!205 = !DILocation(line: 54, column: 7, scope: !148, atomGroup: 16, atomRank: 1)
!206 = !DILocation(line: 56, column: 19, scope: !148)
!207 = !DILocation(line: 56, column: 12, scope: !148)
!208 = !DILocation(line: 56, column: 12, scope: !148, atomGroup: 17, atomRank: 1)
!209 = !{i64 0, i64 4, !158, i64 8, i64 8, !165, i64 16, i64 8, !210, i64 24, i64 4, !158}
!210 = !{!211, !211, i64 0}
!211 = !{!"p1 _ZTS13DWordS_struct", !119, i64 0}
!212 = !DILocation(line: 57, column: 50, scope: !148)
!213 = !{!214, !72, i64 0}
!214 = !{!"LargeS_struct", !72, i64 0, !166, i64 8, !211, i64 16, !72, i64 24}
!215 = !DILocation(line: 57, column: 56, scope: !148)
!216 = !{!214, !166, i64 8}
!217 = !DILocation(line: 57, column: 62, scope: !148)
!218 = !{!214, !211, i64 16}
!219 = !DILocation(line: 57, column: 66, scope: !148)
!220 = !DILocation(line: 57, column: 75, scope: !148)
!221 = !{!214, !72, i64 24}
!222 = !DILocation(line: 57, column: 7, scope: !148)
!223 = !DILocation(line: 58, column: 7, scope: !148, atomGroup: 18, atomRank: 1)
!224 = distinct !{!224, !135, !225, !226}
!225 = !DILocation(line: 59, column: 5, scope: !75)
!226 = !{!"llvm.loop.mustprogress"}
!227 = !DILocation(line: 60, column: 10, scope: !75)
!228 = !DILocation(line: 60, column: 3, scope: !75)
!229 = !DILocation(line: 61, column: 1, scope: !75)
!230 = !DILocation(line: 61, column: 1, scope: !75, atomGroup: 19, atomRank: 1)
!231 = !DISubprogram(name: "printf", scope: !232, file: !232, line: 370, type: !233, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!232 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!233 = !DISubroutineType(types: !234)
!234 = !{!92, !235, null}
!235 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !236)
!236 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !237, size: 64)
!237 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!238 = distinct !DISubprogram(name: "testVaListArg", scope: !2, file: !2, line: 63, type: !239, scopeLine: 63, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !60, retainedNodes: !241, keyInstructions: true)
!239 = !DISubroutineType(types: !240)
!240 = !{null, !78, null}
!241 = !{!242, !243}
!242 = !DILocalVariable(name: "fmt", arg: 1, scope: !238, file: !2, line: 63, type: !78)
!243 = !DILocalVariable(name: "ap", scope: !238, file: !2, line: 64, type: !244)
!244 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !245, line: 12, baseType: !246)
!245 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "7bd78a282b99fcfe41a9e3c566d14f7d")
!246 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !2, baseType: !247)
!247 = !DICompositeType(tag: DW_TAG_array_type, baseType: !80, size: 192, elements: !248)
!248 = !{!249}
!249 = !DISubrange(count: 1)
!250 = !DILocation(line: 63, column: 26, scope: !238)
!251 = !DILocation(line: 64, column: 3, scope: !238)
!252 = !DILocation(line: 64, column: 11, scope: !238)
!253 = !DILocation(line: 65, column: 3, scope: !238)
!254 = !DILocation(line: 66, column: 8, scope: !238)
!255 = !DILocation(line: 66, column: 13, scope: !238)
!256 = !DILocation(line: 66, column: 3, scope: !238)
!257 = !DILocation(line: 67, column: 3, scope: !238)
!258 = !DILocation(line: 68, column: 1, scope: !238)
!259 = !DILocation(line: 68, column: 1, scope: !238, atomGroup: 1, atomRank: 1)
!260 = distinct !DISubprogram(name: "testVaCopyArg", scope: !2, file: !2, line: 70, type: !239, scopeLine: 70, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !60, retainedNodes: !261, keyInstructions: true)
!261 = !{!262, !263, !264}
!262 = !DILocalVariable(name: "fmt", arg: 1, scope: !260, file: !2, line: 70, type: !78)
!263 = !DILocalVariable(name: "ap", scope: !260, file: !2, line: 71, type: !244)
!264 = !DILocalVariable(name: "aq", scope: !260, file: !2, line: 71, type: !244)
!265 = !DILocation(line: 70, column: 26, scope: !260)
!266 = !DILocation(line: 71, column: 3, scope: !260)
!267 = !DILocation(line: 71, column: 11, scope: !260)
!268 = !DILocation(line: 71, column: 15, scope: !260)
!269 = !DILocation(line: 72, column: 3, scope: !260)
!270 = !DILocation(line: 73, column: 3, scope: !260)
!271 = !DILocation(line: 74, column: 8, scope: !260)
!272 = !DILocation(line: 74, column: 13, scope: !260)
!273 = !DILocation(line: 74, column: 3, scope: !260)
!274 = !DILocation(line: 75, column: 3, scope: !260)
!275 = !DILocation(line: 76, column: 3, scope: !260)
!276 = !DILocation(line: 77, column: 1, scope: !260)
!277 = !DILocation(line: 77, column: 1, scope: !260, atomGroup: 1, atomRank: 1)
!278 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 79, type: !279, scopeLine: 79, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !60, retainedNodes: !281, keyInstructions: true)
!279 = !DISubroutineType(types: !280)
!280 = !{!92}
!281 = !{!282, !283, !284}
!282 = !DILocalVariable(name: "dw", scope: !278, file: !2, line: 80, type: !96)
!283 = !DILocalVariable(name: "qw", scope: !278, file: !2, line: 81, type: !102)
!284 = !DILocalVariable(name: "ls", scope: !278, file: !2, line: 82, type: !109)
!285 = !DILocation(line: 80, column: 3, scope: !278)
!286 = !DILocation(line: 80, column: 10, scope: !278)
!287 = !DILocation(line: 80, column: 10, scope: !278, atomGroup: 1, atomRank: 1)
!288 = !DILocation(line: 81, column: 3, scope: !278)
!289 = !DILocation(line: 81, column: 13, scope: !278)
!290 = !DILocation(line: 81, column: 13, scope: !278, atomGroup: 2, atomRank: 1)
!291 = !DILocation(line: 82, column: 3, scope: !278)
!292 = !DILocation(line: 82, column: 10, scope: !278)
!293 = !DILocation(line: 82, column: 15, scope: !278)
!294 = !DILocation(line: 82, column: 15, scope: !278, atomGroup: 3, atomRank: 1)
!295 = !DILocation(line: 84, column: 3, scope: !278)
!296 = !DILocation(line: 85, column: 3, scope: !278)
!297 = !DILocation(line: 88, column: 3, scope: !278)
!298 = !DILocation(line: 89, column: 3, scope: !278)
!299 = !DILocation(line: 92, column: 3, scope: !278)
!300 = !DILocation(line: 93, column: 3, scope: !278)
!301 = !DILocation(line: 96, column: 1, scope: !278)
!302 = !DILocation(line: 95, column: 3, scope: !278, atomGroup: 5, atomRank: 1)
