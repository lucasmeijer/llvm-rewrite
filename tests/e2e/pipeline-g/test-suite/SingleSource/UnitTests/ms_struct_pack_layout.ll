; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct_pack_layout.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct_pack_layout.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct_pack_layout.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.one = type { i32, i8, i16, i8 }
%struct.two = type { i32, i8, i32, i8 }
%struct.three = type { i16, i16, i8 }
%struct.four = type { i16, [2 x i8], i8, [3 x i8] }
%struct.five = type { i8, i8, i8 }
%struct.six = type { i8, [3 x i8], i8, i8, [2 x i8] }
%struct.seven = type { i8, i8, i8 }
%struct.eight = type { i16, i8 }
%union.nine = type { i64 }
%struct.ten = type { i64, i8 }

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !13 {
  %1 = alloca i32, align 4
  %2 = alloca [16 x i8], align 16
  %3 = alloca %struct.one, align 4
  %4 = alloca %struct.two, align 4
  %5 = alloca %struct.three, align 2
  %6 = alloca %struct.four, align 4
  %7 = alloca %struct.five, align 1
  %8 = alloca %struct.six, align 4
  %9 = alloca %struct.seven, align 1
  %10 = alloca %struct.eight, align 2
  %11 = alloca %union.nine, align 1
  %12 = alloca %struct.ten, align 8
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca i64, align 8
  %18 = alloca i64, align 8
  %19 = alloca i64, align 8
  %20 = alloca i64, align 8
  %21 = alloca i64, align 8
  %22 = alloca i64, align 8
  %23 = alloca i8, align 1
  %24 = alloca i8, align 1
  %25 = alloca i8, align 1
  %26 = alloca i8, align 1
  %27 = alloca i8, align 1
  %28 = alloca i8, align 1
  %29 = alloca i8, align 1
  %30 = alloca i8, align 1
  %31 = alloca i8, align 1
  %32 = alloca i8, align 1
  %33 = alloca i8, align 1
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #3, !dbg !113
    #dbg_declare(ptr %2, !18, !DIExpression(), !114)
  call void @llvm.lifetime.start.p0(ptr %3) #3, !dbg !115
    #dbg_declare(ptr %3, !23, !DIExpression(), !116)
  call void @llvm.lifetime.start.p0(ptr %4) #3, !dbg !117
    #dbg_declare(ptr %4, !32, !DIExpression(), !118)
  call void @llvm.lifetime.start.p0(ptr %5) #3, !dbg !119
    #dbg_declare(ptr %5, !40, !DIExpression(), !120)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !121
    #dbg_declare(ptr %6, !48, !DIExpression(), !122)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !123
    #dbg_declare(ptr %7, !54, !DIExpression(), !124)
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !125
    #dbg_declare(ptr %8, !60, !DIExpression(), !126)
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !127
    #dbg_declare(ptr %9, !66, !DIExpression(), !128)
  call void @llvm.lifetime.start.p0(ptr %10) #3, !dbg !129
    #dbg_declare(ptr %10, !72, !DIExpression(), !130)
  call void @llvm.lifetime.start.p0(ptr %11) #3, !dbg !131
    #dbg_declare(ptr %11, !77, !DIExpression(), !132)
  call void @llvm.lifetime.start.p0(ptr %12) #3, !dbg !133
    #dbg_declare(ptr %12, !83, !DIExpression(), !134)
  call void @llvm.lifetime.start.p0(ptr %13) #3, !dbg !135
    #dbg_declare(ptr %13, !89, !DIExpression(), !136)
  store i64 12, ptr %13, align 8, !dbg !137, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %14) #3, !dbg !140
    #dbg_declare(ptr %14, !93, !DIExpression(), !141)
  store i64 16, ptr %14, align 8, !dbg !142, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %15) #3, !dbg !143
    #dbg_declare(ptr %15, !94, !DIExpression(), !144)
  store i64 6, ptr %15, align 8, !dbg !145, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %16) #3, !dbg !146
    #dbg_declare(ptr %16, !95, !DIExpression(), !147)
  store i64 8, ptr %16, align 8, !dbg !148, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %17) #3, !dbg !149
    #dbg_declare(ptr %17, !96, !DIExpression(), !150)
  store i64 3, ptr %17, align 8, !dbg !151, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %18) #3, !dbg !152
    #dbg_declare(ptr %18, !97, !DIExpression(), !153)
  store i64 8, ptr %18, align 8, !dbg !154, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %19) #3, !dbg !155
    #dbg_declare(ptr %19, !98, !DIExpression(), !156)
  store i64 3, ptr %19, align 8, !dbg !157, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %20) #3, !dbg !158
    #dbg_declare(ptr %20, !99, !DIExpression(), !159)
  store i64 4, ptr %20, align 8, !dbg !160, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %21) #3, !dbg !161
    #dbg_declare(ptr %21, !100, !DIExpression(), !162)
  store i64 8, ptr %21, align 8, !dbg !163, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %22) #3, !dbg !164
    #dbg_declare(ptr %22, !101, !DIExpression(), !165)
  store i64 16, ptr %22, align 8, !dbg !166, !tbaa !138
  call void @llvm.lifetime.start.p0(ptr %23) #3, !dbg !167
    #dbg_declare(ptr %23, !102, !DIExpression(), !168)
  store i8 8, ptr %23, align 1, !dbg !169, !tbaa !170
  call void @llvm.lifetime.start.p0(ptr %24) #3, !dbg !171
    #dbg_declare(ptr %24, !103, !DIExpression(), !172)
  store i8 12, ptr %24, align 1, !dbg !173, !tbaa !170
  call void @llvm.lifetime.start.p0(ptr %25) #3, !dbg !174
    #dbg_declare(ptr %25, !104, !DIExpression(), !175)
  store i8 4, ptr %25, align 1, !dbg !176, !tbaa !170
  call void @llvm.lifetime.start.p0(ptr %26) #3, !dbg !177
    #dbg_declare(ptr %26, !105, !DIExpression(), !178)
  store i8 4, ptr %26, align 1, !dbg !179, !tbaa !170
  call void @llvm.lifetime.start.p0(ptr %27) #3, !dbg !180
    #dbg_declare(ptr %27, !106, !DIExpression(), !181)
  store i8 2, ptr %27, align 1, !dbg !182, !tbaa !170
  call void @llvm.lifetime.start.p0(ptr %28) #3, !dbg !183
    #dbg_declare(ptr %28, !107, !DIExpression(), !184)
  store i8 5, ptr %28, align 1, !dbg !185, !tbaa !170
  call void @llvm.lifetime.start.p0(ptr %29) #3, !dbg !186
    #dbg_declare(ptr %29, !108, !DIExpression(), !187)
  store i8 2, ptr %29, align 1, !dbg !188, !tbaa !170
  call void @llvm.lifetime.start.p0(ptr %30) #3, !dbg !189
    #dbg_declare(ptr %30, !109, !DIExpression(), !190)
  store i8 2, ptr %30, align 1, !dbg !191, !tbaa !170
  call void @llvm.lifetime.start.p0(ptr %31) #3, !dbg !192
    #dbg_declare(ptr %31, !110, !DIExpression(), !193)
  store i8 0, ptr %31, align 1, !dbg !194, !tbaa !170
  call void @llvm.lifetime.start.p0(ptr %32) #3, !dbg !195
    #dbg_declare(ptr %32, !111, !DIExpression(), !196)
  store i8 8, ptr %32, align 1, !dbg !197, !tbaa !170
  call void @llvm.lifetime.start.p0(ptr %33) #3, !dbg !198
    #dbg_declare(ptr %33, !112, !DIExpression(), !199)
  store i8 0, ptr %33, align 1, !dbg !200, !tbaa !170
  br label %34, !dbg !202

34:                                               ; preds = %43, %0
  %35 = load i8, ptr %33, align 1, !dbg !203, !tbaa !170
  %36 = zext i8 %35 to i32, !dbg !203
  %37 = icmp slt i32 %36, 16, !dbg !205
  br i1 %37, label %38, label %46, !dbg !206

38:                                               ; preds = %34
  %39 = load i8, ptr %33, align 1, !dbg !207, !tbaa !170
  %40 = load i8, ptr %33, align 1, !dbg !208, !tbaa !170
  %41 = zext i8 %40 to i64, !dbg !209
  %42 = getelementptr inbounds nuw [16 x i8], ptr %2, i64 0, i64 %41, !dbg !209
  store i8 %39, ptr %42, align 1, !dbg !210, !tbaa !170
  br label %43, !dbg !211

43:                                               ; preds = %38
  %44 = load i8, ptr %33, align 1, !dbg !212, !tbaa !170
  %45 = add i8 %44, 1, !dbg !213
  store i8 %45, ptr %33, align 1, !dbg !214, !tbaa !170
  br label %34, !dbg !215, !llvm.loop !216

46:                                               ; preds = %34
  %47 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !220
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %3, ptr align 16 %47, i64 12, i1 false), !dbg !222
  %48 = getelementptr inbounds nuw %struct.one, ptr %3, i32 0, i32 3, !dbg !223
  %49 = load i8, ptr %48, align 4, !dbg !223, !tbaa !225
  %50 = sext i8 %49 to i32, !dbg !223
  %51 = load i8, ptr %23, align 1, !dbg !223, !tbaa !170
  %52 = zext i8 %51 to i32, !dbg !223
  %53 = icmp ne i32 %50, %52, !dbg !228
  br i1 %53, label %54, label %55, !dbg !229

54:                                               ; preds = %46
  call void @abort() #4, !dbg !223
  unreachable, !dbg !223

55:                                               ; preds = %46
  %56 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !230
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %4, ptr align 16 %56, i64 16, i1 false), !dbg !232
  %57 = getelementptr inbounds nuw %struct.two, ptr %4, i32 0, i32 3, !dbg !233
  %58 = load i8, ptr %57, align 4, !dbg !233, !tbaa !235
  %59 = sext i8 %58 to i32, !dbg !233
  %60 = load i8, ptr %24, align 1, !dbg !233, !tbaa !170
  %61 = zext i8 %60 to i32, !dbg !233
  %62 = icmp ne i32 %59, %61, !dbg !237
  br i1 %62, label %63, label %64, !dbg !238

63:                                               ; preds = %55
  call void @abort() #4, !dbg !233
  unreachable, !dbg !233

64:                                               ; preds = %55
  %65 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !239
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %5, ptr align 16 %65, i64 6, i1 false), !dbg !241
  %66 = getelementptr inbounds nuw %struct.three, ptr %5, i32 0, i32 2, !dbg !242
  %67 = load i8, ptr %66, align 2, !dbg !242
  %68 = and i8 %67, 127, !dbg !242
  %69 = zext i8 %68 to i32, !dbg !242
  %70 = load i8, ptr %25, align 1, !dbg !242, !tbaa !170
  %71 = zext i8 %70 to i32, !dbg !242
  %72 = icmp ne i32 %69, %71, !dbg !244
  br i1 %72, label %73, label %74, !dbg !245

73:                                               ; preds = %64
  call void @abort() #4, !dbg !242
  unreachable, !dbg !242

74:                                               ; preds = %64
  %75 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !246
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %6, ptr align 16 %75, i64 8, i1 false), !dbg !248
  %76 = getelementptr inbounds nuw %struct.four, ptr %6, i32 0, i32 2, !dbg !249
  %77 = load i8, ptr %76, align 4, !dbg !249
  %78 = and i8 %77, 127, !dbg !249
  %79 = zext i8 %78 to i32, !dbg !249
  %80 = load i8, ptr %26, align 1, !dbg !249, !tbaa !170
  %81 = zext i8 %80 to i32, !dbg !249
  %82 = icmp ne i32 %79, %81, !dbg !251
  br i1 %82, label %83, label %84, !dbg !252

83:                                               ; preds = %74
  call void @abort() #4, !dbg !249
  unreachable, !dbg !249

84:                                               ; preds = %74
  %85 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !253
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %7, ptr align 16 %85, i64 3, i1 false), !dbg !255
  %86 = getelementptr inbounds nuw %struct.five, ptr %7, i32 0, i32 2, !dbg !256
  %87 = load i8, ptr %86, align 1, !dbg !256, !tbaa !258
  %88 = sext i8 %87 to i32, !dbg !256
  %89 = load i8, ptr %27, align 1, !dbg !256, !tbaa !170
  %90 = sext i8 %89 to i32, !dbg !256
  %91 = icmp ne i32 %88, %90, !dbg !260
  br i1 %91, label %92, label %93, !dbg !261

92:                                               ; preds = %84
  call void @abort() #4, !dbg !256
  unreachable, !dbg !256

93:                                               ; preds = %84
  %94 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !262
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %8, ptr align 16 %94, i64 8, i1 false), !dbg !264
  %95 = getelementptr inbounds nuw %struct.six, ptr %8, i32 0, i32 3, !dbg !265
  %96 = load i8, ptr %95, align 1, !dbg !265, !tbaa !267
  %97 = sext i8 %96 to i32, !dbg !265
  %98 = load i8, ptr %28, align 1, !dbg !265, !tbaa !170
  %99 = sext i8 %98 to i32, !dbg !265
  %100 = icmp ne i32 %97, %99, !dbg !269
  br i1 %100, label %101, label %102, !dbg !270

101:                                              ; preds = %93
  call void @abort() #4, !dbg !265
  unreachable, !dbg !265

102:                                              ; preds = %93
  %103 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !271
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %9, ptr align 16 %103, i64 3, i1 false), !dbg !273
  %104 = getelementptr inbounds nuw %struct.seven, ptr %9, i32 0, i32 2, !dbg !274
  %105 = load i8, ptr %104, align 1, !dbg !274, !tbaa !276
  %106 = sext i8 %105 to i32, !dbg !274
  %107 = load i8, ptr %29, align 1, !dbg !274, !tbaa !170
  %108 = sext i8 %107 to i32, !dbg !274
  %109 = icmp ne i32 %106, %108, !dbg !278
  br i1 %109, label %110, label %111, !dbg !279

110:                                              ; preds = %102
  call void @abort() #4, !dbg !274
  unreachable, !dbg !274

111:                                              ; preds = %102
  %112 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !280
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %10, ptr align 16 %112, i64 4, i1 false), !dbg !282
  %113 = getelementptr inbounds nuw %struct.eight, ptr %10, i32 0, i32 1, !dbg !283
  %114 = load i8, ptr %113, align 2, !dbg !283, !tbaa !285
  %115 = sext i8 %114 to i32, !dbg !283
  %116 = load i8, ptr %30, align 1, !dbg !283, !tbaa !170
  %117 = sext i8 %116 to i32, !dbg !283
  %118 = icmp ne i32 %115, %117, !dbg !287
  br i1 %118, label %119, label %120, !dbg !288

119:                                              ; preds = %111
  call void @abort() #4, !dbg !283
  unreachable, !dbg !283

120:                                              ; preds = %111
  %121 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !289
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %11, ptr align 16 %121, i64 8, i1 false), !dbg !291
  %122 = load i8, ptr %11, align 1, !dbg !292, !tbaa !170
  %123 = sext i8 %122 to i32, !dbg !292
  %124 = load i8, ptr %31, align 1, !dbg !292, !tbaa !170
  %125 = sext i8 %124 to i32, !dbg !292
  %126 = icmp ne i32 %123, %125, !dbg !294
  br i1 %126, label %127, label %128, !dbg !295

127:                                              ; preds = %120
  call void @abort() #4, !dbg !292
  unreachable, !dbg !292

128:                                              ; preds = %120
  %129 = getelementptr inbounds [16 x i8], ptr %2, i64 0, i64 0, !dbg !296
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %12, ptr align 16 %129, i64 16, i1 false), !dbg !298
  %130 = getelementptr inbounds nuw %struct.ten, ptr %12, i32 0, i32 1, !dbg !299
  %131 = load i8, ptr %130, align 8, !dbg !299, !tbaa !301
  %132 = sext i8 %131 to i32, !dbg !299
  %133 = load i8, ptr %32, align 1, !dbg !299, !tbaa !170
  %134 = sext i8 %133 to i32, !dbg !299
  %135 = icmp ne i32 %132, %134, !dbg !304
  br i1 %135, label %136, label %137, !dbg !305

136:                                              ; preds = %128
  call void @abort() #4, !dbg !299
  unreachable, !dbg !299

137:                                              ; preds = %128
  %138 = load i64, ptr %13, align 8, !dbg !306, !tbaa !138
  %139 = icmp ne i64 12, %138, !dbg !309
  br i1 %139, label %140, label %141, !dbg !310

140:                                              ; preds = %137
  call void @abort() #4, !dbg !306
  unreachable, !dbg !306

141:                                              ; preds = %137
  %142 = load i64, ptr %14, align 8, !dbg !311, !tbaa !138
  %143 = icmp ne i64 16, %142, !dbg !314
  br i1 %143, label %144, label %145, !dbg !315

144:                                              ; preds = %141
  call void @abort() #4, !dbg !311
  unreachable, !dbg !311

145:                                              ; preds = %141
  %146 = load i64, ptr %15, align 8, !dbg !316, !tbaa !138
  %147 = icmp ne i64 6, %146, !dbg !319
  br i1 %147, label %148, label %149, !dbg !320

148:                                              ; preds = %145
  call void @abort() #4, !dbg !316
  unreachable, !dbg !316

149:                                              ; preds = %145
  %150 = load i64, ptr %16, align 8, !dbg !321, !tbaa !138
  %151 = icmp ne i64 8, %150, !dbg !324
  br i1 %151, label %152, label %153, !dbg !325

152:                                              ; preds = %149
  call void @abort() #4, !dbg !321
  unreachable, !dbg !321

153:                                              ; preds = %149
  %154 = load i64, ptr %17, align 8, !dbg !326, !tbaa !138
  %155 = icmp ne i64 3, %154, !dbg !329
  br i1 %155, label %156, label %157, !dbg !330

156:                                              ; preds = %153
  call void @abort() #4, !dbg !326
  unreachable, !dbg !326

157:                                              ; preds = %153
  %158 = load i64, ptr %18, align 8, !dbg !331, !tbaa !138
  %159 = icmp ne i64 8, %158, !dbg !334
  br i1 %159, label %160, label %161, !dbg !335

160:                                              ; preds = %157
  call void @abort() #4, !dbg !331
  unreachable, !dbg !331

161:                                              ; preds = %157
  %162 = load i64, ptr %19, align 8, !dbg !336, !tbaa !138
  %163 = icmp ne i64 3, %162, !dbg !339
  br i1 %163, label %164, label %165, !dbg !340

164:                                              ; preds = %161
  call void @abort() #4, !dbg !336
  unreachable, !dbg !336

165:                                              ; preds = %161
  %166 = load i64, ptr %20, align 8, !dbg !341, !tbaa !138
  %167 = icmp ne i64 4, %166, !dbg !344
  br i1 %167, label %168, label %169, !dbg !345

168:                                              ; preds = %165
  call void @abort() #4, !dbg !341
  unreachable, !dbg !341

169:                                              ; preds = %165
  %170 = load i64, ptr %21, align 8, !dbg !346, !tbaa !138
  %171 = icmp ne i64 8, %170, !dbg !349
  br i1 %171, label %172, label %173, !dbg !350

172:                                              ; preds = %169
  call void @abort() #4, !dbg !346
  unreachable, !dbg !346

173:                                              ; preds = %169
  %174 = load i64, ptr %22, align 8, !dbg !351, !tbaa !138
  %175 = icmp ne i64 16, %174, !dbg !354
  br i1 %175, label %176, label %177, !dbg !355

176:                                              ; preds = %173
  call void @abort() #4, !dbg !351
  unreachable, !dbg !351

177:                                              ; preds = %173
  call void @llvm.lifetime.end.p0(ptr %33) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %32) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %31) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %30) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %29) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %28) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %27) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %26) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %25) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %24) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %23) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %22) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %21) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %20) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %19) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %18) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %17) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %16) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %15) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %14) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %13) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %12) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %11) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %10) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %5) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %4) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %3) #3, !dbg !356
  call void @llvm.lifetime.end.p0(ptr %2) #3, !dbg !356
  ret i32 0, !dbg !357
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: noreturn nounwind
declare void @abort() #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { noreturn nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }
attributes #4 = { noreturn nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/ms_struct_pack_layout.c", directory: ".", checksumkind: CSK_MD5, checksum: "81662abc2eaafc431f1e279499920686")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!8 = !{!9, !10, i64 0}
!9 = !{!"__libc_errno", !10, i64 0}
!10 = !{!"int", !11, i64 0}
!11 = !{!"omnipotent char", !12, i64 0}
!12 = !{!"Simple C/C++ TBAA"}
!13 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 129, type: !14, scopeLine: 129, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !17, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{!16}
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !{!18, !23, !32, !40, !48, !54, !60, !66, !72, !77, !83, !89, !93, !94, !95, !96, !97, !98, !99, !100, !101, !102, !103, !104, !105, !106, !107, !108, !109, !110, !111, !112}
!18 = !DILocalVariable(name: "filler", scope: !13, file: !1, line: 131, type: !19)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !20, size: 128, elements: !21)
!20 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!21 = !{!22}
!22 = !DISubrange(count: 16)
!23 = !DILocalVariable(name: "test_one", scope: !13, file: !1, line: 132, type: !24)
!24 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "one", file: !1, line: 10, size: 96, align: 32, elements: !25)
!25 = !{!26, !27, !28, !30}
!26 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !24, file: !1, line: 11, baseType: !16, size: 32)
!27 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !24, file: !1, line: 12, baseType: !20, size: 8, offset: 32)
!28 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !24, file: !1, line: 13, baseType: !29, size: 7, offset: 48, flags: DIFlagBitField, extraData: i64 48)
!29 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!30 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !24, file: !1, line: 14, baseType: !31, size: 8, offset: 64)
!31 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!32 = !DILocalVariable(name: "test_two", scope: !13, file: !1, line: 133, type: !33)
!33 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "two", file: !1, line: 17, size: 128, align: 32, elements: !34)
!34 = !{!35, !36, !37, !39}
!35 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !33, file: !1, line: 18, baseType: !16, size: 32)
!36 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !33, file: !1, line: 19, baseType: !20, size: 8, offset: 32)
!37 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !33, file: !1, line: 20, baseType: !38, size: 7, offset: 64, flags: DIFlagBitField, extraData: i64 64)
!38 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!39 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !33, file: !1, line: 21, baseType: !31, size: 8, offset: 96)
!40 = !DILocalVariable(name: "test_three", scope: !13, file: !1, line: 134, type: !41)
!41 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "three", file: !1, line: 24, size: 48, align: 16, elements: !42)
!42 = !{!43, !45, !46, !47}
!43 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !41, file: !1, line: 25, baseType: !44, size: 16)
!44 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !41, file: !1, line: 26, baseType: !29, size: 3, offset: 16, flags: DIFlagBitField, extraData: i64 16)
!46 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !41, file: !1, line: 27, baseType: !29, size: 9, offset: 19, flags: DIFlagBitField, extraData: i64 16)
!47 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !41, file: !1, line: 28, baseType: !20, size: 7, offset: 32, flags: DIFlagBitField, extraData: i64 32)
!48 = !DILocalVariable(name: "test_four", scope: !13, file: !1, line: 135, type: !49)
!49 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "four", file: !1, line: 34, size: 64, align: 32, elements: !50)
!50 = !{!51, !52, !53}
!51 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !49, file: !1, line: 35, baseType: !29, size: 3, flags: DIFlagBitField, extraData: i64 0)
!52 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !49, file: !1, line: 36, baseType: !29, size: 9, offset: 3, flags: DIFlagBitField, extraData: i64 0)
!53 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !49, file: !1, line: 38, baseType: !20, size: 7, offset: 32, flags: DIFlagBitField, extraData: i64 32)
!54 = !DILocalVariable(name: "test_five", scope: !13, file: !1, line: 136, type: !55)
!55 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "five", file: !1, line: 41, size: 24, align: 8, elements: !56)
!56 = !{!57, !58, !59}
!57 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !55, file: !1, line: 42, baseType: !31, size: 8)
!58 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !55, file: !1, line: 44, baseType: !31, size: 8, offset: 8)
!59 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !55, file: !1, line: 45, baseType: !31, size: 8, offset: 16)
!60 = !DILocalVariable(name: "test_six", scope: !13, file: !1, line: 137, type: !61)
!61 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "six", file: !1, line: 48, size: 64, align: 32, elements: !62)
!62 = !{!63, !64, !65}
!63 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !61, file: !1, line: 49, baseType: !31, size: 8, flags: DIFlagBitField, extraData: i64 0)
!64 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !61, file: !1, line: 52, baseType: !31, size: 8, offset: 32)
!65 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !61, file: !1, line: 53, baseType: !31, size: 8, offset: 40)
!66 = !DILocalVariable(name: "test_seven", scope: !13, file: !1, line: 138, type: !67)
!67 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "seven", file: !1, line: 56, size: 24, align: 8, elements: !68)
!68 = !{!69, !70, !71}
!69 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !67, file: !1, line: 57, baseType: !31, size: 8, flags: DIFlagBitField, extraData: i64 0)
!70 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !67, file: !1, line: 60, baseType: !31, size: 8, offset: 8)
!71 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !67, file: !1, line: 61, baseType: !31, size: 8, offset: 16)
!72 = !DILocalVariable(name: "test_eight", scope: !13, file: !1, line: 139, type: !73)
!73 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "eight", file: !1, line: 64, size: 32, align: 16, elements: !74)
!74 = !{!75, !76}
!75 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !73, file: !1, line: 65, baseType: !44, size: 3, flags: DIFlagBitField, extraData: i64 0)
!76 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !73, file: !1, line: 66, baseType: !31, size: 8, offset: 16)
!77 = !DILocalVariable(name: "test_nine", scope: !13, file: !1, line: 140, type: !78)
!78 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "nine", file: !1, line: 71, size: 64, align: 8, elements: !79)
!79 = !{!80, !82}
!80 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !78, file: !1, line: 72, baseType: !81, size: 3, flags: DIFlagBitField, extraData: i64 0)
!81 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!82 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !78, file: !1, line: 73, baseType: !31, size: 8)
!83 = !DILocalVariable(name: "test_ten", scope: !13, file: !1, line: 141, type: !84)
!84 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "ten", file: !1, line: 76, size: 128, align: 64, elements: !85)
!85 = !{!86, !87, !88}
!86 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !84, file: !1, line: 77, baseType: !81, size: 3, flags: DIFlagBitField, extraData: i64 0)
!87 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !84, file: !1, line: 78, baseType: !81, size: 3, offset: 3, flags: DIFlagBitField, extraData: i64 0)
!88 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !84, file: !1, line: 79, baseType: !31, size: 8, offset: 64)
!89 = !DILocalVariable(name: "exp_sizeof_one", scope: !13, file: !1, line: 143, type: !90)
!90 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !91, line: 18, baseType: !92)
!91 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!92 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!93 = !DILocalVariable(name: "exp_sizeof_two", scope: !13, file: !1, line: 144, type: !90)
!94 = !DILocalVariable(name: "exp_sizeof_three", scope: !13, file: !1, line: 145, type: !90)
!95 = !DILocalVariable(name: "exp_sizeof_four", scope: !13, file: !1, line: 146, type: !90)
!96 = !DILocalVariable(name: "exp_sizeof_five", scope: !13, file: !1, line: 147, type: !90)
!97 = !DILocalVariable(name: "exp_sizeof_six", scope: !13, file: !1, line: 148, type: !90)
!98 = !DILocalVariable(name: "exp_sizeof_seven", scope: !13, file: !1, line: 149, type: !90)
!99 = !DILocalVariable(name: "exp_sizeof_eight", scope: !13, file: !1, line: 150, type: !90)
!100 = !DILocalVariable(name: "exp_sizeof_nine", scope: !13, file: !1, line: 151, type: !90)
!101 = !DILocalVariable(name: "exp_sizeof_ten", scope: !13, file: !1, line: 152, type: !90)
!102 = !DILocalVariable(name: "exp_one_c", scope: !13, file: !1, line: 154, type: !20)
!103 = !DILocalVariable(name: "exp_two_c", scope: !13, file: !1, line: 155, type: !20)
!104 = !DILocalVariable(name: "exp_three_c", scope: !13, file: !1, line: 156, type: !20)
!105 = !DILocalVariable(name: "exp_four_c", scope: !13, file: !1, line: 157, type: !20)
!106 = !DILocalVariable(name: "exp_five_c", scope: !13, file: !1, line: 158, type: !31)
!107 = !DILocalVariable(name: "exp_six_c", scope: !13, file: !1, line: 159, type: !31)
!108 = !DILocalVariable(name: "exp_seven_c", scope: !13, file: !1, line: 160, type: !31)
!109 = !DILocalVariable(name: "exp_eight_c", scope: !13, file: !1, line: 161, type: !31)
!110 = !DILocalVariable(name: "exp_nine_c", scope: !13, file: !1, line: 162, type: !31)
!111 = !DILocalVariable(name: "exp_ten_c", scope: !13, file: !1, line: 163, type: !31)
!112 = !DILocalVariable(name: "i", scope: !13, file: !1, line: 165, type: !20)
!113 = !DILocation(line: 131, column: 3, scope: !13)
!114 = !DILocation(line: 131, column: 17, scope: !13)
!115 = !DILocation(line: 132, column: 3, scope: !13)
!116 = !DILocation(line: 132, column: 14, scope: !13)
!117 = !DILocation(line: 133, column: 3, scope: !13)
!118 = !DILocation(line: 133, column: 14, scope: !13)
!119 = !DILocation(line: 134, column: 3, scope: !13)
!120 = !DILocation(line: 134, column: 16, scope: !13)
!121 = !DILocation(line: 135, column: 3, scope: !13)
!122 = !DILocation(line: 135, column: 15, scope: !13)
!123 = !DILocation(line: 136, column: 3, scope: !13)
!124 = !DILocation(line: 136, column: 15, scope: !13)
!125 = !DILocation(line: 137, column: 3, scope: !13)
!126 = !DILocation(line: 137, column: 14, scope: !13)
!127 = !DILocation(line: 138, column: 3, scope: !13)
!128 = !DILocation(line: 138, column: 16, scope: !13)
!129 = !DILocation(line: 139, column: 3, scope: !13)
!130 = !DILocation(line: 139, column: 16, scope: !13)
!131 = !DILocation(line: 140, column: 3, scope: !13)
!132 = !DILocation(line: 140, column: 14, scope: !13)
!133 = !DILocation(line: 141, column: 3, scope: !13)
!134 = !DILocation(line: 141, column: 14, scope: !13)
!135 = !DILocation(line: 143, column: 3, scope: !13)
!136 = !DILocation(line: 143, column: 10, scope: !13)
!137 = !DILocation(line: 143, column: 10, scope: !13, atomGroup: 1, atomRank: 1)
!138 = !{!139, !139, i64 0}
!139 = !{!"long", !11, i64 0}
!140 = !DILocation(line: 144, column: 3, scope: !13)
!141 = !DILocation(line: 144, column: 10, scope: !13)
!142 = !DILocation(line: 144, column: 10, scope: !13, atomGroup: 2, atomRank: 1)
!143 = !DILocation(line: 145, column: 3, scope: !13)
!144 = !DILocation(line: 145, column: 10, scope: !13)
!145 = !DILocation(line: 145, column: 10, scope: !13, atomGroup: 3, atomRank: 1)
!146 = !DILocation(line: 146, column: 3, scope: !13)
!147 = !DILocation(line: 146, column: 10, scope: !13)
!148 = !DILocation(line: 146, column: 10, scope: !13, atomGroup: 4, atomRank: 1)
!149 = !DILocation(line: 147, column: 3, scope: !13)
!150 = !DILocation(line: 147, column: 10, scope: !13)
!151 = !DILocation(line: 147, column: 10, scope: !13, atomGroup: 5, atomRank: 1)
!152 = !DILocation(line: 148, column: 3, scope: !13)
!153 = !DILocation(line: 148, column: 10, scope: !13)
!154 = !DILocation(line: 148, column: 10, scope: !13, atomGroup: 6, atomRank: 1)
!155 = !DILocation(line: 149, column: 3, scope: !13)
!156 = !DILocation(line: 149, column: 10, scope: !13)
!157 = !DILocation(line: 149, column: 10, scope: !13, atomGroup: 7, atomRank: 1)
!158 = !DILocation(line: 150, column: 3, scope: !13)
!159 = !DILocation(line: 150, column: 10, scope: !13)
!160 = !DILocation(line: 150, column: 10, scope: !13, atomGroup: 8, atomRank: 1)
!161 = !DILocation(line: 151, column: 3, scope: !13)
!162 = !DILocation(line: 151, column: 10, scope: !13)
!163 = !DILocation(line: 151, column: 10, scope: !13, atomGroup: 9, atomRank: 1)
!164 = !DILocation(line: 152, column: 3, scope: !13)
!165 = !DILocation(line: 152, column: 10, scope: !13)
!166 = !DILocation(line: 152, column: 10, scope: !13, atomGroup: 10, atomRank: 1)
!167 = !DILocation(line: 154, column: 3, scope: !13)
!168 = !DILocation(line: 154, column: 17, scope: !13)
!169 = !DILocation(line: 154, column: 17, scope: !13, atomGroup: 11, atomRank: 1)
!170 = !{!11, !11, i64 0}
!171 = !DILocation(line: 155, column: 3, scope: !13)
!172 = !DILocation(line: 155, column: 17, scope: !13)
!173 = !DILocation(line: 155, column: 17, scope: !13, atomGroup: 12, atomRank: 1)
!174 = !DILocation(line: 156, column: 3, scope: !13)
!175 = !DILocation(line: 156, column: 17, scope: !13)
!176 = !DILocation(line: 156, column: 17, scope: !13, atomGroup: 13, atomRank: 1)
!177 = !DILocation(line: 157, column: 3, scope: !13)
!178 = !DILocation(line: 157, column: 17, scope: !13)
!179 = !DILocation(line: 157, column: 17, scope: !13, atomGroup: 14, atomRank: 1)
!180 = !DILocation(line: 158, column: 3, scope: !13)
!181 = !DILocation(line: 158, column: 8, scope: !13)
!182 = !DILocation(line: 158, column: 8, scope: !13, atomGroup: 15, atomRank: 1)
!183 = !DILocation(line: 159, column: 3, scope: !13)
!184 = !DILocation(line: 159, column: 8, scope: !13)
!185 = !DILocation(line: 159, column: 8, scope: !13, atomGroup: 16, atomRank: 1)
!186 = !DILocation(line: 160, column: 3, scope: !13)
!187 = !DILocation(line: 160, column: 8, scope: !13)
!188 = !DILocation(line: 160, column: 8, scope: !13, atomGroup: 17, atomRank: 1)
!189 = !DILocation(line: 161, column: 3, scope: !13)
!190 = !DILocation(line: 161, column: 8, scope: !13)
!191 = !DILocation(line: 161, column: 8, scope: !13, atomGroup: 18, atomRank: 1)
!192 = !DILocation(line: 162, column: 3, scope: !13)
!193 = !DILocation(line: 162, column: 8, scope: !13)
!194 = !DILocation(line: 162, column: 8, scope: !13, atomGroup: 19, atomRank: 1)
!195 = !DILocation(line: 163, column: 3, scope: !13)
!196 = !DILocation(line: 163, column: 8, scope: !13)
!197 = !DILocation(line: 163, column: 8, scope: !13, atomGroup: 20, atomRank: 1)
!198 = !DILocation(line: 165, column: 3, scope: !13)
!199 = !DILocation(line: 165, column: 17, scope: !13)
!200 = !DILocation(line: 166, column: 11, scope: !201, atomGroup: 21, atomRank: 1)
!201 = distinct !DILexicalBlock(scope: !13, file: !1, line: 166, column: 3)
!202 = !DILocation(line: 166, column: 9, scope: !201)
!203 = !DILocation(line: 166, column: 16, scope: !204)
!204 = distinct !DILexicalBlock(scope: !201, file: !1, line: 166, column: 3)
!205 = !DILocation(line: 166, column: 18, scope: !204, atomGroup: 22, atomRank: 1)
!206 = !DILocation(line: 166, column: 3, scope: !201, atomGroup: 23, atomRank: 1)
!207 = !DILocation(line: 167, column: 17, scope: !204, atomGroup: 24, atomRank: 2)
!208 = !DILocation(line: 167, column: 12, scope: !204)
!209 = !DILocation(line: 167, column: 5, scope: !204)
!210 = !DILocation(line: 167, column: 15, scope: !204, atomGroup: 24, atomRank: 1)
!211 = !DILocation(line: 167, column: 5, scope: !204, atomGroup: 26, atomRank: 1)
!212 = !DILocation(line: 166, column: 25, scope: !204)
!213 = !DILocation(line: 166, column: 25, scope: !204, atomGroup: 25, atomRank: 2)
!214 = !DILocation(line: 166, column: 25, scope: !204, atomGroup: 25, atomRank: 1)
!215 = !DILocation(line: 166, column: 3, scope: !204)
!216 = distinct !{!216, !217, !218, !219}
!217 = !DILocation(line: 166, column: 3, scope: !201)
!218 = !DILocation(line: 167, column: 17, scope: !201)
!219 = !{!"llvm.loop.mustprogress"}
!220 = !DILocation(line: 169, column: 3, scope: !221)
!221 = distinct !DILexicalBlock(scope: !13, file: !1, line: 169, column: 3)
!222 = !DILocation(line: 169, column: 3, scope: !221, atomGroup: 27, atomRank: 1)
!223 = !DILocation(line: 169, column: 3, scope: !224)
!224 = distinct !DILexicalBlock(scope: !221, file: !1, line: 169, column: 3)
!225 = !{!226, !11, i64 8}
!226 = !{!"one", !10, i64 0, !11, i64 4, !227, i64 6, !11, i64 8}
!227 = !{!"short", !11, i64 0}
!228 = !DILocation(line: 169, column: 3, scope: !224, atomGroup: 28, atomRank: 2)
!229 = !DILocation(line: 169, column: 3, scope: !224, atomGroup: 28, atomRank: 1)
!230 = !DILocation(line: 170, column: 3, scope: !231)
!231 = distinct !DILexicalBlock(scope: !13, file: !1, line: 170, column: 3)
!232 = !DILocation(line: 170, column: 3, scope: !231, atomGroup: 29, atomRank: 1)
!233 = !DILocation(line: 170, column: 3, scope: !234)
!234 = distinct !DILexicalBlock(scope: !231, file: !1, line: 170, column: 3)
!235 = !{!236, !11, i64 12}
!236 = !{!"two", !10, i64 0, !11, i64 4, !10, i64 8, !11, i64 12}
!237 = !DILocation(line: 170, column: 3, scope: !234, atomGroup: 30, atomRank: 2)
!238 = !DILocation(line: 170, column: 3, scope: !234, atomGroup: 30, atomRank: 1)
!239 = !DILocation(line: 171, column: 3, scope: !240)
!240 = distinct !DILexicalBlock(scope: !13, file: !1, line: 171, column: 3)
!241 = !DILocation(line: 171, column: 3, scope: !240, atomGroup: 31, atomRank: 1)
!242 = !DILocation(line: 171, column: 3, scope: !243)
!243 = distinct !DILexicalBlock(scope: !240, file: !1, line: 171, column: 3)
!244 = !DILocation(line: 171, column: 3, scope: !243, atomGroup: 32, atomRank: 2)
!245 = !DILocation(line: 171, column: 3, scope: !243, atomGroup: 32, atomRank: 1)
!246 = !DILocation(line: 172, column: 3, scope: !247)
!247 = distinct !DILexicalBlock(scope: !13, file: !1, line: 172, column: 3)
!248 = !DILocation(line: 172, column: 3, scope: !247, atomGroup: 33, atomRank: 1)
!249 = !DILocation(line: 172, column: 3, scope: !250)
!250 = distinct !DILexicalBlock(scope: !247, file: !1, line: 172, column: 3)
!251 = !DILocation(line: 172, column: 3, scope: !250, atomGroup: 34, atomRank: 2)
!252 = !DILocation(line: 172, column: 3, scope: !250, atomGroup: 34, atomRank: 1)
!253 = !DILocation(line: 173, column: 3, scope: !254)
!254 = distinct !DILexicalBlock(scope: !13, file: !1, line: 173, column: 3)
!255 = !DILocation(line: 173, column: 3, scope: !254, atomGroup: 35, atomRank: 1)
!256 = !DILocation(line: 173, column: 3, scope: !257)
!257 = distinct !DILexicalBlock(scope: !254, file: !1, line: 173, column: 3)
!258 = !{!259, !11, i64 2}
!259 = !{!"five", !11, i64 0, !11, i64 1, !11, i64 2}
!260 = !DILocation(line: 173, column: 3, scope: !257, atomGroup: 36, atomRank: 2)
!261 = !DILocation(line: 173, column: 3, scope: !257, atomGroup: 36, atomRank: 1)
!262 = !DILocation(line: 174, column: 3, scope: !263)
!263 = distinct !DILexicalBlock(scope: !13, file: !1, line: 174, column: 3)
!264 = !DILocation(line: 174, column: 3, scope: !263, atomGroup: 37, atomRank: 1)
!265 = !DILocation(line: 174, column: 3, scope: !266)
!266 = distinct !DILexicalBlock(scope: !263, file: !1, line: 174, column: 3)
!267 = !{!268, !11, i64 5}
!268 = !{!"six", !11, i64 0, !11, i64 4, !11, i64 5}
!269 = !DILocation(line: 174, column: 3, scope: !266, atomGroup: 38, atomRank: 2)
!270 = !DILocation(line: 174, column: 3, scope: !266, atomGroup: 38, atomRank: 1)
!271 = !DILocation(line: 175, column: 3, scope: !272)
!272 = distinct !DILexicalBlock(scope: !13, file: !1, line: 175, column: 3)
!273 = !DILocation(line: 175, column: 3, scope: !272, atomGroup: 39, atomRank: 1)
!274 = !DILocation(line: 175, column: 3, scope: !275)
!275 = distinct !DILexicalBlock(scope: !272, file: !1, line: 175, column: 3)
!276 = !{!277, !11, i64 2}
!277 = !{!"seven", !11, i64 0, !11, i64 1, !11, i64 2}
!278 = !DILocation(line: 175, column: 3, scope: !275, atomGroup: 40, atomRank: 2)
!279 = !DILocation(line: 175, column: 3, scope: !275, atomGroup: 40, atomRank: 1)
!280 = !DILocation(line: 176, column: 3, scope: !281)
!281 = distinct !DILexicalBlock(scope: !13, file: !1, line: 176, column: 3)
!282 = !DILocation(line: 176, column: 3, scope: !281, atomGroup: 41, atomRank: 1)
!283 = !DILocation(line: 176, column: 3, scope: !284)
!284 = distinct !DILexicalBlock(scope: !281, file: !1, line: 176, column: 3)
!285 = !{!286, !11, i64 2}
!286 = !{!"eight", !227, i64 0, !11, i64 2}
!287 = !DILocation(line: 176, column: 3, scope: !284, atomGroup: 42, atomRank: 2)
!288 = !DILocation(line: 176, column: 3, scope: !284, atomGroup: 42, atomRank: 1)
!289 = !DILocation(line: 177, column: 3, scope: !290)
!290 = distinct !DILexicalBlock(scope: !13, file: !1, line: 177, column: 3)
!291 = !DILocation(line: 177, column: 3, scope: !290, atomGroup: 43, atomRank: 1)
!292 = !DILocation(line: 177, column: 3, scope: !293)
!293 = distinct !DILexicalBlock(scope: !290, file: !1, line: 177, column: 3)
!294 = !DILocation(line: 177, column: 3, scope: !293, atomGroup: 44, atomRank: 2)
!295 = !DILocation(line: 177, column: 3, scope: !293, atomGroup: 44, atomRank: 1)
!296 = !DILocation(line: 178, column: 3, scope: !297)
!297 = distinct !DILexicalBlock(scope: !13, file: !1, line: 178, column: 3)
!298 = !DILocation(line: 178, column: 3, scope: !297, atomGroup: 45, atomRank: 1)
!299 = !DILocation(line: 178, column: 3, scope: !300)
!300 = distinct !DILexicalBlock(scope: !297, file: !1, line: 178, column: 3)
!301 = !{!302, !11, i64 8}
!302 = !{!"ten", !303, i64 0, !303, i64 0, !11, i64 8}
!303 = !{!"long long", !11, i64 0}
!304 = !DILocation(line: 178, column: 3, scope: !300, atomGroup: 46, atomRank: 2)
!305 = !DILocation(line: 178, column: 3, scope: !300, atomGroup: 46, atomRank: 1)
!306 = !DILocation(line: 180, column: 3, scope: !307)
!307 = distinct !DILexicalBlock(scope: !308, file: !1, line: 180, column: 3)
!308 = distinct !DILexicalBlock(scope: !13, file: !1, line: 180, column: 3)
!309 = !DILocation(line: 180, column: 3, scope: !307, atomGroup: 47, atomRank: 2)
!310 = !DILocation(line: 180, column: 3, scope: !307, atomGroup: 47, atomRank: 1)
!311 = !DILocation(line: 181, column: 3, scope: !312)
!312 = distinct !DILexicalBlock(scope: !313, file: !1, line: 181, column: 3)
!313 = distinct !DILexicalBlock(scope: !13, file: !1, line: 181, column: 3)
!314 = !DILocation(line: 181, column: 3, scope: !312, atomGroup: 48, atomRank: 2)
!315 = !DILocation(line: 181, column: 3, scope: !312, atomGroup: 48, atomRank: 1)
!316 = !DILocation(line: 182, column: 3, scope: !317)
!317 = distinct !DILexicalBlock(scope: !318, file: !1, line: 182, column: 3)
!318 = distinct !DILexicalBlock(scope: !13, file: !1, line: 182, column: 3)
!319 = !DILocation(line: 182, column: 3, scope: !317, atomGroup: 49, atomRank: 2)
!320 = !DILocation(line: 182, column: 3, scope: !317, atomGroup: 49, atomRank: 1)
!321 = !DILocation(line: 183, column: 3, scope: !322)
!322 = distinct !DILexicalBlock(scope: !323, file: !1, line: 183, column: 3)
!323 = distinct !DILexicalBlock(scope: !13, file: !1, line: 183, column: 3)
!324 = !DILocation(line: 183, column: 3, scope: !322, atomGroup: 50, atomRank: 2)
!325 = !DILocation(line: 183, column: 3, scope: !322, atomGroup: 50, atomRank: 1)
!326 = !DILocation(line: 184, column: 3, scope: !327)
!327 = distinct !DILexicalBlock(scope: !328, file: !1, line: 184, column: 3)
!328 = distinct !DILexicalBlock(scope: !13, file: !1, line: 184, column: 3)
!329 = !DILocation(line: 184, column: 3, scope: !327, atomGroup: 51, atomRank: 2)
!330 = !DILocation(line: 184, column: 3, scope: !327, atomGroup: 51, atomRank: 1)
!331 = !DILocation(line: 185, column: 3, scope: !332)
!332 = distinct !DILexicalBlock(scope: !333, file: !1, line: 185, column: 3)
!333 = distinct !DILexicalBlock(scope: !13, file: !1, line: 185, column: 3)
!334 = !DILocation(line: 185, column: 3, scope: !332, atomGroup: 52, atomRank: 2)
!335 = !DILocation(line: 185, column: 3, scope: !332, atomGroup: 52, atomRank: 1)
!336 = !DILocation(line: 186, column: 3, scope: !337)
!337 = distinct !DILexicalBlock(scope: !338, file: !1, line: 186, column: 3)
!338 = distinct !DILexicalBlock(scope: !13, file: !1, line: 186, column: 3)
!339 = !DILocation(line: 186, column: 3, scope: !337, atomGroup: 53, atomRank: 2)
!340 = !DILocation(line: 186, column: 3, scope: !337, atomGroup: 53, atomRank: 1)
!341 = !DILocation(line: 187, column: 3, scope: !342)
!342 = distinct !DILexicalBlock(scope: !343, file: !1, line: 187, column: 3)
!343 = distinct !DILexicalBlock(scope: !13, file: !1, line: 187, column: 3)
!344 = !DILocation(line: 187, column: 3, scope: !342, atomGroup: 54, atomRank: 2)
!345 = !DILocation(line: 187, column: 3, scope: !342, atomGroup: 54, atomRank: 1)
!346 = !DILocation(line: 188, column: 3, scope: !347)
!347 = distinct !DILexicalBlock(scope: !348, file: !1, line: 188, column: 3)
!348 = distinct !DILexicalBlock(scope: !13, file: !1, line: 188, column: 3)
!349 = !DILocation(line: 188, column: 3, scope: !347, atomGroup: 55, atomRank: 2)
!350 = !DILocation(line: 188, column: 3, scope: !347, atomGroup: 55, atomRank: 1)
!351 = !DILocation(line: 189, column: 3, scope: !352)
!352 = distinct !DILexicalBlock(scope: !353, file: !1, line: 189, column: 3)
!353 = distinct !DILexicalBlock(scope: !13, file: !1, line: 189, column: 3)
!354 = !DILocation(line: 189, column: 3, scope: !352, atomGroup: 56, atomRank: 2)
!355 = !DILocation(line: 189, column: 3, scope: !352, atomGroup: 56, atomRank: 1)
!356 = !DILocation(line: 192, column: 1, scope: !13)
!357 = !DILocation(line: 191, column: 3, scope: !13, atomGroup: 58, atomRank: 1)
