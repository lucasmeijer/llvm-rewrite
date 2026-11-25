; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/ffbench.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/ffbench.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/ffbench.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@main.nsize = internal global [3 x i32] zeroinitializer, align 4, !dbg !0
@stderr = external global ptr, align 8
@.str = private unnamed_addr constant [28 x i8] c"Can't allocate data array.\0A\00", align 1, !dbg !13
@.str.1 = private unnamed_addr constant [48 x i8] c"Wrong answer at (%d,%d)!  Expected %d, got %d.\0A\00", align 1, !dbg !19
@.str.2 = private unnamed_addr constant [35 x i8] c"%d passes.  No errors in results.\0A\00", align 1, !dbg !24
@.str.3 = private unnamed_addr constant [35 x i8] c"%d passes.  %d errors in results.\0A\00", align 1, !dbg !29

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !2 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca i64, align 8
  %11 = alloca i64, align 8
  %12 = alloca double, align 8
  %13 = alloca double, align 8
  %14 = alloca double, align 8
  %15 = alloca double, align 8
  %16 = alloca double, align 8
  %17 = alloca double, align 8
  %18 = alloca double, align 8
  %19 = alloca double, align 8
  %20 = alloca double, align 8
  %21 = alloca double, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !42, !DIExpression(), !43)
    #dbg_declare(ptr %3, !44, !DIExpression(), !45)
    #dbg_declare(ptr %4, !46, !DIExpression(), !47)
    #dbg_declare(ptr %5, !48, !DIExpression(), !49)
    #dbg_declare(ptr %6, !50, !DIExpression(), !51)
    #dbg_declare(ptr %7, !52, !DIExpression(), !53)
  store i32 63, ptr %7, align 4, !dbg !53
    #dbg_declare(ptr %8, !54, !DIExpression(), !55)
    #dbg_declare(ptr %9, !56, !DIExpression(), !57)
    #dbg_declare(ptr %10, !58, !DIExpression(), !60)
    #dbg_declare(ptr %11, !61, !DIExpression(), !62)
    #dbg_declare(ptr %12, !63, !DIExpression(), !64)
    #dbg_declare(ptr %13, !65, !DIExpression(), !66)
    #dbg_declare(ptr %14, !67, !DIExpression(), !68)
    #dbg_declare(ptr %15, !69, !DIExpression(), !70)
    #dbg_declare(ptr %16, !71, !DIExpression(), !72)
    #dbg_declare(ptr %17, !73, !DIExpression(), !74)
  store i32 256, ptr %8, align 4, !dbg !75
  %22 = load i32, ptr %8, align 4, !dbg !76
  %23 = load i32, ptr %8, align 4, !dbg !77
  %24 = mul nsw i32 %22, %23, !dbg !78
  %25 = sext i32 %24 to i64, !dbg !76
  store i64 %25, ptr %10, align 8, !dbg !79
  %26 = load i64, ptr %10, align 8, !dbg !80
  %27 = add nsw i64 %26, 1, !dbg !81
  %28 = mul nsw i64 %27, 2, !dbg !82
  %29 = mul i64 %28, 8, !dbg !83
  store i64 %29, ptr %11, align 8, !dbg !84
  %30 = load i32, ptr %8, align 4, !dbg !85
  store i32 %30, ptr getelementptr inbounds nuw (i8, ptr @main.nsize, i64 8), align 4, !dbg !86
  store i32 %30, ptr getelementptr inbounds nuw (i8, ptr @main.nsize, i64 4), align 4, !dbg !87
  %31 = load i64, ptr %11, align 8, !dbg !88
  %32 = call noalias ptr @malloc(i64 noundef %31) #6, !dbg !89
  store ptr %32, ptr %9, align 8, !dbg !90
  %33 = load ptr, ptr %9, align 8, !dbg !91
  %34 = icmp eq ptr %33, null, !dbg !93
  br i1 %34, label %35, label %38, !dbg !93

35:                                               ; preds = %0
  %36 = load ptr, ptr @stderr, align 8, !dbg !94
  %37 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %36, ptr noundef @.str) #7, !dbg !96
  call void @exit(i32 noundef 1) #8, !dbg !97
  unreachable, !dbg !97

38:                                               ; preds = %0
  %39 = load ptr, ptr %9, align 8, !dbg !98
  %40 = load i64, ptr %11, align 8, !dbg !99
  call void @llvm.memset.p0.i64(ptr align 8 %39, i8 0, i64 %40, i1 false), !dbg !100
  store i32 0, ptr %2, align 4, !dbg !101
  br label %41, !dbg !103

41:                                               ; preds = %74, %38
  %42 = load i32, ptr %2, align 4, !dbg !104
  %43 = load i32, ptr %8, align 4, !dbg !106
  %44 = icmp slt i32 %42, %43, !dbg !107
  br i1 %44, label %45, label %77, !dbg !108

45:                                               ; preds = %41
  store i32 0, ptr %3, align 4, !dbg !109
  br label %46, !dbg !112

46:                                               ; preds = %70, %45
  %47 = load i32, ptr %3, align 4, !dbg !113
  %48 = load i32, ptr %8, align 4, !dbg !115
  %49 = icmp slt i32 %47, %48, !dbg !116
  br i1 %49, label %50, label %73, !dbg !117

50:                                               ; preds = %46
  %51 = load i32, ptr %2, align 4, !dbg !118
  %52 = and i32 %51, 15, !dbg !121
  %53 = icmp eq i32 %52, 8, !dbg !122
  br i1 %53, label %58, label %54, !dbg !123

54:                                               ; preds = %50
  %55 = load i32, ptr %3, align 4, !dbg !124
  %56 = and i32 %55, 15, !dbg !125
  %57 = icmp eq i32 %56, 8, !dbg !126
  br i1 %57, label %58, label %69, !dbg !123

58:                                               ; preds = %54, %50
  %59 = load ptr, ptr %9, align 8, !dbg !127
  %60 = load i32, ptr %8, align 4, !dbg !127
  %61 = load i32, ptr %2, align 4, !dbg !128
  %62 = mul nsw i32 %60, %61, !dbg !127
  %63 = load i32, ptr %3, align 4, !dbg !129
  %64 = add nsw i32 %62, %63, !dbg !127
  %65 = mul nsw i32 %64, 2, !dbg !127
  %66 = add nsw i32 1, %65, !dbg !127
  %67 = sext i32 %66 to i64, !dbg !127
  %68 = getelementptr inbounds double, ptr %59, i64 %67, !dbg !127
  store double 1.280000e+02, ptr %68, align 8, !dbg !130
  br label %69, !dbg !127

69:                                               ; preds = %58, %54
  br label %70, !dbg !131

70:                                               ; preds = %69
  %71 = load i32, ptr %3, align 4, !dbg !132
  %72 = add nsw i32 %71, 1, !dbg !132
  store i32 %72, ptr %3, align 4, !dbg !132
  br label %46, !dbg !133, !llvm.loop !134

73:                                               ; preds = %46
  br label %74, !dbg !137

74:                                               ; preds = %73
  %75 = load i32, ptr %2, align 4, !dbg !138
  %76 = add nsw i32 %75, 1, !dbg !138
  store i32 %76, ptr %2, align 4, !dbg !138
  br label %41, !dbg !139, !llvm.loop !140

77:                                               ; preds = %41
  store i32 0, ptr %2, align 4, !dbg !142
  br label %78, !dbg !144

78:                                               ; preds = %85, %77
  %79 = load i32, ptr %2, align 4, !dbg !145
  %80 = load i32, ptr %7, align 4, !dbg !147
  %81 = icmp slt i32 %79, %80, !dbg !148
  br i1 %81, label %82, label %88, !dbg !149

82:                                               ; preds = %78
  %83 = load ptr, ptr %9, align 8, !dbg !150
  call void @fourn(ptr noundef %83, ptr noundef @main.nsize, i32 noundef 2, i32 noundef 1), !dbg !152
  %84 = load ptr, ptr %9, align 8, !dbg !153
  call void @fourn(ptr noundef %84, ptr noundef @main.nsize, i32 noundef 2, i32 noundef -1), !dbg !154
  br label %85, !dbg !155

85:                                               ; preds = %82
  %86 = load i32, ptr %2, align 4, !dbg !156
  %87 = add nsw i32 %86, 1, !dbg !156
  store i32 %87, ptr %2, align 4, !dbg !156
  br label %78, !dbg !157, !llvm.loop !158

88:                                               ; preds = %78
    #dbg_declare(ptr %18, !160, !DIExpression(), !162)
    #dbg_declare(ptr %19, !163, !DIExpression(), !164)
    #dbg_declare(ptr %20, !165, !DIExpression(), !166)
    #dbg_declare(ptr %21, !167, !DIExpression(), !168)
  store double 1.000000e+10, ptr %14, align 8, !dbg !169
  store double -1.000000e+10, ptr %15, align 8, !dbg !170
  store double 1.000000e+10, ptr %16, align 8, !dbg !171
  store double -1.000000e+10, ptr %17, align 8, !dbg !172
  store double 0.000000e+00, ptr %20, align 8, !dbg !173
  store double 0.000000e+00, ptr %21, align 8, !dbg !174
  store i32 1, ptr %2, align 4, !dbg !175
  br label %89, !dbg !177

89:                                               ; preds = %148, %88
  %90 = load i32, ptr %2, align 4, !dbg !178
  %91 = sext i32 %90 to i64, !dbg !178
  %92 = load i64, ptr %10, align 8, !dbg !180
  %93 = icmp sle i64 %91, %92, !dbg !181
  br i1 %93, label %94, label %151, !dbg !182

94:                                               ; preds = %89
  %95 = load ptr, ptr %9, align 8, !dbg !183
  %96 = load i32, ptr %2, align 4, !dbg !185
  %97 = sext i32 %96 to i64, !dbg !183
  %98 = getelementptr inbounds double, ptr %95, i64 %97, !dbg !183
  %99 = load double, ptr %98, align 8, !dbg !183
  store double %99, ptr %18, align 8, !dbg !186
  %100 = load ptr, ptr %9, align 8, !dbg !187
  %101 = load i32, ptr %2, align 4, !dbg !188
  %102 = add nsw i32 %101, 1, !dbg !189
  %103 = sext i32 %102 to i64, !dbg !187
  %104 = getelementptr inbounds double, ptr %100, i64 %103, !dbg !187
  %105 = load double, ptr %104, align 8, !dbg !187
  store double %105, ptr %19, align 8, !dbg !190
  %106 = load double, ptr %18, align 8, !dbg !191
  %107 = load double, ptr %20, align 8, !dbg !192
  %108 = fadd double %107, %106, !dbg !192
  store double %108, ptr %20, align 8, !dbg !192
  %109 = load double, ptr %19, align 8, !dbg !193
  %110 = load double, ptr %21, align 8, !dbg !194
  %111 = fadd double %110, %109, !dbg !194
  store double %111, ptr %21, align 8, !dbg !194
  %112 = load double, ptr %18, align 8, !dbg !195
  %113 = load double, ptr %14, align 8, !dbg !196
  %114 = fcmp ole double %112, %113, !dbg !197
  br i1 %114, label %115, label %117, !dbg !197

115:                                              ; preds = %94
  %116 = load double, ptr %18, align 8, !dbg !195
  br label %119, !dbg !197

117:                                              ; preds = %94
  %118 = load double, ptr %14, align 8, !dbg !196
  br label %119, !dbg !197

119:                                              ; preds = %117, %115
  %120 = phi double [ %116, %115 ], [ %118, %117 ], !dbg !197
  store double %120, ptr %14, align 8, !dbg !198
  %121 = load double, ptr %18, align 8, !dbg !199
  %122 = load double, ptr %15, align 8, !dbg !200
  %123 = fcmp ogt double %121, %122, !dbg !201
  br i1 %123, label %124, label %126, !dbg !201

124:                                              ; preds = %119
  %125 = load double, ptr %18, align 8, !dbg !199
  br label %128, !dbg !201

126:                                              ; preds = %119
  %127 = load double, ptr %15, align 8, !dbg !200
  br label %128, !dbg !201

128:                                              ; preds = %126, %124
  %129 = phi double [ %125, %124 ], [ %127, %126 ], !dbg !201
  store double %129, ptr %15, align 8, !dbg !202
  %130 = load double, ptr %19, align 8, !dbg !203
  %131 = load double, ptr %16, align 8, !dbg !204
  %132 = fcmp ole double %130, %131, !dbg !205
  br i1 %132, label %133, label %135, !dbg !205

133:                                              ; preds = %128
  %134 = load double, ptr %19, align 8, !dbg !203
  br label %137, !dbg !205

135:                                              ; preds = %128
  %136 = load double, ptr %16, align 8, !dbg !204
  br label %137, !dbg !205

137:                                              ; preds = %135, %133
  %138 = phi double [ %134, %133 ], [ %136, %135 ], !dbg !205
  store double %138, ptr %16, align 8, !dbg !206
  %139 = load double, ptr %19, align 8, !dbg !207
  %140 = load double, ptr %17, align 8, !dbg !208
  %141 = fcmp ogt double %139, %140, !dbg !209
  br i1 %141, label %142, label %144, !dbg !209

142:                                              ; preds = %137
  %143 = load double, ptr %19, align 8, !dbg !207
  br label %146, !dbg !209

144:                                              ; preds = %137
  %145 = load double, ptr %17, align 8, !dbg !208
  br label %146, !dbg !209

146:                                              ; preds = %144, %142
  %147 = phi double [ %143, %142 ], [ %145, %144 ], !dbg !209
  store double %147, ptr %17, align 8, !dbg !210
  br label %148, !dbg !211

148:                                              ; preds = %146
  %149 = load i32, ptr %2, align 4, !dbg !212
  %150 = add nsw i32 %149, 2, !dbg !212
  store i32 %150, ptr %2, align 4, !dbg !212
  br label %89, !dbg !213, !llvm.loop !214

151:                                              ; preds = %89
  %152 = load double, ptr %14, align 8, !dbg !216
  store double %152, ptr %12, align 8, !dbg !217
  %153 = load double, ptr %15, align 8, !dbg !218
  %154 = load double, ptr %14, align 8, !dbg !219
  %155 = fsub double %153, %154, !dbg !220
  %156 = fdiv double 2.550000e+02, %155, !dbg !221
  store double %156, ptr %13, align 8, !dbg !222
  store i32 0, ptr %6, align 4, !dbg !223
  store i32 0, ptr %2, align 4, !dbg !224
  br label %157, !dbg !226

157:                                              ; preds = %211, %151
  %158 = load i32, ptr %2, align 4, !dbg !227
  %159 = load i32, ptr %8, align 4, !dbg !229
  %160 = icmp slt i32 %158, %159, !dbg !230
  br i1 %160, label %161, label %214, !dbg !231

161:                                              ; preds = %157
  store i32 0, ptr %3, align 4, !dbg !232
  br label %162, !dbg !235

162:                                              ; preds = %207, %161
  %163 = load i32, ptr %3, align 4, !dbg !236
  %164 = load i32, ptr %8, align 4, !dbg !238
  %165 = icmp slt i32 %163, %164, !dbg !239
  br i1 %165, label %166, label %210, !dbg !240

166:                                              ; preds = %162
  %167 = load ptr, ptr %9, align 8, !dbg !241
  %168 = load i32, ptr %8, align 4, !dbg !241
  %169 = load i32, ptr %2, align 4, !dbg !243
  %170 = mul nsw i32 %168, %169, !dbg !241
  %171 = load i32, ptr %3, align 4, !dbg !244
  %172 = add nsw i32 %170, %171, !dbg !241
  %173 = mul nsw i32 %172, 2, !dbg !241
  %174 = add nsw i32 1, %173, !dbg !241
  %175 = sext i32 %174 to i64, !dbg !241
  %176 = getelementptr inbounds double, ptr %167, i64 %175, !dbg !241
  %177 = load double, ptr %176, align 8, !dbg !241
  %178 = load double, ptr %12, align 8, !dbg !245
  %179 = fsub double %177, %178, !dbg !246
  %180 = load double, ptr %13, align 8, !dbg !247
  %181 = fmul double %179, %180, !dbg !248
  %182 = fptosi double %181 to i32, !dbg !249
  store i32 %182, ptr %4, align 4, !dbg !250
  %183 = load i32, ptr %2, align 4, !dbg !251
  %184 = and i32 %183, 15, !dbg !252
  %185 = icmp eq i32 %184, 8, !dbg !253
  br i1 %185, label %190, label %186, !dbg !254

186:                                              ; preds = %166
  %187 = load i32, ptr %3, align 4, !dbg !255
  %188 = and i32 %187, 15, !dbg !256
  %189 = icmp eq i32 %188, 8, !dbg !257
  br label %190, !dbg !254

190:                                              ; preds = %186, %166
  %191 = phi i1 [ true, %166 ], [ %189, %186 ]
  %192 = zext i1 %191 to i64, !dbg !258
  %193 = select i1 %191, i32 255, i32 0, !dbg !258
  store i32 %193, ptr %5, align 4, !dbg !259
  %194 = load i32, ptr %4, align 4, !dbg !260
  %195 = load i32, ptr %5, align 4, !dbg !262
  %196 = icmp ne i32 %194, %195, !dbg !263
  br i1 %196, label %197, label %206, !dbg !263

197:                                              ; preds = %190
  %198 = load i32, ptr %6, align 4, !dbg !264
  %199 = add nsw i32 %198, 1, !dbg !264
  store i32 %199, ptr %6, align 4, !dbg !264
  %200 = load ptr, ptr @stderr, align 8, !dbg !266
  %201 = load i32, ptr %2, align 4, !dbg !267
  %202 = load i32, ptr %3, align 4, !dbg !268
  %203 = load i32, ptr %5, align 4, !dbg !269
  %204 = load i32, ptr %4, align 4, !dbg !270
  %205 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %200, ptr noundef @.str.1, i32 noundef %201, i32 noundef %202, i32 noundef %203, i32 noundef %204) #7, !dbg !271
  br label %206, !dbg !272

206:                                              ; preds = %197, %190
  br label %207, !dbg !273

207:                                              ; preds = %206
  %208 = load i32, ptr %3, align 4, !dbg !274
  %209 = add nsw i32 %208, 1, !dbg !274
  store i32 %209, ptr %3, align 4, !dbg !274
  br label %162, !dbg !275, !llvm.loop !276

210:                                              ; preds = %162
  br label %211, !dbg !278

211:                                              ; preds = %210
  %212 = load i32, ptr %2, align 4, !dbg !279
  %213 = add nsw i32 %212, 1, !dbg !279
  store i32 %213, ptr %2, align 4, !dbg !279
  br label %157, !dbg !280, !llvm.loop !281

214:                                              ; preds = %157
  %215 = load i32, ptr %6, align 4, !dbg !283
  %216 = icmp eq i32 %215, 0, !dbg !285
  br i1 %216, label %217, label %221, !dbg !285

217:                                              ; preds = %214
  %218 = load ptr, ptr @stderr, align 8, !dbg !286
  %219 = load i32, ptr %7, align 4, !dbg !288
  %220 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %218, ptr noundef @.str.2, i32 noundef %219) #7, !dbg !289
  br label %226, !dbg !290

221:                                              ; preds = %214
  %222 = load ptr, ptr @stderr, align 8, !dbg !291
  %223 = load i32, ptr %7, align 4, !dbg !293
  %224 = load i32, ptr %6, align 4, !dbg !294
  %225 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %222, ptr noundef @.str.3, i32 noundef %223, i32 noundef %224) #7, !dbg !295
  br label %226

226:                                              ; preds = %221, %217
  ret i32 0, !dbg !296
}

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #1

; Function Attrs: nounwind
declare i32 @fprintf(ptr noundef, ptr noundef, ...) #2

; Function Attrs: noreturn nounwind
declare void @exit(i32 noundef) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: noinline nounwind uwtable
define internal void @fourn(ptr noundef %0, ptr noundef %1, i32 noundef %2, i32 noundef %3) #0 !dbg !297 {
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  %17 = alloca i32, align 4
  %18 = alloca i32, align 4
  %19 = alloca i32, align 4
  %20 = alloca i32, align 4
  %21 = alloca i32, align 4
  %22 = alloca i32, align 4
  %23 = alloca i32, align 4
  %24 = alloca i32, align 4
  %25 = alloca i32, align 4
  %26 = alloca i32, align 4
  %27 = alloca double, align 8
  %28 = alloca double, align 8
  %29 = alloca double, align 8
  %30 = alloca double, align 8
  %31 = alloca double, align 8
  %32 = alloca double, align 8
  %33 = alloca double, align 8
  %34 = alloca double, align 8
  store ptr %0, ptr %5, align 8
    #dbg_declare(ptr %5, !302, !DIExpression(), !303)
  store ptr %1, ptr %6, align 8
    #dbg_declare(ptr %6, !304, !DIExpression(), !305)
  store i32 %2, ptr %7, align 4
    #dbg_declare(ptr %7, !306, !DIExpression(), !307)
  store i32 %3, ptr %8, align 4
    #dbg_declare(ptr %8, !308, !DIExpression(), !309)
    #dbg_declare(ptr %9, !310, !DIExpression(), !311)
    #dbg_declare(ptr %10, !312, !DIExpression(), !313)
    #dbg_declare(ptr %11, !314, !DIExpression(), !315)
    #dbg_declare(ptr %12, !316, !DIExpression(), !317)
    #dbg_declare(ptr %13, !318, !DIExpression(), !319)
    #dbg_declare(ptr %14, !320, !DIExpression(), !321)
    #dbg_declare(ptr %15, !322, !DIExpression(), !323)
    #dbg_declare(ptr %16, !324, !DIExpression(), !325)
    #dbg_declare(ptr %17, !326, !DIExpression(), !327)
    #dbg_declare(ptr %18, !328, !DIExpression(), !329)
    #dbg_declare(ptr %19, !330, !DIExpression(), !331)
    #dbg_declare(ptr %20, !332, !DIExpression(), !333)
    #dbg_declare(ptr %21, !334, !DIExpression(), !335)
    #dbg_declare(ptr %22, !336, !DIExpression(), !337)
    #dbg_declare(ptr %23, !338, !DIExpression(), !339)
    #dbg_declare(ptr %24, !340, !DIExpression(), !341)
    #dbg_declare(ptr %25, !342, !DIExpression(), !343)
    #dbg_declare(ptr %26, !344, !DIExpression(), !345)
    #dbg_declare(ptr %27, !346, !DIExpression(), !347)
    #dbg_declare(ptr %28, !348, !DIExpression(), !349)
    #dbg_declare(ptr %29, !350, !DIExpression(), !351)
    #dbg_declare(ptr %30, !352, !DIExpression(), !353)
    #dbg_declare(ptr %31, !354, !DIExpression(), !355)
    #dbg_declare(ptr %32, !356, !DIExpression(), !357)
    #dbg_declare(ptr %33, !358, !DIExpression(), !359)
    #dbg_declare(ptr %34, !360, !DIExpression(), !361)
  store i32 1, ptr %26, align 4, !dbg !362
  store i32 1, ptr %20, align 4, !dbg !363
  br label %35, !dbg !365

35:                                               ; preds = %47, %4
  %36 = load i32, ptr %20, align 4, !dbg !366
  %37 = load i32, ptr %7, align 4, !dbg !368
  %38 = icmp sle i32 %36, %37, !dbg !369
  br i1 %38, label %39, label %50, !dbg !370

39:                                               ; preds = %35
  %40 = load ptr, ptr %6, align 8, !dbg !371
  %41 = load i32, ptr %20, align 4, !dbg !372
  %42 = sext i32 %41 to i64, !dbg !371
  %43 = getelementptr inbounds i32, ptr %40, i64 %42, !dbg !371
  %44 = load i32, ptr %43, align 4, !dbg !371
  %45 = load i32, ptr %26, align 4, !dbg !373
  %46 = mul nsw i32 %45, %44, !dbg !373
  store i32 %46, ptr %26, align 4, !dbg !373
  br label %47, !dbg !374

47:                                               ; preds = %39
  %48 = load i32, ptr %20, align 4, !dbg !375
  %49 = add nsw i32 %48, 1, !dbg !375
  store i32 %49, ptr %20, align 4, !dbg !375
  br label %35, !dbg !376, !llvm.loop !377

50:                                               ; preds = %35
  store i32 1, ptr %24, align 4, !dbg !379
  %51 = load i32, ptr %7, align 4, !dbg !380
  store i32 %51, ptr %20, align 4, !dbg !382
  br label %52, !dbg !383

52:                                               ; preds = %337, %50
  %53 = load i32, ptr %20, align 4, !dbg !384
  %54 = icmp sge i32 %53, 1, !dbg !386
  br i1 %54, label %55, label %340, !dbg !387

55:                                               ; preds = %52
  %56 = load ptr, ptr %6, align 8, !dbg !388
  %57 = load i32, ptr %20, align 4, !dbg !390
  %58 = sext i32 %57 to i64, !dbg !388
  %59 = getelementptr inbounds i32, ptr %56, i64 %58, !dbg !388
  %60 = load i32, ptr %59, align 4, !dbg !388
  store i32 %60, ptr %23, align 4, !dbg !391
  %61 = load i32, ptr %26, align 4, !dbg !392
  %62 = load i32, ptr %23, align 4, !dbg !393
  %63 = load i32, ptr %24, align 4, !dbg !394
  %64 = mul nsw i32 %62, %63, !dbg !395
  %65 = sdiv i32 %61, %64, !dbg !396
  store i32 %65, ptr %25, align 4, !dbg !397
  %66 = load i32, ptr %24, align 4, !dbg !398
  %67 = shl i32 %66, 1, !dbg !399
  store i32 %67, ptr %14, align 4, !dbg !400
  %68 = load i32, ptr %14, align 4, !dbg !401
  %69 = load i32, ptr %23, align 4, !dbg !402
  %70 = mul nsw i32 %68, %69, !dbg !403
  store i32 %70, ptr %15, align 4, !dbg !404
  %71 = load i32, ptr %15, align 4, !dbg !405
  %72 = load i32, ptr %25, align 4, !dbg !406
  %73 = mul nsw i32 %71, %72, !dbg !407
  store i32 %73, ptr %16, align 4, !dbg !408
  store i32 1, ptr %12, align 4, !dbg !409
  store i32 1, ptr %10, align 4, !dbg !410
  br label %74, !dbg !412

74:                                               ; preds = %177, %55
  %75 = load i32, ptr %10, align 4, !dbg !413
  %76 = load i32, ptr %15, align 4, !dbg !415
  %77 = icmp sle i32 %75, %76, !dbg !416
  br i1 %77, label %78, label %181, !dbg !417

78:                                               ; preds = %74
  %79 = load i32, ptr %10, align 4, !dbg !418
  %80 = load i32, ptr %12, align 4, !dbg !421
  %81 = icmp slt i32 %79, %80, !dbg !422
  br i1 %81, label %82, label %154, !dbg !422

82:                                               ; preds = %78
  %83 = load i32, ptr %10, align 4, !dbg !423
  store i32 %83, ptr %9, align 4, !dbg !426
  br label %84, !dbg !427

84:                                               ; preds = %150, %82
  %85 = load i32, ptr %9, align 4, !dbg !428
  %86 = load i32, ptr %10, align 4, !dbg !430
  %87 = load i32, ptr %14, align 4, !dbg !431
  %88 = add nsw i32 %86, %87, !dbg !432
  %89 = sub nsw i32 %88, 2, !dbg !433
  %90 = icmp sle i32 %85, %89, !dbg !434
  br i1 %90, label %91, label %153, !dbg !435

91:                                               ; preds = %84
  %92 = load i32, ptr %9, align 4, !dbg !436
  store i32 %92, ptr %11, align 4, !dbg !439
  br label %93, !dbg !440

93:                                               ; preds = %145, %91
  %94 = load i32, ptr %11, align 4, !dbg !441
  %95 = load i32, ptr %16, align 4, !dbg !443
  %96 = icmp sle i32 %94, %95, !dbg !444
  br i1 %96, label %97, label %149, !dbg !445

97:                                               ; preds = %93
  %98 = load i32, ptr %12, align 4, !dbg !446
  %99 = load i32, ptr %11, align 4, !dbg !448
  %100 = add nsw i32 %98, %99, !dbg !449
  %101 = load i32, ptr %10, align 4, !dbg !450
  %102 = sub nsw i32 %100, %101, !dbg !451
  store i32 %102, ptr %13, align 4, !dbg !452
  %103 = load ptr, ptr %5, align 8, !dbg !453
  %104 = load i32, ptr %11, align 4, !dbg !454
  %105 = sext i32 %104 to i64, !dbg !453
  %106 = getelementptr inbounds double, ptr %103, i64 %105, !dbg !453
  %107 = load double, ptr %106, align 8, !dbg !453
  store double %107, ptr %28, align 8, !dbg !455
  %108 = load ptr, ptr %5, align 8, !dbg !456
  %109 = load i32, ptr %13, align 4, !dbg !457
  %110 = sext i32 %109 to i64, !dbg !456
  %111 = getelementptr inbounds double, ptr %108, i64 %110, !dbg !456
  %112 = load double, ptr %111, align 8, !dbg !456
  %113 = load ptr, ptr %5, align 8, !dbg !453
  %114 = load i32, ptr %11, align 4, !dbg !454
  %115 = sext i32 %114 to i64, !dbg !453
  %116 = getelementptr inbounds double, ptr %113, i64 %115, !dbg !453
  store double %112, ptr %116, align 8, !dbg !455
  %117 = load double, ptr %28, align 8, !dbg !455
  %118 = load ptr, ptr %5, align 8, !dbg !456
  %119 = load i32, ptr %13, align 4, !dbg !457
  %120 = sext i32 %119 to i64, !dbg !456
  %121 = getelementptr inbounds double, ptr %118, i64 %120, !dbg !456
  store double %117, ptr %121, align 8, !dbg !455
  %122 = load ptr, ptr %5, align 8, !dbg !458
  %123 = load i32, ptr %11, align 4, !dbg !459
  %124 = add nsw i32 %123, 1, !dbg !460
  %125 = sext i32 %124 to i64, !dbg !458
  %126 = getelementptr inbounds double, ptr %122, i64 %125, !dbg !458
  %127 = load double, ptr %126, align 8, !dbg !458
  store double %127, ptr %28, align 8, !dbg !461
  %128 = load ptr, ptr %5, align 8, !dbg !462
  %129 = load i32, ptr %13, align 4, !dbg !463
  %130 = add nsw i32 %129, 1, !dbg !464
  %131 = sext i32 %130 to i64, !dbg !462
  %132 = getelementptr inbounds double, ptr %128, i64 %131, !dbg !462
  %133 = load double, ptr %132, align 8, !dbg !462
  %134 = load ptr, ptr %5, align 8, !dbg !458
  %135 = load i32, ptr %11, align 4, !dbg !459
  %136 = add nsw i32 %135, 1, !dbg !460
  %137 = sext i32 %136 to i64, !dbg !458
  %138 = getelementptr inbounds double, ptr %134, i64 %137, !dbg !458
  store double %133, ptr %138, align 8, !dbg !461
  %139 = load double, ptr %28, align 8, !dbg !461
  %140 = load ptr, ptr %5, align 8, !dbg !462
  %141 = load i32, ptr %13, align 4, !dbg !463
  %142 = add nsw i32 %141, 1, !dbg !464
  %143 = sext i32 %142 to i64, !dbg !462
  %144 = getelementptr inbounds double, ptr %140, i64 %143, !dbg !462
  store double %139, ptr %144, align 8, !dbg !461
  br label %145, !dbg !465

145:                                              ; preds = %97
  %146 = load i32, ptr %15, align 4, !dbg !466
  %147 = load i32, ptr %11, align 4, !dbg !467
  %148 = add nsw i32 %147, %146, !dbg !467
  store i32 %148, ptr %11, align 4, !dbg !467
  br label %93, !dbg !468, !llvm.loop !469

149:                                              ; preds = %93
  br label %150, !dbg !471

150:                                              ; preds = %149
  %151 = load i32, ptr %9, align 4, !dbg !472
  %152 = add nsw i32 %151, 2, !dbg !472
  store i32 %152, ptr %9, align 4, !dbg !472
  br label %84, !dbg !473, !llvm.loop !474

153:                                              ; preds = %84
  br label %154, !dbg !476

154:                                              ; preds = %153, %78
  %155 = load i32, ptr %15, align 4, !dbg !477
  %156 = ashr i32 %155, 1, !dbg !478
  store i32 %156, ptr %19, align 4, !dbg !479
  br label %157, !dbg !480

157:                                              ; preds = %167, %154
  %158 = load i32, ptr %19, align 4, !dbg !481
  %159 = load i32, ptr %14, align 4, !dbg !482
  %160 = icmp sge i32 %158, %159, !dbg !483
  br i1 %160, label %161, label %165, !dbg !484

161:                                              ; preds = %157
  %162 = load i32, ptr %12, align 4, !dbg !485
  %163 = load i32, ptr %19, align 4, !dbg !486
  %164 = icmp sgt i32 %162, %163, !dbg !487
  br label %165

165:                                              ; preds = %161, %157
  %166 = phi i1 [ false, %157 ], [ %164, %161 ], !dbg !488
  br i1 %166, label %167, label %173, !dbg !480

167:                                              ; preds = %165
  %168 = load i32, ptr %19, align 4, !dbg !489
  %169 = load i32, ptr %12, align 4, !dbg !491
  %170 = sub nsw i32 %169, %168, !dbg !491
  store i32 %170, ptr %12, align 4, !dbg !491
  %171 = load i32, ptr %19, align 4, !dbg !492
  %172 = ashr i32 %171, 1, !dbg !492
  store i32 %172, ptr %19, align 4, !dbg !492
  br label %157, !dbg !480, !llvm.loop !493

173:                                              ; preds = %165
  %174 = load i32, ptr %19, align 4, !dbg !495
  %175 = load i32, ptr %12, align 4, !dbg !496
  %176 = add nsw i32 %175, %174, !dbg !496
  store i32 %176, ptr %12, align 4, !dbg !496
  br label %177, !dbg !497

177:                                              ; preds = %173
  %178 = load i32, ptr %14, align 4, !dbg !498
  %179 = load i32, ptr %10, align 4, !dbg !499
  %180 = add nsw i32 %179, %178, !dbg !499
  store i32 %180, ptr %10, align 4, !dbg !499
  br label %74, !dbg !500, !llvm.loop !501

181:                                              ; preds = %74
  %182 = load i32, ptr %14, align 4, !dbg !503
  store i32 %182, ptr %17, align 4, !dbg !504
  br label %183, !dbg !505

183:                                              ; preds = %331, %181
  %184 = load i32, ptr %17, align 4, !dbg !506
  %185 = load i32, ptr %15, align 4, !dbg !507
  %186 = icmp slt i32 %184, %185, !dbg !508
  br i1 %186, label %187, label %333, !dbg !505

187:                                              ; preds = %183
  %188 = load i32, ptr %17, align 4, !dbg !509
  %189 = shl i32 %188, 1, !dbg !511
  store i32 %189, ptr %18, align 4, !dbg !512
  %190 = load i32, ptr %8, align 4, !dbg !513
  %191 = sitofp i32 %190 to double, !dbg !513
  %192 = fmul double %191, f0x401921FB54442D1C, !dbg !514
  %193 = load i32, ptr %18, align 4, !dbg !515
  %194 = load i32, ptr %14, align 4, !dbg !516
  %195 = sdiv i32 %193, %194, !dbg !517
  %196 = sitofp i32 %195 to double, !dbg !518
  %197 = fdiv double %192, %196, !dbg !519
  store double %197, ptr %29, align 8, !dbg !520
  %198 = load double, ptr %29, align 8, !dbg !521
  %199 = fmul double 5.000000e-01, %198, !dbg !522
  %200 = call double @sin(double noundef %199) #7, !dbg !523
  store double %200, ptr %34, align 8, !dbg !524
  %201 = load double, ptr %34, align 8, !dbg !525
  %202 = fmul double -2.000000e+00, %201, !dbg !526
  %203 = load double, ptr %34, align 8, !dbg !527
  %204 = fmul double %202, %203, !dbg !528
  store double %204, ptr %32, align 8, !dbg !529
  %205 = load double, ptr %29, align 8, !dbg !530
  %206 = call double @sin(double noundef %205) #7, !dbg !531
  store double %206, ptr %31, align 8, !dbg !532
  store double 1.000000e+00, ptr %33, align 8, !dbg !533
  store double 0.000000e+00, ptr %30, align 8, !dbg !534
  store i32 1, ptr %11, align 4, !dbg !535
  br label %207, !dbg !537

207:                                              ; preds = %327, %187
  %208 = load i32, ptr %11, align 4, !dbg !538
  %209 = load i32, ptr %17, align 4, !dbg !540
  %210 = icmp sle i32 %208, %209, !dbg !541
  br i1 %210, label %211, label %331, !dbg !542

211:                                              ; preds = %207
  %212 = load i32, ptr %11, align 4, !dbg !543
  store i32 %212, ptr %9, align 4, !dbg !546
  br label %213, !dbg !547

213:                                              ; preds = %306, %211
  %214 = load i32, ptr %9, align 4, !dbg !548
  %215 = load i32, ptr %11, align 4, !dbg !550
  %216 = load i32, ptr %14, align 4, !dbg !551
  %217 = add nsw i32 %215, %216, !dbg !552
  %218 = sub nsw i32 %217, 2, !dbg !553
  %219 = icmp sle i32 %214, %218, !dbg !554
  br i1 %219, label %220, label %309, !dbg !555

220:                                              ; preds = %213
  %221 = load i32, ptr %9, align 4, !dbg !556
  store i32 %221, ptr %10, align 4, !dbg !559
  br label %222, !dbg !560

222:                                              ; preds = %301, %220
  %223 = load i32, ptr %10, align 4, !dbg !561
  %224 = load i32, ptr %16, align 4, !dbg !563
  %225 = icmp sle i32 %223, %224, !dbg !564
  br i1 %225, label %226, label %305, !dbg !565

226:                                              ; preds = %222
  %227 = load i32, ptr %10, align 4, !dbg !566
  store i32 %227, ptr %21, align 4, !dbg !568
  %228 = load i32, ptr %21, align 4, !dbg !569
  %229 = load i32, ptr %17, align 4, !dbg !570
  %230 = add nsw i32 %228, %229, !dbg !571
  store i32 %230, ptr %22, align 4, !dbg !572
  %231 = load double, ptr %33, align 8, !dbg !573
  %232 = load ptr, ptr %5, align 8, !dbg !574
  %233 = load i32, ptr %22, align 4, !dbg !575
  %234 = sext i32 %233 to i64, !dbg !574
  %235 = getelementptr inbounds double, ptr %232, i64 %234, !dbg !574
  %236 = load double, ptr %235, align 8, !dbg !574
  %237 = load double, ptr %30, align 8, !dbg !576
  %238 = load ptr, ptr %5, align 8, !dbg !577
  %239 = load i32, ptr %22, align 4, !dbg !578
  %240 = add nsw i32 %239, 1, !dbg !579
  %241 = sext i32 %240 to i64, !dbg !577
  %242 = getelementptr inbounds double, ptr %238, i64 %241, !dbg !577
  %243 = load double, ptr %242, align 8, !dbg !577
  %244 = fmul double %237, %243, !dbg !580
  %245 = fneg double %244, !dbg !581
  %246 = call double @llvm.fmuladd.f64(double %231, double %236, double %245), !dbg !581
  store double %246, ptr %28, align 8, !dbg !582
  %247 = load double, ptr %33, align 8, !dbg !583
  %248 = load ptr, ptr %5, align 8, !dbg !584
  %249 = load i32, ptr %22, align 4, !dbg !585
  %250 = add nsw i32 %249, 1, !dbg !586
  %251 = sext i32 %250 to i64, !dbg !584
  %252 = getelementptr inbounds double, ptr %248, i64 %251, !dbg !584
  %253 = load double, ptr %252, align 8, !dbg !584
  %254 = load double, ptr %30, align 8, !dbg !587
  %255 = load ptr, ptr %5, align 8, !dbg !588
  %256 = load i32, ptr %22, align 4, !dbg !589
  %257 = sext i32 %256 to i64, !dbg !588
  %258 = getelementptr inbounds double, ptr %255, i64 %257, !dbg !588
  %259 = load double, ptr %258, align 8, !dbg !588
  %260 = fmul double %254, %259, !dbg !590
  %261 = call double @llvm.fmuladd.f64(double %247, double %253, double %260), !dbg !591
  store double %261, ptr %27, align 8, !dbg !592
  %262 = load ptr, ptr %5, align 8, !dbg !593
  %263 = load i32, ptr %21, align 4, !dbg !594
  %264 = sext i32 %263 to i64, !dbg !593
  %265 = getelementptr inbounds double, ptr %262, i64 %264, !dbg !593
  %266 = load double, ptr %265, align 8, !dbg !593
  %267 = load double, ptr %28, align 8, !dbg !595
  %268 = fsub double %266, %267, !dbg !596
  %269 = load ptr, ptr %5, align 8, !dbg !597
  %270 = load i32, ptr %22, align 4, !dbg !598
  %271 = sext i32 %270 to i64, !dbg !597
  %272 = getelementptr inbounds double, ptr %269, i64 %271, !dbg !597
  store double %268, ptr %272, align 8, !dbg !599
  %273 = load ptr, ptr %5, align 8, !dbg !600
  %274 = load i32, ptr %21, align 4, !dbg !601
  %275 = add nsw i32 %274, 1, !dbg !602
  %276 = sext i32 %275 to i64, !dbg !600
  %277 = getelementptr inbounds double, ptr %273, i64 %276, !dbg !600
  %278 = load double, ptr %277, align 8, !dbg !600
  %279 = load double, ptr %27, align 8, !dbg !603
  %280 = fsub double %278, %279, !dbg !604
  %281 = load ptr, ptr %5, align 8, !dbg !605
  %282 = load i32, ptr %22, align 4, !dbg !606
  %283 = add nsw i32 %282, 1, !dbg !607
  %284 = sext i32 %283 to i64, !dbg !605
  %285 = getelementptr inbounds double, ptr %281, i64 %284, !dbg !605
  store double %280, ptr %285, align 8, !dbg !608
  %286 = load double, ptr %28, align 8, !dbg !609
  %287 = load ptr, ptr %5, align 8, !dbg !610
  %288 = load i32, ptr %21, align 4, !dbg !611
  %289 = sext i32 %288 to i64, !dbg !610
  %290 = getelementptr inbounds double, ptr %287, i64 %289, !dbg !610
  %291 = load double, ptr %290, align 8, !dbg !612
  %292 = fadd double %291, %286, !dbg !612
  store double %292, ptr %290, align 8, !dbg !612
  %293 = load double, ptr %27, align 8, !dbg !613
  %294 = load ptr, ptr %5, align 8, !dbg !614
  %295 = load i32, ptr %21, align 4, !dbg !615
  %296 = add nsw i32 %295, 1, !dbg !616
  %297 = sext i32 %296 to i64, !dbg !614
  %298 = getelementptr inbounds double, ptr %294, i64 %297, !dbg !614
  %299 = load double, ptr %298, align 8, !dbg !617
  %300 = fadd double %299, %293, !dbg !617
  store double %300, ptr %298, align 8, !dbg !617
  br label %301, !dbg !618

301:                                              ; preds = %226
  %302 = load i32, ptr %18, align 4, !dbg !619
  %303 = load i32, ptr %10, align 4, !dbg !620
  %304 = add nsw i32 %303, %302, !dbg !620
  store i32 %304, ptr %10, align 4, !dbg !620
  br label %222, !dbg !621, !llvm.loop !622

305:                                              ; preds = %222
  br label %306, !dbg !624

306:                                              ; preds = %305
  %307 = load i32, ptr %9, align 4, !dbg !625
  %308 = add nsw i32 %307, 2, !dbg !625
  store i32 %308, ptr %9, align 4, !dbg !625
  br label %213, !dbg !626, !llvm.loop !627

309:                                              ; preds = %213
  %310 = load double, ptr %33, align 8, !dbg !629
  store double %310, ptr %34, align 8, !dbg !630
  %311 = load double, ptr %32, align 8, !dbg !631
  %312 = load double, ptr %30, align 8, !dbg !632
  %313 = load double, ptr %31, align 8, !dbg !633
  %314 = fmul double %312, %313, !dbg !634
  %315 = fneg double %314, !dbg !635
  %316 = call double @llvm.fmuladd.f64(double %310, double %311, double %315), !dbg !635
  %317 = load double, ptr %33, align 8, !dbg !636
  %318 = fadd double %316, %317, !dbg !637
  store double %318, ptr %33, align 8, !dbg !638
  %319 = load double, ptr %30, align 8, !dbg !639
  %320 = load double, ptr %32, align 8, !dbg !640
  %321 = load double, ptr %34, align 8, !dbg !641
  %322 = load double, ptr %31, align 8, !dbg !642
  %323 = fmul double %321, %322, !dbg !643
  %324 = call double @llvm.fmuladd.f64(double %319, double %320, double %323), !dbg !644
  %325 = load double, ptr %30, align 8, !dbg !645
  %326 = fadd double %324, %325, !dbg !646
  store double %326, ptr %30, align 8, !dbg !647
  br label %327, !dbg !648

327:                                              ; preds = %309
  %328 = load i32, ptr %14, align 4, !dbg !649
  %329 = load i32, ptr %11, align 4, !dbg !650
  %330 = add nsw i32 %329, %328, !dbg !650
  store i32 %330, ptr %11, align 4, !dbg !650
  br label %207, !dbg !651, !llvm.loop !652

331:                                              ; preds = %207
  %332 = load i32, ptr %18, align 4, !dbg !654
  store i32 %332, ptr %17, align 4, !dbg !655
  br label %183, !dbg !505, !llvm.loop !656

333:                                              ; preds = %183
  %334 = load i32, ptr %23, align 4, !dbg !658
  %335 = load i32, ptr %24, align 4, !dbg !659
  %336 = mul nsw i32 %335, %334, !dbg !659
  store i32 %336, ptr %24, align 4, !dbg !659
  br label %337, !dbg !660

337:                                              ; preds = %333
  %338 = load i32, ptr %20, align 4, !dbg !661
  %339 = add nsw i32 %338, -1, !dbg !661
  store i32 %339, ptr %20, align 4, !dbg !661
  br label %52, !dbg !662, !llvm.loop !663

340:                                              ; preds = %52
  ret void, !dbg !665
}

; Function Attrs: nounwind
declare double @sin(double noundef) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #5

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { noreturn nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #5 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nounwind allocsize(0) }
attributes #7 = { nounwind }
attributes #8 = { noreturn nounwind }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!35, !36, !37, !38, !39, !40}
!llvm.ident = !{!41}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "nsize", scope: !2, file: !3, line: 231, type: !32, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 227, type: !4, scopeLine: 228, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !31)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/ffbench.c", directory: ".", checksumkind: CSK_MD5, checksum: "b134dcbe5c91f3ce4d9bb175d7d35a56")
!4 = !DISubroutineType(types: !5)
!5 = !{!6}
!6 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !12, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !11}
!9 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !10, size: 64)
!10 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!11 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!12 = !{!13, !19, !24, !29}
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(scope: null, file: !3, line: 242, type: !15, isLocal: true, isDefinition: true)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 224, elements: !17)
!16 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!17 = !{!18}
!18 = !DISubrange(count: 28)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(scope: null, file: !3, line: 305, type: !21, isLocal: true, isDefinition: true)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 384, elements: !22)
!22 = !{!23}
!23 = !DISubrange(count: 48)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !3, line: 311, type: !26, isLocal: true, isDefinition: true)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !16, size: 280, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 35)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(scope: null, file: !3, line: 313, type: !26, isLocal: true, isDefinition: true)
!31 = !{!0}
!32 = !DICompositeType(tag: DW_TAG_array_type, baseType: !6, size: 96, elements: !33)
!33 = !{!34}
!34 = !DISubrange(count: 3)
!35 = !{i32 7, !"Dwarf Version", i32 5}
!36 = !{i32 2, !"Debug Info Version", i32 3}
!37 = !{i32 8, !"PIC Level", i32 2}
!38 = !{i32 7, !"PIE Level", i32 2}
!39 = !{i32 7, !"uwtable", i32 2}
!40 = !{i32 7, !"frame-pointer", i32 2}
!41 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!42 = !DILocalVariable(name: "i", scope: !2, file: !3, line: 229, type: !6)
!43 = !DILocation(line: 229, column: 6, scope: !2)
!44 = !DILocalVariable(name: "j", scope: !2, file: !3, line: 229, type: !6)
!45 = !DILocation(line: 229, column: 9, scope: !2)
!46 = !DILocalVariable(name: "k", scope: !2, file: !3, line: 229, type: !6)
!47 = !DILocation(line: 229, column: 12, scope: !2)
!48 = !DILocalVariable(name: "l", scope: !2, file: !3, line: 229, type: !6)
!49 = !DILocation(line: 229, column: 15, scope: !2)
!50 = !DILocalVariable(name: "m", scope: !2, file: !3, line: 229, type: !6)
!51 = !DILocation(line: 229, column: 18, scope: !2)
!52 = !DILocalVariable(name: "npasses", scope: !2, file: !3, line: 229, type: !6)
!53 = !DILocation(line: 229, column: 21, scope: !2)
!54 = !DILocalVariable(name: "faedge", scope: !2, file: !3, line: 229, type: !6)
!55 = !DILocation(line: 229, column: 39, scope: !2)
!56 = !DILocalVariable(name: "fdata", scope: !2, file: !3, line: 230, type: !9)
!57 = !DILocation(line: 230, column: 9, scope: !2)
!58 = !DILocalVariable(name: "fanum", scope: !2, file: !3, line: 232, type: !59)
!59 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!60 = !DILocation(line: 232, column: 7, scope: !2)
!61 = !DILocalVariable(name: "fasize", scope: !2, file: !3, line: 232, type: !59)
!62 = !DILocation(line: 232, column: 14, scope: !2)
!63 = !DILocalVariable(name: "mapbase", scope: !2, file: !3, line: 233, type: !10)
!64 = !DILocation(line: 233, column: 9, scope: !2)
!65 = !DILocalVariable(name: "mapscale", scope: !2, file: !3, line: 233, type: !10)
!66 = !DILocation(line: 233, column: 18, scope: !2)
!67 = !DILocalVariable(name: "rmin", scope: !2, file: !3, line: 233, type: !10)
!68 = !DILocation(line: 233, column: 28, scope: !2)
!69 = !DILocalVariable(name: "rmax", scope: !2, file: !3, line: 233, type: !10)
!70 = !DILocation(line: 233, column: 34, scope: !2)
!71 = !DILocalVariable(name: "imin", scope: !2, file: !3, line: 233, type: !10)
!72 = !DILocation(line: 233, column: 40, scope: !2)
!73 = !DILocalVariable(name: "imax", scope: !2, file: !3, line: 233, type: !10)
!74 = !DILocation(line: 233, column: 46, scope: !2)
!75 = !DILocation(line: 235, column: 9, scope: !2)
!76 = !DILocation(line: 236, column: 10, scope: !2)
!77 = !DILocation(line: 236, column: 19, scope: !2)
!78 = !DILocation(line: 236, column: 17, scope: !2)
!79 = !DILocation(line: 236, column: 8, scope: !2)
!80 = !DILocation(line: 237, column: 13, scope: !2)
!81 = !DILocation(line: 237, column: 19, scope: !2)
!82 = !DILocation(line: 237, column: 24, scope: !2)
!83 = !DILocation(line: 237, column: 28, scope: !2)
!84 = !DILocation(line: 237, column: 9, scope: !2)
!85 = !DILocation(line: 238, column: 24, scope: !2)
!86 = !DILocation(line: 238, column: 22, scope: !2)
!87 = !DILocation(line: 238, column: 11, scope: !2)
!88 = !DILocation(line: 240, column: 27, scope: !2)
!89 = !DILocation(line: 240, column: 20, scope: !2)
!90 = !DILocation(line: 240, column: 8, scope: !2)
!91 = !DILocation(line: 241, column: 6, scope: !92)
!92 = distinct !DILexicalBlock(scope: !2, file: !3, line: 241, column: 6)
!93 = !DILocation(line: 241, column: 12, scope: !92)
!94 = !DILocation(line: 242, column: 20, scope: !95)
!95 = distinct !DILexicalBlock(scope: !92, file: !3, line: 241, column: 21)
!96 = !DILocation(line: 242, column: 12, scope: !95)
!97 = !DILocation(line: 243, column: 5, scope: !95)
!98 = !DILocation(line: 251, column: 9, scope: !2)
!99 = !DILocation(line: 251, column: 19, scope: !2)
!100 = !DILocation(line: 251, column: 2, scope: !2)
!101 = !DILocation(line: 252, column: 9, scope: !102)
!102 = distinct !DILexicalBlock(scope: !2, file: !3, line: 252, column: 2)
!103 = !DILocation(line: 252, column: 7, scope: !102)
!104 = !DILocation(line: 252, column: 14, scope: !105)
!105 = distinct !DILexicalBlock(scope: !102, file: !3, line: 252, column: 2)
!106 = !DILocation(line: 252, column: 18, scope: !105)
!107 = !DILocation(line: 252, column: 16, scope: !105)
!108 = !DILocation(line: 252, column: 2, scope: !102)
!109 = !DILocation(line: 253, column: 12, scope: !110)
!110 = distinct !DILexicalBlock(scope: !111, file: !3, line: 253, column: 5)
!111 = distinct !DILexicalBlock(scope: !105, file: !3, line: 252, column: 31)
!112 = !DILocation(line: 253, column: 10, scope: !110)
!113 = !DILocation(line: 253, column: 17, scope: !114)
!114 = distinct !DILexicalBlock(scope: !110, file: !3, line: 253, column: 5)
!115 = !DILocation(line: 253, column: 21, scope: !114)
!116 = !DILocation(line: 253, column: 19, scope: !114)
!117 = !DILocation(line: 253, column: 5, scope: !110)
!118 = !DILocation(line: 254, column: 14, scope: !119)
!119 = distinct !DILexicalBlock(scope: !120, file: !3, line: 254, column: 12)
!120 = distinct !DILexicalBlock(scope: !114, file: !3, line: 253, column: 34)
!121 = !DILocation(line: 254, column: 16, scope: !119)
!122 = !DILocation(line: 254, column: 22, scope: !119)
!123 = !DILocation(line: 254, column: 28, scope: !119)
!124 = !DILocation(line: 254, column: 33, scope: !119)
!125 = !DILocation(line: 254, column: 35, scope: !119)
!126 = !DILocation(line: 254, column: 41, scope: !119)
!127 = !DILocation(line: 255, column: 4, scope: !119)
!128 = !DILocation(line: 255, column: 7, scope: !119)
!129 = !DILocation(line: 255, column: 10, scope: !119)
!130 = !DILocation(line: 255, column: 13, scope: !119)
!131 = !DILocation(line: 256, column: 5, scope: !120)
!132 = !DILocation(line: 253, column: 30, scope: !114)
!133 = !DILocation(line: 253, column: 5, scope: !114)
!134 = distinct !{!134, !117, !135, !136}
!135 = !DILocation(line: 256, column: 5, scope: !110)
!136 = !{!"llvm.loop.mustprogress"}
!137 = !DILocation(line: 257, column: 2, scope: !111)
!138 = !DILocation(line: 252, column: 27, scope: !105)
!139 = !DILocation(line: 252, column: 2, scope: !105)
!140 = distinct !{!140, !108, !141, !136}
!141 = !DILocation(line: 257, column: 2, scope: !102)
!142 = !DILocation(line: 259, column: 9, scope: !143)
!143 = distinct !DILexicalBlock(scope: !2, file: !3, line: 259, column: 2)
!144 = !DILocation(line: 259, column: 7, scope: !143)
!145 = !DILocation(line: 259, column: 14, scope: !146)
!146 = distinct !DILexicalBlock(scope: !143, file: !3, line: 259, column: 2)
!147 = !DILocation(line: 259, column: 18, scope: !146)
!148 = !DILocation(line: 259, column: 16, scope: !146)
!149 = !DILocation(line: 259, column: 2, scope: !143)
!150 = !DILocation(line: 262, column: 11, scope: !151)
!151 = distinct !DILexicalBlock(scope: !146, file: !3, line: 259, column: 32)
!152 = !DILocation(line: 262, column: 5, scope: !151)
!153 = !DILocation(line: 265, column: 11, scope: !151)
!154 = !DILocation(line: 265, column: 5, scope: !151)
!155 = !DILocation(line: 266, column: 2, scope: !151)
!156 = !DILocation(line: 259, column: 28, scope: !146)
!157 = !DILocation(line: 259, column: 2, scope: !146)
!158 = distinct !{!158, !149, !159, !136}
!159 = !DILocation(line: 266, column: 2, scope: !143)
!160 = !DILocalVariable(name: "r", scope: !161, file: !3, line: 269, type: !10)
!161 = distinct !DILexicalBlock(scope: !2, file: !3, line: 268, column: 2)
!162 = !DILocation(line: 269, column: 12, scope: !161)
!163 = !DILocalVariable(name: "ij", scope: !161, file: !3, line: 269, type: !10)
!164 = !DILocation(line: 269, column: 15, scope: !161)
!165 = !DILocalVariable(name: "ar", scope: !161, file: !3, line: 269, type: !10)
!166 = !DILocation(line: 269, column: 19, scope: !161)
!167 = !DILocalVariable(name: "ai", scope: !161, file: !3, line: 269, type: !10)
!168 = !DILocation(line: 269, column: 23, scope: !161)
!169 = !DILocation(line: 270, column: 10, scope: !161)
!170 = !DILocation(line: 270, column: 23, scope: !161)
!171 = !DILocation(line: 271, column: 10, scope: !161)
!172 = !DILocation(line: 271, column: 23, scope: !161)
!173 = !DILocation(line: 272, column: 8, scope: !161)
!174 = !DILocation(line: 273, column: 8, scope: !161)
!175 = !DILocation(line: 275, column: 12, scope: !176)
!176 = distinct !DILexicalBlock(scope: !161, file: !3, line: 275, column: 5)
!177 = !DILocation(line: 275, column: 10, scope: !176)
!178 = !DILocation(line: 275, column: 17, scope: !179)
!179 = distinct !DILexicalBlock(scope: !176, file: !3, line: 275, column: 5)
!180 = !DILocation(line: 275, column: 22, scope: !179)
!181 = !DILocation(line: 275, column: 19, scope: !179)
!182 = !DILocation(line: 275, column: 5, scope: !176)
!183 = !DILocation(line: 276, column: 12, scope: !184)
!184 = distinct !DILexicalBlock(scope: !179, file: !3, line: 275, column: 37)
!185 = !DILocation(line: 276, column: 18, scope: !184)
!186 = !DILocation(line: 276, column: 10, scope: !184)
!187 = !DILocation(line: 277, column: 13, scope: !184)
!188 = !DILocation(line: 277, column: 19, scope: !184)
!189 = !DILocation(line: 277, column: 21, scope: !184)
!190 = !DILocation(line: 277, column: 11, scope: !184)
!191 = !DILocation(line: 278, column: 14, scope: !184)
!192 = !DILocation(line: 278, column: 11, scope: !184)
!193 = !DILocation(line: 279, column: 14, scope: !184)
!194 = !DILocation(line: 279, column: 11, scope: !184)
!195 = !DILocation(line: 280, column: 19, scope: !184)
!196 = !DILocation(line: 280, column: 22, scope: !184)
!197 = !DILocation(line: 280, column: 15, scope: !184)
!198 = !DILocation(line: 280, column: 13, scope: !184)
!199 = !DILocation(line: 281, column: 19, scope: !184)
!200 = !DILocation(line: 281, column: 22, scope: !184)
!201 = !DILocation(line: 281, column: 15, scope: !184)
!202 = !DILocation(line: 281, column: 13, scope: !184)
!203 = !DILocation(line: 282, column: 19, scope: !184)
!204 = !DILocation(line: 282, column: 23, scope: !184)
!205 = !DILocation(line: 282, column: 15, scope: !184)
!206 = !DILocation(line: 282, column: 13, scope: !184)
!207 = !DILocation(line: 283, column: 19, scope: !184)
!208 = !DILocation(line: 283, column: 23, scope: !184)
!209 = !DILocation(line: 283, column: 15, scope: !184)
!210 = !DILocation(line: 283, column: 13, scope: !184)
!211 = !DILocation(line: 284, column: 5, scope: !184)
!212 = !DILocation(line: 275, column: 31, scope: !179)
!213 = !DILocation(line: 275, column: 5, scope: !179)
!214 = distinct !{!214, !182, !215, !136}
!215 = !DILocation(line: 284, column: 5, scope: !176)
!216 = !DILocation(line: 291, column: 15, scope: !161)
!217 = !DILocation(line: 291, column: 13, scope: !161)
!218 = !DILocation(line: 292, column: 23, scope: !161)
!219 = !DILocation(line: 292, column: 30, scope: !161)
!220 = !DILocation(line: 292, column: 28, scope: !161)
!221 = !DILocation(line: 292, column: 20, scope: !161)
!222 = !DILocation(line: 292, column: 14, scope: !161)
!223 = !DILocation(line: 297, column: 4, scope: !2)
!224 = !DILocation(line: 298, column: 9, scope: !225)
!225 = distinct !DILexicalBlock(scope: !2, file: !3, line: 298, column: 2)
!226 = !DILocation(line: 298, column: 7, scope: !225)
!227 = !DILocation(line: 298, column: 14, scope: !228)
!228 = distinct !DILexicalBlock(scope: !225, file: !3, line: 298, column: 2)
!229 = !DILocation(line: 298, column: 18, scope: !228)
!230 = !DILocation(line: 298, column: 16, scope: !228)
!231 = !DILocation(line: 298, column: 2, scope: !225)
!232 = !DILocation(line: 299, column: 12, scope: !233)
!233 = distinct !DILexicalBlock(scope: !234, file: !3, line: 299, column: 5)
!234 = distinct !DILexicalBlock(scope: !228, file: !3, line: 298, column: 31)
!235 = !DILocation(line: 299, column: 10, scope: !233)
!236 = !DILocation(line: 299, column: 17, scope: !237)
!237 = distinct !DILexicalBlock(scope: !233, file: !3, line: 299, column: 5)
!238 = !DILocation(line: 299, column: 21, scope: !237)
!239 = !DILocation(line: 299, column: 19, scope: !237)
!240 = !DILocation(line: 299, column: 5, scope: !233)
!241 = !DILocation(line: 300, column: 13, scope: !242)
!242 = distinct !DILexicalBlock(scope: !237, file: !3, line: 299, column: 34)
!243 = !DILocation(line: 300, column: 16, scope: !242)
!244 = !DILocation(line: 300, column: 19, scope: !242)
!245 = !DILocation(line: 300, column: 24, scope: !242)
!246 = !DILocation(line: 300, column: 22, scope: !242)
!247 = !DILocation(line: 300, column: 35, scope: !242)
!248 = !DILocation(line: 300, column: 33, scope: !242)
!249 = !DILocation(line: 300, column: 12, scope: !242)
!250 = !DILocation(line: 300, column: 10, scope: !242)
!251 = !DILocation(line: 301, column: 15, scope: !242)
!252 = !DILocation(line: 301, column: 17, scope: !242)
!253 = !DILocation(line: 301, column: 23, scope: !242)
!254 = !DILocation(line: 301, column: 29, scope: !242)
!255 = !DILocation(line: 301, column: 34, scope: !242)
!256 = !DILocation(line: 301, column: 36, scope: !242)
!257 = !DILocation(line: 301, column: 42, scope: !242)
!258 = !DILocation(line: 301, column: 12, scope: !242)
!259 = !DILocation(line: 301, column: 10, scope: !242)
!260 = !DILocation(line: 302, column: 12, scope: !261)
!261 = distinct !DILexicalBlock(scope: !242, file: !3, line: 302, column: 12)
!262 = !DILocation(line: 302, column: 17, scope: !261)
!263 = !DILocation(line: 302, column: 14, scope: !261)
!264 = !DILocation(line: 303, column: 5, scope: !265)
!265 = distinct !DILexicalBlock(scope: !261, file: !3, line: 302, column: 20)
!266 = !DILocation(line: 304, column: 12, scope: !265)
!267 = !DILocation(line: 306, column: 7, scope: !265)
!268 = !DILocation(line: 306, column: 10, scope: !265)
!269 = !DILocation(line: 306, column: 13, scope: !265)
!270 = !DILocation(line: 306, column: 16, scope: !265)
!271 = !DILocation(line: 304, column: 4, scope: !265)
!272 = !DILocation(line: 307, column: 8, scope: !265)
!273 = !DILocation(line: 308, column: 5, scope: !242)
!274 = !DILocation(line: 299, column: 30, scope: !237)
!275 = !DILocation(line: 299, column: 5, scope: !237)
!276 = distinct !{!276, !240, !277, !136}
!277 = !DILocation(line: 308, column: 5, scope: !233)
!278 = !DILocation(line: 309, column: 2, scope: !234)
!279 = !DILocation(line: 298, column: 27, scope: !228)
!280 = !DILocation(line: 298, column: 2, scope: !228)
!281 = distinct !{!281, !231, !282, !136}
!282 = !DILocation(line: 309, column: 2, scope: !225)
!283 = !DILocation(line: 310, column: 6, scope: !284)
!284 = distinct !DILexicalBlock(scope: !2, file: !3, line: 310, column: 6)
!285 = !DILocation(line: 310, column: 8, scope: !284)
!286 = !DILocation(line: 311, column: 20, scope: !287)
!287 = distinct !DILexicalBlock(scope: !284, file: !3, line: 310, column: 14)
!288 = !DILocation(line: 311, column: 67, scope: !287)
!289 = !DILocation(line: 311, column: 12, scope: !287)
!290 = !DILocation(line: 312, column: 2, scope: !287)
!291 = !DILocation(line: 313, column: 20, scope: !292)
!292 = distinct !DILexicalBlock(scope: !284, file: !3, line: 312, column: 9)
!293 = !DILocation(line: 314, column: 8, scope: !292)
!294 = !DILocation(line: 314, column: 17, scope: !292)
!295 = !DILocation(line: 313, column: 12, scope: !292)
!296 = !DILocation(line: 360, column: 2, scope: !2)
!297 = distinct !DISubprogram(name: "fourn", scope: !3, file: !3, line: 157, type: !298, scopeLine: 160, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !301)
!298 = !DISubroutineType(types: !299)
!299 = !{null, !9, !300, !6, !6}
!300 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !6, size: 64)
!301 = !{}
!302 = !DILocalVariable(name: "data", arg: 1, scope: !297, file: !3, line: 158, type: !9)
!303 = !DILocation(line: 158, column: 9, scope: !297)
!304 = !DILocalVariable(name: "nn", arg: 2, scope: !297, file: !3, line: 159, type: !300)
!305 = !DILocation(line: 159, column: 7, scope: !297)
!306 = !DILocalVariable(name: "ndim", arg: 3, scope: !297, file: !3, line: 159, type: !6)
!307 = !DILocation(line: 159, column: 13, scope: !297)
!308 = !DILocalVariable(name: "isign", arg: 4, scope: !297, file: !3, line: 159, type: !6)
!309 = !DILocation(line: 159, column: 19, scope: !297)
!310 = !DILocalVariable(name: "i1", scope: !297, file: !3, line: 161, type: !6)
!311 = !DILocation(line: 161, column: 15, scope: !297)
!312 = !DILocalVariable(name: "i2", scope: !297, file: !3, line: 161, type: !6)
!313 = !DILocation(line: 161, column: 19, scope: !297)
!314 = !DILocalVariable(name: "i3", scope: !297, file: !3, line: 161, type: !6)
!315 = !DILocation(line: 161, column: 23, scope: !297)
!316 = !DILocalVariable(name: "i2rev", scope: !297, file: !3, line: 162, type: !6)
!317 = !DILocation(line: 162, column: 6, scope: !297)
!318 = !DILocalVariable(name: "i3rev", scope: !297, file: !3, line: 162, type: !6)
!319 = !DILocation(line: 162, column: 13, scope: !297)
!320 = !DILocalVariable(name: "ip1", scope: !297, file: !3, line: 162, type: !6)
!321 = !DILocation(line: 162, column: 20, scope: !297)
!322 = !DILocalVariable(name: "ip2", scope: !297, file: !3, line: 162, type: !6)
!323 = !DILocation(line: 162, column: 25, scope: !297)
!324 = !DILocalVariable(name: "ip3", scope: !297, file: !3, line: 162, type: !6)
!325 = !DILocation(line: 162, column: 30, scope: !297)
!326 = !DILocalVariable(name: "ifp1", scope: !297, file: !3, line: 162, type: !6)
!327 = !DILocation(line: 162, column: 35, scope: !297)
!328 = !DILocalVariable(name: "ifp2", scope: !297, file: !3, line: 162, type: !6)
!329 = !DILocation(line: 162, column: 41, scope: !297)
!330 = !DILocalVariable(name: "ibit", scope: !297, file: !3, line: 163, type: !6)
!331 = !DILocation(line: 163, column: 6, scope: !297)
!332 = !DILocalVariable(name: "idim", scope: !297, file: !3, line: 163, type: !6)
!333 = !DILocation(line: 163, column: 12, scope: !297)
!334 = !DILocalVariable(name: "k1", scope: !297, file: !3, line: 163, type: !6)
!335 = !DILocation(line: 163, column: 18, scope: !297)
!336 = !DILocalVariable(name: "k2", scope: !297, file: !3, line: 163, type: !6)
!337 = !DILocation(line: 163, column: 22, scope: !297)
!338 = !DILocalVariable(name: "n", scope: !297, file: !3, line: 163, type: !6)
!339 = !DILocation(line: 163, column: 26, scope: !297)
!340 = !DILocalVariable(name: "nprev", scope: !297, file: !3, line: 163, type: !6)
!341 = !DILocation(line: 163, column: 29, scope: !297)
!342 = !DILocalVariable(name: "nrem", scope: !297, file: !3, line: 163, type: !6)
!343 = !DILocation(line: 163, column: 36, scope: !297)
!344 = !DILocalVariable(name: "ntot", scope: !297, file: !3, line: 163, type: !6)
!345 = !DILocation(line: 163, column: 42, scope: !297)
!346 = !DILocalVariable(name: "tempi", scope: !297, file: !3, line: 164, type: !10)
!347 = !DILocation(line: 164, column: 8, scope: !297)
!348 = !DILocalVariable(name: "tempr", scope: !297, file: !3, line: 164, type: !10)
!349 = !DILocation(line: 164, column: 15, scope: !297)
!350 = !DILocalVariable(name: "theta", scope: !297, file: !3, line: 165, type: !10)
!351 = !DILocation(line: 165, column: 9, scope: !297)
!352 = !DILocalVariable(name: "wi", scope: !297, file: !3, line: 165, type: !10)
!353 = !DILocation(line: 165, column: 16, scope: !297)
!354 = !DILocalVariable(name: "wpi", scope: !297, file: !3, line: 165, type: !10)
!355 = !DILocation(line: 165, column: 20, scope: !297)
!356 = !DILocalVariable(name: "wpr", scope: !297, file: !3, line: 165, type: !10)
!357 = !DILocation(line: 165, column: 25, scope: !297)
!358 = !DILocalVariable(name: "wr", scope: !297, file: !3, line: 165, type: !10)
!359 = !DILocation(line: 165, column: 30, scope: !297)
!360 = !DILocalVariable(name: "wtemp", scope: !297, file: !3, line: 165, type: !10)
!361 = !DILocation(line: 165, column: 34, scope: !297)
!362 = !DILocation(line: 167, column: 7, scope: !297)
!363 = !DILocation(line: 168, column: 12, scope: !364)
!364 = distinct !DILexicalBlock(scope: !297, file: !3, line: 168, column: 2)
!365 = !DILocation(line: 168, column: 7, scope: !364)
!366 = !DILocation(line: 168, column: 17, scope: !367)
!367 = distinct !DILexicalBlock(scope: !364, file: !3, line: 168, column: 2)
!368 = !DILocation(line: 168, column: 25, scope: !367)
!369 = !DILocation(line: 168, column: 22, scope: !367)
!370 = !DILocation(line: 168, column: 2, scope: !364)
!371 = !DILocation(line: 169, column: 13, scope: !367)
!372 = !DILocation(line: 169, column: 16, scope: !367)
!373 = !DILocation(line: 169, column: 10, scope: !367)
!374 = !DILocation(line: 169, column: 5, scope: !367)
!375 = !DILocation(line: 168, column: 35, scope: !367)
!376 = !DILocation(line: 168, column: 2, scope: !367)
!377 = distinct !{!377, !370, !378, !136}
!378 = !DILocation(line: 169, column: 20, scope: !364)
!379 = !DILocation(line: 170, column: 8, scope: !297)
!380 = !DILocation(line: 171, column: 14, scope: !381)
!381 = distinct !DILexicalBlock(scope: !297, file: !3, line: 171, column: 2)
!382 = !DILocation(line: 171, column: 12, scope: !381)
!383 = !DILocation(line: 171, column: 7, scope: !381)
!384 = !DILocation(line: 171, column: 20, scope: !385)
!385 = distinct !DILexicalBlock(scope: !381, file: !3, line: 171, column: 2)
!386 = !DILocation(line: 171, column: 25, scope: !385)
!387 = !DILocation(line: 171, column: 2, scope: !381)
!388 = !DILocation(line: 172, column: 9, scope: !389)
!389 = distinct !DILexicalBlock(scope: !385, file: !3, line: 171, column: 39)
!390 = !DILocation(line: 172, column: 12, scope: !389)
!391 = !DILocation(line: 172, column: 7, scope: !389)
!392 = !DILocation(line: 173, column: 12, scope: !389)
!393 = !DILocation(line: 173, column: 20, scope: !389)
!394 = !DILocation(line: 173, column: 24, scope: !389)
!395 = !DILocation(line: 173, column: 22, scope: !389)
!396 = !DILocation(line: 173, column: 17, scope: !389)
!397 = !DILocation(line: 173, column: 10, scope: !389)
!398 = !DILocation(line: 174, column: 11, scope: !389)
!399 = !DILocation(line: 174, column: 17, scope: !389)
!400 = !DILocation(line: 174, column: 9, scope: !389)
!401 = !DILocation(line: 175, column: 11, scope: !389)
!402 = !DILocation(line: 175, column: 17, scope: !389)
!403 = !DILocation(line: 175, column: 15, scope: !389)
!404 = !DILocation(line: 175, column: 9, scope: !389)
!405 = !DILocation(line: 176, column: 11, scope: !389)
!406 = !DILocation(line: 176, column: 17, scope: !389)
!407 = !DILocation(line: 176, column: 15, scope: !389)
!408 = !DILocation(line: 176, column: 9, scope: !389)
!409 = !DILocation(line: 177, column: 11, scope: !389)
!410 = !DILocation(line: 178, column: 13, scope: !411)
!411 = distinct !DILexicalBlock(scope: !389, file: !3, line: 178, column: 5)
!412 = !DILocation(line: 178, column: 10, scope: !411)
!413 = !DILocation(line: 178, column: 18, scope: !414)
!414 = distinct !DILexicalBlock(scope: !411, file: !3, line: 178, column: 5)
!415 = !DILocation(line: 178, column: 24, scope: !414)
!416 = !DILocation(line: 178, column: 21, scope: !414)
!417 = !DILocation(line: 178, column: 5, scope: !411)
!418 = !DILocation(line: 179, column: 12, scope: !419)
!419 = distinct !DILexicalBlock(scope: !420, file: !3, line: 179, column: 12)
!420 = distinct !DILexicalBlock(scope: !414, file: !3, line: 178, column: 40)
!421 = !DILocation(line: 179, column: 17, scope: !419)
!422 = !DILocation(line: 179, column: 15, scope: !419)
!423 = !DILocation(line: 180, column: 14, scope: !424)
!424 = distinct !DILexicalBlock(scope: !425, file: !3, line: 180, column: 4)
!425 = distinct !DILexicalBlock(scope: !419, file: !3, line: 179, column: 24)
!426 = !DILocation(line: 180, column: 12, scope: !424)
!427 = !DILocation(line: 180, column: 9, scope: !424)
!428 = !DILocation(line: 180, column: 18, scope: !429)
!429 = distinct !DILexicalBlock(scope: !424, file: !3, line: 180, column: 4)
!430 = !DILocation(line: 180, column: 24, scope: !429)
!431 = !DILocation(line: 180, column: 29, scope: !429)
!432 = !DILocation(line: 180, column: 27, scope: !429)
!433 = !DILocation(line: 180, column: 33, scope: !429)
!434 = !DILocation(line: 180, column: 21, scope: !429)
!435 = !DILocation(line: 180, column: 4, scope: !424)
!436 = !DILocation(line: 181, column: 17, scope: !437)
!437 = distinct !DILexicalBlock(scope: !438, file: !3, line: 181, column: 7)
!438 = distinct !DILexicalBlock(scope: !429, file: !3, line: 180, column: 47)
!439 = !DILocation(line: 181, column: 15, scope: !437)
!440 = !DILocation(line: 181, column: 12, scope: !437)
!441 = !DILocation(line: 181, column: 21, scope: !442)
!442 = distinct !DILexicalBlock(scope: !437, file: !3, line: 181, column: 7)
!443 = !DILocation(line: 181, column: 27, scope: !442)
!444 = !DILocation(line: 181, column: 24, scope: !442)
!445 = !DILocation(line: 181, column: 7, scope: !437)
!446 = !DILocation(line: 182, column: 18, scope: !447)
!447 = distinct !DILexicalBlock(scope: !442, file: !3, line: 181, column: 43)
!448 = !DILocation(line: 182, column: 26, scope: !447)
!449 = !DILocation(line: 182, column: 24, scope: !447)
!450 = !DILocation(line: 182, column: 31, scope: !447)
!451 = !DILocation(line: 182, column: 29, scope: !447)
!452 = !DILocation(line: 182, column: 16, scope: !447)
!453 = !DILocation(line: 183, column: 15, scope: !447)
!454 = !DILocation(line: 183, column: 20, scope: !447)
!455 = !DILocation(line: 183, column: 10, scope: !447)
!456 = !DILocation(line: 183, column: 25, scope: !447)
!457 = !DILocation(line: 183, column: 30, scope: !447)
!458 = !DILocation(line: 184, column: 15, scope: !447)
!459 = !DILocation(line: 184, column: 20, scope: !447)
!460 = !DILocation(line: 184, column: 23, scope: !447)
!461 = !DILocation(line: 184, column: 10, scope: !447)
!462 = !DILocation(line: 184, column: 29, scope: !447)
!463 = !DILocation(line: 184, column: 34, scope: !447)
!464 = !DILocation(line: 184, column: 40, scope: !447)
!465 = !DILocation(line: 185, column: 7, scope: !447)
!466 = !DILocation(line: 181, column: 38, scope: !442)
!467 = !DILocation(line: 181, column: 35, scope: !442)
!468 = !DILocation(line: 181, column: 7, scope: !442)
!469 = distinct !{!469, !445, !470, !136}
!470 = !DILocation(line: 185, column: 7, scope: !437)
!471 = !DILocation(line: 186, column: 4, scope: !438)
!472 = !DILocation(line: 180, column: 41, scope: !429)
!473 = !DILocation(line: 180, column: 4, scope: !429)
!474 = distinct !{!474, !435, !475, !136}
!475 = !DILocation(line: 186, column: 4, scope: !424)
!476 = !DILocation(line: 187, column: 8, scope: !425)
!477 = !DILocation(line: 188, column: 15, scope: !420)
!478 = !DILocation(line: 188, column: 19, scope: !420)
!479 = !DILocation(line: 188, column: 13, scope: !420)
!480 = !DILocation(line: 189, column: 8, scope: !420)
!481 = !DILocation(line: 189, column: 15, scope: !420)
!482 = !DILocation(line: 189, column: 23, scope: !420)
!483 = !DILocation(line: 189, column: 20, scope: !420)
!484 = !DILocation(line: 189, column: 27, scope: !420)
!485 = !DILocation(line: 189, column: 30, scope: !420)
!486 = !DILocation(line: 189, column: 38, scope: !420)
!487 = !DILocation(line: 189, column: 36, scope: !420)
!488 = !DILocation(line: 0, scope: !420)
!489 = !DILocation(line: 190, column: 13, scope: !490)
!490 = distinct !DILexicalBlock(scope: !420, file: !3, line: 189, column: 44)
!491 = !DILocation(line: 190, column: 10, scope: !490)
!492 = !DILocation(line: 191, column: 9, scope: !490)
!493 = distinct !{!493, !480, !494, !136}
!494 = !DILocation(line: 192, column: 8, scope: !420)
!495 = !DILocation(line: 193, column: 17, scope: !420)
!496 = !DILocation(line: 193, column: 14, scope: !420)
!497 = !DILocation(line: 194, column: 5, scope: !420)
!498 = !DILocation(line: 178, column: 35, scope: !414)
!499 = !DILocation(line: 178, column: 32, scope: !414)
!500 = !DILocation(line: 178, column: 5, scope: !414)
!501 = distinct !{!501, !417, !502, !136}
!502 = !DILocation(line: 194, column: 5, scope: !411)
!503 = !DILocation(line: 195, column: 12, scope: !389)
!504 = !DILocation(line: 195, column: 10, scope: !389)
!505 = !DILocation(line: 196, column: 5, scope: !389)
!506 = !DILocation(line: 196, column: 12, scope: !389)
!507 = !DILocation(line: 196, column: 19, scope: !389)
!508 = !DILocation(line: 196, column: 17, scope: !389)
!509 = !DILocation(line: 197, column: 15, scope: !510)
!510 = distinct !DILexicalBlock(scope: !389, file: !3, line: 196, column: 24)
!511 = !DILocation(line: 197, column: 20, scope: !510)
!512 = !DILocation(line: 197, column: 13, scope: !510)
!513 = !DILocation(line: 198, column: 16, scope: !510)
!514 = !DILocation(line: 198, column: 22, scope: !510)
!515 = !DILocation(line: 198, column: 44, scope: !510)
!516 = !DILocation(line: 198, column: 51, scope: !510)
!517 = !DILocation(line: 198, column: 49, scope: !510)
!518 = !DILocation(line: 198, column: 43, scope: !510)
!519 = !DILocation(line: 198, column: 41, scope: !510)
!520 = !DILocation(line: 198, column: 14, scope: !510)
!521 = !DILocation(line: 199, column: 26, scope: !510)
!522 = !DILocation(line: 199, column: 24, scope: !510)
!523 = !DILocation(line: 199, column: 16, scope: !510)
!524 = !DILocation(line: 199, column: 14, scope: !510)
!525 = !DILocation(line: 200, column: 21, scope: !510)
!526 = !DILocation(line: 200, column: 19, scope: !510)
!527 = !DILocation(line: 200, column: 29, scope: !510)
!528 = !DILocation(line: 200, column: 27, scope: !510)
!529 = !DILocation(line: 200, column: 12, scope: !510)
!530 = !DILocation(line: 201, column: 18, scope: !510)
!531 = !DILocation(line: 201, column: 14, scope: !510)
!532 = !DILocation(line: 201, column: 12, scope: !510)
!533 = !DILocation(line: 202, column: 11, scope: !510)
!534 = !DILocation(line: 203, column: 11, scope: !510)
!535 = !DILocation(line: 204, column: 16, scope: !536)
!536 = distinct !DILexicalBlock(scope: !510, file: !3, line: 204, column: 8)
!537 = !DILocation(line: 204, column: 13, scope: !536)
!538 = !DILocation(line: 204, column: 21, scope: !539)
!539 = distinct !DILexicalBlock(scope: !536, file: !3, line: 204, column: 8)
!540 = !DILocation(line: 204, column: 27, scope: !539)
!541 = !DILocation(line: 204, column: 24, scope: !539)
!542 = !DILocation(line: 204, column: 8, scope: !536)
!543 = !DILocation(line: 205, column: 14, scope: !544)
!544 = distinct !DILexicalBlock(scope: !545, file: !3, line: 205, column: 4)
!545 = distinct !DILexicalBlock(scope: !539, file: !3, line: 204, column: 44)
!546 = !DILocation(line: 205, column: 12, scope: !544)
!547 = !DILocation(line: 205, column: 9, scope: !544)
!548 = !DILocation(line: 205, column: 18, scope: !549)
!549 = distinct !DILexicalBlock(scope: !544, file: !3, line: 205, column: 4)
!550 = !DILocation(line: 205, column: 24, scope: !549)
!551 = !DILocation(line: 205, column: 29, scope: !549)
!552 = !DILocation(line: 205, column: 27, scope: !549)
!553 = !DILocation(line: 205, column: 33, scope: !549)
!554 = !DILocation(line: 205, column: 21, scope: !549)
!555 = !DILocation(line: 205, column: 4, scope: !544)
!556 = !DILocation(line: 206, column: 17, scope: !557)
!557 = distinct !DILexicalBlock(scope: !558, file: !3, line: 206, column: 7)
!558 = distinct !DILexicalBlock(scope: !549, file: !3, line: 205, column: 47)
!559 = !DILocation(line: 206, column: 15, scope: !557)
!560 = !DILocation(line: 206, column: 12, scope: !557)
!561 = !DILocation(line: 206, column: 21, scope: !562)
!562 = distinct !DILexicalBlock(scope: !557, file: !3, line: 206, column: 7)
!563 = !DILocation(line: 206, column: 27, scope: !562)
!564 = !DILocation(line: 206, column: 24, scope: !562)
!565 = !DILocation(line: 206, column: 7, scope: !557)
!566 = !DILocation(line: 207, column: 15, scope: !567)
!567 = distinct !DILexicalBlock(scope: !562, file: !3, line: 206, column: 44)
!568 = !DILocation(line: 207, column: 13, scope: !567)
!569 = !DILocation(line: 208, column: 15, scope: !567)
!570 = !DILocation(line: 208, column: 20, scope: !567)
!571 = !DILocation(line: 208, column: 18, scope: !567)
!572 = !DILocation(line: 208, column: 13, scope: !567)
!573 = !DILocation(line: 209, column: 18, scope: !567)
!574 = !DILocation(line: 209, column: 23, scope: !567)
!575 = !DILocation(line: 209, column: 28, scope: !567)
!576 = !DILocation(line: 209, column: 34, scope: !567)
!577 = !DILocation(line: 209, column: 39, scope: !567)
!578 = !DILocation(line: 209, column: 44, scope: !567)
!579 = !DILocation(line: 209, column: 47, scope: !567)
!580 = !DILocation(line: 209, column: 37, scope: !567)
!581 = !DILocation(line: 209, column: 32, scope: !567)
!582 = !DILocation(line: 209, column: 16, scope: !567)
!583 = !DILocation(line: 210, column: 18, scope: !567)
!584 = !DILocation(line: 210, column: 23, scope: !567)
!585 = !DILocation(line: 210, column: 28, scope: !567)
!586 = !DILocation(line: 210, column: 31, scope: !567)
!587 = !DILocation(line: 210, column: 38, scope: !567)
!588 = !DILocation(line: 210, column: 43, scope: !567)
!589 = !DILocation(line: 210, column: 48, scope: !567)
!590 = !DILocation(line: 210, column: 41, scope: !567)
!591 = !DILocation(line: 210, column: 36, scope: !567)
!592 = !DILocation(line: 210, column: 16, scope: !567)
!593 = !DILocation(line: 211, column: 21, scope: !567)
!594 = !DILocation(line: 211, column: 26, scope: !567)
!595 = !DILocation(line: 211, column: 32, scope: !567)
!596 = !DILocation(line: 211, column: 30, scope: !567)
!597 = !DILocation(line: 211, column: 10, scope: !567)
!598 = !DILocation(line: 211, column: 15, scope: !567)
!599 = !DILocation(line: 211, column: 19, scope: !567)
!600 = !DILocation(line: 212, column: 25, scope: !567)
!601 = !DILocation(line: 212, column: 30, scope: !567)
!602 = !DILocation(line: 212, column: 33, scope: !567)
!603 = !DILocation(line: 212, column: 40, scope: !567)
!604 = !DILocation(line: 212, column: 38, scope: !567)
!605 = !DILocation(line: 212, column: 10, scope: !567)
!606 = !DILocation(line: 212, column: 15, scope: !567)
!607 = !DILocation(line: 212, column: 18, scope: !567)
!608 = !DILocation(line: 212, column: 23, scope: !567)
!609 = !DILocation(line: 213, column: 22, scope: !567)
!610 = !DILocation(line: 213, column: 10, scope: !567)
!611 = !DILocation(line: 213, column: 15, scope: !567)
!612 = !DILocation(line: 213, column: 19, scope: !567)
!613 = !DILocation(line: 214, column: 26, scope: !567)
!614 = !DILocation(line: 214, column: 10, scope: !567)
!615 = !DILocation(line: 214, column: 15, scope: !567)
!616 = !DILocation(line: 214, column: 18, scope: !567)
!617 = !DILocation(line: 214, column: 23, scope: !567)
!618 = !DILocation(line: 215, column: 7, scope: !567)
!619 = !DILocation(line: 206, column: 38, scope: !562)
!620 = !DILocation(line: 206, column: 35, scope: !562)
!621 = !DILocation(line: 206, column: 7, scope: !562)
!622 = distinct !{!622, !565, !623, !136}
!623 = !DILocation(line: 215, column: 7, scope: !557)
!624 = !DILocation(line: 216, column: 4, scope: !558)
!625 = !DILocation(line: 205, column: 41, scope: !549)
!626 = !DILocation(line: 205, column: 4, scope: !549)
!627 = distinct !{!627, !555, !628, !136}
!628 = !DILocation(line: 216, column: 4, scope: !544)
!629 = !DILocation(line: 217, column: 18, scope: !545)
!630 = !DILocation(line: 217, column: 16, scope: !545)
!631 = !DILocation(line: 217, column: 24, scope: !545)
!632 = !DILocation(line: 217, column: 30, scope: !545)
!633 = !DILocation(line: 217, column: 35, scope: !545)
!634 = !DILocation(line: 217, column: 33, scope: !545)
!635 = !DILocation(line: 217, column: 28, scope: !545)
!636 = !DILocation(line: 217, column: 41, scope: !545)
!637 = !DILocation(line: 217, column: 39, scope: !545)
!638 = !DILocation(line: 217, column: 7, scope: !545)
!639 = !DILocation(line: 218, column: 9, scope: !545)
!640 = !DILocation(line: 218, column: 14, scope: !545)
!641 = !DILocation(line: 218, column: 20, scope: !545)
!642 = !DILocation(line: 218, column: 28, scope: !545)
!643 = !DILocation(line: 218, column: 26, scope: !545)
!644 = !DILocation(line: 218, column: 18, scope: !545)
!645 = !DILocation(line: 218, column: 34, scope: !545)
!646 = !DILocation(line: 218, column: 32, scope: !545)
!647 = !DILocation(line: 218, column: 7, scope: !545)
!648 = !DILocation(line: 219, column: 8, scope: !545)
!649 = !DILocation(line: 204, column: 39, scope: !539)
!650 = !DILocation(line: 204, column: 36, scope: !539)
!651 = !DILocation(line: 204, column: 8, scope: !539)
!652 = distinct !{!652, !542, !653, !136}
!653 = !DILocation(line: 219, column: 8, scope: !536)
!654 = !DILocation(line: 220, column: 15, scope: !510)
!655 = !DILocation(line: 220, column: 13, scope: !510)
!656 = distinct !{!656, !505, !657, !136}
!657 = !DILocation(line: 221, column: 5, scope: !389)
!658 = !DILocation(line: 222, column: 14, scope: !389)
!659 = !DILocation(line: 222, column: 11, scope: !389)
!660 = !DILocation(line: 223, column: 2, scope: !389)
!661 = !DILocation(line: 171, column: 35, scope: !385)
!662 = !DILocation(line: 171, column: 2, scope: !385)
!663 = distinct !{!663, !387, !664, !136}
!664 = !DILocation(line: 223, column: 2, scope: !381)
!665 = !DILocation(line: 224, column: 1, scope: !297)
