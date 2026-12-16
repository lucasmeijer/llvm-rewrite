; @source: tests/e2e/src/float/long_double_ops.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !90 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca [10 x x86_fp80], align 16
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca x86_fp80, align 16
  %8 = alloca i32, align 4
  %9 = alloca [4 x i64], align 16
  %10 = alloca i32, align 4
  %11 = alloca [4 x i64], align 16
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !118
    #dbg_declare(ptr %2, !94, !DIExpression(), !119)
  store i32 10, ptr %2, align 4, !dbg !120, !tbaa !121
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !122
    #dbg_declare(ptr %3, !95, !DIExpression(), !123)
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !124
    #dbg_declare(ptr %4, !97, !DIExpression(), !125)
  store i32 0, ptr %4, align 4, !dbg !126, !tbaa !121
  br label %14, !dbg !124

14:                                               ; preds = %27, %0
  %15 = load i32, ptr %4, align 4, !dbg !127, !tbaa !121
  %16 = load i32, ptr %2, align 4, !dbg !129, !tbaa !121
  %17 = icmp slt i32 %15, %16, !dbg !130
  br i1 %17, label %19, label %18, !dbg !131

18:                                               ; preds = %14
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !132
  br label %30

19:                                               ; preds = %14
  %20 = load i32, ptr %4, align 4, !dbg !133, !tbaa !121
  %21 = sext i32 %20 to i64, !dbg !134
  %22 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %21, !dbg !134
  %23 = load volatile x86_fp80, ptr %22, align 16, !dbg !135, !tbaa !136
  %24 = load i32, ptr %4, align 4, !dbg !138, !tbaa !121
  %25 = sext i32 %24 to i64, !dbg !139
  %26 = getelementptr inbounds [10 x x86_fp80], ptr %3, i64 0, i64 %25, !dbg !139
  store x86_fp80 %23, ptr %26, align 16, !dbg !140, !tbaa !136
  br label %27, !dbg !141

27:                                               ; preds = %19
  %28 = load i32, ptr %4, align 4, !dbg !142, !tbaa !121
  %29 = add nsw i32 %28, 1, !dbg !143
  store i32 %29, ptr %4, align 4, !dbg !144, !tbaa !121
  br label %14, !dbg !132, !llvm.loop !145

30:                                               ; preds = %18
  %31 = load i32, ptr %2, align 4, !dbg !149, !tbaa !121
  %32 = getelementptr inbounds [10 x x86_fp80], ptr %3, i64 0, i64 0, !dbg !150
  %33 = call x86_fp80 @sum(i32 noundef %31, ptr noundef %32), !dbg !151
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str, x86_fp80 noundef %33), !dbg !152
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !153
    #dbg_declare(ptr %5, !99, !DIExpression(), !154)
  store i32 0, ptr %5, align 4, !dbg !155, !tbaa !121
  br label %35, !dbg !153

35:                                               ; preds = %157, %30
  %36 = load i32, ptr %5, align 4, !dbg !156, !tbaa !121
  %37 = load i32, ptr %2, align 4, !dbg !157, !tbaa !121
  %38 = icmp slt i32 %36, %37, !dbg !158
  br i1 %38, label %40, label %39, !dbg !159

39:                                               ; preds = %35
  store i32 5, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !160
  br label %160

40:                                               ; preds = %35
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !161
    #dbg_declare(ptr %7, !101, !DIExpression(), !162)
  %41 = load i32, ptr %5, align 4, !dbg !163, !tbaa !121
  %42 = sext i32 %41 to i64, !dbg !164
  %43 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %42, !dbg !164
  %44 = load volatile x86_fp80, ptr %43, align 16, !dbg !165, !tbaa !136
  store x86_fp80 %44, ptr %7, align 16, !dbg !166, !tbaa !136
  %45 = load i32, ptr %5, align 4, !dbg !167, !tbaa !121
  %46 = load x86_fp80, ptr %7, align 16, !dbg !168, !tbaa !136
  %47 = fmul x86_fp80 %46, 3.000000e+00, !dbg !169
  %48 = load x86_fp80, ptr %7, align 16, !dbg !170, !tbaa !136
  %49 = fdiv x86_fp80 %48, 7.000000e+00, !dbg !171
  %50 = load x86_fp80, ptr %7, align 16, !dbg !172, !tbaa !136
  %51 = fsub x86_fp80 %50, 1.000000e-01, !dbg !173
  %52 = load x86_fp80, ptr %7, align 16, !dbg !174, !tbaa !136
  %53 = call x86_fp80 @scale(x86_fp80 noundef %52, i32 noundef -3, double noundef 2.500000e-01), !dbg !175
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %45, x86_fp80 noundef %47, x86_fp80 noundef %49, x86_fp80 noundef %51, x86_fp80 noundef %53), !dbg !176
  %55 = load x86_fp80, ptr %7, align 16, !dbg !177, !tbaa !136
  %56 = fptrunc x86_fp80 %55 to double, !dbg !178
  %57 = load x86_fp80, ptr %7, align 16, !dbg !179, !tbaa !136
  %58 = fptrunc x86_fp80 %57 to float, !dbg !180
  %59 = fpext float %58 to double, !dbg !181
  %60 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %56, double noundef %59), !dbg !182
  %61 = load x86_fp80, ptr %7, align 16, !dbg !183, !tbaa !136
  %62 = fcmp ogt x86_fp80 %61, -9.300000e+18, !dbg !185
  br i1 %62, label %63, label %74, !dbg !186

63:                                               ; preds = %40
  %64 = load x86_fp80, ptr %7, align 16, !dbg !187, !tbaa !136
  %65 = fcmp olt x86_fp80 %64, 9.300000e+18, !dbg !188
  br i1 %65, label %66, label %74, !dbg !189

66:                                               ; preds = %63
  %67 = load x86_fp80, ptr %7, align 16, !dbg !190, !tbaa !136
  %68 = load volatile x86_fp80, ptr getelementptr inbounds nuw (i8, ptr @vals, i64 96), align 16, !dbg !191, !tbaa !136
  %69 = fcmp une x86_fp80 %67, %68, !dbg !192
  br i1 %69, label %70, label %74, !dbg !193

70:                                               ; preds = %66
  %71 = load x86_fp80, ptr %7, align 16, !dbg !194, !tbaa !136
  %72 = fptosi x86_fp80 %71 to i64, !dbg !195
  %73 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %72), !dbg !196
  br label %74, !dbg !196

74:                                               ; preds = %70, %66, %63, %40
  %75 = load x86_fp80, ptr %7, align 16, !dbg !197, !tbaa !136
  %76 = fcmp oge x86_fp80 %75, 0.000000e+00, !dbg !199
  br i1 %76, label %77, label %84, !dbg !200

77:                                               ; preds = %74
  %78 = load x86_fp80, ptr %7, align 16, !dbg !201, !tbaa !136
  %79 = fcmp olt x86_fp80 %78, 1.800000e+19, !dbg !202
  br i1 %79, label %80, label %84, !dbg !203

80:                                               ; preds = %77
  %81 = load x86_fp80, ptr %7, align 16, !dbg !204, !tbaa !136
  %82 = fptoui x86_fp80 %81 to i64, !dbg !205
  %83 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %82), !dbg !206
  br label %84, !dbg !206

84:                                               ; preds = %80, %77, %74
  %85 = load x86_fp80, ptr %7, align 16, !dbg !207, !tbaa !136
  %86 = fcmp ogt x86_fp80 %85, f0xC01E8000000100000000, !dbg !209
  br i1 %86, label %87, label %98, !dbg !210

87:                                               ; preds = %84
  %88 = load x86_fp80, ptr %7, align 16, !dbg !211, !tbaa !136
  %89 = fcmp olt x86_fp80 %88, f0x401E8000000000000000, !dbg !212
  br i1 %89, label %90, label %98, !dbg !213

90:                                               ; preds = %87
  %91 = load x86_fp80, ptr %7, align 16, !dbg !214, !tbaa !136
  %92 = fptosi x86_fp80 %91 to i32, !dbg !215
  %93 = load x86_fp80, ptr %7, align 16, !dbg !216, !tbaa !136
  %94 = fptosi x86_fp80 %93 to i32, !dbg !217
  %95 = trunc i32 %94 to i8, !dbg !218
  %96 = zext i8 %95 to i32, !dbg !219
  %97 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %92, i32 noundef %96), !dbg !220
  br label %98, !dbg !220

98:                                               ; preds = %90, %87, %84
  %99 = load x86_fp80, ptr %7, align 16, !dbg !221, !tbaa !136
  %100 = fcmp oge x86_fp80 %99, 0.000000e+00, !dbg !223
  br i1 %100, label %101, label %108, !dbg !224

101:                                              ; preds = %98
  %102 = load x86_fp80, ptr %7, align 16, !dbg !225, !tbaa !136
  %103 = fcmp olt x86_fp80 %102, f0x401F8000000000000000, !dbg !226
  br i1 %103, label %104, label %108, !dbg !227

104:                                              ; preds = %101
  %105 = load x86_fp80, ptr %7, align 16, !dbg !228, !tbaa !136
  %106 = fptoui x86_fp80 %105 to i32, !dbg !229
  %107 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %106), !dbg !230
  br label %108, !dbg !230

108:                                              ; preds = %104, %101, %98
  %109 = load x86_fp80, ptr %7, align 16, !dbg !231, !tbaa !136
  %110 = call x86_fp80 @llvm.fabs.f80(x86_fp80 %109), !dbg !232
  %111 = load x86_fp80, ptr %7, align 16, !dbg !233, !tbaa !136
  %112 = call x86_fp80 @llvm.floor.f80(x86_fp80 %111), !dbg !234
  %113 = load x86_fp80, ptr %7, align 16, !dbg !235, !tbaa !136
  %114 = fcmp oge x86_fp80 %113, 0.000000e+00, !dbg !236
  br i1 %114, label %115, label %118, !dbg !237

115:                                              ; preds = %108
  %116 = load x86_fp80, ptr %7, align 16, !dbg !238, !tbaa !136
  %117 = call x86_fp80 @sqrtl(x86_fp80 noundef %116) #5, !dbg !239
  br label %119, !dbg !235

118:                                              ; preds = %108
  br label %119, !dbg !235

119:                                              ; preds = %118, %115
  %120 = phi x86_fp80 [ %117, %115 ], [ -1.000000e+00, %118 ], !dbg !235
  %121 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, x86_fp80 noundef %110, x86_fp80 noundef %112, x86_fp80 noundef %120), !dbg !240
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !241
    #dbg_declare(ptr %8, !104, !DIExpression(), !242)
  store i32 0, ptr %8, align 4, !dbg !243, !tbaa !121
  br label %122, !dbg !241

122:                                              ; preds = %152, %119
  %123 = load i32, ptr %8, align 4, !dbg !244, !tbaa !121
  %124 = load i32, ptr %2, align 4, !dbg !246, !tbaa !121
  %125 = icmp slt i32 %123, %124, !dbg !247
  br i1 %125, label %127, label %126, !dbg !248

126:                                              ; preds = %122
  store i32 8, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !249
  br label %155

127:                                              ; preds = %122
  %128 = load x86_fp80, ptr %7, align 16, !dbg !250, !tbaa !136
  %129 = load i32, ptr %8, align 4, !dbg !251, !tbaa !121
  %130 = sext i32 %129 to i64, !dbg !252
  %131 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %130, !dbg !252
  %132 = load volatile x86_fp80, ptr %131, align 16, !dbg !252, !tbaa !136
  %133 = fcmp olt x86_fp80 %128, %132, !dbg !253
  %134 = zext i1 %133 to i32, !dbg !253
  %135 = load x86_fp80, ptr %7, align 16, !dbg !254, !tbaa !136
  %136 = load i32, ptr %8, align 4, !dbg !255, !tbaa !121
  %137 = sext i32 %136 to i64, !dbg !256
  %138 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %137, !dbg !256
  %139 = load volatile x86_fp80, ptr %138, align 16, !dbg !256, !tbaa !136
  %140 = fcmp oeq x86_fp80 %135, %139, !dbg !257
  %141 = zext i1 %140 to i32, !dbg !257
  %142 = load x86_fp80, ptr %7, align 16, !dbg !258, !tbaa !136
  %143 = load i32, ptr %8, align 4, !dbg !259, !tbaa !121
  %144 = sext i32 %143 to i64, !dbg !260
  %145 = getelementptr inbounds [10 x x86_fp80], ptr @vals, i64 0, i64 %144, !dbg !260
  %146 = load volatile x86_fp80, ptr %145, align 16, !dbg !260, !tbaa !136
  %147 = call x86_fp80 @pick(x86_fp80 noundef %142, x86_fp80 noundef %146), !dbg !261
  %148 = load x86_fp80, ptr %7, align 16, !dbg !262, !tbaa !136
  %149 = fcmp oeq x86_fp80 %147, %148, !dbg !263
  %150 = zext i1 %149 to i32, !dbg !263
  %151 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %134, i32 noundef %141, i32 noundef %150), !dbg !264
  br label %152, !dbg !265

152:                                              ; preds = %127
  %153 = load i32, ptr %8, align 4, !dbg !266, !tbaa !121
  %154 = add nsw i32 %153, 1, !dbg !267
  store i32 %154, ptr %8, align 4, !dbg !268, !tbaa !121
  br label %122, !dbg !249, !llvm.loop !269

155:                                              ; preds = %126
  %156 = call i32 (ptr, ...) @printf(ptr noundef @.str.9), !dbg !272
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !273
  br label %157, !dbg !274

157:                                              ; preds = %155
  %158 = load i32, ptr %5, align 4, !dbg !275, !tbaa !121
  %159 = add nsw i32 %158, 1, !dbg !276
  store i32 %159, ptr %5, align 4, !dbg !277, !tbaa !121
  br label %35, !dbg !160, !llvm.loop !278

160:                                              ; preds = %39
  call void @llvm.lifetime.start.p0(ptr %9) #5, !dbg !281
    #dbg_declare(ptr %9, !106, !DIExpression(), !282)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %9, ptr align 16 @__const.main.us, i64 32, i1 false), !dbg !283
  call void @llvm.lifetime.start.p0(ptr %10) #5, !dbg !284
    #dbg_declare(ptr %10, !110, !DIExpression(), !285)
  store i32 0, ptr %10, align 4, !dbg !286, !tbaa !121
  br label %161, !dbg !284

161:                                              ; preds = %172, %160
  %162 = load i32, ptr %10, align 4, !dbg !287, !tbaa !121
  %163 = icmp slt i32 %162, 4, !dbg !289
  br i1 %163, label %165, label %164, !dbg !290

164:                                              ; preds = %161
  store i32 11, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %10) #5, !dbg !291
  br label %175

165:                                              ; preds = %161
  %166 = load i32, ptr %10, align 4, !dbg !292, !tbaa !121
  %167 = sext i32 %166 to i64, !dbg !293
  %168 = getelementptr inbounds [4 x i64], ptr %9, i64 0, i64 %167, !dbg !293
  %169 = load i64, ptr %168, align 8, !dbg !293, !tbaa !294
  %170 = uitofp i64 %169 to x86_fp80, !dbg !296
  %171 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, x86_fp80 noundef %170), !dbg !297
  br label %172, !dbg !298

172:                                              ; preds = %165
  %173 = load i32, ptr %10, align 4, !dbg !299, !tbaa !121
  %174 = add nsw i32 %173, 1, !dbg !300
  store i32 %174, ptr %10, align 4, !dbg !301, !tbaa !121
  br label %161, !dbg !291, !llvm.loop !302

175:                                              ; preds = %164
  call void @llvm.lifetime.start.p0(ptr %11) #5, !dbg !305
    #dbg_declare(ptr %11, !112, !DIExpression(), !306)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %11, ptr align 16 @__const.main.ss, i64 32, i1 false), !dbg !307
  call void @llvm.lifetime.start.p0(ptr %12) #5, !dbg !308
    #dbg_declare(ptr %12, !114, !DIExpression(), !309)
  store i32 0, ptr %12, align 4, !dbg !310, !tbaa !121
  br label %176, !dbg !308

176:                                              ; preds = %187, %175
  %177 = load i32, ptr %12, align 4, !dbg !311, !tbaa !121
  %178 = icmp slt i32 %177, 4, !dbg !313
  br i1 %178, label %180, label %179, !dbg !314

179:                                              ; preds = %176
  store i32 14, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %12) #5, !dbg !315
  br label %190

180:                                              ; preds = %176
  %181 = load i32, ptr %12, align 4, !dbg !316, !tbaa !121
  %182 = sext i32 %181 to i64, !dbg !317
  %183 = getelementptr inbounds [4 x i64], ptr %11, i64 0, i64 %182, !dbg !317
  %184 = load i64, ptr %183, align 8, !dbg !317, !tbaa !294
  %185 = sitofp i64 %184 to x86_fp80, !dbg !318
  %186 = call i32 (ptr, ...) @printf(ptr noundef @.str.11, x86_fp80 noundef %185), !dbg !319
  br label %187, !dbg !320

187:                                              ; preds = %180
  %188 = load i32, ptr %12, align 4, !dbg !321, !tbaa !121
  %189 = add nsw i32 %188, 1, !dbg !322
  store i32 %189, ptr %12, align 4, !dbg !323, !tbaa !121
  br label %176, !dbg !315, !llvm.loop !324

190:                                              ; preds = %179
  call void @llvm.lifetime.start.p0(ptr %13) #5, !dbg !327
    #dbg_declare(ptr %13, !116, !DIExpression(), !328)
  store i32 -2, ptr %13, align 4, !dbg !329, !tbaa !121
  br label %191, !dbg !327

191:                                              ; preds = %204, %190
  %192 = load i32, ptr %13, align 4, !dbg !330, !tbaa !121
  %193 = icmp sle i32 %192, 2, !dbg !332
  br i1 %193, label %195, label %194, !dbg !333

194:                                              ; preds = %191
  store i32 17, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %13) #5, !dbg !334
  br label %207

195:                                              ; preds = %191
  %196 = load i32, ptr %13, align 4, !dbg !335, !tbaa !121
  %197 = mul nsw i32 %196, 1000, !dbg !336
  %198 = trunc i32 %197 to i16, !dbg !337
  %199 = sitofp i16 %198 to x86_fp80, !dbg !338
  %200 = load i32, ptr %13, align 4, !dbg !339, !tbaa !121
  %201 = mul nsw i32 %200, 7, !dbg !340
  %202 = uitofp i32 %201 to x86_fp80, !dbg !341
  %203 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, x86_fp80 noundef %199, x86_fp80 noundef %202), !dbg !342
  br label %204, !dbg !343

204:                                              ; preds = %195
  %205 = load i32, ptr %13, align 4, !dbg !344, !tbaa !121
  %206 = add nsw i32 %205, 1, !dbg !345
  store i32 %206, ptr %13, align 4, !dbg !346, !tbaa !121
  br label %191, !dbg !334, !llvm.loop !347

207:                                              ; preds = %194
  %208 = call x86_fp80 @ldexpl(x86_fp80 noundef 1.250000e+00, i32 noundef 40) #5, !dbg !350
  %209 = call x86_fp80 @powl(x86_fp80 noundef 2.000000e+00, x86_fp80 noundef 5.000000e-01) #5, !dbg !351
  %210 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, x86_fp80 noundef %208, x86_fp80 noundef %209), !dbg !352
  store i32 0, ptr %1, align 4, !dbg !353
  store i32 1, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %11) #5, !dbg !354
  call void @llvm.lifetime.end.p0(ptr %9) #5, !dbg !354
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !354
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !354
  %211 = load i32, ptr %1, align 4, !dbg !355
  ret i32 %211, !dbg !356
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !357 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind uwtable
define internal x86_fp80 @sum(i32 noundef %0, ptr noundef %1) #0 !dbg !364 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca x86_fp80, align 16
  %6 = alloca i32, align 4
  store i32 %0, ptr %3, align 4, !tbaa !121
    #dbg_declare(ptr %3, !370, !DIExpression(), !375)
  store ptr %1, ptr %4, align 8, !tbaa !376
    #dbg_declare(ptr %4, !371, !DIExpression(), !379)
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !380
    #dbg_declare(ptr %5, !372, !DIExpression(), !381)
  store x86_fp80 0.000000e+00, ptr %5, align 16, !dbg !382, !tbaa !136
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !383
    #dbg_declare(ptr %6, !373, !DIExpression(), !384)
  store i32 0, ptr %6, align 4, !dbg !385, !tbaa !121
  br label %7, !dbg !383

7:                                                ; preds = %20, %2
  %8 = load i32, ptr %6, align 4, !dbg !386, !tbaa !121
  %9 = load i32, ptr %3, align 4, !dbg !388, !tbaa !121
  %10 = icmp slt i32 %8, %9, !dbg !389
  br i1 %10, label %12, label %11, !dbg !390

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !391
  br label %23

12:                                               ; preds = %7
  %13 = load ptr, ptr %4, align 8, !dbg !392, !tbaa !376
  %14 = load i32, ptr %6, align 4, !dbg !393, !tbaa !121
  %15 = sext i32 %14 to i64, !dbg !392
  %16 = getelementptr inbounds x86_fp80, ptr %13, i64 %15, !dbg !392
  %17 = load x86_fp80, ptr %16, align 16, !dbg !392, !tbaa !136
  %18 = load x86_fp80, ptr %5, align 16, !dbg !394, !tbaa !136
  %19 = fadd x86_fp80 %18, %17, !dbg !395
  store x86_fp80 %19, ptr %5, align 16, !dbg !396, !tbaa !136
  br label %20, !dbg !397

20:                                               ; preds = %12
  %21 = load i32, ptr %6, align 4, !dbg !398, !tbaa !121
  %22 = add nsw i32 %21, 1, !dbg !399
  store i32 %22, ptr %6, align 4, !dbg !400, !tbaa !121
  br label %7, !dbg !391, !llvm.loop !401

23:                                               ; preds = %11
  %24 = load x86_fp80, ptr %5, align 16, !dbg !404, !tbaa !136
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !405
  ret x86_fp80 %24, !dbg !406
}

; Function Attrs: nounwind uwtable
define internal x86_fp80 @scale(x86_fp80 noundef %0, i32 noundef %1, double noundef %2) #0 !dbg !407 {
  %4 = alloca x86_fp80, align 16
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  store x86_fp80 %0, ptr %4, align 16, !tbaa !136
    #dbg_declare(ptr %4, !411, !DIExpression(), !414)
  store i32 %1, ptr %5, align 4, !tbaa !121
    #dbg_declare(ptr %5, !412, !DIExpression(), !415)
  store double %2, ptr %6, align 8, !tbaa !416
    #dbg_declare(ptr %6, !413, !DIExpression(), !418)
  %7 = load x86_fp80, ptr %4, align 16, !dbg !419, !tbaa !136
  %8 = load i32, ptr %5, align 4, !dbg !420, !tbaa !121
  %9 = sitofp i32 %8 to x86_fp80, !dbg !420
  %10 = load double, ptr %6, align 8, !dbg !421, !tbaa !416
  %11 = fpext double %10 to x86_fp80, !dbg !421
  %12 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %7, x86_fp80 %9, x86_fp80 %11), !dbg !422
  ret x86_fp80 %12, !dbg !423
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fabs.f80(x86_fp80) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.floor.f80(x86_fp80) #3

; Function Attrs: nounwind
declare !dbg !424 x86_fp80 @sqrtl(x86_fp80 noundef) #4

; Function Attrs: nounwind uwtable
define internal x86_fp80 @pick(x86_fp80 noundef %0, x86_fp80 noundef %1) #0 !dbg !428 {
  %3 = alloca x86_fp80, align 16
  %4 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %3, align 16, !tbaa !136
    #dbg_declare(ptr %3, !432, !DIExpression(), !434)
  store x86_fp80 %1, ptr %4, align 16, !tbaa !136
    #dbg_declare(ptr %4, !433, !DIExpression(), !435)
  %5 = load x86_fp80, ptr %3, align 16, !dbg !436, !tbaa !136
  %6 = load x86_fp80, ptr %4, align 16, !dbg !437, !tbaa !136
  %7 = fcmp ogt x86_fp80 %5, %6, !dbg !438
  br i1 %7, label %8, label %10, !dbg !439

8:                                                ; preds = %2
  %9 = load x86_fp80, ptr %3, align 16, !dbg !440, !tbaa !136
  br label %12, !dbg !436

10:                                               ; preds = %2
  %11 = load x86_fp80, ptr %4, align 16, !dbg !441, !tbaa !136
  br label %12, !dbg !436

12:                                               ; preds = %10, %8
  %13 = phi x86_fp80 [ %9, %8 ], [ %11, %10 ], !dbg !442
  ret x86_fp80 %13, !dbg !443
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nounwind
declare !dbg !444 x86_fp80 @ldexpl(x86_fp80 noundef, i32 noundef) #4

; Function Attrs: nounwind
declare !dbg !447 x86_fp80 @powl(x86_fp80 noundef, x86_fp80 noundef) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!79, !80, !81, !82, !83}
!llvm.ident = !{!84}
!llvm.errno.tbaa = !{!85}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "vals", scope: !2, file: !3, line: 10, type: !77, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !14, splitDebugInlining: false, nameTableKind: None)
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
!84 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!85 = !{!86, !87, i64 0}
!86 = !{!"__libc_errno", !87, i64 0}
!87 = !{!"int", !88, i64 0}
!88 = !{!"omnipotent char", !89, i64 0}
!89 = !{!"Simple C/C++ TBAA"}
!90 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 13, type: !91, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !93, keyInstructions: true)
!91 = !DISubroutineType(types: !92)
!92 = !{!9}
!93 = !{!94, !95, !97, !99, !101, !104, !106, !110, !112, !114, !116}
!94 = !DILocalVariable(name: "n", scope: !90, file: !3, line: 14, type: !9)
!95 = !DILocalVariable(name: "v", scope: !90, file: !3, line: 15, type: !96)
!96 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 1280, elements: !34)
!97 = !DILocalVariable(name: "i", scope: !98, file: !3, line: 16, type: !9)
!98 = distinct !DILexicalBlock(scope: !90, file: !3, line: 16, column: 5)
!99 = !DILocalVariable(name: "i", scope: !100, file: !3, line: 18, type: !9)
!100 = distinct !DILexicalBlock(scope: !90, file: !3, line: 18, column: 5)
!101 = !DILocalVariable(name: "x", scope: !102, file: !3, line: 19, type: !12)
!102 = distinct !DILexicalBlock(scope: !103, file: !3, line: 18, column: 33)
!103 = distinct !DILexicalBlock(scope: !100, file: !3, line: 18, column: 5)
!104 = !DILocalVariable(name: "j", scope: !105, file: !3, line: 27, type: !9)
!105 = distinct !DILexicalBlock(scope: !102, file: !3, line: 27, column: 9)
!106 = !DILocalVariable(name: "us", scope: !90, file: !3, line: 30, type: !107)
!107 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 256, elements: !108)
!108 = !{!109}
!109 = !DISubrange(count: 4)
!110 = !DILocalVariable(name: "i", scope: !111, file: !3, line: 31, type: !9)
!111 = distinct !DILexicalBlock(scope: !90, file: !3, line: 31, column: 5)
!112 = !DILocalVariable(name: "ss", scope: !90, file: !3, line: 32, type: !113)
!113 = !DICompositeType(tag: DW_TAG_array_type, baseType: !7, size: 256, elements: !108)
!114 = !DILocalVariable(name: "i", scope: !115, file: !3, line: 33, type: !9)
!115 = distinct !DILexicalBlock(scope: !90, file: !3, line: 33, column: 5)
!116 = !DILocalVariable(name: "i", scope: !117, file: !3, line: 34, type: !9)
!117 = distinct !DILexicalBlock(scope: !90, file: !3, line: 34, column: 5)
!118 = !DILocation(line: 14, column: 5, scope: !90)
!119 = !DILocation(line: 14, column: 9, scope: !90)
!120 = !DILocation(line: 14, column: 9, scope: !90, atomGroup: 1, atomRank: 1)
!121 = !{!87, !87, i64 0}
!122 = !DILocation(line: 15, column: 5, scope: !90)
!123 = !DILocation(line: 15, column: 17, scope: !90)
!124 = !DILocation(line: 16, column: 10, scope: !98)
!125 = !DILocation(line: 16, column: 14, scope: !98)
!126 = !DILocation(line: 16, column: 14, scope: !98, atomGroup: 2, atomRank: 1)
!127 = !DILocation(line: 16, column: 21, scope: !128)
!128 = distinct !DILexicalBlock(scope: !98, file: !3, line: 16, column: 5)
!129 = !DILocation(line: 16, column: 25, scope: !128)
!130 = !DILocation(line: 16, column: 23, scope: !128, atomGroup: 3, atomRank: 1)
!131 = !DILocation(line: 16, column: 5, scope: !98, atomGroup: 4, atomRank: 1)
!132 = !DILocation(line: 16, column: 5, scope: !128)
!133 = !DILocation(line: 16, column: 45, scope: !128)
!134 = !DILocation(line: 16, column: 40, scope: !128)
!135 = !DILocation(line: 16, column: 40, scope: !128, atomGroup: 5, atomRank: 2)
!136 = !{!137, !137, i64 0}
!137 = !{!"long double", !88, i64 0}
!138 = !DILocation(line: 16, column: 35, scope: !128)
!139 = !DILocation(line: 16, column: 33, scope: !128)
!140 = !DILocation(line: 16, column: 38, scope: !128, atomGroup: 5, atomRank: 1)
!141 = !DILocation(line: 16, column: 33, scope: !128, atomGroup: 7, atomRank: 1)
!142 = !DILocation(line: 16, column: 29, scope: !128)
!143 = !DILocation(line: 16, column: 29, scope: !128, atomGroup: 6, atomRank: 2)
!144 = !DILocation(line: 16, column: 29, scope: !128, atomGroup: 6, atomRank: 1)
!145 = distinct !{!145, !146, !147, !148}
!146 = !DILocation(line: 16, column: 5, scope: !98)
!147 = !DILocation(line: 16, column: 46, scope: !98)
!148 = !{!"llvm.loop.mustprogress"}
!149 = !DILocation(line: 17, column: 32, scope: !90)
!150 = !DILocation(line: 17, column: 35, scope: !90)
!151 = !DILocation(line: 17, column: 28, scope: !90)
!152 = !DILocation(line: 17, column: 5, scope: !90)
!153 = !DILocation(line: 18, column: 10, scope: !100)
!154 = !DILocation(line: 18, column: 14, scope: !100)
!155 = !DILocation(line: 18, column: 14, scope: !100, atomGroup: 8, atomRank: 1)
!156 = !DILocation(line: 18, column: 21, scope: !103)
!157 = !DILocation(line: 18, column: 25, scope: !103)
!158 = !DILocation(line: 18, column: 23, scope: !103, atomGroup: 9, atomRank: 1)
!159 = !DILocation(line: 18, column: 5, scope: !100, atomGroup: 10, atomRank: 1)
!160 = !DILocation(line: 18, column: 5, scope: !103)
!161 = !DILocation(line: 19, column: 9, scope: !102)
!162 = !DILocation(line: 19, column: 21, scope: !102)
!163 = !DILocation(line: 19, column: 30, scope: !102)
!164 = !DILocation(line: 19, column: 25, scope: !102)
!165 = !DILocation(line: 19, column: 25, scope: !102, atomGroup: 11, atomRank: 2)
!166 = !DILocation(line: 19, column: 21, scope: !102, atomGroup: 11, atomRank: 1)
!167 = !DILocation(line: 20, column: 53, scope: !102)
!168 = !DILocation(line: 20, column: 56, scope: !102)
!169 = !DILocation(line: 20, column: 58, scope: !102)
!170 = !DILocation(line: 20, column: 63, scope: !102)
!171 = !DILocation(line: 20, column: 65, scope: !102)
!172 = !DILocation(line: 20, column: 70, scope: !102)
!173 = !DILocation(line: 20, column: 72, scope: !102)
!174 = !DILocation(line: 20, column: 86, scope: !102)
!175 = !DILocation(line: 20, column: 80, scope: !102)
!176 = !DILocation(line: 20, column: 9, scope: !102)
!177 = !DILocation(line: 21, column: 45, scope: !102)
!178 = !DILocation(line: 21, column: 37, scope: !102)
!179 = !DILocation(line: 21, column: 63, scope: !102)
!180 = !DILocation(line: 21, column: 56, scope: !102)
!181 = !DILocation(line: 21, column: 48, scope: !102)
!182 = !DILocation(line: 21, column: 9, scope: !102)
!183 = !DILocation(line: 22, column: 13, scope: !184)
!184 = distinct !DILexicalBlock(scope: !102, file: !3, line: 22, column: 13)
!185 = !DILocation(line: 22, column: 15, scope: !184, atomGroup: 12, atomRank: 2)
!186 = !DILocation(line: 22, column: 26, scope: !184, atomGroup: 12, atomRank: 1)
!187 = !DILocation(line: 22, column: 29, scope: !184)
!188 = !DILocation(line: 22, column: 31, scope: !184, atomGroup: 13, atomRank: 2)
!189 = !DILocation(line: 22, column: 41, scope: !184, atomGroup: 13, atomRank: 1)
!190 = !DILocation(line: 22, column: 44, scope: !184)
!191 = !DILocation(line: 22, column: 49, scope: !184)
!192 = !DILocation(line: 22, column: 46, scope: !184, atomGroup: 14, atomRank: 2)
!193 = !DILocation(line: 22, column: 41, scope: !184, atomGroup: 14, atomRank: 1)
!194 = !DILocation(line: 22, column: 89, scope: !184)
!195 = !DILocation(line: 22, column: 78, scope: !184)
!196 = !DILocation(line: 22, column: 58, scope: !184)
!197 = !DILocation(line: 23, column: 13, scope: !198)
!198 = distinct !DILexicalBlock(scope: !102, file: !3, line: 23, column: 13)
!199 = !DILocation(line: 23, column: 15, scope: !198, atomGroup: 15, atomRank: 2)
!200 = !DILocation(line: 23, column: 20, scope: !198, atomGroup: 15, atomRank: 1)
!201 = !DILocation(line: 23, column: 23, scope: !198)
!202 = !DILocation(line: 23, column: 25, scope: !198, atomGroup: 16, atomRank: 2)
!203 = !DILocation(line: 23, column: 20, scope: !198, atomGroup: 16, atomRank: 1)
!204 = !DILocation(line: 23, column: 76, scope: !198)
!205 = !DILocation(line: 23, column: 56, scope: !198)
!206 = !DILocation(line: 23, column: 36, scope: !198)
!207 = !DILocation(line: 24, column: 13, scope: !208)
!208 = distinct !DILexicalBlock(scope: !102, file: !3, line: 24, column: 13)
!209 = !DILocation(line: 24, column: 15, scope: !208, atomGroup: 17, atomRank: 2)
!210 = !DILocation(line: 24, column: 32, scope: !208, atomGroup: 17, atomRank: 1)
!211 = !DILocation(line: 24, column: 35, scope: !208)
!212 = !DILocation(line: 24, column: 37, scope: !208, atomGroup: 18, atomRank: 2)
!213 = !DILocation(line: 24, column: 32, scope: !208, atomGroup: 18, atomRank: 1)
!214 = !DILocation(line: 24, column: 83, scope: !208)
!215 = !DILocation(line: 24, column: 78, scope: !208)
!216 = !DILocation(line: 24, column: 116, scope: !208)
!217 = !DILocation(line: 24, column: 111, scope: !208)
!218 = !DILocation(line: 24, column: 96, scope: !208)
!219 = !DILocation(line: 24, column: 86, scope: !208)
!220 = !DILocation(line: 24, column: 54, scope: !208)
!221 = !DILocation(line: 25, column: 13, scope: !222)
!222 = distinct !DILexicalBlock(scope: !102, file: !3, line: 25, column: 13)
!223 = !DILocation(line: 25, column: 15, scope: !222, atomGroup: 19, atomRank: 2)
!224 = !DILocation(line: 25, column: 20, scope: !222, atomGroup: 19, atomRank: 1)
!225 = !DILocation(line: 25, column: 23, scope: !222)
!226 = !DILocation(line: 25, column: 25, scope: !222, atomGroup: 20, atomRank: 2)
!227 = !DILocation(line: 25, column: 20, scope: !222, atomGroup: 20, atomRank: 1)
!228 = !DILocation(line: 25, column: 70, scope: !222)
!229 = !DILocation(line: 25, column: 60, scope: !222)
!230 = !DILocation(line: 25, column: 42, scope: !222)
!231 = !DILocation(line: 26, column: 65, scope: !102)
!232 = !DILocation(line: 26, column: 59, scope: !102)
!233 = !DILocation(line: 26, column: 76, scope: !102)
!234 = !DILocation(line: 26, column: 69, scope: !102)
!235 = !DILocation(line: 26, column: 80, scope: !102)
!236 = !DILocation(line: 26, column: 82, scope: !102, atomGroup: 21, atomRank: 2)
!237 = !DILocation(line: 26, column: 80, scope: !102, atomGroup: 21, atomRank: 1)
!238 = !DILocation(line: 26, column: 95, scope: !102)
!239 = !DILocation(line: 26, column: 89, scope: !102)
!240 = !DILocation(line: 26, column: 9, scope: !102)
!241 = !DILocation(line: 27, column: 14, scope: !105)
!242 = !DILocation(line: 27, column: 18, scope: !105)
!243 = !DILocation(line: 27, column: 18, scope: !105, atomGroup: 22, atomRank: 1)
!244 = !DILocation(line: 27, column: 25, scope: !245)
!245 = distinct !DILexicalBlock(scope: !105, file: !3, line: 27, column: 9)
!246 = !DILocation(line: 27, column: 29, scope: !245)
!247 = !DILocation(line: 27, column: 27, scope: !245, atomGroup: 23, atomRank: 1)
!248 = !DILocation(line: 27, column: 9, scope: !105, atomGroup: 24, atomRank: 1)
!249 = !DILocation(line: 27, column: 9, scope: !245)
!250 = !DILocation(line: 27, column: 55, scope: !245)
!251 = !DILocation(line: 27, column: 64, scope: !245)
!252 = !DILocation(line: 27, column: 59, scope: !245)
!253 = !DILocation(line: 27, column: 57, scope: !245)
!254 = !DILocation(line: 27, column: 68, scope: !245)
!255 = !DILocation(line: 27, column: 78, scope: !245)
!256 = !DILocation(line: 27, column: 73, scope: !245)
!257 = !DILocation(line: 27, column: 70, scope: !245)
!258 = !DILocation(line: 27, column: 87, scope: !245)
!259 = !DILocation(line: 27, column: 95, scope: !245)
!260 = !DILocation(line: 27, column: 90, scope: !245)
!261 = !DILocation(line: 27, column: 82, scope: !245)
!262 = !DILocation(line: 27, column: 102, scope: !245)
!263 = !DILocation(line: 27, column: 99, scope: !245)
!264 = !DILocation(line: 27, column: 37, scope: !245)
!265 = !DILocation(line: 27, column: 37, scope: !245, atomGroup: 26, atomRank: 1)
!266 = !DILocation(line: 27, column: 33, scope: !245)
!267 = !DILocation(line: 27, column: 33, scope: !245, atomGroup: 25, atomRank: 2)
!268 = !DILocation(line: 27, column: 33, scope: !245, atomGroup: 25, atomRank: 1)
!269 = distinct !{!269, !270, !271, !148}
!270 = !DILocation(line: 27, column: 9, scope: !105)
!271 = !DILocation(line: 27, column: 103, scope: !105)
!272 = !DILocation(line: 28, column: 9, scope: !102)
!273 = !DILocation(line: 29, column: 5, scope: !103)
!274 = !DILocation(line: 29, column: 5, scope: !102, atomGroup: 28, atomRank: 1)
!275 = !DILocation(line: 18, column: 29, scope: !103)
!276 = !DILocation(line: 18, column: 29, scope: !103, atomGroup: 27, atomRank: 2)
!277 = !DILocation(line: 18, column: 29, scope: !103, atomGroup: 27, atomRank: 1)
!278 = distinct !{!278, !279, !280, !148}
!279 = !DILocation(line: 18, column: 5, scope: !100)
!280 = !DILocation(line: 29, column: 5, scope: !100)
!281 = !DILocation(line: 30, column: 5, scope: !90)
!282 = !DILocation(line: 30, column: 24, scope: !90)
!283 = !DILocation(line: 30, column: 24, scope: !90, atomGroup: 29, atomRank: 1)
!284 = !DILocation(line: 31, column: 10, scope: !111)
!285 = !DILocation(line: 31, column: 14, scope: !111)
!286 = !DILocation(line: 31, column: 14, scope: !111, atomGroup: 30, atomRank: 1)
!287 = !DILocation(line: 31, column: 21, scope: !288)
!288 = distinct !DILexicalBlock(scope: !111, file: !3, line: 31, column: 5)
!289 = !DILocation(line: 31, column: 23, scope: !288, atomGroup: 31, atomRank: 1)
!290 = !DILocation(line: 31, column: 5, scope: !111, atomGroup: 32, atomRank: 1)
!291 = !DILocation(line: 31, column: 5, scope: !288)
!292 = !DILocation(line: 31, column: 76, scope: !288)
!293 = !DILocation(line: 31, column: 73, scope: !288)
!294 = !{!295, !295, i64 0}
!295 = !{!"long long", !88, i64 0}
!296 = !DILocation(line: 31, column: 60, scope: !288)
!297 = !DILocation(line: 31, column: 33, scope: !288)
!298 = !DILocation(line: 31, column: 33, scope: !288, atomGroup: 34, atomRank: 1)
!299 = !DILocation(line: 31, column: 29, scope: !288)
!300 = !DILocation(line: 31, column: 29, scope: !288, atomGroup: 33, atomRank: 2)
!301 = !DILocation(line: 31, column: 29, scope: !288, atomGroup: 33, atomRank: 1)
!302 = distinct !{!302, !303, !304, !148}
!303 = !DILocation(line: 31, column: 5, scope: !111)
!304 = !DILocation(line: 31, column: 78, scope: !111)
!305 = !DILocation(line: 32, column: 5, scope: !90)
!306 = !DILocation(line: 32, column: 15, scope: !90)
!307 = !DILocation(line: 32, column: 15, scope: !90, atomGroup: 35, atomRank: 1)
!308 = !DILocation(line: 33, column: 10, scope: !115)
!309 = !DILocation(line: 33, column: 14, scope: !115)
!310 = !DILocation(line: 33, column: 14, scope: !115, atomGroup: 36, atomRank: 1)
!311 = !DILocation(line: 33, column: 21, scope: !312)
!312 = distinct !DILexicalBlock(scope: !115, file: !3, line: 33, column: 5)
!313 = !DILocation(line: 33, column: 23, scope: !312, atomGroup: 37, atomRank: 1)
!314 = !DILocation(line: 33, column: 5, scope: !115, atomGroup: 38, atomRank: 1)
!315 = !DILocation(line: 33, column: 5, scope: !312)
!316 = !DILocation(line: 33, column: 76, scope: !312)
!317 = !DILocation(line: 33, column: 73, scope: !312)
!318 = !DILocation(line: 33, column: 60, scope: !312)
!319 = !DILocation(line: 33, column: 33, scope: !312)
!320 = !DILocation(line: 33, column: 33, scope: !312, atomGroup: 40, atomRank: 1)
!321 = !DILocation(line: 33, column: 29, scope: !312)
!322 = !DILocation(line: 33, column: 29, scope: !312, atomGroup: 39, atomRank: 2)
!323 = !DILocation(line: 33, column: 29, scope: !312, atomGroup: 39, atomRank: 1)
!324 = distinct !{!324, !325, !326, !148}
!325 = !DILocation(line: 33, column: 5, scope: !115)
!326 = !DILocation(line: 33, column: 78, scope: !115)
!327 = !DILocation(line: 34, column: 10, scope: !117)
!328 = !DILocation(line: 34, column: 14, scope: !117)
!329 = !DILocation(line: 34, column: 14, scope: !117, atomGroup: 41, atomRank: 1)
!330 = !DILocation(line: 34, column: 22, scope: !331)
!331 = distinct !DILexicalBlock(scope: !117, file: !3, line: 34, column: 5)
!332 = !DILocation(line: 34, column: 24, scope: !331, atomGroup: 42, atomRank: 1)
!333 = !DILocation(line: 34, column: 5, scope: !117, atomGroup: 43, atomRank: 1)
!334 = !DILocation(line: 34, column: 5, scope: !331)
!335 = !DILocation(line: 34, column: 88, scope: !331)
!336 = !DILocation(line: 34, column: 90, scope: !331)
!337 = !DILocation(line: 34, column: 80, scope: !331)
!338 = !DILocation(line: 34, column: 67, scope: !331)
!339 = !DILocation(line: 34, column: 123, scope: !331)
!340 = !DILocation(line: 34, column: 125, scope: !331)
!341 = !DILocation(line: 34, column: 99, scope: !331)
!342 = !DILocation(line: 34, column: 35, scope: !331)
!343 = !DILocation(line: 34, column: 35, scope: !331, atomGroup: 45, atomRank: 1)
!344 = !DILocation(line: 34, column: 31, scope: !331)
!345 = !DILocation(line: 34, column: 31, scope: !331, atomGroup: 44, atomRank: 2)
!346 = !DILocation(line: 34, column: 31, scope: !331, atomGroup: 44, atomRank: 1)
!347 = distinct !{!347, !348, !349, !148}
!348 = !DILocation(line: 34, column: 5, scope: !117)
!349 = !DILocation(line: 34, column: 129, scope: !117)
!350 = !DILocation(line: 35, column: 41, scope: !90)
!351 = !DILocation(line: 35, column: 60, scope: !90)
!352 = !DILocation(line: 35, column: 5, scope: !90)
!353 = !DILocation(line: 36, column: 5, scope: !90, atomGroup: 46, atomRank: 1)
!354 = !DILocation(line: 37, column: 1, scope: !90)
!355 = !DILocation(line: 37, column: 1, scope: !90, atomGroup: 47, atomRank: 2)
!356 = !DILocation(line: 37, column: 1, scope: !90, atomGroup: 47, atomRank: 1)
!357 = !DISubprogram(name: "printf", scope: !358, file: !358, line: 370, type: !359, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!358 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!359 = !DISubroutineType(types: !360)
!360 = !{!9, !361, null}
!361 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !362)
!362 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !363, size: 64)
!363 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !18)
!364 = distinct !DISubprogram(name: "sum", scope: !3, file: !3, line: 8, type: !365, scopeLine: 8, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !369, keyInstructions: true)
!365 = !DISubroutineType(types: !366)
!366 = !{!12, !9, !367}
!367 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !368, size: 64)
!368 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !12)
!369 = !{!370, !371, !372, !373}
!370 = !DILocalVariable(name: "n", arg: 1, scope: !364, file: !3, line: 8, type: !9)
!371 = !DILocalVariable(name: "v", arg: 2, scope: !364, file: !3, line: 8, type: !367)
!372 = !DILocalVariable(name: "s", scope: !364, file: !3, line: 8, type: !12)
!373 = !DILocalVariable(name: "i", scope: !374, file: !3, line: 8, type: !9)
!374 = distinct !DILexicalBlock(scope: !364, file: !3, line: 8, column: 74)
!375 = !DILocation(line: 8, column: 28, scope: !364)
!376 = !{!377, !377, i64 0}
!377 = !{!"p1 long double", !378, i64 0}
!378 = !{!"any pointer", !88, i64 0}
!379 = !DILocation(line: 8, column: 50, scope: !364)
!380 = !DILocation(line: 8, column: 55, scope: !364)
!381 = !DILocation(line: 8, column: 67, scope: !364)
!382 = !DILocation(line: 8, column: 67, scope: !364, atomGroup: 1, atomRank: 1)
!383 = !DILocation(line: 8, column: 79, scope: !374)
!384 = !DILocation(line: 8, column: 83, scope: !374)
!385 = !DILocation(line: 8, column: 83, scope: !374, atomGroup: 2, atomRank: 1)
!386 = !DILocation(line: 8, column: 90, scope: !387)
!387 = distinct !DILexicalBlock(scope: !374, file: !3, line: 8, column: 74)
!388 = !DILocation(line: 8, column: 94, scope: !387)
!389 = !DILocation(line: 8, column: 92, scope: !387, atomGroup: 3, atomRank: 1)
!390 = !DILocation(line: 8, column: 74, scope: !374, atomGroup: 4, atomRank: 1)
!391 = !DILocation(line: 8, column: 74, scope: !387)
!392 = !DILocation(line: 8, column: 107, scope: !387)
!393 = !DILocation(line: 8, column: 109, scope: !387)
!394 = !DILocation(line: 8, column: 104, scope: !387)
!395 = !DILocation(line: 8, column: 104, scope: !387, atomGroup: 5, atomRank: 2)
!396 = !DILocation(line: 8, column: 104, scope: !387, atomGroup: 5, atomRank: 1)
!397 = !DILocation(line: 8, column: 102, scope: !387, atomGroup: 7, atomRank: 1)
!398 = !DILocation(line: 8, column: 98, scope: !387)
!399 = !DILocation(line: 8, column: 98, scope: !387, atomGroup: 6, atomRank: 2)
!400 = !DILocation(line: 8, column: 98, scope: !387, atomGroup: 6, atomRank: 1)
!401 = distinct !{!401, !402, !403, !148}
!402 = !DILocation(line: 8, column: 74, scope: !374)
!403 = !DILocation(line: 8, column: 110, scope: !374)
!404 = !DILocation(line: 8, column: 120, scope: !364, atomGroup: 9, atomRank: 2)
!405 = !DILocation(line: 8, column: 123, scope: !364)
!406 = !DILocation(line: 8, column: 113, scope: !364, atomGroup: 9, atomRank: 1)
!407 = distinct !DISubprogram(name: "scale", scope: !3, file: !3, line: 6, type: !408, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !410, keyInstructions: true)
!408 = !DISubroutineType(types: !409)
!409 = !{!12, !12, !9, !5}
!410 = !{!411, !412, !413}
!411 = !DILocalVariable(name: "x", arg: 1, scope: !407, file: !3, line: 6, type: !12)
!412 = !DILocalVariable(name: "k", arg: 2, scope: !407, file: !3, line: 6, type: !9)
!413 = !DILocalVariable(name: "d", arg: 3, scope: !407, file: !3, line: 6, type: !5)
!414 = !DILocation(line: 6, column: 38, scope: !407)
!415 = !DILocation(line: 6, column: 45, scope: !407)
!416 = !{!417, !417, i64 0}
!417 = !{!"double", !88, i64 0}
!418 = !DILocation(line: 6, column: 55, scope: !407)
!419 = !DILocation(line: 6, column: 67, scope: !407)
!420 = !DILocation(line: 6, column: 71, scope: !407)
!421 = !DILocation(line: 6, column: 75, scope: !407)
!422 = !DILocation(line: 6, column: 73, scope: !407, atomGroup: 1, atomRank: 2)
!423 = !DILocation(line: 6, column: 60, scope: !407, atomGroup: 1, atomRank: 1)
!424 = !DISubprogram(name: "sqrtl", scope: !425, file: !425, line: 180, type: !426, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!425 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/mathcalls.h", directory: "", checksumkind: CSK_MD5, checksum: "c7445dc6a6cd37d12b4fe7a1fc71c2cd")
!426 = !DISubroutineType(types: !427)
!427 = !{!12, !12}
!428 = distinct !DISubprogram(name: "pick", scope: !3, file: !3, line: 7, type: !429, scopeLine: 7, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !431, keyInstructions: true)
!429 = !DISubroutineType(types: !430)
!430 = !{!12, !12, !12}
!431 = !{!432, !433}
!432 = !DILocalVariable(name: "a", arg: 1, scope: !428, file: !3, line: 7, type: !12)
!433 = !DILocalVariable(name: "b", arg: 2, scope: !428, file: !3, line: 7, type: !12)
!434 = !DILocation(line: 7, column: 37, scope: !428)
!435 = !DILocation(line: 7, column: 52, scope: !428)
!436 = !DILocation(line: 7, column: 64, scope: !428)
!437 = !DILocation(line: 7, column: 68, scope: !428)
!438 = !DILocation(line: 7, column: 66, scope: !428, atomGroup: 2, atomRank: 2)
!439 = !DILocation(line: 7, column: 64, scope: !428, atomGroup: 2, atomRank: 1)
!440 = !DILocation(line: 7, column: 72, scope: !428)
!441 = !DILocation(line: 7, column: 76, scope: !428)
!442 = !DILocation(line: 7, column: 64, scope: !428, atomGroup: 1, atomRank: 2)
!443 = !DILocation(line: 7, column: 57, scope: !428, atomGroup: 1, atomRank: 1)
!444 = !DISubprogram(name: "ldexpl", scope: !425, file: !425, line: 123, type: !445, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!445 = !DISubroutineType(types: !446)
!446 = !{!12, !12, !9}
!447 = !DISubprogram(name: "powl", scope: !425, file: !425, line: 177, type: !429, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
