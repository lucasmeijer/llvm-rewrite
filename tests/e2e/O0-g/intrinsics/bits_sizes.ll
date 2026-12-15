; @source: tests/e2e/src/intrinsics/bits_sizes.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/bits_sizes.c'
source_filename = "tests/e2e/src/intrinsics/bits_sizes.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@c8 = internal global [6 x i8] c"\00\01\80\7F\FFZ", align 1, !dbg !0
@c16 = internal global [6 x i16] [i16 0, i16 1, i16 -32768, i16 32767, i16 -1, i16 4660], align 2, !dbg !50
@c32 = internal global [6 x i32] [i32 0, i32 1, i32 -2147483648, i32 2147483647, i32 -1, i32 305419896], align 16, !dbg !56
@c64 = internal global [6 x i64] [i64 0, i64 1, i64 -9223372036854775808, i64 9223372036854775807, i64 -1, i64 81985529216486895], align 16, !dbg !60
@.str = private unnamed_addr constant [15 x i8] c"%d %d %d %d | \00", align 1, !dbg !12
@.str.1 = private unnamed_addr constant [7 x i8] c"%d %d \00", align 1, !dbg !18
@.str.2 = private unnamed_addr constant [21 x i8] c"| %04x %08x %016llx \00", align 1, !dbg !23
@.str.3 = private unnamed_addr constant [26 x i8] c"| %02x %04x %08x %016llx \00", align 1, !dbg !28
@.str.4 = private unnamed_addr constant [21 x i8] c"| %08x %08x %016llx\0A\00", align 1, !dbg !33
@.str.5 = private unnamed_addr constant [23 x i8] c"%x %d %d %lld %u %llu\0A\00", align 1, !dbg !35
@__const.main.vals = private unnamed_addr constant [6 x i32] [i32 0, i32 1, i32 -1, i32 2147483647, i32 -2147483647, i32 42], align 16
@.str.6 = private unnamed_addr constant [13 x i8] c"%d %ld %lld \00", align 1, !dbg !40
@.str.7 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !45

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !72 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i8, align 1
  %4 = alloca i16, align 2
  %5 = alloca i32, align 4
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i8, align 1
  %10 = alloca i8, align 1
  %11 = alloca i8, align 1
  %12 = alloca i16, align 2
  %13 = alloca i16, align 2
  %14 = alloca i16, align 2
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  %17 = alloca i32, align 4
  %18 = alloca i64, align 8
  %19 = alloca i64, align 8
  %20 = alloca i64, align 8
  %21 = alloca i8, align 1
  %22 = alloca i16, align 2
  %23 = alloca i32, align 4
  %24 = alloca i64, align 8
  %25 = alloca i32, align 4
  %26 = alloca [6 x i32], align 16
  %27 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !76, !DIExpression(), !78)
  store i32 0, ptr %2, align 4, !dbg !78
  br label %28, !dbg !79

28:                                               ; preds = %138, %0
  %29 = load i32, ptr %2, align 4, !dbg !80
  %30 = icmp slt i32 %29, 6, !dbg !82
  br i1 %30, label %31, label %141, !dbg !83

31:                                               ; preds = %28
    #dbg_declare(ptr %3, !84, !DIExpression(), !86)
  %32 = load i32, ptr %2, align 4, !dbg !87
  %33 = sext i32 %32 to i64, !dbg !88
  %34 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %33, !dbg !88
  %35 = load i8, ptr %34, align 1, !dbg !88
  store i8 %35, ptr %3, align 1, !dbg !86
    #dbg_declare(ptr %4, !89, !DIExpression(), !90)
  %36 = load i32, ptr %2, align 4, !dbg !91
  %37 = sext i32 %36 to i64, !dbg !92
  %38 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %37, !dbg !92
  %39 = load i16, ptr %38, align 2, !dbg !92
  store i16 %39, ptr %4, align 2, !dbg !90
    #dbg_declare(ptr %5, !93, !DIExpression(), !94)
  %40 = load i32, ptr %2, align 4, !dbg !95
  %41 = sext i32 %40 to i64, !dbg !96
  %42 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %41, !dbg !96
  %43 = load i32, ptr %42, align 4, !dbg !96
  store i32 %43, ptr %5, align 4, !dbg !94
    #dbg_declare(ptr %6, !97, !DIExpression(), !98)
  %44 = load i32, ptr %2, align 4, !dbg !99
  %45 = sext i32 %44 to i64, !dbg !100
  %46 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %45, !dbg !100
  %47 = load i64, ptr %46, align 8, !dbg !100
  store i64 %47, ptr %6, align 8, !dbg !98
  %48 = load i8, ptr %3, align 1, !dbg !101
  %49 = zext i8 %48 to i32, !dbg !101
  %50 = call i32 @llvm.ctpop.i32(i32 %49), !dbg !102
  %51 = load i16, ptr %4, align 2, !dbg !103
  %52 = zext i16 %51 to i32, !dbg !103
  %53 = call i32 @llvm.ctpop.i32(i32 %52), !dbg !104
  %54 = load i32, ptr %5, align 4, !dbg !105
  %55 = call i32 @llvm.ctpop.i32(i32 %54), !dbg !106
  %56 = load i64, ptr %6, align 8, !dbg !107
  %57 = call i64 @llvm.ctpop.i64(i64 %56), !dbg !108
  %58 = trunc i64 %57 to i32, !dbg !108
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %50, i32 noundef %53, i32 noundef %55, i32 noundef %58), !dbg !109
  %60 = load i8, ptr %3, align 1, !dbg !110
  %61 = icmp ne i8 %60, 0, !dbg !110
  br i1 %61, label %62, label %70, !dbg !110

62:                                               ; preds = %31
  %63 = load i8, ptr %3, align 1, !dbg !112
  %64 = zext i8 %63 to i32, !dbg !112
  %65 = call i32 @llvm.cttz.i32(i32 %64, i1 true), !dbg !113
  %66 = load i8, ptr %3, align 1, !dbg !114
  %67 = zext i8 %66 to i32, !dbg !114
  %68 = call i32 @llvm.ctlz.i32(i32 %67, i1 true), !dbg !115
  %69 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %65, i32 noundef %68), !dbg !116
  br label %70, !dbg !116

70:                                               ; preds = %62, %31
  %71 = load i16, ptr %4, align 2, !dbg !117
  %72 = icmp ne i16 %71, 0, !dbg !117
  br i1 %72, label %73, label %81, !dbg !117

73:                                               ; preds = %70
  %74 = load i16, ptr %4, align 2, !dbg !119
  %75 = call i16 @llvm.cttz.i16(i16 %74, i1 true), !dbg !120
  %76 = zext i16 %75 to i32, !dbg !120
  %77 = load i16, ptr %4, align 2, !dbg !121
  %78 = call i16 @llvm.ctlz.i16(i16 %77, i1 true), !dbg !122
  %79 = zext i16 %78 to i32, !dbg !122
  %80 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %76, i32 noundef %79), !dbg !123
  br label %81, !dbg !123

81:                                               ; preds = %73, %70
  %82 = load i32, ptr %5, align 4, !dbg !124
  %83 = icmp ne i32 %82, 0, !dbg !124
  br i1 %83, label %84, label %90, !dbg !124

84:                                               ; preds = %81
  %85 = load i32, ptr %5, align 4, !dbg !126
  %86 = call i32 @llvm.cttz.i32(i32 %85, i1 true), !dbg !127
  %87 = load i32, ptr %5, align 4, !dbg !128
  %88 = call i32 @llvm.ctlz.i32(i32 %87, i1 true), !dbg !129
  %89 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %86, i32 noundef %88), !dbg !130
  br label %90, !dbg !130

90:                                               ; preds = %84, %81
  %91 = load i64, ptr %6, align 8, !dbg !131
  %92 = icmp ne i64 %91, 0, !dbg !131
  br i1 %92, label %93, label %101, !dbg !131

93:                                               ; preds = %90
  %94 = load i64, ptr %6, align 8, !dbg !133
  %95 = call i64 @llvm.cttz.i64(i64 %94, i1 true), !dbg !134
  %96 = trunc i64 %95 to i32, !dbg !134
  %97 = load i64, ptr %6, align 8, !dbg !135
  %98 = call i64 @llvm.ctlz.i64(i64 %97, i1 true), !dbg !136
  %99 = trunc i64 %98 to i32, !dbg !136
  %100 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %96, i32 noundef %99), !dbg !137
  br label %101, !dbg !137

101:                                              ; preds = %93, %90
  %102 = load i16, ptr %4, align 2, !dbg !138
  %103 = call i16 @llvm.bswap.i16(i16 %102), !dbg !139
  %104 = zext i16 %103 to i32, !dbg !139
  %105 = load i32, ptr %5, align 4, !dbg !140
  %106 = call i32 @llvm.bswap.i32(i32 %105), !dbg !141
  %107 = load i64, ptr %6, align 8, !dbg !142
  %108 = call i64 @llvm.bswap.i64(i64 %107), !dbg !143
  %109 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %104, i32 noundef %106, i64 noundef %108), !dbg !144
  %110 = load i8, ptr %3, align 1, !dbg !145
  %111 = call i8 @llvm.bitreverse.i8(i8 %110), !dbg !146
  %112 = zext i8 %111 to i32, !dbg !146
  %113 = load i16, ptr %4, align 2, !dbg !147
  %114 = call i16 @llvm.bitreverse.i16(i16 %113), !dbg !148
  %115 = zext i16 %114 to i32, !dbg !148
  %116 = load i32, ptr %5, align 4, !dbg !149
  %117 = call i32 @llvm.bitreverse.i32(i32 %116), !dbg !150
  %118 = load i64, ptr %6, align 8, !dbg !151
  %119 = call i64 @llvm.bitreverse.i64(i64 %118), !dbg !152
  %120 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %112, i32 noundef %115, i32 noundef %117, i64 noundef %119), !dbg !153
  %121 = load i32, ptr %5, align 4, !dbg !154
  %122 = load i32, ptr %2, align 4, !dbg !155
  %123 = mul nsw i32 %122, 5, !dbg !156
  %124 = urem i32 %123, 32, !dbg !157
  %125 = call i32 @llvm.fshl.i32(i32 %121, i32 %121, i32 %124), !dbg !157
  %126 = load i32, ptr %5, align 4, !dbg !158
  %127 = load i32, ptr %2, align 4, !dbg !159
  %128 = mul nsw i32 %127, 7, !dbg !160
  %129 = urem i32 %128, 32, !dbg !161
  %130 = call i32 @llvm.fshr.i32(i32 %126, i32 %126, i32 %129), !dbg !161
  %131 = load i64, ptr %6, align 8, !dbg !162
  %132 = load i32, ptr %2, align 4, !dbg !163
  %133 = mul nsw i32 %132, 11, !dbg !164
  %134 = sext i32 %133 to i64, !dbg !163
  %135 = urem i64 %134, 64, !dbg !165
  %136 = call i64 @llvm.fshl.i64(i64 %131, i64 %131, i64 %135), !dbg !165
  %137 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %125, i32 noundef %130, i64 noundef %136), !dbg !166
  br label %138, !dbg !167

138:                                              ; preds = %101
  %139 = load i32, ptr %2, align 4, !dbg !168
  %140 = add nsw i32 %139, 1, !dbg !168
  store i32 %140, ptr %2, align 4, !dbg !168
  br label %28, !dbg !169, !llvm.loop !170

141:                                              ; preds = %28
    #dbg_declare(ptr %7, !173, !DIExpression(), !175)
  store i32 0, ptr %7, align 4, !dbg !175
  br label %142, !dbg !176

142:                                              ; preds = %491, %141
  %143 = load i32, ptr %7, align 4, !dbg !177
  %144 = icmp slt i32 %143, 6, !dbg !179
  br i1 %144, label %145, label %494, !dbg !180

145:                                              ; preds = %142
    #dbg_declare(ptr %8, !181, !DIExpression(), !184)
  store i32 0, ptr %8, align 4, !dbg !184
  br label %146, !dbg !185

146:                                              ; preds = %487, %145
  %147 = load i32, ptr %8, align 4, !dbg !186
  %148 = icmp slt i32 %147, 6, !dbg !188
  br i1 %148, label %149, label %490, !dbg !189

149:                                              ; preds = %146
    #dbg_declare(ptr %9, !190, !DIExpression(), !192)
  %150 = load i32, ptr %7, align 4, !dbg !193
  %151 = sext i32 %150 to i64, !dbg !194
  %152 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %151, !dbg !194
  %153 = load i8, ptr %152, align 1, !dbg !194
  store i8 %153, ptr %9, align 1, !dbg !192
    #dbg_declare(ptr %10, !195, !DIExpression(), !196)
  %154 = load i32, ptr %8, align 4, !dbg !197
  %155 = sext i32 %154 to i64, !dbg !198
  %156 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %155, !dbg !198
  %157 = load i8, ptr %156, align 1, !dbg !198
  store i8 %157, ptr %10, align 1, !dbg !196
    #dbg_declare(ptr %11, !199, !DIExpression(), !200)
    #dbg_declare(ptr %12, !201, !DIExpression(), !202)
  %158 = load i32, ptr %7, align 4, !dbg !203
  %159 = sext i32 %158 to i64, !dbg !204
  %160 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %159, !dbg !204
  %161 = load i16, ptr %160, align 2, !dbg !204
  store i16 %161, ptr %12, align 2, !dbg !202
    #dbg_declare(ptr %13, !205, !DIExpression(), !206)
  %162 = load i32, ptr %8, align 4, !dbg !207
  %163 = sext i32 %162 to i64, !dbg !208
  %164 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %163, !dbg !208
  %165 = load i16, ptr %164, align 2, !dbg !208
  store i16 %165, ptr %13, align 2, !dbg !206
    #dbg_declare(ptr %14, !209, !DIExpression(), !210)
    #dbg_declare(ptr %15, !211, !DIExpression(), !212)
  %166 = load i32, ptr %7, align 4, !dbg !213
  %167 = sext i32 %166 to i64, !dbg !214
  %168 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %167, !dbg !214
  %169 = load i32, ptr %168, align 4, !dbg !214
  store i32 %169, ptr %15, align 4, !dbg !212
    #dbg_declare(ptr %16, !215, !DIExpression(), !216)
  %170 = load i32, ptr %8, align 4, !dbg !217
  %171 = sext i32 %170 to i64, !dbg !218
  %172 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %171, !dbg !218
  %173 = load i32, ptr %172, align 4, !dbg !218
  store i32 %173, ptr %16, align 4, !dbg !216
    #dbg_declare(ptr %17, !219, !DIExpression(), !220)
    #dbg_declare(ptr %18, !221, !DIExpression(), !222)
  %174 = load i32, ptr %7, align 4, !dbg !223
  %175 = sext i32 %174 to i64, !dbg !224
  %176 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %175, !dbg !224
  %177 = load i64, ptr %176, align 8, !dbg !224
  store i64 %177, ptr %18, align 8, !dbg !222
    #dbg_declare(ptr %19, !225, !DIExpression(), !226)
  %178 = load i32, ptr %8, align 4, !dbg !227
  %179 = sext i32 %178 to i64, !dbg !228
  %180 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %179, !dbg !228
  %181 = load i64, ptr %180, align 8, !dbg !228
  store i64 %181, ptr %19, align 8, !dbg !226
    #dbg_declare(ptr %20, !229, !DIExpression(), !230)
    #dbg_declare(ptr %21, !231, !DIExpression(), !232)
    #dbg_declare(ptr %22, !233, !DIExpression(), !234)
    #dbg_declare(ptr %23, !235, !DIExpression(), !236)
    #dbg_declare(ptr %24, !237, !DIExpression(), !238)
    #dbg_declare(ptr %25, !239, !DIExpression(), !240)
  store i32 0, ptr %25, align 4, !dbg !240
  %182 = load i32, ptr %25, align 4, !dbg !241
  %183 = mul nsw i32 %182, 2, !dbg !242
  %184 = load i8, ptr %9, align 1, !dbg !243
  %185 = load i8, ptr %10, align 1, !dbg !244
  %186 = call { i8, i1 } @llvm.sadd.with.overflow.i8(i8 %184, i8 %185), !dbg !245
  %187 = extractvalue { i8, i1 } %186, 1, !dbg !245
  %188 = extractvalue { i8, i1 } %186, 0, !dbg !245
  store i8 %188, ptr %11, align 1, !dbg !245
  %189 = zext i1 %187 to i32, !dbg !245
  %190 = add nsw i32 %183, %189, !dbg !246
  store i32 %190, ptr %25, align 4, !dbg !247
  %191 = load i32, ptr %25, align 4, !dbg !248
  %192 = mul nsw i32 %191, 2, !dbg !249
  %193 = load i8, ptr %9, align 1, !dbg !250
  %194 = load i8, ptr %10, align 1, !dbg !251
  %195 = call { i8, i1 } @llvm.ssub.with.overflow.i8(i8 %193, i8 %194), !dbg !252
  %196 = extractvalue { i8, i1 } %195, 1, !dbg !252
  %197 = extractvalue { i8, i1 } %195, 0, !dbg !252
  store i8 %197, ptr %11, align 1, !dbg !252
  %198 = zext i1 %196 to i32, !dbg !252
  %199 = add nsw i32 %192, %198, !dbg !253
  store i32 %199, ptr %25, align 4, !dbg !254
  %200 = load i32, ptr %25, align 4, !dbg !255
  %201 = mul nsw i32 %200, 2, !dbg !256
  %202 = load i8, ptr %9, align 1, !dbg !257
  %203 = load i8, ptr %10, align 1, !dbg !258
  %204 = call { i8, i1 } @llvm.smul.with.overflow.i8(i8 %202, i8 %203), !dbg !259
  %205 = extractvalue { i8, i1 } %204, 1, !dbg !259
  %206 = extractvalue { i8, i1 } %204, 0, !dbg !259
  store i8 %206, ptr %11, align 1, !dbg !259
  %207 = zext i1 %205 to i32, !dbg !259
  %208 = add nsw i32 %201, %207, !dbg !260
  store i32 %208, ptr %25, align 4, !dbg !261
  %209 = load i32, ptr %25, align 4, !dbg !262
  %210 = mul nsw i32 %209, 2, !dbg !263
  %211 = load i16, ptr %12, align 2, !dbg !264
  %212 = load i16, ptr %13, align 2, !dbg !265
  %213 = call { i16, i1 } @llvm.sadd.with.overflow.i16(i16 %211, i16 %212), !dbg !266
  %214 = extractvalue { i16, i1 } %213, 1, !dbg !266
  %215 = extractvalue { i16, i1 } %213, 0, !dbg !266
  store i16 %215, ptr %14, align 2, !dbg !266
  %216 = zext i1 %214 to i32, !dbg !266
  %217 = add nsw i32 %210, %216, !dbg !267
  store i32 %217, ptr %25, align 4, !dbg !268
  %218 = load i32, ptr %25, align 4, !dbg !269
  %219 = mul nsw i32 %218, 2, !dbg !270
  %220 = load i16, ptr %12, align 2, !dbg !271
  %221 = load i16, ptr %13, align 2, !dbg !272
  %222 = call { i16, i1 } @llvm.ssub.with.overflow.i16(i16 %220, i16 %221), !dbg !273
  %223 = extractvalue { i16, i1 } %222, 1, !dbg !273
  %224 = extractvalue { i16, i1 } %222, 0, !dbg !273
  store i16 %224, ptr %14, align 2, !dbg !273
  %225 = zext i1 %223 to i32, !dbg !273
  %226 = add nsw i32 %219, %225, !dbg !274
  store i32 %226, ptr %25, align 4, !dbg !275
  %227 = load i32, ptr %25, align 4, !dbg !276
  %228 = mul nsw i32 %227, 2, !dbg !277
  %229 = load i16, ptr %12, align 2, !dbg !278
  %230 = load i16, ptr %13, align 2, !dbg !279
  %231 = call { i16, i1 } @llvm.smul.with.overflow.i16(i16 %229, i16 %230), !dbg !280
  %232 = extractvalue { i16, i1 } %231, 1, !dbg !280
  %233 = extractvalue { i16, i1 } %231, 0, !dbg !280
  store i16 %233, ptr %14, align 2, !dbg !280
  %234 = zext i1 %232 to i32, !dbg !280
  %235 = add nsw i32 %228, %234, !dbg !281
  store i32 %235, ptr %25, align 4, !dbg !282
  %236 = load i32, ptr %25, align 4, !dbg !283
  %237 = mul nsw i32 %236, 2, !dbg !284
  %238 = load i32, ptr %15, align 4, !dbg !285
  %239 = load i32, ptr %16, align 4, !dbg !286
  %240 = call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %238, i32 %239), !dbg !287
  %241 = extractvalue { i32, i1 } %240, 1, !dbg !287
  %242 = extractvalue { i32, i1 } %240, 0, !dbg !287
  store i32 %242, ptr %17, align 4, !dbg !287
  %243 = zext i1 %241 to i32, !dbg !287
  %244 = add nsw i32 %237, %243, !dbg !288
  store i32 %244, ptr %25, align 4, !dbg !289
  %245 = load i32, ptr %25, align 4, !dbg !290
  %246 = mul nsw i32 %245, 2, !dbg !291
  %247 = load i32, ptr %15, align 4, !dbg !292
  %248 = load i32, ptr %16, align 4, !dbg !293
  %249 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %247, i32 %248), !dbg !294
  %250 = extractvalue { i32, i1 } %249, 1, !dbg !294
  %251 = extractvalue { i32, i1 } %249, 0, !dbg !294
  store i32 %251, ptr %17, align 4, !dbg !294
  %252 = zext i1 %250 to i32, !dbg !294
  %253 = add nsw i32 %246, %252, !dbg !295
  store i32 %253, ptr %25, align 4, !dbg !296
  %254 = load i32, ptr %25, align 4, !dbg !297
  %255 = mul nsw i32 %254, 2, !dbg !298
  %256 = load i32, ptr %15, align 4, !dbg !299
  %257 = load i32, ptr %16, align 4, !dbg !300
  %258 = call { i32, i1 } @llvm.smul.with.overflow.i32(i32 %256, i32 %257), !dbg !301
  %259 = extractvalue { i32, i1 } %258, 1, !dbg !301
  %260 = extractvalue { i32, i1 } %258, 0, !dbg !301
  store i32 %260, ptr %17, align 4, !dbg !301
  %261 = zext i1 %259 to i32, !dbg !301
  %262 = add nsw i32 %255, %261, !dbg !302
  store i32 %262, ptr %25, align 4, !dbg !303
  %263 = load i32, ptr %25, align 4, !dbg !304
  %264 = mul nsw i32 %263, 2, !dbg !305
  %265 = load i64, ptr %18, align 8, !dbg !306
  %266 = load i64, ptr %19, align 8, !dbg !307
  %267 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %265, i64 %266), !dbg !308
  %268 = extractvalue { i64, i1 } %267, 1, !dbg !308
  %269 = extractvalue { i64, i1 } %267, 0, !dbg !308
  store i64 %269, ptr %20, align 8, !dbg !308
  %270 = zext i1 %268 to i32, !dbg !308
  %271 = add nsw i32 %264, %270, !dbg !309
  store i32 %271, ptr %25, align 4, !dbg !310
  %272 = load i32, ptr %25, align 4, !dbg !311
  %273 = mul nsw i32 %272, 2, !dbg !312
  %274 = load i64, ptr %18, align 8, !dbg !313
  %275 = load i64, ptr %19, align 8, !dbg !314
  %276 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %274, i64 %275), !dbg !315
  %277 = extractvalue { i64, i1 } %276, 1, !dbg !315
  %278 = extractvalue { i64, i1 } %276, 0, !dbg !315
  store i64 %278, ptr %20, align 8, !dbg !315
  %279 = zext i1 %277 to i32, !dbg !315
  %280 = add nsw i32 %273, %279, !dbg !316
  store i32 %280, ptr %25, align 4, !dbg !317
  %281 = load i32, ptr %25, align 4, !dbg !318
  %282 = mul nsw i32 %281, 2, !dbg !319
  %283 = load i64, ptr %18, align 8, !dbg !320
  %284 = load i64, ptr %19, align 8, !dbg !321
  %285 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %283, i64 %284), !dbg !322
  %286 = extractvalue { i64, i1 } %285, 1, !dbg !322
  %287 = extractvalue { i64, i1 } %285, 0, !dbg !322
  store i64 %287, ptr %20, align 8, !dbg !322
  %288 = zext i1 %286 to i32, !dbg !322
  %289 = add nsw i32 %282, %288, !dbg !323
  store i32 %289, ptr %25, align 4, !dbg !324
  %290 = load i32, ptr %25, align 4, !dbg !325
  %291 = mul nsw i32 %290, 2, !dbg !326
  %292 = load i32, ptr %7, align 4, !dbg !327
  %293 = sext i32 %292 to i64, !dbg !328
  %294 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %293, !dbg !328
  %295 = load i8, ptr %294, align 1, !dbg !328
  %296 = load i32, ptr %8, align 4, !dbg !329
  %297 = sext i32 %296 to i64, !dbg !330
  %298 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %297, !dbg !330
  %299 = load i8, ptr %298, align 1, !dbg !330
  %300 = call { i8, i1 } @llvm.uadd.with.overflow.i8(i8 %295, i8 %299), !dbg !331
  %301 = extractvalue { i8, i1 } %300, 1, !dbg !331
  %302 = extractvalue { i8, i1 } %300, 0, !dbg !331
  store i8 %302, ptr %21, align 1, !dbg !331
  %303 = zext i1 %301 to i32, !dbg !331
  %304 = add nsw i32 %291, %303, !dbg !332
  store i32 %304, ptr %25, align 4, !dbg !333
  %305 = load i32, ptr %25, align 4, !dbg !334
  %306 = mul nsw i32 %305, 2, !dbg !335
  %307 = load i32, ptr %7, align 4, !dbg !336
  %308 = sext i32 %307 to i64, !dbg !337
  %309 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %308, !dbg !337
  %310 = load i8, ptr %309, align 1, !dbg !337
  %311 = load i32, ptr %8, align 4, !dbg !338
  %312 = sext i32 %311 to i64, !dbg !339
  %313 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %312, !dbg !339
  %314 = load i8, ptr %313, align 1, !dbg !339
  %315 = call { i8, i1 } @llvm.usub.with.overflow.i8(i8 %310, i8 %314), !dbg !340
  %316 = extractvalue { i8, i1 } %315, 1, !dbg !340
  %317 = extractvalue { i8, i1 } %315, 0, !dbg !340
  store i8 %317, ptr %21, align 1, !dbg !340
  %318 = zext i1 %316 to i32, !dbg !340
  %319 = add nsw i32 %306, %318, !dbg !341
  store i32 %319, ptr %25, align 4, !dbg !342
  %320 = load i32, ptr %25, align 4, !dbg !343
  %321 = mul nsw i32 %320, 2, !dbg !344
  %322 = load i32, ptr %7, align 4, !dbg !345
  %323 = sext i32 %322 to i64, !dbg !346
  %324 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %323, !dbg !346
  %325 = load i8, ptr %324, align 1, !dbg !346
  %326 = load i32, ptr %8, align 4, !dbg !347
  %327 = sext i32 %326 to i64, !dbg !348
  %328 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %327, !dbg !348
  %329 = load i8, ptr %328, align 1, !dbg !348
  %330 = call { i8, i1 } @llvm.umul.with.overflow.i8(i8 %325, i8 %329), !dbg !349
  %331 = extractvalue { i8, i1 } %330, 1, !dbg !349
  %332 = extractvalue { i8, i1 } %330, 0, !dbg !349
  store i8 %332, ptr %21, align 1, !dbg !349
  %333 = zext i1 %331 to i32, !dbg !349
  %334 = add nsw i32 %321, %333, !dbg !350
  store i32 %334, ptr %25, align 4, !dbg !351
  %335 = load i32, ptr %25, align 4, !dbg !352
  %336 = mul nsw i32 %335, 2, !dbg !353
  %337 = load i32, ptr %7, align 4, !dbg !354
  %338 = sext i32 %337 to i64, !dbg !355
  %339 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %338, !dbg !355
  %340 = load i16, ptr %339, align 2, !dbg !355
  %341 = load i32, ptr %8, align 4, !dbg !356
  %342 = sext i32 %341 to i64, !dbg !357
  %343 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %342, !dbg !357
  %344 = load i16, ptr %343, align 2, !dbg !357
  %345 = call { i16, i1 } @llvm.uadd.with.overflow.i16(i16 %340, i16 %344), !dbg !358
  %346 = extractvalue { i16, i1 } %345, 1, !dbg !358
  %347 = extractvalue { i16, i1 } %345, 0, !dbg !358
  store i16 %347, ptr %22, align 2, !dbg !358
  %348 = zext i1 %346 to i32, !dbg !358
  %349 = add nsw i32 %336, %348, !dbg !359
  store i32 %349, ptr %25, align 4, !dbg !360
  %350 = load i32, ptr %25, align 4, !dbg !361
  %351 = mul nsw i32 %350, 2, !dbg !362
  %352 = load i32, ptr %7, align 4, !dbg !363
  %353 = sext i32 %352 to i64, !dbg !364
  %354 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %353, !dbg !364
  %355 = load i16, ptr %354, align 2, !dbg !364
  %356 = load i32, ptr %8, align 4, !dbg !365
  %357 = sext i32 %356 to i64, !dbg !366
  %358 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %357, !dbg !366
  %359 = load i16, ptr %358, align 2, !dbg !366
  %360 = call { i16, i1 } @llvm.usub.with.overflow.i16(i16 %355, i16 %359), !dbg !367
  %361 = extractvalue { i16, i1 } %360, 1, !dbg !367
  %362 = extractvalue { i16, i1 } %360, 0, !dbg !367
  store i16 %362, ptr %22, align 2, !dbg !367
  %363 = zext i1 %361 to i32, !dbg !367
  %364 = add nsw i32 %351, %363, !dbg !368
  store i32 %364, ptr %25, align 4, !dbg !369
  %365 = load i32, ptr %25, align 4, !dbg !370
  %366 = mul nsw i32 %365, 2, !dbg !371
  %367 = load i32, ptr %7, align 4, !dbg !372
  %368 = sext i32 %367 to i64, !dbg !373
  %369 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %368, !dbg !373
  %370 = load i16, ptr %369, align 2, !dbg !373
  %371 = load i32, ptr %8, align 4, !dbg !374
  %372 = sext i32 %371 to i64, !dbg !375
  %373 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %372, !dbg !375
  %374 = load i16, ptr %373, align 2, !dbg !375
  %375 = call { i16, i1 } @llvm.umul.with.overflow.i16(i16 %370, i16 %374), !dbg !376
  %376 = extractvalue { i16, i1 } %375, 1, !dbg !376
  %377 = extractvalue { i16, i1 } %375, 0, !dbg !376
  store i16 %377, ptr %22, align 2, !dbg !376
  %378 = zext i1 %376 to i32, !dbg !376
  %379 = add nsw i32 %366, %378, !dbg !377
  store i32 %379, ptr %25, align 4, !dbg !378
  %380 = load i32, ptr %25, align 4, !dbg !379
  %381 = mul nsw i32 %380, 2, !dbg !380
  %382 = load i32, ptr %7, align 4, !dbg !381
  %383 = sext i32 %382 to i64, !dbg !382
  %384 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %383, !dbg !382
  %385 = load i32, ptr %384, align 4, !dbg !382
  %386 = load i32, ptr %8, align 4, !dbg !383
  %387 = sext i32 %386 to i64, !dbg !384
  %388 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %387, !dbg !384
  %389 = load i32, ptr %388, align 4, !dbg !384
  %390 = call { i32, i1 } @llvm.uadd.with.overflow.i32(i32 %385, i32 %389), !dbg !385
  %391 = extractvalue { i32, i1 } %390, 1, !dbg !385
  %392 = extractvalue { i32, i1 } %390, 0, !dbg !385
  store i32 %392, ptr %23, align 4, !dbg !385
  %393 = zext i1 %391 to i32, !dbg !385
  %394 = add nsw i32 %381, %393, !dbg !386
  store i32 %394, ptr %25, align 4, !dbg !387
  %395 = load i32, ptr %25, align 4, !dbg !388
  %396 = mul nsw i32 %395, 2, !dbg !389
  %397 = load i32, ptr %7, align 4, !dbg !390
  %398 = sext i32 %397 to i64, !dbg !391
  %399 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %398, !dbg !391
  %400 = load i32, ptr %399, align 4, !dbg !391
  %401 = load i32, ptr %8, align 4, !dbg !392
  %402 = sext i32 %401 to i64, !dbg !393
  %403 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %402, !dbg !393
  %404 = load i32, ptr %403, align 4, !dbg !393
  %405 = call { i32, i1 } @llvm.usub.with.overflow.i32(i32 %400, i32 %404), !dbg !394
  %406 = extractvalue { i32, i1 } %405, 1, !dbg !394
  %407 = extractvalue { i32, i1 } %405, 0, !dbg !394
  store i32 %407, ptr %23, align 4, !dbg !394
  %408 = zext i1 %406 to i32, !dbg !394
  %409 = add nsw i32 %396, %408, !dbg !395
  store i32 %409, ptr %25, align 4, !dbg !396
  %410 = load i32, ptr %25, align 4, !dbg !397
  %411 = mul nsw i32 %410, 2, !dbg !398
  %412 = load i32, ptr %7, align 4, !dbg !399
  %413 = sext i32 %412 to i64, !dbg !400
  %414 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %413, !dbg !400
  %415 = load i32, ptr %414, align 4, !dbg !400
  %416 = load i32, ptr %8, align 4, !dbg !401
  %417 = sext i32 %416 to i64, !dbg !402
  %418 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %417, !dbg !402
  %419 = load i32, ptr %418, align 4, !dbg !402
  %420 = call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %415, i32 %419), !dbg !403
  %421 = extractvalue { i32, i1 } %420, 1, !dbg !403
  %422 = extractvalue { i32, i1 } %420, 0, !dbg !403
  store i32 %422, ptr %23, align 4, !dbg !403
  %423 = zext i1 %421 to i32, !dbg !403
  %424 = add nsw i32 %411, %423, !dbg !404
  store i32 %424, ptr %25, align 4, !dbg !405
  %425 = load i32, ptr %25, align 4, !dbg !406
  %426 = mul nsw i32 %425, 2, !dbg !407
  %427 = load i32, ptr %7, align 4, !dbg !408
  %428 = sext i32 %427 to i64, !dbg !409
  %429 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %428, !dbg !409
  %430 = load i64, ptr %429, align 8, !dbg !409
  %431 = load i32, ptr %8, align 4, !dbg !410
  %432 = sext i32 %431 to i64, !dbg !411
  %433 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %432, !dbg !411
  %434 = load i64, ptr %433, align 8, !dbg !411
  %435 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %430, i64 %434), !dbg !412
  %436 = extractvalue { i64, i1 } %435, 1, !dbg !412
  %437 = extractvalue { i64, i1 } %435, 0, !dbg !412
  store i64 %437, ptr %24, align 8, !dbg !412
  %438 = zext i1 %436 to i32, !dbg !412
  %439 = add nsw i32 %426, %438, !dbg !413
  store i32 %439, ptr %25, align 4, !dbg !414
  %440 = load i32, ptr %25, align 4, !dbg !415
  %441 = mul nsw i32 %440, 2, !dbg !416
  %442 = load i32, ptr %7, align 4, !dbg !417
  %443 = sext i32 %442 to i64, !dbg !418
  %444 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %443, !dbg !418
  %445 = load i64, ptr %444, align 8, !dbg !418
  %446 = load i32, ptr %8, align 4, !dbg !419
  %447 = sext i32 %446 to i64, !dbg !420
  %448 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %447, !dbg !420
  %449 = load i64, ptr %448, align 8, !dbg !420
  %450 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %445, i64 %449), !dbg !421
  %451 = extractvalue { i64, i1 } %450, 1, !dbg !421
  %452 = extractvalue { i64, i1 } %450, 0, !dbg !421
  store i64 %452, ptr %24, align 8, !dbg !421
  %453 = zext i1 %451 to i32, !dbg !421
  %454 = add nsw i32 %441, %453, !dbg !422
  store i32 %454, ptr %25, align 4, !dbg !423
  %455 = load i32, ptr %25, align 4, !dbg !424
  %456 = mul nsw i32 %455, 2, !dbg !425
  %457 = load i32, ptr %7, align 4, !dbg !426
  %458 = sext i32 %457 to i64, !dbg !427
  %459 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %458, !dbg !427
  %460 = load i64, ptr %459, align 8, !dbg !427
  %461 = load i32, ptr %8, align 4, !dbg !428
  %462 = sext i32 %461 to i64, !dbg !429
  %463 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %462, !dbg !429
  %464 = load i64, ptr %463, align 8, !dbg !429
  %465 = call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %460, i64 %464), !dbg !430
  %466 = extractvalue { i64, i1 } %465, 1, !dbg !430
  %467 = extractvalue { i64, i1 } %465, 0, !dbg !430
  store i64 %467, ptr %24, align 8, !dbg !430
  %468 = zext i1 %466 to i32, !dbg !430
  %469 = add nsw i32 %456, %468, !dbg !431
  store i32 %469, ptr %25, align 4, !dbg !432
  %470 = load i32, ptr %25, align 4, !dbg !433
  %471 = load i8, ptr %11, align 1, !dbg !434
  %472 = sext i8 %471 to i32, !dbg !434
  %473 = load i16, ptr %14, align 2, !dbg !435
  %474 = sext i16 %473 to i32, !dbg !435
  %475 = add nsw i32 %472, %474, !dbg !436
  %476 = load i32, ptr %17, align 4, !dbg !437
  %477 = load i64, ptr %20, align 8, !dbg !438
  %478 = load i8, ptr %21, align 1, !dbg !439
  %479 = zext i8 %478 to i32, !dbg !439
  %480 = load i16, ptr %22, align 2, !dbg !440
  %481 = zext i16 %480 to i32, !dbg !440
  %482 = add nsw i32 %479, %481, !dbg !441
  %483 = load i32, ptr %23, align 4, !dbg !442
  %484 = add i32 %482, %483, !dbg !443
  %485 = load i64, ptr %24, align 8, !dbg !444
  %486 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %470, i32 noundef %475, i32 noundef %476, i64 noundef %477, i32 noundef %484, i64 noundef %485), !dbg !445
  br label %487, !dbg !446

487:                                              ; preds = %149
  %488 = load i32, ptr %8, align 4, !dbg !447
  %489 = add nsw i32 %488, 1, !dbg !447
  store i32 %489, ptr %8, align 4, !dbg !447
  br label %146, !dbg !448, !llvm.loop !449

490:                                              ; preds = %146
  br label %491, !dbg !451

491:                                              ; preds = %490
  %492 = load i32, ptr %7, align 4, !dbg !452
  %493 = add nsw i32 %492, 1, !dbg !452
  store i32 %493, ptr %7, align 4, !dbg !452
  br label %142, !dbg !453, !llvm.loop !454

494:                                              ; preds = %142
    #dbg_declare(ptr %26, !456, !DIExpression(), !458)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %26, ptr align 16 @__const.main.vals, i64 24, i1 false), !dbg !458
    #dbg_declare(ptr %27, !459, !DIExpression(), !461)
  store i32 0, ptr %27, align 4, !dbg !461
  br label %495, !dbg !462

495:                                              ; preds = %519, %494
  %496 = load i32, ptr %27, align 4, !dbg !463
  %497 = icmp slt i32 %496, 6, !dbg !465
  br i1 %497, label %498, label %522, !dbg !466

498:                                              ; preds = %495
  %499 = load i32, ptr %27, align 4, !dbg !467
  %500 = sext i32 %499 to i64, !dbg !468
  %501 = getelementptr inbounds [6 x i32], ptr %26, i64 0, i64 %500, !dbg !468
  %502 = load i32, ptr %501, align 4, !dbg !468
  %503 = call i32 @llvm.abs.i32(i32 %502, i1 true), !dbg !469
  %504 = load i32, ptr %27, align 4, !dbg !470
  %505 = sext i32 %504 to i64, !dbg !471
  %506 = getelementptr inbounds [6 x i32], ptr %26, i64 0, i64 %505, !dbg !471
  %507 = load i32, ptr %506, align 4, !dbg !471
  %508 = sext i32 %507 to i64, !dbg !472
  %509 = mul nsw i64 %508, 3, !dbg !473
  %510 = call i64 @llvm.abs.i64(i64 %509, i1 true), !dbg !474
  %511 = load i32, ptr %27, align 4, !dbg !475
  %512 = sext i32 %511 to i64, !dbg !476
  %513 = getelementptr inbounds [6 x i32], ptr %26, i64 0, i64 %512, !dbg !476
  %514 = load i32, ptr %513, align 4, !dbg !476
  %515 = sext i32 %514 to i64, !dbg !477
  %516 = mul nsw i64 %515, -5, !dbg !478
  %517 = call i64 @llvm.abs.i64(i64 %516, i1 true), !dbg !479
  %518 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %503, i64 noundef %510, i64 noundef %517), !dbg !480
  br label %519, !dbg !480

519:                                              ; preds = %498
  %520 = load i32, ptr %27, align 4, !dbg !481
  %521 = add nsw i32 %520, 1, !dbg !481
  store i32 %521, ptr %27, align 4, !dbg !481
  br label %495, !dbg !482, !llvm.loop !483

522:                                              ; preds = %495
  %523 = call i32 (ptr, ...) @printf(ptr noundef @.str.7), !dbg !485
  ret i32 0, !dbg !486
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.cttz.i16(i16, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ctlz.i16(i16, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bswap.i16(i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.bitreverse.i8(i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bitreverse.i16(i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshr.i32(i32, i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.sadd.with.overflow.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.ssub.with.overflow.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.smul.with.overflow.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.sadd.with.overflow.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.ssub.with.overflow.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.smul.with.overflow.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.ssub.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.smul.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.uadd.with.overflow.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.usub.with.overflow.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.umul.with.overflow.i8(i8, i8) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.uadd.with.overflow.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.usub.with.overflow.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.umul.with.overflow.i16(i16, i16) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.uadd.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.usub.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.umul.with.overflow.i32(i32, i32) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.umul.with.overflow.i64(i64, i64) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!65, !66, !67, !68, !69, !70}
!llvm.ident = !{!71}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "c8", scope: !2, file: !3, line: 6, type: !63, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !11, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/intrinsics/bits_sizes.c", directory: ".", checksumkind: CSK_MD5, checksum: "e826fc86e7efb83d7ea0540ba693736a")
!4 = !{!5, !6, !7, !8, !9, !10}
!5 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!6 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!7 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!8 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!9 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!10 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!11 = !{!12, !18, !23, !28, !33, !35, !40, !45, !0, !50, !56, !60}
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !3, line: 14, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !15, size: 120, elements: !16)
!15 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!16 = !{!17}
!17 = !DISubrange(count: 15)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(scope: null, file: !3, line: 15, type: !20, isLocal: true, isDefinition: true)
!20 = !DICompositeType(tag: DW_TAG_array_type, baseType: !15, size: 56, elements: !21)
!21 = !{!22}
!22 = !DISubrange(count: 7)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(scope: null, file: !3, line: 19, type: !25, isLocal: true, isDefinition: true)
!25 = !DICompositeType(tag: DW_TAG_array_type, baseType: !15, size: 168, elements: !26)
!26 = !{!27}
!27 = !DISubrange(count: 21)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(scope: null, file: !3, line: 20, type: !30, isLocal: true, isDefinition: true)
!30 = !DICompositeType(tag: DW_TAG_array_type, baseType: !15, size: 208, elements: !31)
!31 = !{!32}
!32 = !DISubrange(count: 26)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(scope: null, file: !3, line: 21, type: !25, isLocal: true, isDefinition: true)
!35 = !DIGlobalVariableExpression(var: !36, expr: !DIExpression())
!36 = distinct !DIGlobalVariable(scope: null, file: !3, line: 39, type: !37, isLocal: true, isDefinition: true)
!37 = !DICompositeType(tag: DW_TAG_array_type, baseType: !15, size: 184, elements: !38)
!38 = !{!39}
!39 = !DISubrange(count: 23)
!40 = !DIGlobalVariableExpression(var: !41, expr: !DIExpression())
!41 = distinct !DIGlobalVariable(scope: null, file: !3, line: 43, type: !42, isLocal: true, isDefinition: true)
!42 = !DICompositeType(tag: DW_TAG_array_type, baseType: !15, size: 104, elements: !43)
!43 = !{!44}
!44 = !DISubrange(count: 13)
!45 = !DIGlobalVariableExpression(var: !46, expr: !DIExpression())
!46 = distinct !DIGlobalVariable(scope: null, file: !3, line: 44, type: !47, isLocal: true, isDefinition: true)
!47 = !DICompositeType(tag: DW_TAG_array_type, baseType: !15, size: 16, elements: !48)
!48 = !{!49}
!49 = !DISubrange(count: 2)
!50 = !DIGlobalVariableExpression(var: !51, expr: !DIExpression())
!51 = distinct !DIGlobalVariable(name: "c16", scope: !2, file: !3, line: 7, type: !52, isLocal: true, isDefinition: true)
!52 = !DICompositeType(tag: DW_TAG_array_type, baseType: !53, size: 96, elements: !54)
!53 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!54 = !{!55}
!55 = !DISubrange(count: 6)
!56 = !DIGlobalVariableExpression(var: !57, expr: !DIExpression())
!57 = distinct !DIGlobalVariable(name: "c32", scope: !2, file: !3, line: 8, type: !58, isLocal: true, isDefinition: true)
!58 = !DICompositeType(tag: DW_TAG_array_type, baseType: !59, size: 192, elements: !54)
!59 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!60 = !DIGlobalVariableExpression(var: !61, expr: !DIExpression())
!61 = distinct !DIGlobalVariable(name: "c64", scope: !2, file: !3, line: 9, type: !62, isLocal: true, isDefinition: true)
!62 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 384, elements: !54)
!63 = !DICompositeType(tag: DW_TAG_array_type, baseType: !64, size: 48, elements: !54)
!64 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!65 = !{i32 7, !"Dwarf Version", i32 5}
!66 = !{i32 2, !"Debug Info Version", i32 3}
!67 = !{i32 8, !"PIC Level", i32 2}
!68 = !{i32 7, !"PIE Level", i32 2}
!69 = !{i32 7, !"uwtable", i32 2}
!70 = !{i32 7, !"frame-pointer", i32 2}
!71 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!72 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 11, type: !73, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !75)
!73 = !DISubroutineType(types: !74)
!74 = !{!8}
!75 = !{}
!76 = !DILocalVariable(name: "i", scope: !77, file: !3, line: 12, type: !8)
!77 = distinct !DILexicalBlock(scope: !72, file: !3, line: 12, column: 3)
!78 = !DILocation(line: 12, column: 12, scope: !77)
!79 = !DILocation(line: 12, column: 8, scope: !77)
!80 = !DILocation(line: 12, column: 19, scope: !81)
!81 = distinct !DILexicalBlock(scope: !77, file: !3, line: 12, column: 3)
!82 = !DILocation(line: 12, column: 21, scope: !81)
!83 = !DILocation(line: 12, column: 3, scope: !77)
!84 = !DILocalVariable(name: "a", scope: !85, file: !3, line: 13, type: !64)
!85 = distinct !DILexicalBlock(scope: !81, file: !3, line: 12, column: 31)
!86 = !DILocation(line: 13, column: 19, scope: !85)
!87 = !DILocation(line: 13, column: 26, scope: !85)
!88 = !DILocation(line: 13, column: 23, scope: !85)
!89 = !DILocalVariable(name: "b", scope: !85, file: !3, line: 13, type: !53)
!90 = !DILocation(line: 13, column: 45, scope: !85)
!91 = !DILocation(line: 13, column: 53, scope: !85)
!92 = !DILocation(line: 13, column: 49, scope: !85)
!93 = !DILocalVariable(name: "c", scope: !85, file: !3, line: 13, type: !59)
!94 = !DILocation(line: 13, column: 66, scope: !85)
!95 = !DILocation(line: 13, column: 74, scope: !85)
!96 = !DILocation(line: 13, column: 70, scope: !85)
!97 = !DILocalVariable(name: "d", scope: !85, file: !3, line: 13, type: !5)
!98 = !DILocation(line: 13, column: 97, scope: !85)
!99 = !DILocation(line: 13, column: 105, scope: !85)
!100 = !DILocation(line: 13, column: 101, scope: !85)
!101 = !DILocation(line: 14, column: 49, scope: !85)
!102 = !DILocation(line: 14, column: 30, scope: !85)
!103 = !DILocation(line: 14, column: 72, scope: !85)
!104 = !DILocation(line: 14, column: 53, scope: !85)
!105 = !DILocation(line: 14, column: 95, scope: !85)
!106 = !DILocation(line: 14, column: 76, scope: !85)
!107 = !DILocation(line: 14, column: 120, scope: !85)
!108 = !DILocation(line: 14, column: 99, scope: !85)
!109 = !DILocation(line: 14, column: 5, scope: !85)
!110 = !DILocation(line: 15, column: 9, scope: !111)
!111 = distinct !DILexicalBlock(scope: !85, file: !3, line: 15, column: 9)
!112 = !DILocation(line: 15, column: 43, scope: !111)
!113 = !DILocation(line: 15, column: 29, scope: !111)
!114 = !DILocation(line: 15, column: 61, scope: !111)
!115 = !DILocation(line: 15, column: 47, scope: !111)
!116 = !DILocation(line: 15, column: 12, scope: !111)
!117 = !DILocation(line: 16, column: 9, scope: !118)
!118 = distinct !DILexicalBlock(scope: !85, file: !3, line: 16, column: 9)
!119 = !DILocation(line: 16, column: 44, scope: !118)
!120 = !DILocation(line: 16, column: 29, scope: !118)
!121 = !DILocation(line: 16, column: 63, scope: !118)
!122 = !DILocation(line: 16, column: 48, scope: !118)
!123 = !DILocation(line: 16, column: 12, scope: !118)
!124 = !DILocation(line: 17, column: 9, scope: !125)
!125 = distinct !DILexicalBlock(scope: !85, file: !3, line: 17, column: 9)
!126 = !DILocation(line: 17, column: 43, scope: !125)
!127 = !DILocation(line: 17, column: 29, scope: !125)
!128 = !DILocation(line: 17, column: 61, scope: !125)
!129 = !DILocation(line: 17, column: 47, scope: !125)
!130 = !DILocation(line: 17, column: 12, scope: !125)
!131 = !DILocation(line: 18, column: 9, scope: !132)
!132 = distinct !DILexicalBlock(scope: !85, file: !3, line: 18, column: 9)
!133 = !DILocation(line: 18, column: 45, scope: !132)
!134 = !DILocation(line: 18, column: 29, scope: !132)
!135 = !DILocation(line: 18, column: 65, scope: !132)
!136 = !DILocation(line: 18, column: 49, scope: !132)
!137 = !DILocation(line: 18, column: 12, scope: !132)
!138 = !DILocation(line: 19, column: 54, scope: !85)
!139 = !DILocation(line: 19, column: 36, scope: !85)
!140 = !DILocation(line: 19, column: 76, scope: !85)
!141 = !DILocation(line: 19, column: 58, scope: !85)
!142 = !DILocation(line: 19, column: 118, scope: !85)
!143 = !DILocation(line: 19, column: 100, scope: !85)
!144 = !DILocation(line: 19, column: 5, scope: !85)
!145 = !DILocation(line: 20, column: 63, scope: !85)
!146 = !DILocation(line: 20, column: 41, scope: !85)
!147 = !DILocation(line: 20, column: 90, scope: !85)
!148 = !DILocation(line: 20, column: 67, scope: !85)
!149 = !DILocation(line: 20, column: 117, scope: !85)
!150 = !DILocation(line: 20, column: 94, scope: !85)
!151 = !DILocation(line: 20, column: 164, scope: !85)
!152 = !DILocation(line: 20, column: 141, scope: !85)
!153 = !DILocation(line: 20, column: 5, scope: !85)
!154 = !DILocation(line: 21, column: 60, scope: !85)
!155 = !DILocation(line: 21, column: 63, scope: !85)
!156 = !DILocation(line: 21, column: 65, scope: !85)
!157 = !DILocation(line: 21, column: 37, scope: !85)
!158 = !DILocation(line: 21, column: 95, scope: !85)
!159 = !DILocation(line: 21, column: 98, scope: !85)
!160 = !DILocation(line: 21, column: 100, scope: !85)
!161 = !DILocation(line: 21, column: 71, scope: !85)
!162 = !DILocation(line: 21, column: 149, scope: !85)
!163 = !DILocation(line: 21, column: 152, scope: !85)
!164 = !DILocation(line: 21, column: 154, scope: !85)
!165 = !DILocation(line: 21, column: 126, scope: !85)
!166 = !DILocation(line: 21, column: 5, scope: !85)
!167 = !DILocation(line: 22, column: 3, scope: !85)
!168 = !DILocation(line: 12, column: 27, scope: !81)
!169 = !DILocation(line: 12, column: 3, scope: !81)
!170 = distinct !{!170, !83, !171, !172}
!171 = !DILocation(line: 22, column: 3, scope: !77)
!172 = !{!"llvm.loop.mustprogress"}
!173 = !DILocalVariable(name: "i", scope: !174, file: !3, line: 23, type: !8)
!174 = distinct !DILexicalBlock(scope: !72, file: !3, line: 23, column: 3)
!175 = !DILocation(line: 23, column: 12, scope: !174)
!176 = !DILocation(line: 23, column: 8, scope: !174)
!177 = !DILocation(line: 23, column: 19, scope: !178)
!178 = distinct !DILexicalBlock(scope: !174, file: !3, line: 23, column: 3)
!179 = !DILocation(line: 23, column: 21, scope: !178)
!180 = !DILocation(line: 23, column: 3, scope: !174)
!181 = !DILocalVariable(name: "j", scope: !182, file: !3, line: 24, type: !8)
!182 = distinct !DILexicalBlock(scope: !183, file: !3, line: 24, column: 5)
!183 = distinct !DILexicalBlock(scope: !178, file: !3, line: 23, column: 31)
!184 = !DILocation(line: 24, column: 14, scope: !182)
!185 = !DILocation(line: 24, column: 10, scope: !182)
!186 = !DILocation(line: 24, column: 21, scope: !187)
!187 = distinct !DILexicalBlock(scope: !182, file: !3, line: 24, column: 5)
!188 = !DILocation(line: 24, column: 23, scope: !187)
!189 = !DILocation(line: 24, column: 5, scope: !182)
!190 = !DILocalVariable(name: "sa", scope: !191, file: !3, line: 25, type: !6)
!191 = distinct !DILexicalBlock(scope: !187, file: !3, line: 24, column: 33)
!192 = !DILocation(line: 25, column: 19, scope: !191)
!193 = !DILocation(line: 25, column: 40, scope: !191)
!194 = !DILocation(line: 25, column: 37, scope: !191)
!195 = !DILocalVariable(name: "sb", scope: !191, file: !3, line: 25, type: !6)
!196 = !DILocation(line: 25, column: 44, scope: !191)
!197 = !DILocation(line: 25, column: 65, scope: !191)
!198 = !DILocation(line: 25, column: 62, scope: !191)
!199 = !DILocalVariable(name: "sr", scope: !191, file: !3, line: 25, type: !6)
!200 = !DILocation(line: 25, column: 69, scope: !191)
!201 = !DILocalVariable(name: "ha", scope: !191, file: !3, line: 26, type: !7)
!202 = !DILocation(line: 26, column: 13, scope: !191)
!203 = !DILocation(line: 26, column: 29, scope: !191)
!204 = !DILocation(line: 26, column: 25, scope: !191)
!205 = !DILocalVariable(name: "hb", scope: !191, file: !3, line: 26, type: !7)
!206 = !DILocation(line: 26, column: 33, scope: !191)
!207 = !DILocation(line: 26, column: 49, scope: !191)
!208 = !DILocation(line: 26, column: 45, scope: !191)
!209 = !DILocalVariable(name: "hr", scope: !191, file: !3, line: 26, type: !7)
!210 = !DILocation(line: 26, column: 53, scope: !191)
!211 = !DILocalVariable(name: "ia", scope: !191, file: !3, line: 27, type: !8)
!212 = !DILocation(line: 27, column: 11, scope: !191)
!213 = !DILocation(line: 27, column: 25, scope: !191)
!214 = !DILocation(line: 27, column: 21, scope: !191)
!215 = !DILocalVariable(name: "ib", scope: !191, file: !3, line: 27, type: !8)
!216 = !DILocation(line: 27, column: 29, scope: !191)
!217 = !DILocation(line: 27, column: 43, scope: !191)
!218 = !DILocation(line: 27, column: 39, scope: !191)
!219 = !DILocalVariable(name: "ir", scope: !191, file: !3, line: 27, type: !8)
!220 = !DILocation(line: 27, column: 47, scope: !191)
!221 = !DILocalVariable(name: "la", scope: !191, file: !3, line: 28, type: !9)
!222 = !DILocation(line: 28, column: 17, scope: !191)
!223 = !DILocation(line: 28, column: 37, scope: !191)
!224 = !DILocation(line: 28, column: 33, scope: !191)
!225 = !DILocalVariable(name: "lb", scope: !191, file: !3, line: 28, type: !9)
!226 = !DILocation(line: 28, column: 41, scope: !191)
!227 = !DILocation(line: 28, column: 61, scope: !191)
!228 = !DILocation(line: 28, column: 57, scope: !191)
!229 = !DILocalVariable(name: "lr", scope: !191, file: !3, line: 28, type: !9)
!230 = !DILocation(line: 28, column: 65, scope: !191)
!231 = !DILocalVariable(name: "ur8", scope: !191, file: !3, line: 29, type: !64)
!232 = !DILocation(line: 29, column: 21, scope: !191)
!233 = !DILocalVariable(name: "ur16", scope: !191, file: !3, line: 29, type: !53)
!234 = !DILocation(line: 29, column: 41, scope: !191)
!235 = !DILocalVariable(name: "ur32", scope: !191, file: !3, line: 29, type: !59)
!236 = !DILocation(line: 29, column: 56, scope: !191)
!237 = !DILocalVariable(name: "ur64", scope: !191, file: !3, line: 29, type: !5)
!238 = !DILocation(line: 29, column: 81, scope: !191)
!239 = !DILocalVariable(name: "o", scope: !191, file: !3, line: 30, type: !8)
!240 = !DILocation(line: 30, column: 11, scope: !191)
!241 = !DILocation(line: 31, column: 11, scope: !191)
!242 = !DILocation(line: 31, column: 13, scope: !191)
!243 = !DILocation(line: 31, column: 42, scope: !191)
!244 = !DILocation(line: 31, column: 46, scope: !191)
!245 = !DILocation(line: 31, column: 19, scope: !191)
!246 = !DILocation(line: 31, column: 17, scope: !191)
!247 = !DILocation(line: 31, column: 9, scope: !191)
!248 = !DILocation(line: 31, column: 60, scope: !191)
!249 = !DILocation(line: 31, column: 62, scope: !191)
!250 = !DILocation(line: 31, column: 91, scope: !191)
!251 = !DILocation(line: 31, column: 95, scope: !191)
!252 = !DILocation(line: 31, column: 68, scope: !191)
!253 = !DILocation(line: 31, column: 66, scope: !191)
!254 = !DILocation(line: 31, column: 58, scope: !191)
!255 = !DILocation(line: 31, column: 109, scope: !191)
!256 = !DILocation(line: 31, column: 111, scope: !191)
!257 = !DILocation(line: 31, column: 140, scope: !191)
!258 = !DILocation(line: 31, column: 144, scope: !191)
!259 = !DILocation(line: 31, column: 117, scope: !191)
!260 = !DILocation(line: 31, column: 115, scope: !191)
!261 = !DILocation(line: 31, column: 107, scope: !191)
!262 = !DILocation(line: 32, column: 11, scope: !191)
!263 = !DILocation(line: 32, column: 13, scope: !191)
!264 = !DILocation(line: 32, column: 42, scope: !191)
!265 = !DILocation(line: 32, column: 46, scope: !191)
!266 = !DILocation(line: 32, column: 19, scope: !191)
!267 = !DILocation(line: 32, column: 17, scope: !191)
!268 = !DILocation(line: 32, column: 9, scope: !191)
!269 = !DILocation(line: 32, column: 60, scope: !191)
!270 = !DILocation(line: 32, column: 62, scope: !191)
!271 = !DILocation(line: 32, column: 91, scope: !191)
!272 = !DILocation(line: 32, column: 95, scope: !191)
!273 = !DILocation(line: 32, column: 68, scope: !191)
!274 = !DILocation(line: 32, column: 66, scope: !191)
!275 = !DILocation(line: 32, column: 58, scope: !191)
!276 = !DILocation(line: 32, column: 109, scope: !191)
!277 = !DILocation(line: 32, column: 111, scope: !191)
!278 = !DILocation(line: 32, column: 140, scope: !191)
!279 = !DILocation(line: 32, column: 144, scope: !191)
!280 = !DILocation(line: 32, column: 117, scope: !191)
!281 = !DILocation(line: 32, column: 115, scope: !191)
!282 = !DILocation(line: 32, column: 107, scope: !191)
!283 = !DILocation(line: 33, column: 11, scope: !191)
!284 = !DILocation(line: 33, column: 13, scope: !191)
!285 = !DILocation(line: 33, column: 42, scope: !191)
!286 = !DILocation(line: 33, column: 46, scope: !191)
!287 = !DILocation(line: 33, column: 19, scope: !191)
!288 = !DILocation(line: 33, column: 17, scope: !191)
!289 = !DILocation(line: 33, column: 9, scope: !191)
!290 = !DILocation(line: 33, column: 60, scope: !191)
!291 = !DILocation(line: 33, column: 62, scope: !191)
!292 = !DILocation(line: 33, column: 91, scope: !191)
!293 = !DILocation(line: 33, column: 95, scope: !191)
!294 = !DILocation(line: 33, column: 68, scope: !191)
!295 = !DILocation(line: 33, column: 66, scope: !191)
!296 = !DILocation(line: 33, column: 58, scope: !191)
!297 = !DILocation(line: 33, column: 109, scope: !191)
!298 = !DILocation(line: 33, column: 111, scope: !191)
!299 = !DILocation(line: 33, column: 140, scope: !191)
!300 = !DILocation(line: 33, column: 144, scope: !191)
!301 = !DILocation(line: 33, column: 117, scope: !191)
!302 = !DILocation(line: 33, column: 115, scope: !191)
!303 = !DILocation(line: 33, column: 107, scope: !191)
!304 = !DILocation(line: 34, column: 11, scope: !191)
!305 = !DILocation(line: 34, column: 13, scope: !191)
!306 = !DILocation(line: 34, column: 42, scope: !191)
!307 = !DILocation(line: 34, column: 46, scope: !191)
!308 = !DILocation(line: 34, column: 19, scope: !191)
!309 = !DILocation(line: 34, column: 17, scope: !191)
!310 = !DILocation(line: 34, column: 9, scope: !191)
!311 = !DILocation(line: 34, column: 60, scope: !191)
!312 = !DILocation(line: 34, column: 62, scope: !191)
!313 = !DILocation(line: 34, column: 91, scope: !191)
!314 = !DILocation(line: 34, column: 95, scope: !191)
!315 = !DILocation(line: 34, column: 68, scope: !191)
!316 = !DILocation(line: 34, column: 66, scope: !191)
!317 = !DILocation(line: 34, column: 58, scope: !191)
!318 = !DILocation(line: 34, column: 109, scope: !191)
!319 = !DILocation(line: 34, column: 111, scope: !191)
!320 = !DILocation(line: 34, column: 140, scope: !191)
!321 = !DILocation(line: 34, column: 144, scope: !191)
!322 = !DILocation(line: 34, column: 117, scope: !191)
!323 = !DILocation(line: 34, column: 115, scope: !191)
!324 = !DILocation(line: 34, column: 107, scope: !191)
!325 = !DILocation(line: 35, column: 11, scope: !191)
!326 = !DILocation(line: 35, column: 13, scope: !191)
!327 = !DILocation(line: 35, column: 45, scope: !191)
!328 = !DILocation(line: 35, column: 42, scope: !191)
!329 = !DILocation(line: 35, column: 52, scope: !191)
!330 = !DILocation(line: 35, column: 49, scope: !191)
!331 = !DILocation(line: 35, column: 19, scope: !191)
!332 = !DILocation(line: 35, column: 17, scope: !191)
!333 = !DILocation(line: 35, column: 9, scope: !191)
!334 = !DILocation(line: 35, column: 67, scope: !191)
!335 = !DILocation(line: 35, column: 69, scope: !191)
!336 = !DILocation(line: 35, column: 101, scope: !191)
!337 = !DILocation(line: 35, column: 98, scope: !191)
!338 = !DILocation(line: 35, column: 108, scope: !191)
!339 = !DILocation(line: 35, column: 105, scope: !191)
!340 = !DILocation(line: 35, column: 75, scope: !191)
!341 = !DILocation(line: 35, column: 73, scope: !191)
!342 = !DILocation(line: 35, column: 65, scope: !191)
!343 = !DILocation(line: 35, column: 123, scope: !191)
!344 = !DILocation(line: 35, column: 125, scope: !191)
!345 = !DILocation(line: 35, column: 157, scope: !191)
!346 = !DILocation(line: 35, column: 154, scope: !191)
!347 = !DILocation(line: 35, column: 164, scope: !191)
!348 = !DILocation(line: 35, column: 161, scope: !191)
!349 = !DILocation(line: 35, column: 131, scope: !191)
!350 = !DILocation(line: 35, column: 129, scope: !191)
!351 = !DILocation(line: 35, column: 121, scope: !191)
!352 = !DILocation(line: 36, column: 11, scope: !191)
!353 = !DILocation(line: 36, column: 13, scope: !191)
!354 = !DILocation(line: 36, column: 46, scope: !191)
!355 = !DILocation(line: 36, column: 42, scope: !191)
!356 = !DILocation(line: 36, column: 54, scope: !191)
!357 = !DILocation(line: 36, column: 50, scope: !191)
!358 = !DILocation(line: 36, column: 19, scope: !191)
!359 = !DILocation(line: 36, column: 17, scope: !191)
!360 = !DILocation(line: 36, column: 9, scope: !191)
!361 = !DILocation(line: 36, column: 70, scope: !191)
!362 = !DILocation(line: 36, column: 72, scope: !191)
!363 = !DILocation(line: 36, column: 105, scope: !191)
!364 = !DILocation(line: 36, column: 101, scope: !191)
!365 = !DILocation(line: 36, column: 113, scope: !191)
!366 = !DILocation(line: 36, column: 109, scope: !191)
!367 = !DILocation(line: 36, column: 78, scope: !191)
!368 = !DILocation(line: 36, column: 76, scope: !191)
!369 = !DILocation(line: 36, column: 68, scope: !191)
!370 = !DILocation(line: 36, column: 129, scope: !191)
!371 = !DILocation(line: 36, column: 131, scope: !191)
!372 = !DILocation(line: 36, column: 164, scope: !191)
!373 = !DILocation(line: 36, column: 160, scope: !191)
!374 = !DILocation(line: 36, column: 172, scope: !191)
!375 = !DILocation(line: 36, column: 168, scope: !191)
!376 = !DILocation(line: 36, column: 137, scope: !191)
!377 = !DILocation(line: 36, column: 135, scope: !191)
!378 = !DILocation(line: 36, column: 127, scope: !191)
!379 = !DILocation(line: 37, column: 11, scope: !191)
!380 = !DILocation(line: 37, column: 13, scope: !191)
!381 = !DILocation(line: 37, column: 46, scope: !191)
!382 = !DILocation(line: 37, column: 42, scope: !191)
!383 = !DILocation(line: 37, column: 54, scope: !191)
!384 = !DILocation(line: 37, column: 50, scope: !191)
!385 = !DILocation(line: 37, column: 19, scope: !191)
!386 = !DILocation(line: 37, column: 17, scope: !191)
!387 = !DILocation(line: 37, column: 9, scope: !191)
!388 = !DILocation(line: 37, column: 70, scope: !191)
!389 = !DILocation(line: 37, column: 72, scope: !191)
!390 = !DILocation(line: 37, column: 105, scope: !191)
!391 = !DILocation(line: 37, column: 101, scope: !191)
!392 = !DILocation(line: 37, column: 113, scope: !191)
!393 = !DILocation(line: 37, column: 109, scope: !191)
!394 = !DILocation(line: 37, column: 78, scope: !191)
!395 = !DILocation(line: 37, column: 76, scope: !191)
!396 = !DILocation(line: 37, column: 68, scope: !191)
!397 = !DILocation(line: 37, column: 129, scope: !191)
!398 = !DILocation(line: 37, column: 131, scope: !191)
!399 = !DILocation(line: 37, column: 164, scope: !191)
!400 = !DILocation(line: 37, column: 160, scope: !191)
!401 = !DILocation(line: 37, column: 172, scope: !191)
!402 = !DILocation(line: 37, column: 168, scope: !191)
!403 = !DILocation(line: 37, column: 137, scope: !191)
!404 = !DILocation(line: 37, column: 135, scope: !191)
!405 = !DILocation(line: 37, column: 127, scope: !191)
!406 = !DILocation(line: 38, column: 11, scope: !191)
!407 = !DILocation(line: 38, column: 13, scope: !191)
!408 = !DILocation(line: 38, column: 46, scope: !191)
!409 = !DILocation(line: 38, column: 42, scope: !191)
!410 = !DILocation(line: 38, column: 54, scope: !191)
!411 = !DILocation(line: 38, column: 50, scope: !191)
!412 = !DILocation(line: 38, column: 19, scope: !191)
!413 = !DILocation(line: 38, column: 17, scope: !191)
!414 = !DILocation(line: 38, column: 9, scope: !191)
!415 = !DILocation(line: 38, column: 70, scope: !191)
!416 = !DILocation(line: 38, column: 72, scope: !191)
!417 = !DILocation(line: 38, column: 105, scope: !191)
!418 = !DILocation(line: 38, column: 101, scope: !191)
!419 = !DILocation(line: 38, column: 113, scope: !191)
!420 = !DILocation(line: 38, column: 109, scope: !191)
!421 = !DILocation(line: 38, column: 78, scope: !191)
!422 = !DILocation(line: 38, column: 76, scope: !191)
!423 = !DILocation(line: 38, column: 68, scope: !191)
!424 = !DILocation(line: 38, column: 129, scope: !191)
!425 = !DILocation(line: 38, column: 131, scope: !191)
!426 = !DILocation(line: 38, column: 164, scope: !191)
!427 = !DILocation(line: 38, column: 160, scope: !191)
!428 = !DILocation(line: 38, column: 172, scope: !191)
!429 = !DILocation(line: 38, column: 168, scope: !191)
!430 = !DILocation(line: 38, column: 137, scope: !191)
!431 = !DILocation(line: 38, column: 135, scope: !191)
!432 = !DILocation(line: 38, column: 127, scope: !191)
!433 = !DILocation(line: 39, column: 41, scope: !191)
!434 = !DILocation(line: 39, column: 44, scope: !191)
!435 = !DILocation(line: 39, column: 49, scope: !191)
!436 = !DILocation(line: 39, column: 47, scope: !191)
!437 = !DILocation(line: 39, column: 53, scope: !191)
!438 = !DILocation(line: 39, column: 57, scope: !191)
!439 = !DILocation(line: 39, column: 61, scope: !191)
!440 = !DILocation(line: 39, column: 67, scope: !191)
!441 = !DILocation(line: 39, column: 65, scope: !191)
!442 = !DILocation(line: 39, column: 74, scope: !191)
!443 = !DILocation(line: 39, column: 72, scope: !191)
!444 = !DILocation(line: 39, column: 80, scope: !191)
!445 = !DILocation(line: 39, column: 7, scope: !191)
!446 = !DILocation(line: 40, column: 5, scope: !191)
!447 = !DILocation(line: 24, column: 29, scope: !187)
!448 = !DILocation(line: 24, column: 5, scope: !187)
!449 = distinct !{!449, !189, !450, !172}
!450 = !DILocation(line: 40, column: 5, scope: !182)
!451 = !DILocation(line: 41, column: 3, scope: !183)
!452 = !DILocation(line: 23, column: 27, scope: !178)
!453 = !DILocation(line: 23, column: 3, scope: !178)
!454 = distinct !{!454, !180, !455, !172}
!455 = !DILocation(line: 41, column: 3, scope: !174)
!456 = !DILocalVariable(name: "vals", scope: !72, file: !3, line: 42, type: !457)
!457 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 192, elements: !54)
!458 = !DILocation(line: 42, column: 7, scope: !72)
!459 = !DILocalVariable(name: "i", scope: !460, file: !3, line: 43, type: !8)
!460 = distinct !DILexicalBlock(scope: !72, file: !3, line: 43, column: 3)
!461 = !DILocation(line: 43, column: 12, scope: !460)
!462 = !DILocation(line: 43, column: 8, scope: !460)
!463 = !DILocation(line: 43, column: 19, scope: !464)
!464 = distinct !DILexicalBlock(scope: !460, file: !3, line: 43, column: 3)
!465 = !DILocation(line: 43, column: 21, scope: !464)
!466 = !DILocation(line: 43, column: 3, scope: !460)
!467 = !DILocation(line: 43, column: 73, scope: !464)
!468 = !DILocation(line: 43, column: 68, scope: !464)
!469 = !DILocation(line: 43, column: 54, scope: !464)
!470 = !DILocation(line: 43, column: 104, scope: !464)
!471 = !DILocation(line: 43, column: 99, scope: !464)
!472 = !DILocation(line: 43, column: 93, scope: !464)
!473 = !DILocation(line: 43, column: 107, scope: !464)
!474 = !DILocation(line: 43, column: 78, scope: !464)
!475 = !DILocation(line: 43, column: 145, scope: !464)
!476 = !DILocation(line: 43, column: 140, scope: !464)
!477 = !DILocation(line: 43, column: 129, scope: !464)
!478 = !DILocation(line: 43, column: 148, scope: !464)
!479 = !DILocation(line: 43, column: 113, scope: !464)
!480 = !DILocation(line: 43, column: 31, scope: !464)
!481 = !DILocation(line: 43, column: 27, scope: !464)
!482 = !DILocation(line: 43, column: 3, scope: !464)
!483 = distinct !{!483, !466, !484, !172}
!484 = !DILocation(line: 43, column: 153, scope: !460)
!485 = !DILocation(line: 44, column: 3, scope: !72)
!486 = !DILocation(line: 45, column: 3, scope: !72)
