; @source: tests/e2e/src/intrinsics/bits_sizes.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/intrinsics/bits_sizes.c'
source_filename = "tests/e2e/src/intrinsics/bits_sizes.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@c8 = internal global [6 x i8] c"\00\01\80\7F\FFZ", align 1
@c16 = internal global [6 x i16] [i16 0, i16 1, i16 -32768, i16 32767, i16 -1, i16 4660], align 2
@c32 = internal global [6 x i32] [i32 0, i32 1, i32 -2147483648, i32 2147483647, i32 -1, i32 305419896], align 16
@c64 = internal global [6 x i64] [i64 0, i64 1, i64 -9223372036854775808, i64 9223372036854775807, i64 -1, i64 81985529216486895], align 16
@.str = private unnamed_addr constant [15 x i8] c"%d %d %d %d | \00", align 1
@.str.1 = private unnamed_addr constant [7 x i8] c"%d %d \00", align 1
@.str.2 = private unnamed_addr constant [21 x i8] c"| %04x %08x %016llx \00", align 1
@.str.3 = private unnamed_addr constant [26 x i8] c"| %02x %04x %08x %016llx \00", align 1
@.str.4 = private unnamed_addr constant [21 x i8] c"| %08x %08x %016llx\0A\00", align 1
@.str.5 = private unnamed_addr constant [23 x i8] c"%x %d %d %lld %u %llu\0A\00", align 1
@__const.main.vals = private unnamed_addr constant [6 x i32] [i32 0, i32 1, i32 -1, i32 2147483647, i32 -2147483647, i32 42], align 16
@.str.6 = private unnamed_addr constant [13 x i8] c"%d %ld %lld \00", align 1
@.str.7 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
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
  store i32 0, ptr %2, align 4
  br label %28

28:                                               ; preds = %138, %0
  %29 = load i32, ptr %2, align 4
  %30 = icmp slt i32 %29, 6
  br i1 %30, label %31, label %141

31:                                               ; preds = %28
  %32 = load i32, ptr %2, align 4
  %33 = sext i32 %32 to i64
  %34 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %33
  %35 = load i8, ptr %34, align 1
  store i8 %35, ptr %3, align 1
  %36 = load i32, ptr %2, align 4
  %37 = sext i32 %36 to i64
  %38 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %37
  %39 = load i16, ptr %38, align 2
  store i16 %39, ptr %4, align 2
  %40 = load i32, ptr %2, align 4
  %41 = sext i32 %40 to i64
  %42 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %41
  %43 = load i32, ptr %42, align 4
  store i32 %43, ptr %5, align 4
  %44 = load i32, ptr %2, align 4
  %45 = sext i32 %44 to i64
  %46 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %45
  %47 = load i64, ptr %46, align 8
  store i64 %47, ptr %6, align 8
  %48 = load i8, ptr %3, align 1
  %49 = zext i8 %48 to i32
  %50 = call i32 @llvm.ctpop.i32(i32 %49)
  %51 = load i16, ptr %4, align 2
  %52 = zext i16 %51 to i32
  %53 = call i32 @llvm.ctpop.i32(i32 %52)
  %54 = load i32, ptr %5, align 4
  %55 = call i32 @llvm.ctpop.i32(i32 %54)
  %56 = load i64, ptr %6, align 8
  %57 = call i64 @llvm.ctpop.i64(i64 %56)
  %58 = trunc i64 %57 to i32
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %50, i32 noundef %53, i32 noundef %55, i32 noundef %58)
  %60 = load i8, ptr %3, align 1
  %61 = icmp ne i8 %60, 0
  br i1 %61, label %62, label %70

62:                                               ; preds = %31
  %63 = load i8, ptr %3, align 1
  %64 = zext i8 %63 to i32
  %65 = call i32 @llvm.cttz.i32(i32 %64, i1 true)
  %66 = load i8, ptr %3, align 1
  %67 = zext i8 %66 to i32
  %68 = call i32 @llvm.ctlz.i32(i32 %67, i1 true)
  %69 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %65, i32 noundef %68)
  br label %70

70:                                               ; preds = %62, %31
  %71 = load i16, ptr %4, align 2
  %72 = icmp ne i16 %71, 0
  br i1 %72, label %73, label %81

73:                                               ; preds = %70
  %74 = load i16, ptr %4, align 2
  %75 = call i16 @llvm.cttz.i16(i16 %74, i1 true)
  %76 = zext i16 %75 to i32
  %77 = load i16, ptr %4, align 2
  %78 = call i16 @llvm.ctlz.i16(i16 %77, i1 true)
  %79 = zext i16 %78 to i32
  %80 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %76, i32 noundef %79)
  br label %81

81:                                               ; preds = %73, %70
  %82 = load i32, ptr %5, align 4
  %83 = icmp ne i32 %82, 0
  br i1 %83, label %84, label %90

84:                                               ; preds = %81
  %85 = load i32, ptr %5, align 4
  %86 = call i32 @llvm.cttz.i32(i32 %85, i1 true)
  %87 = load i32, ptr %5, align 4
  %88 = call i32 @llvm.ctlz.i32(i32 %87, i1 true)
  %89 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %86, i32 noundef %88)
  br label %90

90:                                               ; preds = %84, %81
  %91 = load i64, ptr %6, align 8
  %92 = icmp ne i64 %91, 0
  br i1 %92, label %93, label %101

93:                                               ; preds = %90
  %94 = load i64, ptr %6, align 8
  %95 = call i64 @llvm.cttz.i64(i64 %94, i1 true)
  %96 = trunc i64 %95 to i32
  %97 = load i64, ptr %6, align 8
  %98 = call i64 @llvm.ctlz.i64(i64 %97, i1 true)
  %99 = trunc i64 %98 to i32
  %100 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %96, i32 noundef %99)
  br label %101

101:                                              ; preds = %93, %90
  %102 = load i16, ptr %4, align 2
  %103 = call i16 @llvm.bswap.i16(i16 %102)
  %104 = zext i16 %103 to i32
  %105 = load i32, ptr %5, align 4
  %106 = call i32 @llvm.bswap.i32(i32 %105)
  %107 = load i64, ptr %6, align 8
  %108 = call i64 @llvm.bswap.i64(i64 %107)
  %109 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %104, i32 noundef %106, i64 noundef %108)
  %110 = load i8, ptr %3, align 1
  %111 = call i8 @llvm.bitreverse.i8(i8 %110)
  %112 = zext i8 %111 to i32
  %113 = load i16, ptr %4, align 2
  %114 = call i16 @llvm.bitreverse.i16(i16 %113)
  %115 = zext i16 %114 to i32
  %116 = load i32, ptr %5, align 4
  %117 = call i32 @llvm.bitreverse.i32(i32 %116)
  %118 = load i64, ptr %6, align 8
  %119 = call i64 @llvm.bitreverse.i64(i64 %118)
  %120 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %112, i32 noundef %115, i32 noundef %117, i64 noundef %119)
  %121 = load i32, ptr %5, align 4
  %122 = load i32, ptr %2, align 4
  %123 = mul nsw i32 %122, 5
  %124 = urem i32 %123, 32
  %125 = call i32 @llvm.fshl.i32(i32 %121, i32 %121, i32 %124)
  %126 = load i32, ptr %5, align 4
  %127 = load i32, ptr %2, align 4
  %128 = mul nsw i32 %127, 7
  %129 = urem i32 %128, 32
  %130 = call i32 @llvm.fshr.i32(i32 %126, i32 %126, i32 %129)
  %131 = load i64, ptr %6, align 8
  %132 = load i32, ptr %2, align 4
  %133 = mul nsw i32 %132, 11
  %134 = sext i32 %133 to i64
  %135 = urem i64 %134, 64
  %136 = call i64 @llvm.fshl.i64(i64 %131, i64 %131, i64 %135)
  %137 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %125, i32 noundef %130, i64 noundef %136)
  br label %138

138:                                              ; preds = %101
  %139 = load i32, ptr %2, align 4
  %140 = add nsw i32 %139, 1
  store i32 %140, ptr %2, align 4
  br label %28, !llvm.loop !5

141:                                              ; preds = %28
  store i32 0, ptr %7, align 4
  br label %142

142:                                              ; preds = %491, %141
  %143 = load i32, ptr %7, align 4
  %144 = icmp slt i32 %143, 6
  br i1 %144, label %145, label %494

145:                                              ; preds = %142
  store i32 0, ptr %8, align 4
  br label %146

146:                                              ; preds = %487, %145
  %147 = load i32, ptr %8, align 4
  %148 = icmp slt i32 %147, 6
  br i1 %148, label %149, label %490

149:                                              ; preds = %146
  %150 = load i32, ptr %7, align 4
  %151 = sext i32 %150 to i64
  %152 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %151
  %153 = load i8, ptr %152, align 1
  store i8 %153, ptr %9, align 1
  %154 = load i32, ptr %8, align 4
  %155 = sext i32 %154 to i64
  %156 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %155
  %157 = load i8, ptr %156, align 1
  store i8 %157, ptr %10, align 1
  %158 = load i32, ptr %7, align 4
  %159 = sext i32 %158 to i64
  %160 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %159
  %161 = load i16, ptr %160, align 2
  store i16 %161, ptr %12, align 2
  %162 = load i32, ptr %8, align 4
  %163 = sext i32 %162 to i64
  %164 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %163
  %165 = load i16, ptr %164, align 2
  store i16 %165, ptr %13, align 2
  %166 = load i32, ptr %7, align 4
  %167 = sext i32 %166 to i64
  %168 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %167
  %169 = load i32, ptr %168, align 4
  store i32 %169, ptr %15, align 4
  %170 = load i32, ptr %8, align 4
  %171 = sext i32 %170 to i64
  %172 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %171
  %173 = load i32, ptr %172, align 4
  store i32 %173, ptr %16, align 4
  %174 = load i32, ptr %7, align 4
  %175 = sext i32 %174 to i64
  %176 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %175
  %177 = load i64, ptr %176, align 8
  store i64 %177, ptr %18, align 8
  %178 = load i32, ptr %8, align 4
  %179 = sext i32 %178 to i64
  %180 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %179
  %181 = load i64, ptr %180, align 8
  store i64 %181, ptr %19, align 8
  store i32 0, ptr %25, align 4
  %182 = load i32, ptr %25, align 4
  %183 = mul nsw i32 %182, 2
  %184 = load i8, ptr %9, align 1
  %185 = load i8, ptr %10, align 1
  %186 = call { i8, i1 } @llvm.sadd.with.overflow.i8(i8 %184, i8 %185)
  %187 = extractvalue { i8, i1 } %186, 1
  %188 = extractvalue { i8, i1 } %186, 0
  store i8 %188, ptr %11, align 1
  %189 = zext i1 %187 to i32
  %190 = add nsw i32 %183, %189
  store i32 %190, ptr %25, align 4
  %191 = load i32, ptr %25, align 4
  %192 = mul nsw i32 %191, 2
  %193 = load i8, ptr %9, align 1
  %194 = load i8, ptr %10, align 1
  %195 = call { i8, i1 } @llvm.ssub.with.overflow.i8(i8 %193, i8 %194)
  %196 = extractvalue { i8, i1 } %195, 1
  %197 = extractvalue { i8, i1 } %195, 0
  store i8 %197, ptr %11, align 1
  %198 = zext i1 %196 to i32
  %199 = add nsw i32 %192, %198
  store i32 %199, ptr %25, align 4
  %200 = load i32, ptr %25, align 4
  %201 = mul nsw i32 %200, 2
  %202 = load i8, ptr %9, align 1
  %203 = load i8, ptr %10, align 1
  %204 = call { i8, i1 } @llvm.smul.with.overflow.i8(i8 %202, i8 %203)
  %205 = extractvalue { i8, i1 } %204, 1
  %206 = extractvalue { i8, i1 } %204, 0
  store i8 %206, ptr %11, align 1
  %207 = zext i1 %205 to i32
  %208 = add nsw i32 %201, %207
  store i32 %208, ptr %25, align 4
  %209 = load i32, ptr %25, align 4
  %210 = mul nsw i32 %209, 2
  %211 = load i16, ptr %12, align 2
  %212 = load i16, ptr %13, align 2
  %213 = call { i16, i1 } @llvm.sadd.with.overflow.i16(i16 %211, i16 %212)
  %214 = extractvalue { i16, i1 } %213, 1
  %215 = extractvalue { i16, i1 } %213, 0
  store i16 %215, ptr %14, align 2
  %216 = zext i1 %214 to i32
  %217 = add nsw i32 %210, %216
  store i32 %217, ptr %25, align 4
  %218 = load i32, ptr %25, align 4
  %219 = mul nsw i32 %218, 2
  %220 = load i16, ptr %12, align 2
  %221 = load i16, ptr %13, align 2
  %222 = call { i16, i1 } @llvm.ssub.with.overflow.i16(i16 %220, i16 %221)
  %223 = extractvalue { i16, i1 } %222, 1
  %224 = extractvalue { i16, i1 } %222, 0
  store i16 %224, ptr %14, align 2
  %225 = zext i1 %223 to i32
  %226 = add nsw i32 %219, %225
  store i32 %226, ptr %25, align 4
  %227 = load i32, ptr %25, align 4
  %228 = mul nsw i32 %227, 2
  %229 = load i16, ptr %12, align 2
  %230 = load i16, ptr %13, align 2
  %231 = call { i16, i1 } @llvm.smul.with.overflow.i16(i16 %229, i16 %230)
  %232 = extractvalue { i16, i1 } %231, 1
  %233 = extractvalue { i16, i1 } %231, 0
  store i16 %233, ptr %14, align 2
  %234 = zext i1 %232 to i32
  %235 = add nsw i32 %228, %234
  store i32 %235, ptr %25, align 4
  %236 = load i32, ptr %25, align 4
  %237 = mul nsw i32 %236, 2
  %238 = load i32, ptr %15, align 4
  %239 = load i32, ptr %16, align 4
  %240 = call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %238, i32 %239)
  %241 = extractvalue { i32, i1 } %240, 1
  %242 = extractvalue { i32, i1 } %240, 0
  store i32 %242, ptr %17, align 4
  %243 = zext i1 %241 to i32
  %244 = add nsw i32 %237, %243
  store i32 %244, ptr %25, align 4
  %245 = load i32, ptr %25, align 4
  %246 = mul nsw i32 %245, 2
  %247 = load i32, ptr %15, align 4
  %248 = load i32, ptr %16, align 4
  %249 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %247, i32 %248)
  %250 = extractvalue { i32, i1 } %249, 1
  %251 = extractvalue { i32, i1 } %249, 0
  store i32 %251, ptr %17, align 4
  %252 = zext i1 %250 to i32
  %253 = add nsw i32 %246, %252
  store i32 %253, ptr %25, align 4
  %254 = load i32, ptr %25, align 4
  %255 = mul nsw i32 %254, 2
  %256 = load i32, ptr %15, align 4
  %257 = load i32, ptr %16, align 4
  %258 = call { i32, i1 } @llvm.smul.with.overflow.i32(i32 %256, i32 %257)
  %259 = extractvalue { i32, i1 } %258, 1
  %260 = extractvalue { i32, i1 } %258, 0
  store i32 %260, ptr %17, align 4
  %261 = zext i1 %259 to i32
  %262 = add nsw i32 %255, %261
  store i32 %262, ptr %25, align 4
  %263 = load i32, ptr %25, align 4
  %264 = mul nsw i32 %263, 2
  %265 = load i64, ptr %18, align 8
  %266 = load i64, ptr %19, align 8
  %267 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %265, i64 %266)
  %268 = extractvalue { i64, i1 } %267, 1
  %269 = extractvalue { i64, i1 } %267, 0
  store i64 %269, ptr %20, align 8
  %270 = zext i1 %268 to i32
  %271 = add nsw i32 %264, %270
  store i32 %271, ptr %25, align 4
  %272 = load i32, ptr %25, align 4
  %273 = mul nsw i32 %272, 2
  %274 = load i64, ptr %18, align 8
  %275 = load i64, ptr %19, align 8
  %276 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %274, i64 %275)
  %277 = extractvalue { i64, i1 } %276, 1
  %278 = extractvalue { i64, i1 } %276, 0
  store i64 %278, ptr %20, align 8
  %279 = zext i1 %277 to i32
  %280 = add nsw i32 %273, %279
  store i32 %280, ptr %25, align 4
  %281 = load i32, ptr %25, align 4
  %282 = mul nsw i32 %281, 2
  %283 = load i64, ptr %18, align 8
  %284 = load i64, ptr %19, align 8
  %285 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %283, i64 %284)
  %286 = extractvalue { i64, i1 } %285, 1
  %287 = extractvalue { i64, i1 } %285, 0
  store i64 %287, ptr %20, align 8
  %288 = zext i1 %286 to i32
  %289 = add nsw i32 %282, %288
  store i32 %289, ptr %25, align 4
  %290 = load i32, ptr %25, align 4
  %291 = mul nsw i32 %290, 2
  %292 = load i32, ptr %7, align 4
  %293 = sext i32 %292 to i64
  %294 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %293
  %295 = load i8, ptr %294, align 1
  %296 = load i32, ptr %8, align 4
  %297 = sext i32 %296 to i64
  %298 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %297
  %299 = load i8, ptr %298, align 1
  %300 = call { i8, i1 } @llvm.uadd.with.overflow.i8(i8 %295, i8 %299)
  %301 = extractvalue { i8, i1 } %300, 1
  %302 = extractvalue { i8, i1 } %300, 0
  store i8 %302, ptr %21, align 1
  %303 = zext i1 %301 to i32
  %304 = add nsw i32 %291, %303
  store i32 %304, ptr %25, align 4
  %305 = load i32, ptr %25, align 4
  %306 = mul nsw i32 %305, 2
  %307 = load i32, ptr %7, align 4
  %308 = sext i32 %307 to i64
  %309 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %308
  %310 = load i8, ptr %309, align 1
  %311 = load i32, ptr %8, align 4
  %312 = sext i32 %311 to i64
  %313 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %312
  %314 = load i8, ptr %313, align 1
  %315 = call { i8, i1 } @llvm.usub.with.overflow.i8(i8 %310, i8 %314)
  %316 = extractvalue { i8, i1 } %315, 1
  %317 = extractvalue { i8, i1 } %315, 0
  store i8 %317, ptr %21, align 1
  %318 = zext i1 %316 to i32
  %319 = add nsw i32 %306, %318
  store i32 %319, ptr %25, align 4
  %320 = load i32, ptr %25, align 4
  %321 = mul nsw i32 %320, 2
  %322 = load i32, ptr %7, align 4
  %323 = sext i32 %322 to i64
  %324 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %323
  %325 = load i8, ptr %324, align 1
  %326 = load i32, ptr %8, align 4
  %327 = sext i32 %326 to i64
  %328 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %327
  %329 = load i8, ptr %328, align 1
  %330 = call { i8, i1 } @llvm.umul.with.overflow.i8(i8 %325, i8 %329)
  %331 = extractvalue { i8, i1 } %330, 1
  %332 = extractvalue { i8, i1 } %330, 0
  store i8 %332, ptr %21, align 1
  %333 = zext i1 %331 to i32
  %334 = add nsw i32 %321, %333
  store i32 %334, ptr %25, align 4
  %335 = load i32, ptr %25, align 4
  %336 = mul nsw i32 %335, 2
  %337 = load i32, ptr %7, align 4
  %338 = sext i32 %337 to i64
  %339 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %338
  %340 = load i16, ptr %339, align 2
  %341 = load i32, ptr %8, align 4
  %342 = sext i32 %341 to i64
  %343 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %342
  %344 = load i16, ptr %343, align 2
  %345 = call { i16, i1 } @llvm.uadd.with.overflow.i16(i16 %340, i16 %344)
  %346 = extractvalue { i16, i1 } %345, 1
  %347 = extractvalue { i16, i1 } %345, 0
  store i16 %347, ptr %22, align 2
  %348 = zext i1 %346 to i32
  %349 = add nsw i32 %336, %348
  store i32 %349, ptr %25, align 4
  %350 = load i32, ptr %25, align 4
  %351 = mul nsw i32 %350, 2
  %352 = load i32, ptr %7, align 4
  %353 = sext i32 %352 to i64
  %354 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %353
  %355 = load i16, ptr %354, align 2
  %356 = load i32, ptr %8, align 4
  %357 = sext i32 %356 to i64
  %358 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %357
  %359 = load i16, ptr %358, align 2
  %360 = call { i16, i1 } @llvm.usub.with.overflow.i16(i16 %355, i16 %359)
  %361 = extractvalue { i16, i1 } %360, 1
  %362 = extractvalue { i16, i1 } %360, 0
  store i16 %362, ptr %22, align 2
  %363 = zext i1 %361 to i32
  %364 = add nsw i32 %351, %363
  store i32 %364, ptr %25, align 4
  %365 = load i32, ptr %25, align 4
  %366 = mul nsw i32 %365, 2
  %367 = load i32, ptr %7, align 4
  %368 = sext i32 %367 to i64
  %369 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %368
  %370 = load i16, ptr %369, align 2
  %371 = load i32, ptr %8, align 4
  %372 = sext i32 %371 to i64
  %373 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %372
  %374 = load i16, ptr %373, align 2
  %375 = call { i16, i1 } @llvm.umul.with.overflow.i16(i16 %370, i16 %374)
  %376 = extractvalue { i16, i1 } %375, 1
  %377 = extractvalue { i16, i1 } %375, 0
  store i16 %377, ptr %22, align 2
  %378 = zext i1 %376 to i32
  %379 = add nsw i32 %366, %378
  store i32 %379, ptr %25, align 4
  %380 = load i32, ptr %25, align 4
  %381 = mul nsw i32 %380, 2
  %382 = load i32, ptr %7, align 4
  %383 = sext i32 %382 to i64
  %384 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %383
  %385 = load i32, ptr %384, align 4
  %386 = load i32, ptr %8, align 4
  %387 = sext i32 %386 to i64
  %388 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %387
  %389 = load i32, ptr %388, align 4
  %390 = call { i32, i1 } @llvm.uadd.with.overflow.i32(i32 %385, i32 %389)
  %391 = extractvalue { i32, i1 } %390, 1
  %392 = extractvalue { i32, i1 } %390, 0
  store i32 %392, ptr %23, align 4
  %393 = zext i1 %391 to i32
  %394 = add nsw i32 %381, %393
  store i32 %394, ptr %25, align 4
  %395 = load i32, ptr %25, align 4
  %396 = mul nsw i32 %395, 2
  %397 = load i32, ptr %7, align 4
  %398 = sext i32 %397 to i64
  %399 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %398
  %400 = load i32, ptr %399, align 4
  %401 = load i32, ptr %8, align 4
  %402 = sext i32 %401 to i64
  %403 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %402
  %404 = load i32, ptr %403, align 4
  %405 = call { i32, i1 } @llvm.usub.with.overflow.i32(i32 %400, i32 %404)
  %406 = extractvalue { i32, i1 } %405, 1
  %407 = extractvalue { i32, i1 } %405, 0
  store i32 %407, ptr %23, align 4
  %408 = zext i1 %406 to i32
  %409 = add nsw i32 %396, %408
  store i32 %409, ptr %25, align 4
  %410 = load i32, ptr %25, align 4
  %411 = mul nsw i32 %410, 2
  %412 = load i32, ptr %7, align 4
  %413 = sext i32 %412 to i64
  %414 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %413
  %415 = load i32, ptr %414, align 4
  %416 = load i32, ptr %8, align 4
  %417 = sext i32 %416 to i64
  %418 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %417
  %419 = load i32, ptr %418, align 4
  %420 = call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %415, i32 %419)
  %421 = extractvalue { i32, i1 } %420, 1
  %422 = extractvalue { i32, i1 } %420, 0
  store i32 %422, ptr %23, align 4
  %423 = zext i1 %421 to i32
  %424 = add nsw i32 %411, %423
  store i32 %424, ptr %25, align 4
  %425 = load i32, ptr %25, align 4
  %426 = mul nsw i32 %425, 2
  %427 = load i32, ptr %7, align 4
  %428 = sext i32 %427 to i64
  %429 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %428
  %430 = load i64, ptr %429, align 8
  %431 = load i32, ptr %8, align 4
  %432 = sext i32 %431 to i64
  %433 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %432
  %434 = load i64, ptr %433, align 8
  %435 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %430, i64 %434)
  %436 = extractvalue { i64, i1 } %435, 1
  %437 = extractvalue { i64, i1 } %435, 0
  store i64 %437, ptr %24, align 8
  %438 = zext i1 %436 to i32
  %439 = add nsw i32 %426, %438
  store i32 %439, ptr %25, align 4
  %440 = load i32, ptr %25, align 4
  %441 = mul nsw i32 %440, 2
  %442 = load i32, ptr %7, align 4
  %443 = sext i32 %442 to i64
  %444 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %443
  %445 = load i64, ptr %444, align 8
  %446 = load i32, ptr %8, align 4
  %447 = sext i32 %446 to i64
  %448 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %447
  %449 = load i64, ptr %448, align 8
  %450 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %445, i64 %449)
  %451 = extractvalue { i64, i1 } %450, 1
  %452 = extractvalue { i64, i1 } %450, 0
  store i64 %452, ptr %24, align 8
  %453 = zext i1 %451 to i32
  %454 = add nsw i32 %441, %453
  store i32 %454, ptr %25, align 4
  %455 = load i32, ptr %25, align 4
  %456 = mul nsw i32 %455, 2
  %457 = load i32, ptr %7, align 4
  %458 = sext i32 %457 to i64
  %459 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %458
  %460 = load i64, ptr %459, align 8
  %461 = load i32, ptr %8, align 4
  %462 = sext i32 %461 to i64
  %463 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %462
  %464 = load i64, ptr %463, align 8
  %465 = call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %460, i64 %464)
  %466 = extractvalue { i64, i1 } %465, 1
  %467 = extractvalue { i64, i1 } %465, 0
  store i64 %467, ptr %24, align 8
  %468 = zext i1 %466 to i32
  %469 = add nsw i32 %456, %468
  store i32 %469, ptr %25, align 4
  %470 = load i32, ptr %25, align 4
  %471 = load i8, ptr %11, align 1
  %472 = sext i8 %471 to i32
  %473 = load i16, ptr %14, align 2
  %474 = sext i16 %473 to i32
  %475 = add nsw i32 %472, %474
  %476 = load i32, ptr %17, align 4
  %477 = load i64, ptr %20, align 8
  %478 = load i8, ptr %21, align 1
  %479 = zext i8 %478 to i32
  %480 = load i16, ptr %22, align 2
  %481 = zext i16 %480 to i32
  %482 = add nsw i32 %479, %481
  %483 = load i32, ptr %23, align 4
  %484 = add i32 %482, %483
  %485 = load i64, ptr %24, align 8
  %486 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %470, i32 noundef %475, i32 noundef %476, i64 noundef %477, i32 noundef %484, i64 noundef %485)
  br label %487

487:                                              ; preds = %149
  %488 = load i32, ptr %8, align 4
  %489 = add nsw i32 %488, 1
  store i32 %489, ptr %8, align 4
  br label %146, !llvm.loop !7

490:                                              ; preds = %146
  br label %491

491:                                              ; preds = %490
  %492 = load i32, ptr %7, align 4
  %493 = add nsw i32 %492, 1
  store i32 %493, ptr %7, align 4
  br label %142, !llvm.loop !8

494:                                              ; preds = %142
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %26, ptr align 16 @__const.main.vals, i64 24, i1 false)
  store i32 0, ptr %27, align 4
  br label %495

495:                                              ; preds = %519, %494
  %496 = load i32, ptr %27, align 4
  %497 = icmp slt i32 %496, 6
  br i1 %497, label %498, label %522

498:                                              ; preds = %495
  %499 = load i32, ptr %27, align 4
  %500 = sext i32 %499 to i64
  %501 = getelementptr inbounds [6 x i32], ptr %26, i64 0, i64 %500
  %502 = load i32, ptr %501, align 4
  %503 = call i32 @llvm.abs.i32(i32 %502, i1 true)
  %504 = load i32, ptr %27, align 4
  %505 = sext i32 %504 to i64
  %506 = getelementptr inbounds [6 x i32], ptr %26, i64 0, i64 %505
  %507 = load i32, ptr %506, align 4
  %508 = sext i32 %507 to i64
  %509 = mul nsw i64 %508, 3
  %510 = call i64 @llvm.abs.i64(i64 %509, i1 true)
  %511 = load i32, ptr %27, align 4
  %512 = sext i32 %511 to i64
  %513 = getelementptr inbounds [6 x i32], ptr %26, i64 0, i64 %512
  %514 = load i32, ptr %513, align 4
  %515 = sext i32 %514 to i64
  %516 = mul nsw i64 %515, -5
  %517 = call i64 @llvm.abs.i64(i64 %516, i1 true)
  %518 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %503, i64 noundef %510, i64 noundef %517)
  br label %519

519:                                              ; preds = %498
  %520 = load i32, ptr %27, align 4
  %521 = add nsw i32 %520, 1
  store i32 %521, ptr %27, align 4
  br label %495, !llvm.loop !9

522:                                              ; preds = %495
  %523 = call i32 (ptr, ...) @printf(ptr noundef @.str.7)
  ret i32 0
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

!llvm.module.flags = !{!0, !1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{i32 7, !"frame-pointer", i32 2}
!4 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!5 = distinct !{!5, !6}
!6 = !{!"llvm.loop.mustprogress"}
!7 = distinct !{!7, !6}
!8 = distinct !{!8, !6}
!9 = distinct !{!9, !6}
