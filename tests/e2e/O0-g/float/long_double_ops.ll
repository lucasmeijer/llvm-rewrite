; @source: tests/e2e/src/float/long_double_ops.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/long_double_ops.c'
source_filename = "tests/e2e/src/float/long_double_ops.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@vals = internal global [10 x x86_fp80] [x86_fp80 0.000000e+00, x86_fp80 -0.000000e+00, x86_fp80 1.000000e+00, x86_fp80 -1.500000e+00, x86_fp80 f0x4000C90FDAA22168C233, x86_fp80 1.000000e+20, x86_fp80 f0xC03DFFFFFFFFFFFFFFF0, x86_fp80 f0x403EFFFFFFFFFFFFFFFF, x86_fp80 f0x3FFDAAAAAAAAAAAAAAAB, x86_fp80 1.000000e-4000], align 16, !dbg !0
@.str = private unnamed_addr constant [12 x i8] c"sum %.21Lg\0A\00", align 1, !dbg !15
@.str.1 = private unnamed_addr constant [33 x i8] c"%d: %.21Lg %.21Lg %.21Lg %.21Lg\0A\00", align 1, !dbg !21
@.str.2 = private unnamed_addr constant [18 x i8] c"   d %.17g f %.9g\00", align 1, !dbg !26
@.str.3 = private unnamed_addr constant [10 x i8] c" s64 %lld\00", align 1, !dbg !31
@.str.4 = private unnamed_addr constant [10 x i8] c" u64 %llu\00", align 1, !dbg !36
@.str.5 = private unnamed_addr constant [14 x i8] c" s32 %d u8 %u\00", align 1, !dbg !38
@.str.6 = private unnamed_addr constant [8 x i8] c" u32 %u\00", align 1, !dbg !43
@.str.7 = private unnamed_addr constant [39 x i8] c" fabs %.21Lg floor %.21Lg sqrt %.21Lg\0A\00", align 1, !dbg !48
@.str.8 = private unnamed_addr constant [8 x i8] c"%d%d%d \00", align 1, !dbg !53
@.str.9 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !55
@__const.main.us = private unnamed_addr constant [4 x i64] [i64 0, i64 1, i64 -9223372036854775808, i64 -1], align 16
@.str.10 = private unnamed_addr constant [16 x i8] c"u64->ld %.21Lg\0A\00", align 1, !dbg !60
@__const.main.ss = private unnamed_addr constant [4 x i64] [i64 0, i64 -1, i64 -9223372036854775808, i64 123456789012345], align 16
@.str.11 = private unnamed_addr constant [16 x i8] c"s64->ld %.21Lg\0A\00", align 1, !dbg !65
@.str.12 = private unnamed_addr constant [21 x i8] c"i->ld %.21Lg %.21Lg\0A\00", align 1, !dbg !67
@.str.13 = private unnamed_addr constant [25 x i8] c"ldexp %.21Lg pow %.21Lg\0A\00", align 1, !dbg !72

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !86 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca [10 x x86_fp80], align 16
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca x86_fp80, align 16
  %7 = alloca i32, align 4
  %8 = alloca [4 x i64], align 16
  %9 = alloca i32, align 4
  %10 = alloca [4 x i64], align 16
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !90, !DIExpression(), !91)
  store i32 10, ptr %2, align 4, !dbg !91
    #dbg_declare(ptr %3, !92, !DIExpression(), !94)
    #dbg_declare(ptr %4, !95, !DIExpression(), !97)
  store i32 0, ptr %4, align 4, !dbg !97
  br label %13, !dbg !98

13:                                               ; preds = %25, %0
  %14 = load i32, ptr %4, align 4, !dbg !99
  %15 = load i32, ptr %2, align 4, !dbg !101
  %16 = icmp slt i32 %14, %15, !dbg !102
  br i1 %16, label %17, label %28, !dbg !103

17:                                               ; preds = %13
  %18 = load i32, ptr %4, align 4, !dbg !104
  %19 = sext i32 %18 to i64, !dbg !105
  %20 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %19, !dbg !105
  %21 = load volatile x86_fp80, ptr %20, align 16, !dbg !105
  %22 = load i32, ptr %4, align 4, !dbg !106
  %23 = sext i32 %22 to i64, !dbg !107
  %24 = getelementptr inbounds [10 x x86_fp80], ptr %3, i64 0, i64 %23, !dbg !107
  store x86_fp80 %21, ptr %24, align 16, !dbg !108
  br label %25, !dbg !107

25:                                               ; preds = %17
  %26 = load i32, ptr %4, align 4, !dbg !109
  %27 = add nsw i32 %26, 1, !dbg !109
  store i32 %27, ptr %4, align 4, !dbg !109
  br label %13, !dbg !110, !llvm.loop !111

28:                                               ; preds = %13
  %29 = load i32, ptr %2, align 4, !dbg !114
  %30 = getelementptr inbounds [10 x x86_fp80], ptr %3, i64 0, i64 0, !dbg !115
  %31 = call x86_fp80 @sum(i32 noundef %29, ptr noundef %30), !dbg !116
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str, x86_fp80 noundef %31), !dbg !117
    #dbg_declare(ptr %5, !118, !DIExpression(), !120)
  store i32 0, ptr %5, align 4, !dbg !120
  br label %33, !dbg !121

33:                                               ; preds = %153, %28
  %34 = load i32, ptr %5, align 4, !dbg !122
  %35 = load i32, ptr %2, align 4, !dbg !124
  %36 = icmp slt i32 %34, %35, !dbg !125
  br i1 %36, label %37, label %156, !dbg !126

37:                                               ; preds = %33
    #dbg_declare(ptr %6, !127, !DIExpression(), !129)
  %38 = load i32, ptr %5, align 4, !dbg !130
  %39 = sext i32 %38 to i64, !dbg !131
  %40 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %39, !dbg !131
  %41 = load volatile x86_fp80, ptr %40, align 16, !dbg !131
  store x86_fp80 %41, ptr %6, align 16, !dbg !129
  %42 = load i32, ptr %5, align 4, !dbg !132
  %43 = load x86_fp80, ptr %6, align 16, !dbg !133
  %44 = fmul x86_fp80 %43, 3.000000e+00, !dbg !134
  %45 = load x86_fp80, ptr %6, align 16, !dbg !135
  %46 = fdiv x86_fp80 %45, 7.000000e+00, !dbg !136
  %47 = load x86_fp80, ptr %6, align 16, !dbg !137
  %48 = fsub x86_fp80 %47, 1.000000e-01, !dbg !138
  %49 = load x86_fp80, ptr %6, align 16, !dbg !139
  %50 = call x86_fp80 @scale(x86_fp80 noundef %49, i32 noundef -3, double noundef 2.500000e-01), !dbg !140
  %51 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %42, x86_fp80 noundef %44, x86_fp80 noundef %46, x86_fp80 noundef %48, x86_fp80 noundef %50), !dbg !141
  %52 = load x86_fp80, ptr %6, align 16, !dbg !142
  %53 = fptrunc x86_fp80 %52 to double, !dbg !143
  %54 = load x86_fp80, ptr %6, align 16, !dbg !144
  %55 = fptrunc x86_fp80 %54 to float, !dbg !145
  %56 = fpext float %55 to double, !dbg !146
  %57 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %53, double noundef %56), !dbg !147
  %58 = load x86_fp80, ptr %6, align 16, !dbg !148
  %59 = fcmp ogt x86_fp80 %58, -9.300000e+18, !dbg !150
  br i1 %59, label %60, label %71, !dbg !151

60:                                               ; preds = %37
  %61 = load x86_fp80, ptr %6, align 16, !dbg !152
  %62 = fcmp olt x86_fp80 %61, 9.300000e+18, !dbg !153
  br i1 %62, label %63, label %71, !dbg !154

63:                                               ; preds = %60
  %64 = load x86_fp80, ptr %6, align 16, !dbg !155
  %65 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 96), align 16, !dbg !156
  %66 = fcmp une x86_fp80 %64, %65, !dbg !157
  br i1 %66, label %67, label %71, !dbg !154

67:                                               ; preds = %63
  %68 = load x86_fp80, ptr %6, align 16, !dbg !158
  %69 = fptosi x86_fp80 %68 to i64, !dbg !159
  %70 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %69), !dbg !160
  br label %71, !dbg !160

71:                                               ; preds = %67, %63, %60, %37
  %72 = load x86_fp80, ptr %6, align 16, !dbg !161
  %73 = fcmp oge x86_fp80 %72, 0.000000e+00, !dbg !163
  br i1 %73, label %74, label %81, !dbg !164

74:                                               ; preds = %71
  %75 = load x86_fp80, ptr %6, align 16, !dbg !165
  %76 = fcmp olt x86_fp80 %75, 1.800000e+19, !dbg !166
  br i1 %76, label %77, label %81, !dbg !164

77:                                               ; preds = %74
  %78 = load x86_fp80, ptr %6, align 16, !dbg !167
  %79 = fptoui x86_fp80 %78 to i64, !dbg !168
  %80 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %79), !dbg !169
  br label %81, !dbg !169

81:                                               ; preds = %77, %74, %71
  %82 = load x86_fp80, ptr %6, align 16, !dbg !170
  %83 = fcmp ogt x86_fp80 %82, f0xC01E8000000100000000, !dbg !172
  br i1 %83, label %84, label %95, !dbg !173

84:                                               ; preds = %81
  %85 = load x86_fp80, ptr %6, align 16, !dbg !174
  %86 = fcmp olt x86_fp80 %85, f0x401E8000000000000000, !dbg !175
  br i1 %86, label %87, label %95, !dbg !173

87:                                               ; preds = %84
  %88 = load x86_fp80, ptr %6, align 16, !dbg !176
  %89 = fptosi x86_fp80 %88 to i32, !dbg !177
  %90 = load x86_fp80, ptr %6, align 16, !dbg !178
  %91 = fptosi x86_fp80 %90 to i32, !dbg !179
  %92 = trunc i32 %91 to i8, !dbg !180
  %93 = zext i8 %92 to i32, !dbg !181
  %94 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %89, i32 noundef %93), !dbg !182
  br label %95, !dbg !182

95:                                               ; preds = %87, %84, %81
  %96 = load x86_fp80, ptr %6, align 16, !dbg !183
  %97 = fcmp oge x86_fp80 %96, 0.000000e+00, !dbg !185
  br i1 %97, label %98, label %105, !dbg !186

98:                                               ; preds = %95
  %99 = load x86_fp80, ptr %6, align 16, !dbg !187
  %100 = fcmp olt x86_fp80 %99, f0x401F8000000000000000, !dbg !188
  br i1 %100, label %101, label %105, !dbg !186

101:                                              ; preds = %98
  %102 = load x86_fp80, ptr %6, align 16, !dbg !189
  %103 = fptoui x86_fp80 %102 to i32, !dbg !190
  %104 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %103), !dbg !191
  br label %105, !dbg !191

105:                                              ; preds = %101, %98, %95
  %106 = load x86_fp80, ptr %6, align 16, !dbg !192
  %107 = call x86_fp80 @llvm.fabs.f80(x86_fp80 %106), !dbg !193
  %108 = load x86_fp80, ptr %6, align 16, !dbg !194
  %109 = call x86_fp80 @llvm.floor.f80(x86_fp80 %108), !dbg !195
  %110 = load x86_fp80, ptr %6, align 16, !dbg !196
  %111 = fcmp oge x86_fp80 %110, 0.000000e+00, !dbg !197
  br i1 %111, label %112, label %115, !dbg !196

112:                                              ; preds = %105
  %113 = load x86_fp80, ptr %6, align 16, !dbg !198
  %114 = call x86_fp80 @sqrtl(x86_fp80 noundef %113) #5, !dbg !199
  br label %116, !dbg !196

115:                                              ; preds = %105
  br label %116, !dbg !196

116:                                              ; preds = %115, %112
  %117 = phi x86_fp80 [ %114, %112 ], [ -1.000000e+00, %115 ], !dbg !196
  %118 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, x86_fp80 noundef %107, x86_fp80 noundef %109, x86_fp80 noundef %117), !dbg !200
    #dbg_declare(ptr %7, !201, !DIExpression(), !203)
  store i32 0, ptr %7, align 4, !dbg !203
  br label %119, !dbg !204

119:                                              ; preds = %148, %116
  %120 = load i32, ptr %7, align 4, !dbg !205
  %121 = load i32, ptr %2, align 4, !dbg !207
  %122 = icmp slt i32 %120, %121, !dbg !208
  br i1 %122, label %123, label %151, !dbg !209

123:                                              ; preds = %119
  %124 = load x86_fp80, ptr %6, align 16, !dbg !210
  %125 = load i32, ptr %7, align 4, !dbg !211
  %126 = sext i32 %125 to i64, !dbg !212
  %127 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %126, !dbg !212
  %128 = load volatile x86_fp80, ptr %127, align 16, !dbg !212
  %129 = fcmp olt x86_fp80 %124, %128, !dbg !213
  %130 = zext i1 %129 to i32, !dbg !213
  %131 = load x86_fp80, ptr %6, align 16, !dbg !214
  %132 = load i32, ptr %7, align 4, !dbg !215
  %133 = sext i32 %132 to i64, !dbg !216
  %134 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %133, !dbg !216
  %135 = load volatile x86_fp80, ptr %134, align 16, !dbg !216
  %136 = fcmp oeq x86_fp80 %131, %135, !dbg !217
  %137 = zext i1 %136 to i32, !dbg !217
  %138 = load x86_fp80, ptr %6, align 16, !dbg !218
  %139 = load i32, ptr %7, align 4, !dbg !219
  %140 = sext i32 %139 to i64, !dbg !220
  %141 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %140, !dbg !220
  %142 = load volatile x86_fp80, ptr %141, align 16, !dbg !220
  %143 = call x86_fp80 @pick(x86_fp80 noundef %138, x86_fp80 noundef %142), !dbg !221
  %144 = load x86_fp80, ptr %6, align 16, !dbg !222
  %145 = fcmp oeq x86_fp80 %143, %144, !dbg !223
  %146 = zext i1 %145 to i32, !dbg !223
  %147 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %130, i32 noundef %137, i32 noundef %146), !dbg !224
  br label %148, !dbg !224

148:                                              ; preds = %123
  %149 = load i32, ptr %7, align 4, !dbg !225
  %150 = add nsw i32 %149, 1, !dbg !225
  store i32 %150, ptr %7, align 4, !dbg !225
  br label %119, !dbg !226, !llvm.loop !227

151:                                              ; preds = %119
  %152 = call i32 (ptr, ...) @printf(ptr noundef @.str.9), !dbg !229
  br label %153, !dbg !230

153:                                              ; preds = %151
  %154 = load i32, ptr %5, align 4, !dbg !231
  %155 = add nsw i32 %154, 1, !dbg !231
  store i32 %155, ptr %5, align 4, !dbg !231
  br label %33, !dbg !232, !llvm.loop !233

156:                                              ; preds = %33
    #dbg_declare(ptr %8, !235, !DIExpression(), !239)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %8, ptr align 16 @__const.main.us, i64 32, i1 false), !dbg !239
    #dbg_declare(ptr %9, !240, !DIExpression(), !242)
  store i32 0, ptr %9, align 4, !dbg !242
  br label %157, !dbg !243

157:                                              ; preds = %167, %156
  %158 = load i32, ptr %9, align 4, !dbg !244
  %159 = icmp slt i32 %158, 4, !dbg !246
  br i1 %159, label %160, label %170, !dbg !247

160:                                              ; preds = %157
  %161 = load i32, ptr %9, align 4, !dbg !248
  %162 = sext i32 %161 to i64, !dbg !249
  %163 = getelementptr inbounds [4 x i64], ptr %8, i64 0, i64 %162, !dbg !249
  %164 = load i64, ptr %163, align 8, !dbg !249
  %165 = uitofp i64 %164 to x86_fp80, !dbg !250
  %166 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, x86_fp80 noundef %165), !dbg !251
  br label %167, !dbg !251

167:                                              ; preds = %160
  %168 = load i32, ptr %9, align 4, !dbg !252
  %169 = add nsw i32 %168, 1, !dbg !252
  store i32 %169, ptr %9, align 4, !dbg !252
  br label %157, !dbg !253, !llvm.loop !254

170:                                              ; preds = %157
    #dbg_declare(ptr %10, !256, !DIExpression(), !258)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %10, ptr align 16 @__const.main.ss, i64 32, i1 false), !dbg !258
    #dbg_declare(ptr %11, !259, !DIExpression(), !261)
  store i32 0, ptr %11, align 4, !dbg !261
  br label %171, !dbg !262

171:                                              ; preds = %181, %170
  %172 = load i32, ptr %11, align 4, !dbg !263
  %173 = icmp slt i32 %172, 4, !dbg !265
  br i1 %173, label %174, label %184, !dbg !266

174:                                              ; preds = %171
  %175 = load i32, ptr %11, align 4, !dbg !267
  %176 = sext i32 %175 to i64, !dbg !268
  %177 = getelementptr inbounds [4 x i64], ptr %10, i64 0, i64 %176, !dbg !268
  %178 = load i64, ptr %177, align 8, !dbg !268
  %179 = sitofp i64 %178 to x86_fp80, !dbg !269
  %180 = call i32 (ptr, ...) @printf(ptr noundef @.str.11, x86_fp80 noundef %179), !dbg !270
  br label %181, !dbg !270

181:                                              ; preds = %174
  %182 = load i32, ptr %11, align 4, !dbg !271
  %183 = add nsw i32 %182, 1, !dbg !271
  store i32 %183, ptr %11, align 4, !dbg !271
  br label %171, !dbg !272, !llvm.loop !273

184:                                              ; preds = %171
    #dbg_declare(ptr %12, !275, !DIExpression(), !277)
  store i32 -2, ptr %12, align 4, !dbg !277
  br label %185, !dbg !278

185:                                              ; preds = %197, %184
  %186 = load i32, ptr %12, align 4, !dbg !279
  %187 = icmp sle i32 %186, 2, !dbg !281
  br i1 %187, label %188, label %200, !dbg !282

188:                                              ; preds = %185
  %189 = load i32, ptr %12, align 4, !dbg !283
  %190 = mul nsw i32 %189, 1000, !dbg !284
  %191 = trunc i32 %190 to i16, !dbg !285
  %192 = sitofp i16 %191 to x86_fp80, !dbg !286
  %193 = load i32, ptr %12, align 4, !dbg !287
  %194 = mul nsw i32 %193, 7, !dbg !288
  %195 = uitofp i32 %194 to x86_fp80, !dbg !289
  %196 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, x86_fp80 noundef %192, x86_fp80 noundef %195), !dbg !290
  br label %197, !dbg !290

197:                                              ; preds = %188
  %198 = load i32, ptr %12, align 4, !dbg !291
  %199 = add nsw i32 %198, 1, !dbg !291
  store i32 %199, ptr %12, align 4, !dbg !291
  br label %185, !dbg !292, !llvm.loop !293

200:                                              ; preds = %185
  %201 = call x86_fp80 @ldexpl(x86_fp80 noundef 1.250000e+00, i32 noundef 40) #5, !dbg !295
  %202 = call x86_fp80 @powl(x86_fp80 noundef 2.000000e+00, x86_fp80 noundef 5.000000e-01) #5, !dbg !296
  %203 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, x86_fp80 noundef %201, x86_fp80 noundef %202), !dbg !297
  ret i32 0, !dbg !298
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal x86_fp80 @sum(i32 noundef %0, ptr noundef %1) #0 !dbg !299 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca x86_fp80, align 16
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !304, !DIExpression(), !305)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !306, !DIExpression(), !307)
    #dbg_declare(ptr %5, !308, !DIExpression(), !309)
  store x86_fp80 0.000000e+00, ptr %5, align 16, !dbg !309
    #dbg_declare(ptr %6, !310, !DIExpression(), !312)
  store i32 0, ptr %6, align 4, !dbg !312
  br label %7, !dbg !313

7:                                                ; preds = %19, %2
  %8 = load i32, ptr %6, align 4, !dbg !314
  %9 = load i32, ptr %3, align 4, !dbg !316
  %10 = icmp slt i32 %8, %9, !dbg !317
  br i1 %10, label %11, label %22, !dbg !318

11:                                               ; preds = %7
  %12 = load ptr, ptr %4, align 8, !dbg !319
  %13 = load i32, ptr %6, align 4, !dbg !320
  %14 = sext i32 %13 to i64, !dbg !319
  %15 = getelementptr inbounds x86_fp80, ptr %12, i64 %14, !dbg !319
  %16 = load x86_fp80, ptr %15, align 16, !dbg !319
  %17 = load x86_fp80, ptr %5, align 16, !dbg !321
  %18 = fadd x86_fp80 %17, %16, !dbg !321
  store x86_fp80 %18, ptr %5, align 16, !dbg !321
  br label %19, !dbg !322

19:                                               ; preds = %11
  %20 = load i32, ptr %6, align 4, !dbg !323
  %21 = add nsw i32 %20, 1, !dbg !323
  store i32 %21, ptr %6, align 4, !dbg !323
  br label %7, !dbg !324, !llvm.loop !325

22:                                               ; preds = %7
  %23 = load x86_fp80, ptr %5, align 16, !dbg !327
  ret x86_fp80 %23, !dbg !328
}

; Function Attrs: noinline nounwind uwtable
define internal x86_fp80 @scale(x86_fp80 noundef %0, i32 noundef %1, double noundef %2) #0 !dbg !329 {
  %4 = alloca x86_fp80, align 16
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  store x86_fp80 %0, ptr %4, align 16
    #dbg_declare(ptr %4, !332, !DIExpression(), !333)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !334, !DIExpression(), !335)
  store double %2, ptr %6, align 8
    #dbg_declare(ptr %6, !336, !DIExpression(), !337)
  %7 = load x86_fp80, ptr %4, align 16, !dbg !338
  %8 = load i32, ptr %5, align 4, !dbg !339
  %9 = sitofp i32 %8 to x86_fp80, !dbg !339
  %10 = load double, ptr %6, align 8, !dbg !340
  %11 = fpext double %10 to x86_fp80, !dbg !340
  %12 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %7, x86_fp80 %9, x86_fp80 %11), !dbg !341
  ret x86_fp80 %12, !dbg !342
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fabs.f80(x86_fp80) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.floor.f80(x86_fp80) #2

; Function Attrs: nounwind
declare x86_fp80 @sqrtl(x86_fp80 noundef) #3

; Function Attrs: noinline nounwind uwtable
define internal x86_fp80 @pick(x86_fp80 noundef %0, x86_fp80 noundef %1) #0 !dbg !343 {
  %3 = alloca x86_fp80, align 16
  %4 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %3, align 16
    #dbg_declare(ptr %3, !346, !DIExpression(), !347)
  store x86_fp80 %1, ptr %4, align 16
    #dbg_declare(ptr %4, !348, !DIExpression(), !349)
  %5 = load x86_fp80, ptr %3, align 16, !dbg !350
  %6 = load x86_fp80, ptr %4, align 16, !dbg !351
  %7 = fcmp ogt x86_fp80 %5, %6, !dbg !352
  br i1 %7, label %8, label %10, !dbg !350

8:                                                ; preds = %2
  %9 = load x86_fp80, ptr %3, align 16, !dbg !353
  br label %12, !dbg !350

10:                                               ; preds = %2
  %11 = load x86_fp80, ptr %4, align 16, !dbg !354
  br label %12, !dbg !350

12:                                               ; preds = %10, %8
  %13 = phi x86_fp80 [ %9, %8 ], [ %11, %10 ], !dbg !350
  ret x86_fp80 %13, !dbg !355
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #4

; Function Attrs: nounwind
declare x86_fp80 @ldexpl(x86_fp80 noundef, i32 noundef) #3

; Function Attrs: nounwind
declare x86_fp80 @powl(x86_fp80 noundef, x86_fp80 noundef) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!79, !80, !81, !82, !83, !84}
!llvm.ident = !{!85}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "vals", scope: !2, file: !3, line: 10, type: !77, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !14, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/float/long_double_ops.c", directory: ".", checksumkind: CSK_MD5, checksum: "078eefab0fed656647f2ba559acacf19")
!4 = !{!5, !6, !7, !8, !9, !10, !11, !12, !13}
!5 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!6 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!7 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!8 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!9 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!10 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!11 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!12 = !DIBasicType(name: "long double", size: 128, encoding: DW_ATE_float)
!13 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!14 = !{!15, !21, !26, !31, !36, !38, !43, !48, !53, !55, !60, !65, !67, !72, !0}
!15 = !DIGlobalVariableExpression(var: !16, expr: !DIExpression())
!16 = distinct !DIGlobalVariable(scope: null, file: !3, line: 17, type: !17, isLocal: true, isDefinition: true)
!17 = !DICompositeType(tag: DW_TAG_array_type, baseType: !18, size: 96, elements: !19)
!18 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!19 = !{!20}
!20 = !DISubrange(count: 12)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression())
!22 = distinct !DIGlobalVariable(scope: null, file: !3, line: 20, type: !23, isLocal: true, isDefinition: true)
!23 = !DICompositeType(tag: DW_TAG_array_type, baseType: !18, size: 264, elements: !24)
!24 = !{!25}
!25 = !DISubrange(count: 33)
!26 = !DIGlobalVariableExpression(var: !27, expr: !DIExpression())
!27 = distinct !DIGlobalVariable(scope: null, file: !3, line: 21, type: !28, isLocal: true, isDefinition: true)
!28 = !DICompositeType(tag: DW_TAG_array_type, baseType: !18, size: 144, elements: !29)
!29 = !{!30}
!30 = !DISubrange(count: 18)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(scope: null, file: !3, line: 22, type: !33, isLocal: true, isDefinition: true)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !18, size: 80, elements: !34)
!34 = !{!35}
!35 = !DISubrange(count: 10)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(scope: null, file: !3, line: 23, type: !33, isLocal: true, isDefinition: true)
!38 = !DIGlobalVariableExpression(var: !39, expr: !DIExpression())
!39 = distinct !DIGlobalVariable(scope: null, file: !3, line: 24, type: !40, isLocal: true, isDefinition: true)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !18, size: 112, elements: !41)
!41 = !{!42}
!42 = !DISubrange(count: 14)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(scope: null, file: !3, line: 25, type: !45, isLocal: true, isDefinition: true)
!45 = !DICompositeType(tag: DW_TAG_array_type, baseType: !18, size: 64, elements: !46)
!46 = !{!47}
!47 = !DISubrange(count: 8)
!48 = !DIGlobalVariableExpression(var: !49, expr: !DIExpression())
!49 = distinct !DIGlobalVariable(scope: null, file: !3, line: 26, type: !50, isLocal: true, isDefinition: true)
!50 = !DICompositeType(tag: DW_TAG_array_type, baseType: !18, size: 312, elements: !51)
!51 = !{!52}
!52 = !DISubrange(count: 39)
!53 = !DIGlobalVariableExpression(var: !54, expr: !DIExpression())
!54 = distinct !DIGlobalVariable(scope: null, file: !3, line: 27, type: !45, isLocal: true, isDefinition: true)
!55 = !DIGlobalVariableExpression(var: !56, expr: !DIExpression())
!56 = distinct !DIGlobalVariable(scope: null, file: !3, line: 28, type: !57, isLocal: true, isDefinition: true)
!57 = !DICompositeType(tag: DW_TAG_array_type, baseType: !18, size: 16, elements: !58)
!58 = !{!59}
!59 = !DISubrange(count: 2)
!60 = !DIGlobalVariableExpression(var: !61, expr: !DIExpression())
!61 = distinct !DIGlobalVariable(scope: null, file: !3, line: 31, type: !62, isLocal: true, isDefinition: true)
!62 = !DICompositeType(tag: DW_TAG_array_type, baseType: !18, size: 128, elements: !63)
!63 = !{!64}
!64 = !DISubrange(count: 16)
!65 = !DIGlobalVariableExpression(var: !66, expr: !DIExpression())
!66 = distinct !DIGlobalVariable(scope: null, file: !3, line: 33, type: !62, isLocal: true, isDefinition: true)
!67 = !DIGlobalVariableExpression(var: !68, expr: !DIExpression())
!68 = distinct !DIGlobalVariable(scope: null, file: !3, line: 34, type: !69, isLocal: true, isDefinition: true)
!69 = !DICompositeType(tag: DW_TAG_array_type, baseType: !18, size: 168, elements: !70)
!70 = !{!71}
!71 = !DISubrange(count: 21)
!72 = !DIGlobalVariableExpression(var: !73, expr: !DIExpression())
!73 = distinct !DIGlobalVariable(scope: null, file: !3, line: 35, type: !74, isLocal: true, isDefinition: true)
!74 = !DICompositeType(tag: DW_TAG_array_type, baseType: !18, size: 200, elements: !75)
!75 = !{!76}
!76 = !DISubrange(count: 25)
!77 = !DICompositeType(tag: DW_TAG_array_type, baseType: !78, size: 1280, elements: !34)
!78 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !12)
!79 = !{i32 7, !"Dwarf Version", i32 5}
!80 = !{i32 2, !"Debug Info Version", i32 3}
!81 = !{i32 8, !"PIC Level", i32 2}
!82 = !{i32 7, !"PIE Level", i32 2}
!83 = !{i32 7, !"uwtable", i32 2}
!84 = !{i32 7, !"frame-pointer", i32 2}
!85 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!86 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 13, type: !87, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !89)
!87 = !DISubroutineType(types: !88)
!88 = !{!9}
!89 = !{}
!90 = !DILocalVariable(name: "n", scope: !86, file: !3, line: 14, type: !9)
!91 = !DILocation(line: 14, column: 9, scope: !86)
!92 = !DILocalVariable(name: "v", scope: !86, file: !3, line: 15, type: !93)
!93 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 1280, elements: !34)
!94 = !DILocation(line: 15, column: 17, scope: !86)
!95 = !DILocalVariable(name: "i", scope: !96, file: !3, line: 16, type: !9)
!96 = distinct !DILexicalBlock(scope: !86, file: !3, line: 16, column: 5)
!97 = !DILocation(line: 16, column: 14, scope: !96)
!98 = !DILocation(line: 16, column: 10, scope: !96)
!99 = !DILocation(line: 16, column: 21, scope: !100)
!100 = distinct !DILexicalBlock(scope: !96, file: !3, line: 16, column: 5)
!101 = !DILocation(line: 16, column: 25, scope: !100)
!102 = !DILocation(line: 16, column: 23, scope: !100)
!103 = !DILocation(line: 16, column: 5, scope: !96)
!104 = !DILocation(line: 16, column: 45, scope: !100)
!105 = !DILocation(line: 16, column: 40, scope: !100)
!106 = !DILocation(line: 16, column: 35, scope: !100)
!107 = !DILocation(line: 16, column: 33, scope: !100)
!108 = !DILocation(line: 16, column: 38, scope: !100)
!109 = !DILocation(line: 16, column: 29, scope: !100)
!110 = !DILocation(line: 16, column: 5, scope: !100)
!111 = distinct !{!111, !103, !112, !113}
!112 = !DILocation(line: 16, column: 46, scope: !96)
!113 = !{!"llvm.loop.mustprogress"}
!114 = !DILocation(line: 17, column: 32, scope: !86)
!115 = !DILocation(line: 17, column: 35, scope: !86)
!116 = !DILocation(line: 17, column: 28, scope: !86)
!117 = !DILocation(line: 17, column: 5, scope: !86)
!118 = !DILocalVariable(name: "i", scope: !119, file: !3, line: 18, type: !9)
!119 = distinct !DILexicalBlock(scope: !86, file: !3, line: 18, column: 5)
!120 = !DILocation(line: 18, column: 14, scope: !119)
!121 = !DILocation(line: 18, column: 10, scope: !119)
!122 = !DILocation(line: 18, column: 21, scope: !123)
!123 = distinct !DILexicalBlock(scope: !119, file: !3, line: 18, column: 5)
!124 = !DILocation(line: 18, column: 25, scope: !123)
!125 = !DILocation(line: 18, column: 23, scope: !123)
!126 = !DILocation(line: 18, column: 5, scope: !119)
!127 = !DILocalVariable(name: "x", scope: !128, file: !3, line: 19, type: !12)
!128 = distinct !DILexicalBlock(scope: !123, file: !3, line: 18, column: 33)
!129 = !DILocation(line: 19, column: 21, scope: !128)
!130 = !DILocation(line: 19, column: 30, scope: !128)
!131 = !DILocation(line: 19, column: 25, scope: !128)
!132 = !DILocation(line: 20, column: 53, scope: !128)
!133 = !DILocation(line: 20, column: 56, scope: !128)
!134 = !DILocation(line: 20, column: 58, scope: !128)
!135 = !DILocation(line: 20, column: 63, scope: !128)
!136 = !DILocation(line: 20, column: 65, scope: !128)
!137 = !DILocation(line: 20, column: 70, scope: !128)
!138 = !DILocation(line: 20, column: 72, scope: !128)
!139 = !DILocation(line: 20, column: 86, scope: !128)
!140 = !DILocation(line: 20, column: 80, scope: !128)
!141 = !DILocation(line: 20, column: 9, scope: !128)
!142 = !DILocation(line: 21, column: 45, scope: !128)
!143 = !DILocation(line: 21, column: 37, scope: !128)
!144 = !DILocation(line: 21, column: 63, scope: !128)
!145 = !DILocation(line: 21, column: 56, scope: !128)
!146 = !DILocation(line: 21, column: 48, scope: !128)
!147 = !DILocation(line: 21, column: 9, scope: !128)
!148 = !DILocation(line: 22, column: 13, scope: !149)
!149 = distinct !DILexicalBlock(scope: !128, file: !3, line: 22, column: 13)
!150 = !DILocation(line: 22, column: 15, scope: !149)
!151 = !DILocation(line: 22, column: 26, scope: !149)
!152 = !DILocation(line: 22, column: 29, scope: !149)
!153 = !DILocation(line: 22, column: 31, scope: !149)
!154 = !DILocation(line: 22, column: 41, scope: !149)
!155 = !DILocation(line: 22, column: 44, scope: !149)
!156 = !DILocation(line: 22, column: 49, scope: !149)
!157 = !DILocation(line: 22, column: 46, scope: !149)
!158 = !DILocation(line: 22, column: 89, scope: !149)
!159 = !DILocation(line: 22, column: 78, scope: !149)
!160 = !DILocation(line: 22, column: 58, scope: !149)
!161 = !DILocation(line: 23, column: 13, scope: !162)
!162 = distinct !DILexicalBlock(scope: !128, file: !3, line: 23, column: 13)
!163 = !DILocation(line: 23, column: 15, scope: !162)
!164 = !DILocation(line: 23, column: 20, scope: !162)
!165 = !DILocation(line: 23, column: 23, scope: !162)
!166 = !DILocation(line: 23, column: 25, scope: !162)
!167 = !DILocation(line: 23, column: 76, scope: !162)
!168 = !DILocation(line: 23, column: 56, scope: !162)
!169 = !DILocation(line: 23, column: 36, scope: !162)
!170 = !DILocation(line: 24, column: 13, scope: !171)
!171 = distinct !DILexicalBlock(scope: !128, file: !3, line: 24, column: 13)
!172 = !DILocation(line: 24, column: 15, scope: !171)
!173 = !DILocation(line: 24, column: 32, scope: !171)
!174 = !DILocation(line: 24, column: 35, scope: !171)
!175 = !DILocation(line: 24, column: 37, scope: !171)
!176 = !DILocation(line: 24, column: 83, scope: !171)
!177 = !DILocation(line: 24, column: 78, scope: !171)
!178 = !DILocation(line: 24, column: 116, scope: !171)
!179 = !DILocation(line: 24, column: 111, scope: !171)
!180 = !DILocation(line: 24, column: 96, scope: !171)
!181 = !DILocation(line: 24, column: 86, scope: !171)
!182 = !DILocation(line: 24, column: 54, scope: !171)
!183 = !DILocation(line: 25, column: 13, scope: !184)
!184 = distinct !DILexicalBlock(scope: !128, file: !3, line: 25, column: 13)
!185 = !DILocation(line: 25, column: 15, scope: !184)
!186 = !DILocation(line: 25, column: 20, scope: !184)
!187 = !DILocation(line: 25, column: 23, scope: !184)
!188 = !DILocation(line: 25, column: 25, scope: !184)
!189 = !DILocation(line: 25, column: 70, scope: !184)
!190 = !DILocation(line: 25, column: 60, scope: !184)
!191 = !DILocation(line: 25, column: 42, scope: !184)
!192 = !DILocation(line: 26, column: 65, scope: !128)
!193 = !DILocation(line: 26, column: 59, scope: !128)
!194 = !DILocation(line: 26, column: 76, scope: !128)
!195 = !DILocation(line: 26, column: 69, scope: !128)
!196 = !DILocation(line: 26, column: 80, scope: !128)
!197 = !DILocation(line: 26, column: 82, scope: !128)
!198 = !DILocation(line: 26, column: 95, scope: !128)
!199 = !DILocation(line: 26, column: 89, scope: !128)
!200 = !DILocation(line: 26, column: 9, scope: !128)
!201 = !DILocalVariable(name: "j", scope: !202, file: !3, line: 27, type: !9)
!202 = distinct !DILexicalBlock(scope: !128, file: !3, line: 27, column: 9)
!203 = !DILocation(line: 27, column: 18, scope: !202)
!204 = !DILocation(line: 27, column: 14, scope: !202)
!205 = !DILocation(line: 27, column: 25, scope: !206)
!206 = distinct !DILexicalBlock(scope: !202, file: !3, line: 27, column: 9)
!207 = !DILocation(line: 27, column: 29, scope: !206)
!208 = !DILocation(line: 27, column: 27, scope: !206)
!209 = !DILocation(line: 27, column: 9, scope: !202)
!210 = !DILocation(line: 27, column: 55, scope: !206)
!211 = !DILocation(line: 27, column: 64, scope: !206)
!212 = !DILocation(line: 27, column: 59, scope: !206)
!213 = !DILocation(line: 27, column: 57, scope: !206)
!214 = !DILocation(line: 27, column: 68, scope: !206)
!215 = !DILocation(line: 27, column: 78, scope: !206)
!216 = !DILocation(line: 27, column: 73, scope: !206)
!217 = !DILocation(line: 27, column: 70, scope: !206)
!218 = !DILocation(line: 27, column: 87, scope: !206)
!219 = !DILocation(line: 27, column: 95, scope: !206)
!220 = !DILocation(line: 27, column: 90, scope: !206)
!221 = !DILocation(line: 27, column: 82, scope: !206)
!222 = !DILocation(line: 27, column: 102, scope: !206)
!223 = !DILocation(line: 27, column: 99, scope: !206)
!224 = !DILocation(line: 27, column: 37, scope: !206)
!225 = !DILocation(line: 27, column: 33, scope: !206)
!226 = !DILocation(line: 27, column: 9, scope: !206)
!227 = distinct !{!227, !209, !228, !113}
!228 = !DILocation(line: 27, column: 103, scope: !202)
!229 = !DILocation(line: 28, column: 9, scope: !128)
!230 = !DILocation(line: 29, column: 5, scope: !128)
!231 = !DILocation(line: 18, column: 29, scope: !123)
!232 = !DILocation(line: 18, column: 5, scope: !123)
!233 = distinct !{!233, !126, !234, !113}
!234 = !DILocation(line: 29, column: 5, scope: !119)
!235 = !DILocalVariable(name: "us", scope: !86, file: !3, line: 30, type: !236)
!236 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 256, elements: !237)
!237 = !{!238}
!238 = !DISubrange(count: 4)
!239 = !DILocation(line: 30, column: 24, scope: !86)
!240 = !DILocalVariable(name: "i", scope: !241, file: !3, line: 31, type: !9)
!241 = distinct !DILexicalBlock(scope: !86, file: !3, line: 31, column: 5)
!242 = !DILocation(line: 31, column: 14, scope: !241)
!243 = !DILocation(line: 31, column: 10, scope: !241)
!244 = !DILocation(line: 31, column: 21, scope: !245)
!245 = distinct !DILexicalBlock(scope: !241, file: !3, line: 31, column: 5)
!246 = !DILocation(line: 31, column: 23, scope: !245)
!247 = !DILocation(line: 31, column: 5, scope: !241)
!248 = !DILocation(line: 31, column: 76, scope: !245)
!249 = !DILocation(line: 31, column: 73, scope: !245)
!250 = !DILocation(line: 31, column: 60, scope: !245)
!251 = !DILocation(line: 31, column: 33, scope: !245)
!252 = !DILocation(line: 31, column: 29, scope: !245)
!253 = !DILocation(line: 31, column: 5, scope: !245)
!254 = distinct !{!254, !247, !255, !113}
!255 = !DILocation(line: 31, column: 78, scope: !241)
!256 = !DILocalVariable(name: "ss", scope: !86, file: !3, line: 32, type: !257)
!257 = !DICompositeType(tag: DW_TAG_array_type, baseType: !7, size: 256, elements: !237)
!258 = !DILocation(line: 32, column: 15, scope: !86)
!259 = !DILocalVariable(name: "i", scope: !260, file: !3, line: 33, type: !9)
!260 = distinct !DILexicalBlock(scope: !86, file: !3, line: 33, column: 5)
!261 = !DILocation(line: 33, column: 14, scope: !260)
!262 = !DILocation(line: 33, column: 10, scope: !260)
!263 = !DILocation(line: 33, column: 21, scope: !264)
!264 = distinct !DILexicalBlock(scope: !260, file: !3, line: 33, column: 5)
!265 = !DILocation(line: 33, column: 23, scope: !264)
!266 = !DILocation(line: 33, column: 5, scope: !260)
!267 = !DILocation(line: 33, column: 76, scope: !264)
!268 = !DILocation(line: 33, column: 73, scope: !264)
!269 = !DILocation(line: 33, column: 60, scope: !264)
!270 = !DILocation(line: 33, column: 33, scope: !264)
!271 = !DILocation(line: 33, column: 29, scope: !264)
!272 = !DILocation(line: 33, column: 5, scope: !264)
!273 = distinct !{!273, !266, !274, !113}
!274 = !DILocation(line: 33, column: 78, scope: !260)
!275 = !DILocalVariable(name: "i", scope: !276, file: !3, line: 34, type: !9)
!276 = distinct !DILexicalBlock(scope: !86, file: !3, line: 34, column: 5)
!277 = !DILocation(line: 34, column: 14, scope: !276)
!278 = !DILocation(line: 34, column: 10, scope: !276)
!279 = !DILocation(line: 34, column: 22, scope: !280)
!280 = distinct !DILexicalBlock(scope: !276, file: !3, line: 34, column: 5)
!281 = !DILocation(line: 34, column: 24, scope: !280)
!282 = !DILocation(line: 34, column: 5, scope: !276)
!283 = !DILocation(line: 34, column: 88, scope: !280)
!284 = !DILocation(line: 34, column: 90, scope: !280)
!285 = !DILocation(line: 34, column: 80, scope: !280)
!286 = !DILocation(line: 34, column: 67, scope: !280)
!287 = !DILocation(line: 34, column: 123, scope: !280)
!288 = !DILocation(line: 34, column: 125, scope: !280)
!289 = !DILocation(line: 34, column: 99, scope: !280)
!290 = !DILocation(line: 34, column: 35, scope: !280)
!291 = !DILocation(line: 34, column: 31, scope: !280)
!292 = !DILocation(line: 34, column: 5, scope: !280)
!293 = distinct !{!293, !282, !294, !113}
!294 = !DILocation(line: 34, column: 129, scope: !276)
!295 = !DILocation(line: 35, column: 41, scope: !86)
!296 = !DILocation(line: 35, column: 60, scope: !86)
!297 = !DILocation(line: 35, column: 5, scope: !86)
!298 = !DILocation(line: 36, column: 5, scope: !86)
!299 = distinct !DISubprogram(name: "sum", scope: !3, file: !3, line: 8, type: !300, scopeLine: 8, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !89)
!300 = !DISubroutineType(types: !301)
!301 = !{!12, !9, !302}
!302 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !303, size: 64)
!303 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !12)
!304 = !DILocalVariable(name: "n", arg: 1, scope: !299, file: !3, line: 8, type: !9)
!305 = !DILocation(line: 8, column: 28, scope: !299)
!306 = !DILocalVariable(name: "v", arg: 2, scope: !299, file: !3, line: 8, type: !302)
!307 = !DILocation(line: 8, column: 50, scope: !299)
!308 = !DILocalVariable(name: "s", scope: !299, file: !3, line: 8, type: !12)
!309 = !DILocation(line: 8, column: 67, scope: !299)
!310 = !DILocalVariable(name: "i", scope: !311, file: !3, line: 8, type: !9)
!311 = distinct !DILexicalBlock(scope: !299, file: !3, line: 8, column: 74)
!312 = !DILocation(line: 8, column: 83, scope: !311)
!313 = !DILocation(line: 8, column: 79, scope: !311)
!314 = !DILocation(line: 8, column: 90, scope: !315)
!315 = distinct !DILexicalBlock(scope: !311, file: !3, line: 8, column: 74)
!316 = !DILocation(line: 8, column: 94, scope: !315)
!317 = !DILocation(line: 8, column: 92, scope: !315)
!318 = !DILocation(line: 8, column: 74, scope: !311)
!319 = !DILocation(line: 8, column: 107, scope: !315)
!320 = !DILocation(line: 8, column: 109, scope: !315)
!321 = !DILocation(line: 8, column: 104, scope: !315)
!322 = !DILocation(line: 8, column: 102, scope: !315)
!323 = !DILocation(line: 8, column: 98, scope: !315)
!324 = !DILocation(line: 8, column: 74, scope: !315)
!325 = distinct !{!325, !318, !326, !113}
!326 = !DILocation(line: 8, column: 110, scope: !311)
!327 = !DILocation(line: 8, column: 120, scope: !299)
!328 = !DILocation(line: 8, column: 113, scope: !299)
!329 = distinct !DISubprogram(name: "scale", scope: !3, file: !3, line: 6, type: !330, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !89)
!330 = !DISubroutineType(types: !331)
!331 = !{!12, !12, !9, !5}
!332 = !DILocalVariable(name: "x", arg: 1, scope: !329, file: !3, line: 6, type: !12)
!333 = !DILocation(line: 6, column: 38, scope: !329)
!334 = !DILocalVariable(name: "k", arg: 2, scope: !329, file: !3, line: 6, type: !9)
!335 = !DILocation(line: 6, column: 45, scope: !329)
!336 = !DILocalVariable(name: "d", arg: 3, scope: !329, file: !3, line: 6, type: !5)
!337 = !DILocation(line: 6, column: 55, scope: !329)
!338 = !DILocation(line: 6, column: 67, scope: !329)
!339 = !DILocation(line: 6, column: 71, scope: !329)
!340 = !DILocation(line: 6, column: 75, scope: !329)
!341 = !DILocation(line: 6, column: 73, scope: !329)
!342 = !DILocation(line: 6, column: 60, scope: !329)
!343 = distinct !DISubprogram(name: "pick", scope: !3, file: !3, line: 7, type: !344, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !2, retainedNodes: !89)
!344 = !DISubroutineType(types: !345)
!345 = !{!12, !12, !12}
!346 = !DILocalVariable(name: "a", arg: 1, scope: !343, file: !3, line: 7, type: !12)
!347 = !DILocation(line: 7, column: 37, scope: !343)
!348 = !DILocalVariable(name: "b", arg: 2, scope: !343, file: !3, line: 7, type: !12)
!349 = !DILocation(line: 7, column: 52, scope: !343)
!350 = !DILocation(line: 7, column: 64, scope: !343)
!351 = !DILocation(line: 7, column: 68, scope: !343)
!352 = !DILocation(line: 7, column: 66, scope: !343)
!353 = !DILocation(line: 7, column: 72, scope: !343)
!354 = !DILocation(line: 7, column: 76, scope: !343)
!355 = !DILocation(line: 7, column: 57, scope: !343)
