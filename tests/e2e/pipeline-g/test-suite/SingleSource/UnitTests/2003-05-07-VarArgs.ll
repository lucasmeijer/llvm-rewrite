; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-07-VarArgs.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-07-VarArgs.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-07-VarArgs.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }
%struct.DWordS_struct = type { i32, i8 }
%struct.QuadWordS_struct = type { i32, double }
%struct.LargeS_struct = type { i32, double, ptr, i32 }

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
define dso_local void @test(ptr noundef %0, ...) #0 !dbg !75 {
  %2 = alloca ptr, align 8
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca [1 x %struct.__va_list_tag], align 16
  %5 = alloca i32, align 4
  %6 = alloca i8, align 1
  %7 = alloca ptr, align 8
  %8 = alloca %struct.DWordS_struct, align 4
  %9 = alloca %struct.QuadWordS_struct, align 8
  %10 = alloca %struct.LargeS_struct, align 8
  %11 = alloca %struct.QuadWordS_struct, align 8
  store ptr %0, ptr %2, align 8, !tbaa !123
    #dbg_declare(ptr %2, !80, !DIExpression(), !126)
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !127
    #dbg_declare(ptr %3, !81, !DIExpression(), !128)
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !127
    #dbg_declare(ptr %4, !96, !DIExpression(), !129)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !130
    #dbg_declare(ptr %5, !97, !DIExpression(), !131)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !132
    #dbg_declare(ptr %6, !99, !DIExpression(), !133)
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !132
    #dbg_declare(ptr %7, !100, !DIExpression(), !134)
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !135
    #dbg_declare(ptr %8, !101, !DIExpression(), !136)
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !137
    #dbg_declare(ptr %9, !107, !DIExpression(), !138)
  call void @llvm.lifetime.start.p0(ptr %10) #5, !dbg !139
    #dbg_declare(ptr %10, !114, !DIExpression(), !140)
  %12 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !141
  call void @llvm.va_start.p0(ptr %12), !dbg !141
  %13 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !142
  %14 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !142
  call void @llvm.va_copy.p0(ptr %13, ptr %14), !dbg !142
  %15 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %4, i64 0, i64 0, !dbg !143
  call void @llvm.va_end.p0(ptr %15), !dbg !143
  br label %16, !dbg !144

16:                                               ; preds = %189, %1
  %17 = load ptr, ptr %2, align 8, !dbg !145, !tbaa !123
  %18 = load i8, ptr %17, align 1, !dbg !146, !tbaa !147
  %19 = icmp ne i8 %18, 0, !dbg !148
  br i1 %19, label %20, label %190, !dbg !149

20:                                               ; preds = %16
  %21 = load ptr, ptr %2, align 8, !dbg !150, !tbaa !123
  %22 = getelementptr inbounds nuw i8, ptr %21, i32 1, !dbg !151
  store ptr %22, ptr %2, align 8, !dbg !152, !tbaa !123
  %23 = load i8, ptr %21, align 1, !dbg !153, !tbaa !147
  %24 = sext i8 %23 to i32, !dbg !154
  switch i32 %24, label %189 [
    i32 115, label %25
    i32 105, label %44
    i32 100, label %63
    i32 108, label %81
    i32 99, label %99
    i32 68, label %120
    i32 81, label %142
    i32 76, label %173
  ], !dbg !155

25:                                               ; preds = %20
  %26 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !156
  %27 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %26, i32 0, i32 0, !dbg !156
  %28 = load i32, ptr %27, align 16, !dbg !156
  %29 = icmp ule i32 %28, 40, !dbg !156
  br i1 %29, label %30, label %35, !dbg !156

30:                                               ; preds = %25
  %31 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %26, i32 0, i32 3, !dbg !156
  %32 = load ptr, ptr %31, align 16, !dbg !156
  %33 = getelementptr i8, ptr %32, i32 %28, !dbg !156
  %34 = add i32 %28, 8, !dbg !156
  store i32 %34, ptr %27, align 16, !dbg !156
  br label %39, !dbg !156

35:                                               ; preds = %25
  %36 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %26, i32 0, i32 2, !dbg !156
  %37 = load ptr, ptr %36, align 8, !dbg !156
  %38 = getelementptr i8, ptr %37, i32 8, !dbg !156
  store ptr %38, ptr %36, align 8, !dbg !156
  br label %39, !dbg !156

39:                                               ; preds = %35, %30
  %40 = phi ptr [ %33, %30 ], [ %37, %35 ], !dbg !156
  %41 = load ptr, ptr %40, align 8, !dbg !158, !tbaa !123
  store ptr %41, ptr %7, align 8, !dbg !159, !tbaa !123
  %42 = load ptr, ptr %7, align 8, !dbg !160, !tbaa !123
  %43 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef %42), !dbg !161
  br label %189, !dbg !162

44:                                               ; preds = %20
  %45 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !163
  %46 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %45, i32 0, i32 0, !dbg !163
  %47 = load i32, ptr %46, align 16, !dbg !163
  %48 = icmp ule i32 %47, 40, !dbg !163
  br i1 %48, label %49, label %54, !dbg !163

49:                                               ; preds = %44
  %50 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %45, i32 0, i32 3, !dbg !163
  %51 = load ptr, ptr %50, align 16, !dbg !163
  %52 = getelementptr i8, ptr %51, i32 %47, !dbg !163
  %53 = add i32 %47, 8, !dbg !163
  store i32 %53, ptr %46, align 16, !dbg !163
  br label %58, !dbg !163

54:                                               ; preds = %44
  %55 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %45, i32 0, i32 2, !dbg !163
  %56 = load ptr, ptr %55, align 8, !dbg !163
  %57 = getelementptr i8, ptr %56, i32 8, !dbg !163
  store ptr %57, ptr %55, align 8, !dbg !163
  br label %58, !dbg !163

58:                                               ; preds = %54, %49
  %59 = phi ptr [ %52, %49 ], [ %56, %54 ], !dbg !163
  %60 = load i32, ptr %59, align 4, !dbg !164, !tbaa !165
  store i32 %60, ptr %5, align 4, !dbg !166, !tbaa !165
  %61 = load i32, ptr %5, align 4, !dbg !167, !tbaa !165
  %62 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %61), !dbg !168
  br label %189, !dbg !169

63:                                               ; preds = %20
  %64 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !170
  %65 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %64, i32 0, i32 1, !dbg !170
  %66 = load i32, ptr %65, align 4, !dbg !170
  %67 = icmp ule i32 %66, 160, !dbg !170
  br i1 %67, label %68, label %73, !dbg !170

68:                                               ; preds = %63
  %69 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %64, i32 0, i32 3, !dbg !170
  %70 = load ptr, ptr %69, align 16, !dbg !170
  %71 = getelementptr i8, ptr %70, i32 %66, !dbg !170
  %72 = add i32 %66, 16, !dbg !170
  store i32 %72, ptr %65, align 4, !dbg !170
  br label %77, !dbg !170

73:                                               ; preds = %63
  %74 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %64, i32 0, i32 2, !dbg !170
  %75 = load ptr, ptr %74, align 8, !dbg !170
  %76 = getelementptr i8, ptr %75, i32 8, !dbg !170
  store ptr %76, ptr %74, align 8, !dbg !170
  br label %77, !dbg !170

77:                                               ; preds = %73, %68
  %78 = phi ptr [ %71, %68 ], [ %75, %73 ], !dbg !170
  %79 = load double, ptr %78, align 8, !dbg !170, !tbaa !171
  %80 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %79), !dbg !173
  br label %189, !dbg !174

81:                                               ; preds = %20
  %82 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !175
  %83 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %82, i32 0, i32 0, !dbg !175
  %84 = load i32, ptr %83, align 16, !dbg !175
  %85 = icmp ule i32 %84, 40, !dbg !175
  br i1 %85, label %86, label %91, !dbg !175

86:                                               ; preds = %81
  %87 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %82, i32 0, i32 3, !dbg !175
  %88 = load ptr, ptr %87, align 16, !dbg !175
  %89 = getelementptr i8, ptr %88, i32 %84, !dbg !175
  %90 = add i32 %84, 8, !dbg !175
  store i32 %90, ptr %83, align 16, !dbg !175
  br label %95, !dbg !175

91:                                               ; preds = %81
  %92 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %82, i32 0, i32 2, !dbg !175
  %93 = load ptr, ptr %92, align 8, !dbg !175
  %94 = getelementptr i8, ptr %93, i32 8, !dbg !175
  store ptr %94, ptr %92, align 8, !dbg !175
  br label %95, !dbg !175

95:                                               ; preds = %91, %86
  %96 = phi ptr [ %89, %86 ], [ %93, %91 ], !dbg !175
  %97 = load i64, ptr %96, align 8, !dbg !175, !tbaa !176
  %98 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %97), !dbg !178
  br label %189, !dbg !179

99:                                               ; preds = %20
  %100 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !180
  %101 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %100, i32 0, i32 0, !dbg !180
  %102 = load i32, ptr %101, align 16, !dbg !180
  %103 = icmp ule i32 %102, 40, !dbg !180
  br i1 %103, label %104, label %109, !dbg !180

104:                                              ; preds = %99
  %105 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %100, i32 0, i32 3, !dbg !180
  %106 = load ptr, ptr %105, align 16, !dbg !180
  %107 = getelementptr i8, ptr %106, i32 %102, !dbg !180
  %108 = add i32 %102, 8, !dbg !180
  store i32 %108, ptr %101, align 16, !dbg !180
  br label %113, !dbg !180

109:                                              ; preds = %99
  %110 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %100, i32 0, i32 2, !dbg !180
  %111 = load ptr, ptr %110, align 8, !dbg !180
  %112 = getelementptr i8, ptr %111, i32 8, !dbg !180
  store ptr %112, ptr %110, align 8, !dbg !180
  br label %113, !dbg !180

113:                                              ; preds = %109, %104
  %114 = phi ptr [ %107, %104 ], [ %111, %109 ], !dbg !180
  %115 = load i32, ptr %114, align 4, !dbg !181, !tbaa !165
  %116 = trunc i32 %115 to i8, !dbg !182
  store i8 %116, ptr %6, align 1, !dbg !183, !tbaa !147
  %117 = load i8, ptr %6, align 1, !dbg !184, !tbaa !147
  %118 = sext i8 %117 to i32, !dbg !184
  %119 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %118), !dbg !185
  br label %189, !dbg !186

120:                                              ; preds = %20
  %121 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !187
  %122 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %121, i32 0, i32 0, !dbg !187
  %123 = load i32, ptr %122, align 16, !dbg !187
  %124 = icmp ule i32 %123, 40, !dbg !187
  br i1 %124, label %125, label %130, !dbg !187

125:                                              ; preds = %120
  %126 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %121, i32 0, i32 3, !dbg !187
  %127 = load ptr, ptr %126, align 16, !dbg !187
  %128 = getelementptr i8, ptr %127, i32 %123, !dbg !187
  %129 = add i32 %123, 8, !dbg !187
  store i32 %129, ptr %122, align 16, !dbg !187
  br label %134, !dbg !187

130:                                              ; preds = %120
  %131 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %121, i32 0, i32 2, !dbg !187
  %132 = load ptr, ptr %131, align 8, !dbg !187
  %133 = getelementptr i8, ptr %132, i32 8, !dbg !187
  store ptr %133, ptr %131, align 8, !dbg !187
  br label %134, !dbg !187

134:                                              ; preds = %130, %125
  %135 = phi ptr [ %128, %125 ], [ %132, %130 ], !dbg !187
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %8, ptr align 4 %135, i64 8, i1 false), !dbg !188, !tbaa.struct !189
  %136 = getelementptr inbounds nuw %struct.DWordS_struct, ptr %8, i32 0, i32 0, !dbg !190
  %137 = load i32, ptr %136, align 4, !dbg !190, !tbaa !191
  %138 = getelementptr inbounds nuw %struct.DWordS_struct, ptr %8, i32 0, i32 1, !dbg !193
  %139 = load i8, ptr %138, align 4, !dbg !193, !tbaa !194
  %140 = sext i8 %139 to i32, !dbg !195
  %141 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %137, i32 noundef %140), !dbg !196
  br label %189, !dbg !197

142:                                              ; preds = %20
  %143 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !198
  %144 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %143, i32 0, i32 0, !dbg !198
  %145 = load i32, ptr %144, align 16, !dbg !198
  %146 = icmp ule i32 %145, 40, !dbg !198
  %147 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %143, i32 0, i32 1, !dbg !198
  %148 = load i32, ptr %147, align 4, !dbg !198
  %149 = icmp ule i32 %148, 160, !dbg !198
  %150 = and i1 %146, %149, !dbg !198
  br i1 %150, label %151, label %162, !dbg !198

151:                                              ; preds = %142
  %152 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %143, i32 0, i32 3, !dbg !198
  %153 = load ptr, ptr %152, align 16, !dbg !198
  %154 = getelementptr i8, ptr %153, i32 %145, !dbg !198
  %155 = getelementptr i8, ptr %153, i32 %148, !dbg !198
  %156 = load i32, ptr %154, align 4, !dbg !198
  %157 = getelementptr inbounds nuw { i32, double }, ptr %11, i32 0, i32 0, !dbg !198
  store i32 %156, ptr %157, align 8, !dbg !198
  %158 = load double, ptr %155, align 8, !dbg !198
  %159 = getelementptr inbounds nuw { i32, double }, ptr %11, i32 0, i32 1, !dbg !198
  store double %158, ptr %159, align 8, !dbg !198
  %160 = add i32 %145, 8, !dbg !198
  store i32 %160, ptr %144, align 16, !dbg !198
  %161 = add i32 %148, 16, !dbg !198
  store i32 %161, ptr %147, align 4, !dbg !198
  br label %166, !dbg !198

162:                                              ; preds = %142
  %163 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %143, i32 0, i32 2, !dbg !198
  %164 = load ptr, ptr %163, align 8, !dbg !198
  %165 = getelementptr i8, ptr %164, i32 16, !dbg !198
  store ptr %165, ptr %163, align 8, !dbg !198
  br label %166, !dbg !198

166:                                              ; preds = %162, %151
  %167 = phi ptr [ %11, %151 ], [ %164, %162 ], !dbg !198
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %9, ptr align 8 %167, i64 16, i1 false), !dbg !199, !tbaa.struct !200
  %168 = getelementptr inbounds nuw %struct.QuadWordS_struct, ptr %9, i32 0, i32 0, !dbg !201
  %169 = load i32, ptr %168, align 8, !dbg !201, !tbaa !202
  %170 = getelementptr inbounds nuw %struct.QuadWordS_struct, ptr %9, i32 0, i32 1, !dbg !204
  %171 = load double, ptr %170, align 8, !dbg !204, !tbaa !205
  %172 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %169, double noundef %171), !dbg !206
  br label %189, !dbg !207

173:                                              ; preds = %20
  %174 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !208
  %175 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %174, i32 0, i32 2, !dbg !208
  %176 = load ptr, ptr %175, align 8, !dbg !208
  %177 = getelementptr i8, ptr %176, i32 32, !dbg !208
  store ptr %177, ptr %175, align 8, !dbg !208
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %10, ptr align 8 %176, i64 32, i1 false), !dbg !209, !tbaa.struct !210
  %178 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 0, !dbg !213
  %179 = load i32, ptr %178, align 8, !dbg !213, !tbaa !214
  %180 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 1, !dbg !216
  %181 = load double, ptr %180, align 8, !dbg !216, !tbaa !217
  %182 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 2, !dbg !218
  %183 = load ptr, ptr %182, align 8, !dbg !218, !tbaa !219
  %184 = icmp ne ptr %183, null, !dbg !220
  %185 = zext i1 %184 to i32, !dbg !220
  %186 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %10, i32 0, i32 3, !dbg !221
  %187 = load i32, ptr %186, align 8, !dbg !221, !tbaa !222
  %188 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %179, double noundef %181, i32 noundef %185, i32 noundef %187), !dbg !223
  br label %189, !dbg !224

189:                                              ; preds = %20, %173, %166, %134, %113, %95, %77, %58, %39
  br label %16, !dbg !144, !llvm.loop !225

190:                                              ; preds = %16
  %191 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !228
  call void @llvm.va_end.p0(ptr %191), !dbg !228
  call void @llvm.lifetime.end.p0(ptr %10) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !229
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !229
  ret void, !dbg !230
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_copy.p0(ptr, ptr) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #2

declare !dbg !231 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !238 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.DWordS_struct, align 4
  %3 = alloca %struct.QuadWordS_struct, align 8
  %4 = alloca %struct.LargeS_struct, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !245
    #dbg_declare(ptr %2, !242, !DIExpression(), !246)
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %2, ptr align 4 @__const.main.dw, i64 8, i1 false), !dbg !247
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !248
    #dbg_declare(ptr %3, !243, !DIExpression(), !249)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %3, ptr align 8 @__const.main.qw, i64 16, i1 false), !dbg !250
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !251
    #dbg_declare(ptr %4, !244, !DIExpression(), !252)
  %5 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 0, !dbg !253
  store i32 21, ptr %5, align 8, !dbg !254, !tbaa !214
  %6 = getelementptr i8, ptr %4, i64 4, !dbg !253
  call void @llvm.memset.p0.i64(ptr align 4 %6, i8 0, i64 4, i1 false), !dbg !253
  %7 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 1, !dbg !253
  store double 2.200000e+01, ptr %7, align 8, !dbg !254, !tbaa !217
  %8 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 2, !dbg !253
  store ptr %2, ptr %8, align 8, !dbg !254, !tbaa !219
  %9 = getelementptr inbounds nuw %struct.LargeS_struct, ptr %4, i32 0, i32 3, !dbg !253
  store i32 23, ptr %9, align 8, !dbg !254, !tbaa !222
  %10 = getelementptr i8, ptr %4, i64 28, !dbg !253
  call void @llvm.memset.p0.i64(ptr align 4 %10, i8 0, i64 4, i1 false), !dbg !253
  call void (ptr, ...) @test(ptr noundef @.str.8, ptr noundef @.str.9, ptr noundef @.str.10, i32 noundef -123, i32 noundef 97, i32 noundef 123, i32 noundef 6, i32 noundef 7, i32 noundef 8, i32 noundef 9, ptr noundef @.str.11), !dbg !255
  call void (ptr, ...) @test(ptr noundef @.str.12, double noundef 1.000000e+00, double noundef 2.000000e+00, i32 noundef 32764, i64 noundef 12345677823423), !dbg !256
  %11 = load i64, ptr %2, align 4, !dbg !257
  %12 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 0, !dbg !257
  %13 = load i32, ptr %12, align 8, !dbg !257
  %14 = getelementptr inbounds nuw { i32, double }, ptr %3, i32 0, i32 1, !dbg !257
  %15 = load double, ptr %14, align 8, !dbg !257
  call void (ptr, ...) @test(ptr noundef @.str.13, i64 %11, i32 %13, double %15, ptr noundef byval(%struct.LargeS_struct) align 8 %4), !dbg !257
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !258
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !258
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !258
  ret i32 0, !dbg !259
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!60}
!llvm.module.flags = !{!64, !65, !66, !67, !68}
!llvm.ident = !{!69}
!llvm.errno.tbaa = !{!70}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 31, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-05-07-VarArgs.c", directory: ".", checksumkind: CSK_MD5, checksum: "b4a801bb777960d6c1c438d3129d4fee")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 35, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 8)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 38, type: !3, isLocal: true, isDefinition: true)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !2, line: 41, type: !16, isLocal: true, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 16)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(scope: null, file: !2, line: 47, type: !21, isLocal: true, isDefinition: true)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 72, elements: !22)
!22 = !{!23}
!23 = !DISubrange(count: 9)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 51, type: !26, isLocal: true, isDefinition: true)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 144, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 18)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(scope: null, file: !2, line: 55, type: !31, isLocal: true, isDefinition: true)
!31 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !32)
!32 = !{!33}
!33 = !DISubrange(count: 21)
!34 = !DIGlobalVariableExpression(var: !35, expr: !DIExpression())
!35 = distinct !DIGlobalVariable(scope: null, file: !2, line: 59, type: !36, isLocal: true, isDefinition: true)
!36 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 232, elements: !37)
!37 = !{!38}
!38 = !DISubrange(count: 29)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(scope: null, file: !2, line: 70, type: !3, isLocal: true, isDefinition: true)
!41 = !DIGlobalVariableExpression(var: !42, expr: !DIExpression())
!42 = distinct !DIGlobalVariable(scope: null, file: !2, line: 70, type: !43, isLocal: true, isDefinition: true)
!43 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !44)
!44 = !{!45}
!45 = !DISubrange(count: 4)
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(scope: null, file: !2, line: 70, type: !43, isLocal: true, isDefinition: true)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(scope: null, file: !2, line: 70, type: !50, isLocal: true, isDefinition: true)
!50 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !51)
!51 = !{!52}
!52 = !DISubrange(count: 14)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(scope: null, file: !2, line: 73, type: !55, isLocal: true, isDefinition: true)
!55 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !56)
!56 = !{!57}
!57 = !DISubrange(count: 5)
!58 = !DIGlobalVariableExpression(var: !59, expr: !DIExpression())
!59 = distinct !DIGlobalVariable(scope: null, file: !2, line: 76, type: !43, isLocal: true, isDefinition: true)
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
!75 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 14, type: !76, scopeLine: 14, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !60, retainedNodes: !79, keyInstructions: true)
!76 = !DISubroutineType(types: !77)
!77 = !{null, !78, null}
!78 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!79 = !{!80, !81, !96, !97, !99, !100, !101, !107, !114}
!80 = !DILocalVariable(name: "fmt", arg: 1, scope: !75, file: !2, line: 14, type: !78)
!81 = !DILocalVariable(name: "ap", scope: !75, file: !2, line: 15, type: !82)
!82 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !83, line: 12, baseType: !84)
!83 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "7bd78a282b99fcfe41a9e3c566d14f7d")
!84 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !2, baseType: !85)
!85 = !DICompositeType(tag: DW_TAG_array_type, baseType: !86, size: 192, elements: !94)
!86 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !87)
!87 = !{!88, !90, !91, !93}
!88 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !86, file: !2, line: 15, baseType: !89, size: 32)
!89 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!90 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !86, file: !2, line: 15, baseType: !89, size: 32, offset: 32)
!91 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !86, file: !2, line: 15, baseType: !92, size: 64, offset: 64)
!92 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!93 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !86, file: !2, line: 15, baseType: !92, size: 64, offset: 128)
!94 = !{!95}
!95 = !DISubrange(count: 1)
!96 = !DILocalVariable(name: "aq", scope: !75, file: !2, line: 15, type: !82)
!97 = !DILocalVariable(name: "d", scope: !75, file: !2, line: 16, type: !98)
!98 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!99 = !DILocalVariable(name: "c", scope: !75, file: !2, line: 17, type: !4)
!100 = !DILocalVariable(name: "s", scope: !75, file: !2, line: 17, type: !78)
!101 = !DILocalVariable(name: "dw", scope: !75, file: !2, line: 18, type: !102)
!102 = !DIDerivedType(tag: DW_TAG_typedef, name: "DWordS", file: !2, line: 5, baseType: !103)
!103 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "DWordS_struct", file: !2, line: 5, size: 64, elements: !104)
!104 = !{!105, !106}
!105 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !103, file: !2, line: 5, baseType: !98, size: 32)
!106 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !103, file: !2, line: 5, baseType: !4, size: 8, offset: 32)
!107 = !DILocalVariable(name: "qw", scope: !75, file: !2, line: 19, type: !108)
!108 = !DIDerivedType(tag: DW_TAG_typedef, name: "QuadWordS", file: !2, line: 8, baseType: !109)
!109 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "QuadWordS_struct", file: !2, line: 8, size: 128, elements: !110)
!110 = !{!111, !112}
!111 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !109, file: !2, line: 8, baseType: !98, size: 32)
!112 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !109, file: !2, line: 8, baseType: !113, size: 64, offset: 64)
!113 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!114 = !DILocalVariable(name: "ls", scope: !75, file: !2, line: 20, type: !115)
!115 = !DIDerivedType(tag: DW_TAG_typedef, name: "LargeS", file: !2, line: 12, baseType: !116)
!116 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "LargeS_struct", file: !2, line: 12, size: 256, elements: !117)
!117 = !{!118, !119, !120, !122}
!118 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !116, file: !2, line: 12, baseType: !98, size: 32)
!119 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !116, file: !2, line: 12, baseType: !113, size: 64, offset: 64)
!120 = !DIDerivedType(tag: DW_TAG_member, name: "ptr", scope: !116, file: !2, line: 12, baseType: !121, size: 64, offset: 128)
!121 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !102, size: 64)
!122 = !DIDerivedType(tag: DW_TAG_member, name: "j", scope: !116, file: !2, line: 12, baseType: !98, size: 32, offset: 192)
!123 = !{!124, !124, i64 0}
!124 = !{!"p1 omnipotent char", !125, i64 0}
!125 = !{!"any pointer", !73, i64 0}
!126 = !DILocation(line: 14, column: 17, scope: !75)
!127 = !DILocation(line: 15, column: 3, scope: !75)
!128 = !DILocation(line: 15, column: 11, scope: !75)
!129 = !DILocation(line: 15, column: 15, scope: !75)
!130 = !DILocation(line: 16, column: 3, scope: !75)
!131 = !DILocation(line: 16, column: 7, scope: !75)
!132 = !DILocation(line: 17, column: 3, scope: !75)
!133 = !DILocation(line: 17, column: 8, scope: !75)
!134 = !DILocation(line: 17, column: 12, scope: !75)
!135 = !DILocation(line: 18, column: 3, scope: !75)
!136 = !DILocation(line: 18, column: 10, scope: !75)
!137 = !DILocation(line: 19, column: 3, scope: !75)
!138 = !DILocation(line: 19, column: 13, scope: !75)
!139 = !DILocation(line: 20, column: 3, scope: !75)
!140 = !DILocation(line: 20, column: 10, scope: !75)
!141 = !DILocation(line: 22, column: 3, scope: !75)
!142 = !DILocation(line: 24, column: 3, scope: !75)
!143 = !DILocation(line: 25, column: 3, scope: !75)
!144 = !DILocation(line: 27, column: 3, scope: !75)
!145 = !DILocation(line: 27, column: 11, scope: !75)
!146 = !DILocation(line: 27, column: 10, scope: !75)
!147 = !{!73, !73, i64 0}
!148 = !DILocation(line: 27, column: 3, scope: !75, atomGroup: 1, atomRank: 1)
!149 = !DILocation(line: 27, column: 3, scope: !75, atomGroup: 2, atomRank: 1)
!150 = !DILocation(line: 28, column: 16, scope: !75)
!151 = !DILocation(line: 28, column: 16, scope: !75, atomGroup: 3, atomRank: 2)
!152 = !DILocation(line: 28, column: 16, scope: !75, atomGroup: 3, atomRank: 1)
!153 = !DILocation(line: 28, column: 12, scope: !75, atomGroup: 4, atomRank: 3)
!154 = !DILocation(line: 28, column: 12, scope: !75, atomGroup: 4, atomRank: 2)
!155 = !DILocation(line: 28, column: 5, scope: !75, atomGroup: 4, atomRank: 1)
!156 = !DILocation(line: 30, column: 11, scope: !157)
!157 = distinct !DILexicalBlock(scope: !75, file: !2, line: 28, column: 20)
!158 = !DILocation(line: 30, column: 11, scope: !157, atomGroup: 5, atomRank: 2)
!159 = !DILocation(line: 30, column: 9, scope: !157, atomGroup: 5, atomRank: 1)
!160 = !DILocation(line: 31, column: 29, scope: !157)
!161 = !DILocation(line: 31, column: 7, scope: !157)
!162 = !DILocation(line: 32, column: 7, scope: !157, atomGroup: 6, atomRank: 1)
!163 = !DILocation(line: 34, column: 11, scope: !157)
!164 = !DILocation(line: 34, column: 11, scope: !157, atomGroup: 7, atomRank: 2)
!165 = !{!72, !72, i64 0}
!166 = !DILocation(line: 34, column: 9, scope: !157, atomGroup: 7, atomRank: 1)
!167 = !DILocation(line: 35, column: 26, scope: !157)
!168 = !DILocation(line: 35, column: 7, scope: !157)
!169 = !DILocation(line: 36, column: 7, scope: !157, atomGroup: 8, atomRank: 1)
!170 = !DILocation(line: 38, column: 29, scope: !157)
!171 = !{!172, !172, i64 0}
!172 = !{!"double", !73, i64 0}
!173 = !DILocation(line: 38, column: 7, scope: !157)
!174 = !DILocation(line: 39, column: 7, scope: !157, atomGroup: 9, atomRank: 1)
!175 = !DILocation(line: 41, column: 34, scope: !157)
!176 = !{!177, !177, i64 0}
!177 = !{!"long long", !73, i64 0}
!178 = !DILocation(line: 41, column: 7, scope: !157)
!179 = !DILocation(line: 42, column: 7, scope: !157, atomGroup: 10, atomRank: 1)
!180 = !DILocation(line: 46, column: 18, scope: !157)
!181 = !DILocation(line: 46, column: 18, scope: !157, atomGroup: 11, atomRank: 3)
!182 = !DILocation(line: 46, column: 11, scope: !157, atomGroup: 11, atomRank: 2)
!183 = !DILocation(line: 46, column: 9, scope: !157, atomGroup: 11, atomRank: 1)
!184 = !DILocation(line: 47, column: 27, scope: !157)
!185 = !DILocation(line: 47, column: 7, scope: !157)
!186 = !DILocation(line: 48, column: 7, scope: !157, atomGroup: 12, atomRank: 1)
!187 = !DILocation(line: 50, column: 12, scope: !157)
!188 = !DILocation(line: 50, column: 12, scope: !157, atomGroup: 13, atomRank: 1)
!189 = !{i64 0, i64 4, !165, i64 4, i64 1, !147}
!190 = !DILocation(line: 51, column: 39, scope: !157)
!191 = !{!192, !72, i64 0}
!192 = !{!"DWordS_struct", !72, i64 0, !73, i64 4}
!193 = !DILocation(line: 51, column: 45, scope: !157)
!194 = !{!192, !73, i64 4}
!195 = !DILocation(line: 51, column: 42, scope: !157)
!196 = !DILocation(line: 51, column: 7, scope: !157)
!197 = !DILocation(line: 52, column: 7, scope: !157, atomGroup: 14, atomRank: 1)
!198 = !DILocation(line: 54, column: 12, scope: !157)
!199 = !DILocation(line: 54, column: 12, scope: !157, atomGroup: 15, atomRank: 1)
!200 = !{i64 0, i64 4, !165, i64 8, i64 8, !171}
!201 = !DILocation(line: 55, column: 42, scope: !157)
!202 = !{!203, !72, i64 0}
!203 = !{!"QuadWordS_struct", !72, i64 0, !172, i64 8}
!204 = !DILocation(line: 55, column: 48, scope: !157)
!205 = !{!203, !172, i64 8}
!206 = !DILocation(line: 55, column: 7, scope: !157)
!207 = !DILocation(line: 56, column: 7, scope: !157, atomGroup: 16, atomRank: 1)
!208 = !DILocation(line: 58, column: 12, scope: !157)
!209 = !DILocation(line: 58, column: 12, scope: !157, atomGroup: 17, atomRank: 1)
!210 = !{i64 0, i64 4, !165, i64 8, i64 8, !171, i64 16, i64 8, !211, i64 24, i64 4, !165}
!211 = !{!212, !212, i64 0}
!212 = !{!"p1 _ZTS13DWordS_struct", !125, i64 0}
!213 = !DILocation(line: 59, column: 50, scope: !157)
!214 = !{!215, !72, i64 0}
!215 = !{!"LargeS_struct", !72, i64 0, !172, i64 8, !212, i64 16, !72, i64 24}
!216 = !DILocation(line: 59, column: 56, scope: !157)
!217 = !{!215, !172, i64 8}
!218 = !DILocation(line: 59, column: 62, scope: !157)
!219 = !{!215, !212, i64 16}
!220 = !DILocation(line: 59, column: 66, scope: !157)
!221 = !DILocation(line: 59, column: 75, scope: !157)
!222 = !{!215, !72, i64 24}
!223 = !DILocation(line: 59, column: 7, scope: !157)
!224 = !DILocation(line: 60, column: 7, scope: !157, atomGroup: 18, atomRank: 1)
!225 = distinct !{!225, !144, !226, !227}
!226 = !DILocation(line: 61, column: 5, scope: !75)
!227 = !{!"llvm.loop.mustprogress"}
!228 = !DILocation(line: 62, column: 3, scope: !75)
!229 = !DILocation(line: 63, column: 1, scope: !75)
!230 = !DILocation(line: 63, column: 1, scope: !75, atomGroup: 19, atomRank: 1)
!231 = !DISubprogram(name: "printf", scope: !232, file: !232, line: 370, type: !233, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!232 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!233 = !DISubroutineType(types: !234)
!234 = !{!98, !235, null}
!235 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !236)
!236 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !237, size: 64)
!237 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!238 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 65, type: !239, scopeLine: 65, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !60, retainedNodes: !241, keyInstructions: true)
!239 = !DISubroutineType(types: !240)
!240 = !{!98}
!241 = !{!242, !243, !244}
!242 = !DILocalVariable(name: "dw", scope: !238, file: !2, line: 66, type: !102)
!243 = !DILocalVariable(name: "qw", scope: !238, file: !2, line: 67, type: !108)
!244 = !DILocalVariable(name: "ls", scope: !238, file: !2, line: 68, type: !115)
!245 = !DILocation(line: 66, column: 3, scope: !238)
!246 = !DILocation(line: 66, column: 10, scope: !238)
!247 = !DILocation(line: 66, column: 10, scope: !238, atomGroup: 1, atomRank: 1)
!248 = !DILocation(line: 67, column: 3, scope: !238)
!249 = !DILocation(line: 67, column: 13, scope: !238)
!250 = !DILocation(line: 67, column: 13, scope: !238, atomGroup: 2, atomRank: 1)
!251 = !DILocation(line: 68, column: 3, scope: !238)
!252 = !DILocation(line: 68, column: 10, scope: !238)
!253 = !DILocation(line: 68, column: 15, scope: !238)
!254 = !DILocation(line: 68, column: 15, scope: !238, atomGroup: 3, atomRank: 1)
!255 = !DILocation(line: 70, column: 3, scope: !238)
!256 = !DILocation(line: 73, column: 3, scope: !238)
!257 = !DILocation(line: 76, column: 3, scope: !238)
!258 = !DILocation(line: 79, column: 1, scope: !238)
!259 = !DILocation(line: 78, column: 3, scope: !238, atomGroup: 5, atomRank: 1)
