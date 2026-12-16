; @source: tests/e2e/src/float/fp_conversions_edge.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/fp_conversions_edge.c'
source_filename = "tests/e2e/src/float/fp_conversions_edge.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [19 x i8] c"u64 %llu -> %a %a\0A\00", align 1, !dbg !0
@u64s = internal global [9 x i64] [i64 0, i64 1, i64 9223372036854775807, i64 -9223372036854775808, i64 -9223372036854775807, i64 -9223372036854773759, i64 -2048, i64 -1, i64 12345678901234567], align 16, !dbg !7
@.str.1 = private unnamed_addr constant [19 x i8] c"s64 %lld -> %a %a\0A\00", align 1, !dbg !22
@s64s = internal global [6 x i64] [i64 0, i64 -1, i64 1, i64 -9007199254740993, i64 9007199254740993, i64 -9223372036854775808], align 16, !dbg !67
@.str.2 = private unnamed_addr constant [17 x i8] c"u32 %u -> %a %a\0A\00", align 1, !dbg !24
@u32s = internal global [7 x i32] [i32 0, i32 1, i32 2147483647, i32 -2147483648, i32 -2147483647, i32 -1, i32 16777217], align 16, !dbg !73
@ds = internal global [12 x double] [double 0.000000e+00, double 5.000000e-01, double 1.500000e+00, double -1.500000e+00, double 2.500000e+00, double 1.000000e+09, double f0x41EFFFFFFFE00000, double f0x43DFFFFFFFFFFFFF, double f0x43E0000000000000, double f0x43EFFFFFFFFFFFFF, double 1.000000e-300, double f0x400FFFFFFFDDA3E8], align 16, !dbg !77
@.str.3 = private unnamed_addr constant [10 x i8] c"d %a f %a\00", align 1, !dbg !29
@.str.4 = private unnamed_addr constant [10 x i8] c" u64 %llu\00", align 1, !dbg !34
@.str.5 = private unnamed_addr constant [10 x i8] c" s64 %lld\00", align 1, !dbg !36
@.str.6 = private unnamed_addr constant [8 x i8] c" u32 %u\00", align 1, !dbg !38
@.str.7 = private unnamed_addr constant [8 x i8] c" s32 %d\00", align 1, !dbg !43
@.str.8 = private unnamed_addr constant [7 x i8] c" u8 %u\00", align 1, !dbg !45
@.str.9 = private unnamed_addr constant [8 x i8] c" s16 %d\00", align 1, !dbg !50
@.str.10 = private unnamed_addr constant [11 x i8] c" fu64 %llu\00", align 1, !dbg !52
@.str.11 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !57
@.str.12 = private unnamed_addr constant [20 x i8] c"narrow %a %a %a %a\0A\00", align 1, !dbg !62

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !98 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  %7 = alloca float, align 4
  %8 = alloca i32, align 4
  %9 = alloca i8, align 1
  %10 = alloca i8, align 1
  %11 = alloca i16, align 2
  %12 = alloca i16, align 2
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !122
    #dbg_declare(ptr %2, !102, !DIExpression(), !123)
  store i32 0, ptr %2, align 4, !dbg !124, !tbaa !125
  br label %13, !dbg !122

13:                                               ; preds = %35, %0
  %14 = load i32, ptr %2, align 4, !dbg !126, !tbaa !125
  %15 = zext i32 %14 to i64, !dbg !126
  %16 = icmp ult i64 %15, 9, !dbg !128
  br i1 %16, label %18, label %17, !dbg !129

17:                                               ; preds = %13
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !130
  br label %38

18:                                               ; preds = %13
  %19 = load i32, ptr %2, align 4, !dbg !131, !tbaa !125
  %20 = zext i32 %19 to i64, !dbg !132
  %21 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %20, !dbg !132
  %22 = load volatile i64, ptr %21, align 8, !dbg !132, !tbaa !133
  %23 = load i32, ptr %2, align 4, !dbg !135, !tbaa !125
  %24 = zext i32 %23 to i64, !dbg !136
  %25 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %24, !dbg !136
  %26 = load volatile i64, ptr %25, align 8, !dbg !136, !tbaa !133
  %27 = uitofp i64 %26 to double, !dbg !137
  %28 = load i32, ptr %2, align 4, !dbg !138, !tbaa !125
  %29 = zext i32 %28 to i64, !dbg !139
  %30 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %29, !dbg !139
  %31 = load volatile i64, ptr %30, align 8, !dbg !139, !tbaa !133
  %32 = uitofp i64 %31 to float, !dbg !140
  %33 = fpext float %32 to double, !dbg !141
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %22, double noundef %27, double noundef %33), !dbg !142
  br label %35, !dbg !143

35:                                               ; preds = %18
  %36 = load i32, ptr %2, align 4, !dbg !144, !tbaa !125
  %37 = add i32 %36, 1, !dbg !145
  store i32 %37, ptr %2, align 4, !dbg !146, !tbaa !125
  br label %13, !dbg !130, !llvm.loop !147

38:                                               ; preds = %17
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !151
    #dbg_declare(ptr %3, !104, !DIExpression(), !152)
  store i32 0, ptr %3, align 4, !dbg !153, !tbaa !125
  br label %39, !dbg !151

39:                                               ; preds = %61, %38
  %40 = load i32, ptr %3, align 4, !dbg !154, !tbaa !125
  %41 = zext i32 %40 to i64, !dbg !154
  %42 = icmp ult i64 %41, 6, !dbg !156
  br i1 %42, label %44, label %43, !dbg !157

43:                                               ; preds = %39
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !158
  br label %64

44:                                               ; preds = %39
  %45 = load i32, ptr %3, align 4, !dbg !159, !tbaa !125
  %46 = zext i32 %45 to i64, !dbg !160
  %47 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %46, !dbg !160
  %48 = load volatile i64, ptr %47, align 8, !dbg !160, !tbaa !133
  %49 = load i32, ptr %3, align 4, !dbg !161, !tbaa !125
  %50 = zext i32 %49 to i64, !dbg !162
  %51 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %50, !dbg !162
  %52 = load volatile i64, ptr %51, align 8, !dbg !162, !tbaa !133
  %53 = sitofp i64 %52 to double, !dbg !163
  %54 = load i32, ptr %3, align 4, !dbg !164, !tbaa !125
  %55 = zext i32 %54 to i64, !dbg !165
  %56 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %55, !dbg !165
  %57 = load volatile i64, ptr %56, align 8, !dbg !165, !tbaa !133
  %58 = sitofp i64 %57 to float, !dbg !166
  %59 = fpext float %58 to double, !dbg !167
  %60 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %48, double noundef %53, double noundef %59), !dbg !168
  br label %61, !dbg !169

61:                                               ; preds = %44
  %62 = load i32, ptr %3, align 4, !dbg !170, !tbaa !125
  %63 = add i32 %62, 1, !dbg !171
  store i32 %63, ptr %3, align 4, !dbg !172, !tbaa !125
  br label %39, !dbg !158, !llvm.loop !173

64:                                               ; preds = %43
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !176
    #dbg_declare(ptr %4, !106, !DIExpression(), !177)
  store i32 0, ptr %4, align 4, !dbg !178, !tbaa !125
  br label %65, !dbg !176

65:                                               ; preds = %87, %64
  %66 = load i32, ptr %4, align 4, !dbg !179, !tbaa !125
  %67 = zext i32 %66 to i64, !dbg !179
  %68 = icmp ult i64 %67, 7, !dbg !181
  br i1 %68, label %70, label %69, !dbg !182

69:                                               ; preds = %65
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !183
  br label %90

70:                                               ; preds = %65
  %71 = load i32, ptr %4, align 4, !dbg !184, !tbaa !125
  %72 = zext i32 %71 to i64, !dbg !185
  %73 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %72, !dbg !185
  %74 = load volatile i32, ptr %73, align 4, !dbg !185, !tbaa !125
  %75 = load i32, ptr %4, align 4, !dbg !186, !tbaa !125
  %76 = zext i32 %75 to i64, !dbg !187
  %77 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %76, !dbg !187
  %78 = load volatile i32, ptr %77, align 4, !dbg !187, !tbaa !125
  %79 = uitofp i32 %78 to double, !dbg !188
  %80 = load i32, ptr %4, align 4, !dbg !189, !tbaa !125
  %81 = zext i32 %80 to i64, !dbg !190
  %82 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %81, !dbg !190
  %83 = load volatile i32, ptr %82, align 4, !dbg !190, !tbaa !125
  %84 = uitofp i32 %83 to float, !dbg !191
  %85 = fpext float %84 to double, !dbg !192
  %86 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %74, double noundef %79, double noundef %85), !dbg !193
  br label %87, !dbg !194

87:                                               ; preds = %70
  %88 = load i32, ptr %4, align 4, !dbg !195, !tbaa !125
  %89 = add i32 %88, 1, !dbg !196
  store i32 %89, ptr %4, align 4, !dbg !197, !tbaa !125
  br label %65, !dbg !183, !llvm.loop !198

90:                                               ; preds = %69
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !201
    #dbg_declare(ptr %5, !108, !DIExpression(), !202)
  store i32 0, ptr %5, align 4, !dbg !203, !tbaa !125
  br label %91, !dbg !201

91:                                               ; preds = %180, %90
  %92 = load i32, ptr %5, align 4, !dbg !204, !tbaa !125
  %93 = zext i32 %92 to i64, !dbg !204
  %94 = icmp ult i64 %93, 12, !dbg !205
  br i1 %94, label %96, label %95, !dbg !206

95:                                               ; preds = %91
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !207
  br label %183

96:                                               ; preds = %91
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !208
    #dbg_declare(ptr %6, !110, !DIExpression(), !209)
  %97 = load i32, ptr %5, align 4, !dbg !210, !tbaa !125
  %98 = zext i32 %97 to i64, !dbg !211
  %99 = getelementptr inbounds nuw [12 x double], ptr @ds, i64 0, i64 %98, !dbg !211
  %100 = load volatile double, ptr %99, align 8, !dbg !212, !tbaa !213
  store double %100, ptr %6, align 8, !dbg !215, !tbaa !213
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !216
    #dbg_declare(ptr %7, !113, !DIExpression(), !217)
  %101 = load double, ptr %6, align 8, !dbg !218, !tbaa !213
  %102 = fptrunc double %101 to float, !dbg !219
  store float %102, ptr %7, align 4, !dbg !220, !tbaa !221
  %103 = load double, ptr %6, align 8, !dbg !223, !tbaa !213
  %104 = load float, ptr %7, align 4, !dbg !224, !tbaa !221
  %105 = fpext float %104 to double, !dbg !225
  %106 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %103, double noundef %105), !dbg !226
  %107 = load double, ptr %6, align 8, !dbg !227, !tbaa !213
  %108 = fcmp oge double %107, 0.000000e+00, !dbg !229
  br i1 %108, label %109, label %116, !dbg !230

109:                                              ; preds = %96
  %110 = load double, ptr %6, align 8, !dbg !231, !tbaa !213
  %111 = fcmp olt double %110, f0x43F0000000000000, !dbg !232
  br i1 %111, label %112, label %116, !dbg !233

112:                                              ; preds = %109
  %113 = load double, ptr %6, align 8, !dbg !234, !tbaa !213
  %114 = fptoui double %113 to i64, !dbg !235
  %115 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %114), !dbg !236
  br label %116, !dbg !236

116:                                              ; preds = %112, %109, %96
  %117 = load double, ptr %6, align 8, !dbg !237, !tbaa !213
  %118 = fcmp ogt double %117, f0xC3E0000000000000, !dbg !239
  br i1 %118, label %119, label %126, !dbg !240

119:                                              ; preds = %116
  %120 = load double, ptr %6, align 8, !dbg !241, !tbaa !213
  %121 = fcmp olt double %120, f0x43E0000000000000, !dbg !242
  br i1 %121, label %122, label %126, !dbg !243

122:                                              ; preds = %119
  %123 = load double, ptr %6, align 8, !dbg !244, !tbaa !213
  %124 = fptosi double %123 to i64, !dbg !245
  %125 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i64 noundef %124), !dbg !246
  br label %126, !dbg !246

126:                                              ; preds = %122, %119, %116
  %127 = load double, ptr %6, align 8, !dbg !247, !tbaa !213
  %128 = fcmp oge double %127, 0.000000e+00, !dbg !249
  br i1 %128, label %129, label %136, !dbg !250

129:                                              ; preds = %126
  %130 = load double, ptr %6, align 8, !dbg !251, !tbaa !213
  %131 = fcmp olt double %130, f0x41F0000000000000, !dbg !252
  br i1 %131, label %132, label %136, !dbg !253

132:                                              ; preds = %129
  %133 = load double, ptr %6, align 8, !dbg !254, !tbaa !213
  %134 = fptoui double %133 to i32, !dbg !255
  %135 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %134), !dbg !256
  br label %136, !dbg !256

136:                                              ; preds = %132, %129, %126
  %137 = load double, ptr %6, align 8, !dbg !257, !tbaa !213
  %138 = fcmp ogt double %137, f0xC1E0000000200000, !dbg !259
  br i1 %138, label %139, label %146, !dbg !260

139:                                              ; preds = %136
  %140 = load double, ptr %6, align 8, !dbg !261, !tbaa !213
  %141 = fcmp olt double %140, f0x41E0000000000000, !dbg !262
  br i1 %141, label %142, label %146, !dbg !263

142:                                              ; preds = %139
  %143 = load double, ptr %6, align 8, !dbg !264, !tbaa !213
  %144 = fptosi double %143 to i32, !dbg !265
  %145 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %144), !dbg !266
  br label %146, !dbg !266

146:                                              ; preds = %142, %139, %136
  %147 = load double, ptr %6, align 8, !dbg !267, !tbaa !213
  %148 = fcmp oge double %147, 0.000000e+00, !dbg !269
  br i1 %148, label %149, label %157, !dbg !270

149:                                              ; preds = %146
  %150 = load double, ptr %6, align 8, !dbg !271, !tbaa !213
  %151 = fcmp olt double %150, 2.560000e+02, !dbg !272
  br i1 %151, label %152, label %157, !dbg !273

152:                                              ; preds = %149
  %153 = load double, ptr %6, align 8, !dbg !274, !tbaa !213
  %154 = fptoui double %153 to i8, !dbg !275
  %155 = zext i8 %154 to i32, !dbg !276
  %156 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %155), !dbg !277
  br label %157, !dbg !277

157:                                              ; preds = %152, %149, %146
  %158 = load double, ptr %6, align 8, !dbg !278, !tbaa !213
  %159 = fcmp ogt double %158, -3.276900e+04, !dbg !280
  br i1 %159, label %160, label %168, !dbg !281

160:                                              ; preds = %157
  %161 = load double, ptr %6, align 8, !dbg !282, !tbaa !213
  %162 = fcmp olt double %161, 3.276800e+04, !dbg !283
  br i1 %162, label %163, label %168, !dbg !284

163:                                              ; preds = %160
  %164 = load double, ptr %6, align 8, !dbg !285, !tbaa !213
  %165 = fptosi double %164 to i16, !dbg !286
  %166 = sext i16 %165 to i32, !dbg !287
  %167 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef %166), !dbg !288
  br label %168, !dbg !288

168:                                              ; preds = %163, %160, %157
  %169 = load float, ptr %7, align 4, !dbg !289, !tbaa !221
  %170 = fcmp oge float %169, 0.000000e+00, !dbg !291
  br i1 %170, label %171, label %178, !dbg !292

171:                                              ; preds = %168
  %172 = load float, ptr %7, align 4, !dbg !293, !tbaa !221
  %173 = fcmp olt float %172, f0x5F800000, !dbg !294
  br i1 %173, label %174, label %178, !dbg !295

174:                                              ; preds = %171
  %175 = load float, ptr %7, align 4, !dbg !296, !tbaa !221
  %176 = fptoui float %175 to i64, !dbg !297
  %177 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i64 noundef %176), !dbg !298
  br label %178, !dbg !298

178:                                              ; preds = %174, %171, %168
  %179 = call i32 (ptr, ...) @printf(ptr noundef @.str.11), !dbg !299
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !300
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !300
  br label %180, !dbg !301

180:                                              ; preds = %178
  %181 = load i32, ptr %5, align 4, !dbg !302, !tbaa !125
  %182 = add i32 %181, 1, !dbg !303
  store i32 %182, ptr %5, align 4, !dbg !304, !tbaa !125
  br label %91, !dbg !207, !llvm.loop !305

183:                                              ; preds = %95
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !308
    #dbg_declare(ptr %8, !114, !DIExpression(), !309)
  store i32 -3, ptr %8, align 4, !dbg !310, !tbaa !125
  br label %184, !dbg !308

184:                                              ; preds = %212, %183
  %185 = load i32, ptr %8, align 4, !dbg !311, !tbaa !125
  %186 = icmp sle i32 %185, 3, !dbg !312
  br i1 %186, label %188, label %187, !dbg !313

187:                                              ; preds = %184
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !314
  br label %215

188:                                              ; preds = %184
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !315
    #dbg_declare(ptr %9, !116, !DIExpression(), !316)
  %189 = load i32, ptr %8, align 4, !dbg !317, !tbaa !125
  %190 = mul nsw i32 %189, 40, !dbg !318
  %191 = trunc i32 %190 to i8, !dbg !319
  store i8 %191, ptr %9, align 1, !dbg !320, !tbaa !321
  call void @llvm.lifetime.start.p0(ptr %10) #3, !dbg !322
    #dbg_declare(ptr %10, !119, !DIExpression(), !323)
  %192 = load i32, ptr %8, align 4, !dbg !324, !tbaa !125
  %193 = mul nsw i32 %192, 70, !dbg !325
  %194 = trunc i32 %193 to i8, !dbg !326
  store i8 %194, ptr %10, align 1, !dbg !327, !tbaa !321
  call void @llvm.lifetime.start.p0(ptr %11) #3, !dbg !328
    #dbg_declare(ptr %11, !120, !DIExpression(), !329)
  %195 = load i32, ptr %8, align 4, !dbg !330, !tbaa !125
  %196 = mul nsw i32 %195, 10000, !dbg !331
  %197 = trunc i32 %196 to i16, !dbg !332
  store i16 %197, ptr %11, align 2, !dbg !333, !tbaa !334
  call void @llvm.lifetime.start.p0(ptr %12) #3, !dbg !336
    #dbg_declare(ptr %12, !121, !DIExpression(), !337)
  %198 = load i32, ptr %8, align 4, !dbg !338, !tbaa !125
  %199 = mul nsw i32 %198, 20000, !dbg !339
  %200 = trunc i32 %199 to i16, !dbg !340
  store i16 %200, ptr %12, align 2, !dbg !341, !tbaa !334
  %201 = load i8, ptr %9, align 1, !dbg !342, !tbaa !321
  %202 = sitofp i8 %201 to double, !dbg !343
  %203 = load i8, ptr %10, align 1, !dbg !344, !tbaa !321
  %204 = uitofp i8 %203 to float, !dbg !345
  %205 = fpext float %204 to double, !dbg !346
  %206 = load i16, ptr %11, align 2, !dbg !347, !tbaa !334
  %207 = sitofp i16 %206 to double, !dbg !348
  %208 = load i16, ptr %12, align 2, !dbg !349, !tbaa !334
  %209 = uitofp i16 %208 to float, !dbg !350
  %210 = fpext float %209 to double, !dbg !351
  %211 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, double noundef %202, double noundef %205, double noundef %207, double noundef %210), !dbg !352
  call void @llvm.lifetime.end.p0(ptr %12) #3, !dbg !353
  call void @llvm.lifetime.end.p0(ptr %11) #3, !dbg !353
  call void @llvm.lifetime.end.p0(ptr %10) #3, !dbg !353
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !353
  br label %212, !dbg !354

212:                                              ; preds = %188
  %213 = load i32, ptr %8, align 4, !dbg !355, !tbaa !125
  %214 = add nsw i32 %213, 1, !dbg !356
  store i32 %214, ptr %8, align 4, !dbg !357, !tbaa !125
  br label %184, !dbg !314, !llvm.loop !358

215:                                              ; preds = %187
  ret i32 0, !dbg !361
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !362 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!87, !88, !89, !90, !91}
!llvm.ident = !{!92}
!llvm.errno.tbaa = !{!93}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/float/fp_conversions_edge.c", directory: ".", checksumkind: CSK_MD5, checksum: "3a4d3b49f8724116e8b4013a95390e70")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 19)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "u64s", scope: !9, file: !2, line: 5, type: !83, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !21, splitDebugInlining: false, nameTableKind: None)
!10 = !{!11, !12, !13, !14, !15, !16, !17, !18, !19, !20}
!11 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!12 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!13 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!14 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!15 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!18 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!19 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!20 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!21 = !{!0, !22, !24, !29, !34, !36, !38, !43, !45, !50, !52, !57, !62, !7, !67, !73, !77}
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 18, type: !26, isLocal: true, isDefinition: true)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 136, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 17)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !31, isLocal: true, isDefinition: true)
!31 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 80, elements: !32)
!32 = !{!33}
!33 = !DISubrange(count: 10)
!34 = !DIGlobalVariableExpression(var: !35, expr: !DIExpression())
!35 = distinct !DIGlobalVariable(scope: null, file: !2, line: 23, type: !31, isLocal: true, isDefinition: true)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !31, isLocal: true, isDefinition: true)
!38 = !DIGlobalVariableExpression(var: !39, expr: !DIExpression())
!39 = distinct !DIGlobalVariable(scope: null, file: !2, line: 25, type: !40, isLocal: true, isDefinition: true)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !41)
!41 = !{!42}
!42 = !DISubrange(count: 8)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(scope: null, file: !2, line: 26, type: !40, isLocal: true, isDefinition: true)
!45 = !DIGlobalVariableExpression(var: !46, expr: !DIExpression())
!46 = distinct !DIGlobalVariable(scope: null, file: !2, line: 27, type: !47, isLocal: true, isDefinition: true)
!47 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !48)
!48 = !{!49}
!49 = !DISubrange(count: 7)
!50 = !DIGlobalVariableExpression(var: !51, expr: !DIExpression())
!51 = distinct !DIGlobalVariable(scope: null, file: !2, line: 28, type: !40, isLocal: true, isDefinition: true)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(scope: null, file: !2, line: 29, type: !54, isLocal: true, isDefinition: true)
!54 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !55)
!55 = !{!56}
!56 = !DISubrange(count: 11)
!57 = !DIGlobalVariableExpression(var: !58, expr: !DIExpression())
!58 = distinct !DIGlobalVariable(scope: null, file: !2, line: 30, type: !59, isLocal: true, isDefinition: true)
!59 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !60)
!60 = !{!61}
!61 = !DISubrange(count: 2)
!62 = !DIGlobalVariableExpression(var: !63, expr: !DIExpression())
!63 = distinct !DIGlobalVariable(scope: null, file: !2, line: 37, type: !64, isLocal: true, isDefinition: true)
!64 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 160, elements: !65)
!65 = !{!66}
!66 = !DISubrange(count: 20)
!67 = !DIGlobalVariableExpression(var: !68, expr: !DIExpression())
!68 = distinct !DIGlobalVariable(name: "s64s", scope: !9, file: !2, line: 7, type: !69, isLocal: true, isDefinition: true)
!69 = !DICompositeType(tag: DW_TAG_array_type, baseType: !70, size: 384, elements: !71)
!70 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !14)
!71 = !{!72}
!72 = !DISubrange(count: 6)
!73 = !DIGlobalVariableExpression(var: !74, expr: !DIExpression())
!74 = distinct !DIGlobalVariable(name: "u32s", scope: !9, file: !2, line: 8, type: !75, isLocal: true, isDefinition: true)
!75 = !DICompositeType(tag: DW_TAG_array_type, baseType: !76, size: 224, elements: !48)
!76 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !15)
!77 = !DIGlobalVariableExpression(var: !78, expr: !DIExpression())
!78 = distinct !DIGlobalVariable(name: "ds", scope: !9, file: !2, line: 9, type: !79, isLocal: true, isDefinition: true)
!79 = !DICompositeType(tag: DW_TAG_array_type, baseType: !80, size: 768, elements: !81)
!80 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !11)
!81 = !{!82}
!82 = !DISubrange(count: 12)
!83 = !DICompositeType(tag: DW_TAG_array_type, baseType: !84, size: 576, elements: !85)
!84 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !13)
!85 = !{!86}
!86 = !DISubrange(count: 9)
!87 = !{i32 7, !"Dwarf Version", i32 5}
!88 = !{i32 2, !"Debug Info Version", i32 3}
!89 = !{i32 8, !"PIC Level", i32 2}
!90 = !{i32 7, !"PIE Level", i32 2}
!91 = !{i32 7, !"uwtable", i32 2}
!92 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!93 = !{!94, !95, i64 0}
!94 = !{!"__libc_errno", !95, i64 0}
!95 = !{!"int", !96, i64 0}
!96 = !{!"omnipotent char", !97, i64 0}
!97 = !{!"Simple C/C++ TBAA"}
!98 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 12, type: !99, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !101, keyInstructions: true)
!99 = !DISubroutineType(types: !100)
!100 = !{!16}
!101 = !{!102, !104, !106, !108, !110, !113, !114, !116, !119, !120, !121}
!102 = !DILocalVariable(name: "i", scope: !103, file: !2, line: 13, type: !15)
!103 = distinct !DILexicalBlock(scope: !98, file: !2, line: 13, column: 5)
!104 = !DILocalVariable(name: "i", scope: !105, file: !2, line: 15, type: !15)
!105 = distinct !DILexicalBlock(scope: !98, file: !2, line: 15, column: 5)
!106 = !DILocalVariable(name: "i", scope: !107, file: !2, line: 17, type: !15)
!107 = distinct !DILexicalBlock(scope: !98, file: !2, line: 17, column: 5)
!108 = !DILocalVariable(name: "i", scope: !109, file: !2, line: 19, type: !15)
!109 = distinct !DILexicalBlock(scope: !98, file: !2, line: 19, column: 5)
!110 = !DILocalVariable(name: "d", scope: !111, file: !2, line: 20, type: !11)
!111 = distinct !DILexicalBlock(scope: !112, file: !2, line: 19, column: 61)
!112 = distinct !DILexicalBlock(scope: !109, file: !2, line: 19, column: 5)
!113 = !DILocalVariable(name: "f", scope: !111, file: !2, line: 21, type: !12)
!114 = !DILocalVariable(name: "i", scope: !115, file: !2, line: 32, type: !16)
!115 = distinct !DILexicalBlock(scope: !98, file: !2, line: 32, column: 5)
!116 = !DILocalVariable(name: "c", scope: !117, file: !2, line: 33, type: !19)
!117 = distinct !DILexicalBlock(scope: !118, file: !2, line: 32, column: 35)
!118 = distinct !DILexicalBlock(scope: !115, file: !2, line: 32, column: 5)
!119 = !DILocalVariable(name: "uc", scope: !117, file: !2, line: 34, type: !17)
!120 = !DILocalVariable(name: "s", scope: !117, file: !2, line: 35, type: !18)
!121 = !DILocalVariable(name: "us", scope: !117, file: !2, line: 36, type: !20)
!122 = !DILocation(line: 13, column: 10, scope: !103)
!123 = !DILocation(line: 13, column: 19, scope: !103)
!124 = !DILocation(line: 13, column: 19, scope: !103, atomGroup: 1, atomRank: 1)
!125 = !{!95, !95, i64 0}
!126 = !DILocation(line: 13, column: 26, scope: !127)
!127 = distinct !DILexicalBlock(scope: !103, file: !2, line: 13, column: 5)
!128 = !DILocation(line: 13, column: 28, scope: !127, atomGroup: 2, atomRank: 1)
!129 = !DILocation(line: 13, column: 5, scope: !103, atomGroup: 3, atomRank: 1)
!130 = !DILocation(line: 13, column: 5, scope: !127)
!131 = !DILocation(line: 14, column: 44, scope: !127)
!132 = !DILocation(line: 14, column: 39, scope: !127)
!133 = !{!134, !134, i64 0}
!134 = !{!"long long", !96, i64 0}
!135 = !DILocation(line: 14, column: 61, scope: !127)
!136 = !DILocation(line: 14, column: 56, scope: !127)
!137 = !DILocation(line: 14, column: 48, scope: !127)
!138 = !DILocation(line: 14, column: 85, scope: !127)
!139 = !DILocation(line: 14, column: 80, scope: !127)
!140 = !DILocation(line: 14, column: 73, scope: !127)
!141 = !DILocation(line: 14, column: 65, scope: !127)
!142 = !DILocation(line: 14, column: 9, scope: !127)
!143 = !DILocation(line: 14, column: 9, scope: !127, atomGroup: 5, atomRank: 1)
!144 = !DILocation(line: 13, column: 61, scope: !127)
!145 = !DILocation(line: 13, column: 61, scope: !127, atomGroup: 4, atomRank: 2)
!146 = !DILocation(line: 13, column: 61, scope: !127, atomGroup: 4, atomRank: 1)
!147 = distinct !{!147, !148, !149, !150}
!148 = !DILocation(line: 13, column: 5, scope: !103)
!149 = !DILocation(line: 14, column: 87, scope: !103)
!150 = !{!"llvm.loop.mustprogress"}
!151 = !DILocation(line: 15, column: 10, scope: !105)
!152 = !DILocation(line: 15, column: 19, scope: !105)
!153 = !DILocation(line: 15, column: 19, scope: !105, atomGroup: 6, atomRank: 1)
!154 = !DILocation(line: 15, column: 26, scope: !155)
!155 = distinct !DILexicalBlock(scope: !105, file: !2, line: 15, column: 5)
!156 = !DILocation(line: 15, column: 28, scope: !155, atomGroup: 7, atomRank: 1)
!157 = !DILocation(line: 15, column: 5, scope: !105, atomGroup: 8, atomRank: 1)
!158 = !DILocation(line: 15, column: 5, scope: !155)
!159 = !DILocation(line: 16, column: 44, scope: !155)
!160 = !DILocation(line: 16, column: 39, scope: !155)
!161 = !DILocation(line: 16, column: 61, scope: !155)
!162 = !DILocation(line: 16, column: 56, scope: !155)
!163 = !DILocation(line: 16, column: 48, scope: !155)
!164 = !DILocation(line: 16, column: 85, scope: !155)
!165 = !DILocation(line: 16, column: 80, scope: !155)
!166 = !DILocation(line: 16, column: 73, scope: !155)
!167 = !DILocation(line: 16, column: 65, scope: !155)
!168 = !DILocation(line: 16, column: 9, scope: !155)
!169 = !DILocation(line: 16, column: 9, scope: !155, atomGroup: 10, atomRank: 1)
!170 = !DILocation(line: 15, column: 61, scope: !155)
!171 = !DILocation(line: 15, column: 61, scope: !155, atomGroup: 9, atomRank: 2)
!172 = !DILocation(line: 15, column: 61, scope: !155, atomGroup: 9, atomRank: 1)
!173 = distinct !{!173, !174, !175, !150}
!174 = !DILocation(line: 15, column: 5, scope: !105)
!175 = !DILocation(line: 16, column: 87, scope: !105)
!176 = !DILocation(line: 17, column: 10, scope: !107)
!177 = !DILocation(line: 17, column: 19, scope: !107)
!178 = !DILocation(line: 17, column: 19, scope: !107, atomGroup: 11, atomRank: 1)
!179 = !DILocation(line: 17, column: 26, scope: !180)
!180 = distinct !DILexicalBlock(scope: !107, file: !2, line: 17, column: 5)
!181 = !DILocation(line: 17, column: 28, scope: !180, atomGroup: 12, atomRank: 1)
!182 = !DILocation(line: 17, column: 5, scope: !107, atomGroup: 13, atomRank: 1)
!183 = !DILocation(line: 17, column: 5, scope: !180)
!184 = !DILocation(line: 18, column: 42, scope: !180)
!185 = !DILocation(line: 18, column: 37, scope: !180)
!186 = !DILocation(line: 18, column: 59, scope: !180)
!187 = !DILocation(line: 18, column: 54, scope: !180)
!188 = !DILocation(line: 18, column: 46, scope: !180)
!189 = !DILocation(line: 18, column: 83, scope: !180)
!190 = !DILocation(line: 18, column: 78, scope: !180)
!191 = !DILocation(line: 18, column: 71, scope: !180)
!192 = !DILocation(line: 18, column: 63, scope: !180)
!193 = !DILocation(line: 18, column: 9, scope: !180)
!194 = !DILocation(line: 18, column: 9, scope: !180, atomGroup: 15, atomRank: 1)
!195 = !DILocation(line: 17, column: 61, scope: !180)
!196 = !DILocation(line: 17, column: 61, scope: !180, atomGroup: 14, atomRank: 2)
!197 = !DILocation(line: 17, column: 61, scope: !180, atomGroup: 14, atomRank: 1)
!198 = distinct !{!198, !199, !200, !150}
!199 = !DILocation(line: 17, column: 5, scope: !107)
!200 = !DILocation(line: 18, column: 85, scope: !107)
!201 = !DILocation(line: 19, column: 10, scope: !109)
!202 = !DILocation(line: 19, column: 19, scope: !109)
!203 = !DILocation(line: 19, column: 19, scope: !109, atomGroup: 16, atomRank: 1)
!204 = !DILocation(line: 19, column: 26, scope: !112)
!205 = !DILocation(line: 19, column: 28, scope: !112, atomGroup: 17, atomRank: 1)
!206 = !DILocation(line: 19, column: 5, scope: !109, atomGroup: 18, atomRank: 1)
!207 = !DILocation(line: 19, column: 5, scope: !112)
!208 = !DILocation(line: 20, column: 9, scope: !111)
!209 = !DILocation(line: 20, column: 16, scope: !111)
!210 = !DILocation(line: 20, column: 23, scope: !111)
!211 = !DILocation(line: 20, column: 20, scope: !111)
!212 = !DILocation(line: 20, column: 20, scope: !111, atomGroup: 19, atomRank: 2)
!213 = !{!214, !214, i64 0}
!214 = !{!"double", !96, i64 0}
!215 = !DILocation(line: 20, column: 16, scope: !111, atomGroup: 19, atomRank: 1)
!216 = !DILocation(line: 21, column: 9, scope: !111)
!217 = !DILocation(line: 21, column: 15, scope: !111)
!218 = !DILocation(line: 21, column: 26, scope: !111, atomGroup: 20, atomRank: 3)
!219 = !DILocation(line: 21, column: 19, scope: !111, atomGroup: 20, atomRank: 2)
!220 = !DILocation(line: 21, column: 15, scope: !111, atomGroup: 20, atomRank: 1)
!221 = !{!222, !222, i64 0}
!222 = !{!"float", !96, i64 0}
!223 = !DILocation(line: 22, column: 29, scope: !111)
!224 = !DILocation(line: 22, column: 40, scope: !111)
!225 = !DILocation(line: 22, column: 32, scope: !111)
!226 = !DILocation(line: 22, column: 9, scope: !111)
!227 = !DILocation(line: 23, column: 13, scope: !228)
!228 = distinct !DILexicalBlock(scope: !111, file: !2, line: 23, column: 13)
!229 = !DILocation(line: 23, column: 15, scope: !228, atomGroup: 21, atomRank: 2)
!230 = !DILocation(line: 23, column: 20, scope: !228, atomGroup: 21, atomRank: 1)
!231 = !DILocation(line: 23, column: 23, scope: !228)
!232 = !DILocation(line: 23, column: 25, scope: !228, atomGroup: 22, atomRank: 2)
!233 = !DILocation(line: 23, column: 20, scope: !228, atomGroup: 22, atomRank: 1)
!234 = !DILocation(line: 23, column: 91, scope: !228)
!235 = !DILocation(line: 23, column: 71, scope: !228)
!236 = !DILocation(line: 23, column: 51, scope: !228)
!237 = !DILocation(line: 24, column: 13, scope: !238)
!238 = distinct !DILexicalBlock(scope: !111, file: !2, line: 24, column: 13)
!239 = !DILocation(line: 24, column: 15, scope: !238, atomGroup: 23, atomRank: 2)
!240 = !DILocation(line: 24, column: 40, scope: !238, atomGroup: 23, atomRank: 1)
!241 = !DILocation(line: 24, column: 43, scope: !238)
!242 = !DILocation(line: 24, column: 45, scope: !238, atomGroup: 24, atomRank: 2)
!243 = !DILocation(line: 24, column: 40, scope: !238, atomGroup: 24, atomRank: 1)
!244 = !DILocation(line: 24, column: 101, scope: !238)
!245 = !DILocation(line: 24, column: 90, scope: !238)
!246 = !DILocation(line: 24, column: 70, scope: !238)
!247 = !DILocation(line: 25, column: 13, scope: !248)
!248 = distinct !DILexicalBlock(scope: !111, file: !2, line: 25, column: 13)
!249 = !DILocation(line: 25, column: 15, scope: !248, atomGroup: 25, atomRank: 2)
!250 = !DILocation(line: 25, column: 20, scope: !248, atomGroup: 25, atomRank: 1)
!251 = !DILocation(line: 25, column: 23, scope: !248)
!252 = !DILocation(line: 25, column: 25, scope: !248, atomGroup: 26, atomRank: 2)
!253 = !DILocation(line: 25, column: 20, scope: !248, atomGroup: 26, atomRank: 1)
!254 = !DILocation(line: 25, column: 69, scope: !248)
!255 = !DILocation(line: 25, column: 59, scope: !248)
!256 = !DILocation(line: 25, column: 41, scope: !248)
!257 = !DILocation(line: 26, column: 13, scope: !258)
!258 = distinct !DILexicalBlock(scope: !111, file: !2, line: 26, column: 13)
!259 = !DILocation(line: 26, column: 15, scope: !258, atomGroup: 27, atomRank: 2)
!260 = !DILocation(line: 26, column: 31, scope: !258, atomGroup: 27, atomRank: 1)
!261 = !DILocation(line: 26, column: 34, scope: !258)
!262 = !DILocation(line: 26, column: 36, scope: !258, atomGroup: 28, atomRank: 2)
!263 = !DILocation(line: 26, column: 31, scope: !258, atomGroup: 28, atomRank: 1)
!264 = !DILocation(line: 26, column: 75, scope: !258)
!265 = !DILocation(line: 26, column: 70, scope: !258)
!266 = !DILocation(line: 26, column: 52, scope: !258)
!267 = !DILocation(line: 27, column: 13, scope: !268)
!268 = distinct !DILexicalBlock(scope: !111, file: !2, line: 27, column: 13)
!269 = !DILocation(line: 27, column: 15, scope: !268, atomGroup: 29, atomRank: 2)
!270 = !DILocation(line: 27, column: 20, scope: !268, atomGroup: 29, atomRank: 1)
!271 = !DILocation(line: 27, column: 23, scope: !268)
!272 = !DILocation(line: 27, column: 25, scope: !268, atomGroup: 30, atomRank: 2)
!273 = !DILocation(line: 27, column: 20, scope: !268, atomGroup: 30, atomRank: 1)
!274 = !DILocation(line: 27, column: 76, scope: !268)
!275 = !DILocation(line: 27, column: 61, scope: !268)
!276 = !DILocation(line: 27, column: 51, scope: !268)
!277 = !DILocation(line: 27, column: 34, scope: !268)
!278 = !DILocation(line: 28, column: 13, scope: !279)
!279 = distinct !DILexicalBlock(scope: !111, file: !2, line: 28, column: 13)
!280 = !DILocation(line: 28, column: 15, scope: !279, atomGroup: 31, atomRank: 2)
!281 = !DILocation(line: 28, column: 26, scope: !279, atomGroup: 31, atomRank: 1)
!282 = !DILocation(line: 28, column: 29, scope: !279)
!283 = !DILocation(line: 28, column: 31, scope: !279, atomGroup: 32, atomRank: 2)
!284 = !DILocation(line: 28, column: 26, scope: !279, atomGroup: 32, atomRank: 1)
!285 = !DILocation(line: 28, column: 72, scope: !279)
!286 = !DILocation(line: 28, column: 65, scope: !279)
!287 = !DILocation(line: 28, column: 60, scope: !279)
!288 = !DILocation(line: 28, column: 42, scope: !279)
!289 = !DILocation(line: 29, column: 13, scope: !290)
!290 = distinct !DILexicalBlock(scope: !111, file: !2, line: 29, column: 13)
!291 = !DILocation(line: 29, column: 15, scope: !290, atomGroup: 33, atomRank: 2)
!292 = !DILocation(line: 29, column: 20, scope: !290, atomGroup: 33, atomRank: 1)
!293 = !DILocation(line: 29, column: 23, scope: !290)
!294 = !DILocation(line: 29, column: 25, scope: !290, atomGroup: 34, atomRank: 2)
!295 = !DILocation(line: 29, column: 20, scope: !290, atomGroup: 34, atomRank: 1)
!296 = !DILocation(line: 29, column: 93, scope: !290)
!297 = !DILocation(line: 29, column: 73, scope: !290)
!298 = !DILocation(line: 29, column: 52, scope: !290)
!299 = !DILocation(line: 30, column: 9, scope: !111)
!300 = !DILocation(line: 31, column: 5, scope: !112)
!301 = !DILocation(line: 31, column: 5, scope: !111, atomGroup: 36, atomRank: 1)
!302 = !DILocation(line: 19, column: 57, scope: !112)
!303 = !DILocation(line: 19, column: 57, scope: !112, atomGroup: 35, atomRank: 2)
!304 = !DILocation(line: 19, column: 57, scope: !112, atomGroup: 35, atomRank: 1)
!305 = distinct !{!305, !306, !307, !150}
!306 = !DILocation(line: 19, column: 5, scope: !109)
!307 = !DILocation(line: 31, column: 5, scope: !109)
!308 = !DILocation(line: 32, column: 10, scope: !115)
!309 = !DILocation(line: 32, column: 14, scope: !115)
!310 = !DILocation(line: 32, column: 14, scope: !115, atomGroup: 37, atomRank: 1)
!311 = !DILocation(line: 32, column: 22, scope: !118)
!312 = !DILocation(line: 32, column: 24, scope: !118, atomGroup: 38, atomRank: 1)
!313 = !DILocation(line: 32, column: 5, scope: !115, atomGroup: 39, atomRank: 1)
!314 = !DILocation(line: 32, column: 5, scope: !118)
!315 = !DILocation(line: 33, column: 9, scope: !117)
!316 = !DILocation(line: 33, column: 21, scope: !117)
!317 = !DILocation(line: 33, column: 39, scope: !117)
!318 = !DILocation(line: 33, column: 41, scope: !117, atomGroup: 40, atomRank: 3)
!319 = !DILocation(line: 33, column: 25, scope: !117, atomGroup: 40, atomRank: 2)
!320 = !DILocation(line: 33, column: 21, scope: !117, atomGroup: 40, atomRank: 1)
!321 = !{!96, !96, i64 0}
!322 = !DILocation(line: 34, column: 9, scope: !117)
!323 = !DILocation(line: 34, column: 23, scope: !117)
!324 = !DILocation(line: 34, column: 44, scope: !117)
!325 = !DILocation(line: 34, column: 46, scope: !117, atomGroup: 41, atomRank: 3)
!326 = !DILocation(line: 34, column: 28, scope: !117, atomGroup: 41, atomRank: 2)
!327 = !DILocation(line: 34, column: 23, scope: !117, atomGroup: 41, atomRank: 1)
!328 = !DILocation(line: 35, column: 9, scope: !117)
!329 = !DILocation(line: 35, column: 15, scope: !117)
!330 = !DILocation(line: 35, column: 27, scope: !117)
!331 = !DILocation(line: 35, column: 29, scope: !117, atomGroup: 42, atomRank: 3)
!332 = !DILocation(line: 35, column: 19, scope: !117, atomGroup: 42, atomRank: 2)
!333 = !DILocation(line: 35, column: 15, scope: !117, atomGroup: 42, atomRank: 1)
!334 = !{!335, !335, i64 0}
!335 = !{!"short", !96, i64 0}
!336 = !DILocation(line: 36, column: 9, scope: !117)
!337 = !DILocation(line: 36, column: 24, scope: !117)
!338 = !DILocation(line: 36, column: 46, scope: !117)
!339 = !DILocation(line: 36, column: 48, scope: !117, atomGroup: 43, atomRank: 3)
!340 = !DILocation(line: 36, column: 29, scope: !117, atomGroup: 43, atomRank: 2)
!341 = !DILocation(line: 36, column: 24, scope: !117, atomGroup: 43, atomRank: 1)
!342 = !DILocation(line: 37, column: 48, scope: !117)
!343 = !DILocation(line: 37, column: 40, scope: !117)
!344 = !DILocation(line: 37, column: 66, scope: !117)
!345 = !DILocation(line: 37, column: 59, scope: !117)
!346 = !DILocation(line: 37, column: 51, scope: !117)
!347 = !DILocation(line: 37, column: 78, scope: !117)
!348 = !DILocation(line: 37, column: 70, scope: !117)
!349 = !DILocation(line: 37, column: 96, scope: !117)
!350 = !DILocation(line: 37, column: 89, scope: !117)
!351 = !DILocation(line: 37, column: 81, scope: !117)
!352 = !DILocation(line: 37, column: 9, scope: !117)
!353 = !DILocation(line: 38, column: 5, scope: !118)
!354 = !DILocation(line: 38, column: 5, scope: !117, atomGroup: 45, atomRank: 1)
!355 = !DILocation(line: 32, column: 31, scope: !118)
!356 = !DILocation(line: 32, column: 31, scope: !118, atomGroup: 44, atomRank: 2)
!357 = !DILocation(line: 32, column: 31, scope: !118, atomGroup: 44, atomRank: 1)
!358 = distinct !{!358, !359, !360, !150}
!359 = !DILocation(line: 32, column: 5, scope: !115)
!360 = !DILocation(line: 38, column: 5, scope: !115)
!361 = !DILocation(line: 39, column: 5, scope: !98, atomGroup: 46, atomRank: 1)
!362 = !DISubprogram(name: "printf", scope: !363, file: !363, line: 370, type: !364, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!363 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!364 = !DISubroutineType(types: !365)
!365 = !{!16, !366, null}
!366 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !367)
!367 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !368, size: 64)
!368 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
