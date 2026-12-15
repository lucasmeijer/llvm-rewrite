; @source: tests/e2e/src/intrinsics/bits_sizes.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i8, align 1
  %4 = alloca i16, align 2
  %5 = alloca i32, align 4
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i8, align 1
  %11 = alloca i8, align 1
  %12 = alloca i8, align 1
  %13 = alloca i16, align 2
  %14 = alloca i16, align 2
  %15 = alloca i16, align 2
  %16 = alloca i32, align 4
  %17 = alloca i32, align 4
  %18 = alloca i32, align 4
  %19 = alloca i64, align 8
  %20 = alloca i64, align 8
  %21 = alloca i64, align 8
  %22 = alloca i8, align 1
  %23 = alloca i16, align 2
  %24 = alloca i32, align 4
  %25 = alloca i64, align 8
  %26 = alloca i32, align 4
  %27 = alloca [6 x i32], align 16
  %28 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5
  store i32 0, ptr %2, align 4, !tbaa !9
  br label %29

29:                                               ; preds = %140, %0
  %30 = load i32, ptr %2, align 4, !tbaa !9
  %31 = icmp slt i32 %30, 6
  br i1 %31, label %33, label %32

32:                                               ; preds = %29
  call void @llvm.lifetime.end.p0(ptr %2) #5
  br label %143

33:                                               ; preds = %29
  call void @llvm.lifetime.start.p0(ptr %3) #5
  %34 = load i32, ptr %2, align 4, !tbaa !9
  %35 = sext i32 %34 to i64
  %36 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %35
  %37 = load i8, ptr %36, align 1, !tbaa !10
  store i8 %37, ptr %3, align 1, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %4) #5
  %38 = load i32, ptr %2, align 4, !tbaa !9
  %39 = sext i32 %38 to i64
  %40 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %39
  %41 = load i16, ptr %40, align 2, !tbaa !11
  store i16 %41, ptr %4, align 2, !tbaa !11
  call void @llvm.lifetime.start.p0(ptr %5) #5
  %42 = load i32, ptr %2, align 4, !tbaa !9
  %43 = sext i32 %42 to i64
  %44 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %43
  %45 = load i32, ptr %44, align 4, !tbaa !9
  store i32 %45, ptr %5, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %6) #5
  %46 = load i32, ptr %2, align 4, !tbaa !9
  %47 = sext i32 %46 to i64
  %48 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %47
  %49 = load i64, ptr %48, align 8, !tbaa !13
  store i64 %49, ptr %6, align 8, !tbaa !13
  %50 = load i8, ptr %3, align 1, !tbaa !10
  %51 = zext i8 %50 to i32
  %52 = call i32 @llvm.ctpop.i32(i32 %51)
  %53 = load i16, ptr %4, align 2, !tbaa !11
  %54 = zext i16 %53 to i32
  %55 = call i32 @llvm.ctpop.i32(i32 %54)
  %56 = load i32, ptr %5, align 4, !tbaa !9
  %57 = call i32 @llvm.ctpop.i32(i32 %56)
  %58 = load i64, ptr %6, align 8, !tbaa !13
  %59 = call i64 @llvm.ctpop.i64(i64 %58)
  %60 = trunc i64 %59 to i32
  %61 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %52, i32 noundef %55, i32 noundef %57, i32 noundef %60)
  %62 = load i8, ptr %3, align 1, !tbaa !10
  %63 = icmp ne i8 %62, 0
  br i1 %63, label %64, label %72

64:                                               ; preds = %33
  %65 = load i8, ptr %3, align 1, !tbaa !10
  %66 = zext i8 %65 to i32
  %67 = call i32 @llvm.cttz.i32(i32 %66, i1 true)
  %68 = load i8, ptr %3, align 1, !tbaa !10
  %69 = zext i8 %68 to i32
  %70 = call i32 @llvm.ctlz.i32(i32 %69, i1 true)
  %71 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %67, i32 noundef %70)
  br label %72

72:                                               ; preds = %64, %33
  %73 = load i16, ptr %4, align 2, !tbaa !11
  %74 = icmp ne i16 %73, 0
  br i1 %74, label %75, label %83

75:                                               ; preds = %72
  %76 = load i16, ptr %4, align 2, !tbaa !11
  %77 = call i16 @llvm.cttz.i16(i16 %76, i1 true)
  %78 = zext i16 %77 to i32
  %79 = load i16, ptr %4, align 2, !tbaa !11
  %80 = call i16 @llvm.ctlz.i16(i16 %79, i1 true)
  %81 = zext i16 %80 to i32
  %82 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %78, i32 noundef %81)
  br label %83

83:                                               ; preds = %75, %72
  %84 = load i32, ptr %5, align 4, !tbaa !9
  %85 = icmp ne i32 %84, 0
  br i1 %85, label %86, label %92

86:                                               ; preds = %83
  %87 = load i32, ptr %5, align 4, !tbaa !9
  %88 = call i32 @llvm.cttz.i32(i32 %87, i1 true)
  %89 = load i32, ptr %5, align 4, !tbaa !9
  %90 = call i32 @llvm.ctlz.i32(i32 %89, i1 true)
  %91 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %88, i32 noundef %90)
  br label %92

92:                                               ; preds = %86, %83
  %93 = load i64, ptr %6, align 8, !tbaa !13
  %94 = icmp ne i64 %93, 0
  br i1 %94, label %95, label %103

95:                                               ; preds = %92
  %96 = load i64, ptr %6, align 8, !tbaa !13
  %97 = call i64 @llvm.cttz.i64(i64 %96, i1 true)
  %98 = trunc i64 %97 to i32
  %99 = load i64, ptr %6, align 8, !tbaa !13
  %100 = call i64 @llvm.ctlz.i64(i64 %99, i1 true)
  %101 = trunc i64 %100 to i32
  %102 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %98, i32 noundef %101)
  br label %103

103:                                              ; preds = %95, %92
  %104 = load i16, ptr %4, align 2, !tbaa !11
  %105 = call i16 @llvm.bswap.i16(i16 %104)
  %106 = zext i16 %105 to i32
  %107 = load i32, ptr %5, align 4, !tbaa !9
  %108 = call i32 @llvm.bswap.i32(i32 %107)
  %109 = load i64, ptr %6, align 8, !tbaa !13
  %110 = call i64 @llvm.bswap.i64(i64 %109)
  %111 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %106, i32 noundef %108, i64 noundef %110)
  %112 = load i8, ptr %3, align 1, !tbaa !10
  %113 = call i8 @llvm.bitreverse.i8(i8 %112)
  %114 = zext i8 %113 to i32
  %115 = load i16, ptr %4, align 2, !tbaa !11
  %116 = call i16 @llvm.bitreverse.i16(i16 %115)
  %117 = zext i16 %116 to i32
  %118 = load i32, ptr %5, align 4, !tbaa !9
  %119 = call i32 @llvm.bitreverse.i32(i32 %118)
  %120 = load i64, ptr %6, align 8, !tbaa !13
  %121 = call i64 @llvm.bitreverse.i64(i64 %120)
  %122 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %114, i32 noundef %117, i32 noundef %119, i64 noundef %121)
  %123 = load i32, ptr %5, align 4, !tbaa !9
  %124 = load i32, ptr %2, align 4, !tbaa !9
  %125 = mul nsw i32 %124, 5
  %126 = urem i32 %125, 32
  %127 = call i32 @llvm.fshl.i32(i32 %123, i32 %123, i32 %126)
  %128 = load i32, ptr %5, align 4, !tbaa !9
  %129 = load i32, ptr %2, align 4, !tbaa !9
  %130 = mul nsw i32 %129, 7
  %131 = urem i32 %130, 32
  %132 = call i32 @llvm.fshr.i32(i32 %128, i32 %128, i32 %131)
  %133 = load i64, ptr %6, align 8, !tbaa !13
  %134 = load i32, ptr %2, align 4, !tbaa !9
  %135 = mul nsw i32 %134, 11
  %136 = sext i32 %135 to i64
  %137 = urem i64 %136, 64
  %138 = call i64 @llvm.fshl.i64(i64 %133, i64 %133, i64 %137)
  %139 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %127, i32 noundef %132, i64 noundef %138)
  call void @llvm.lifetime.end.p0(ptr %6) #5
  call void @llvm.lifetime.end.p0(ptr %5) #5
  call void @llvm.lifetime.end.p0(ptr %4) #5
  call void @llvm.lifetime.end.p0(ptr %3) #5
  br label %140

140:                                              ; preds = %103
  %141 = load i32, ptr %2, align 4, !tbaa !9
  %142 = add nsw i32 %141, 1
  store i32 %142, ptr %2, align 4, !tbaa !9
  br label %29, !llvm.loop !15

143:                                              ; preds = %32
  call void @llvm.lifetime.start.p0(ptr %7) #5
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %144

144:                                              ; preds = %495, %143
  %145 = load i32, ptr %7, align 4, !tbaa !9
  %146 = icmp slt i32 %145, 6
  br i1 %146, label %148, label %147

147:                                              ; preds = %144
  store i32 5, ptr %8, align 4
  call void @llvm.lifetime.end.p0(ptr %7) #5
  br label %498

148:                                              ; preds = %144
  call void @llvm.lifetime.start.p0(ptr %9) #5
  store i32 0, ptr %9, align 4, !tbaa !9
  br label %149

149:                                              ; preds = %491, %148
  %150 = load i32, ptr %9, align 4, !tbaa !9
  %151 = icmp slt i32 %150, 6
  br i1 %151, label %153, label %152

152:                                              ; preds = %149
  store i32 8, ptr %8, align 4
  call void @llvm.lifetime.end.p0(ptr %9) #5
  br label %494

153:                                              ; preds = %149
  call void @llvm.lifetime.start.p0(ptr %10) #5
  %154 = load i32, ptr %7, align 4, !tbaa !9
  %155 = sext i32 %154 to i64
  %156 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %155
  %157 = load i8, ptr %156, align 1, !tbaa !10
  store i8 %157, ptr %10, align 1, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %11) #5
  %158 = load i32, ptr %9, align 4, !tbaa !9
  %159 = sext i32 %158 to i64
  %160 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %159
  %161 = load i8, ptr %160, align 1, !tbaa !10
  store i8 %161, ptr %11, align 1, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %12) #5
  call void @llvm.lifetime.start.p0(ptr %13) #5
  %162 = load i32, ptr %7, align 4, !tbaa !9
  %163 = sext i32 %162 to i64
  %164 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %163
  %165 = load i16, ptr %164, align 2, !tbaa !11
  store i16 %165, ptr %13, align 2, !tbaa !11
  call void @llvm.lifetime.start.p0(ptr %14) #5
  %166 = load i32, ptr %9, align 4, !tbaa !9
  %167 = sext i32 %166 to i64
  %168 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %167
  %169 = load i16, ptr %168, align 2, !tbaa !11
  store i16 %169, ptr %14, align 2, !tbaa !11
  call void @llvm.lifetime.start.p0(ptr %15) #5
  call void @llvm.lifetime.start.p0(ptr %16) #5
  %170 = load i32, ptr %7, align 4, !tbaa !9
  %171 = sext i32 %170 to i64
  %172 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %171
  %173 = load i32, ptr %172, align 4, !tbaa !9
  store i32 %173, ptr %16, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %17) #5
  %174 = load i32, ptr %9, align 4, !tbaa !9
  %175 = sext i32 %174 to i64
  %176 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %175
  %177 = load i32, ptr %176, align 4, !tbaa !9
  store i32 %177, ptr %17, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %18) #5
  call void @llvm.lifetime.start.p0(ptr %19) #5
  %178 = load i32, ptr %7, align 4, !tbaa !9
  %179 = sext i32 %178 to i64
  %180 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %179
  %181 = load i64, ptr %180, align 8, !tbaa !13
  store i64 %181, ptr %19, align 8, !tbaa !13
  call void @llvm.lifetime.start.p0(ptr %20) #5
  %182 = load i32, ptr %9, align 4, !tbaa !9
  %183 = sext i32 %182 to i64
  %184 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %183
  %185 = load i64, ptr %184, align 8, !tbaa !13
  store i64 %185, ptr %20, align 8, !tbaa !13
  call void @llvm.lifetime.start.p0(ptr %21) #5
  call void @llvm.lifetime.start.p0(ptr %22) #5
  call void @llvm.lifetime.start.p0(ptr %23) #5
  call void @llvm.lifetime.start.p0(ptr %24) #5
  call void @llvm.lifetime.start.p0(ptr %25) #5
  call void @llvm.lifetime.start.p0(ptr %26) #5
  store i32 0, ptr %26, align 4, !tbaa !9
  %186 = load i32, ptr %26, align 4, !tbaa !9
  %187 = mul nsw i32 %186, 2
  %188 = load i8, ptr %10, align 1, !tbaa !10
  %189 = load i8, ptr %11, align 1, !tbaa !10
  %190 = call { i8, i1 } @llvm.sadd.with.overflow.i8(i8 %188, i8 %189)
  %191 = extractvalue { i8, i1 } %190, 1
  %192 = extractvalue { i8, i1 } %190, 0
  store i8 %192, ptr %12, align 1
  %193 = zext i1 %191 to i32
  %194 = add nsw i32 %187, %193
  store i32 %194, ptr %26, align 4, !tbaa !9
  %195 = load i32, ptr %26, align 4, !tbaa !9
  %196 = mul nsw i32 %195, 2
  %197 = load i8, ptr %10, align 1, !tbaa !10
  %198 = load i8, ptr %11, align 1, !tbaa !10
  %199 = call { i8, i1 } @llvm.ssub.with.overflow.i8(i8 %197, i8 %198)
  %200 = extractvalue { i8, i1 } %199, 1
  %201 = extractvalue { i8, i1 } %199, 0
  store i8 %201, ptr %12, align 1
  %202 = zext i1 %200 to i32
  %203 = add nsw i32 %196, %202
  store i32 %203, ptr %26, align 4, !tbaa !9
  %204 = load i32, ptr %26, align 4, !tbaa !9
  %205 = mul nsw i32 %204, 2
  %206 = load i8, ptr %10, align 1, !tbaa !10
  %207 = load i8, ptr %11, align 1, !tbaa !10
  %208 = call { i8, i1 } @llvm.smul.with.overflow.i8(i8 %206, i8 %207)
  %209 = extractvalue { i8, i1 } %208, 1
  %210 = extractvalue { i8, i1 } %208, 0
  store i8 %210, ptr %12, align 1
  %211 = zext i1 %209 to i32
  %212 = add nsw i32 %205, %211
  store i32 %212, ptr %26, align 4, !tbaa !9
  %213 = load i32, ptr %26, align 4, !tbaa !9
  %214 = mul nsw i32 %213, 2
  %215 = load i16, ptr %13, align 2, !tbaa !11
  %216 = load i16, ptr %14, align 2, !tbaa !11
  %217 = call { i16, i1 } @llvm.sadd.with.overflow.i16(i16 %215, i16 %216)
  %218 = extractvalue { i16, i1 } %217, 1
  %219 = extractvalue { i16, i1 } %217, 0
  store i16 %219, ptr %15, align 2
  %220 = zext i1 %218 to i32
  %221 = add nsw i32 %214, %220
  store i32 %221, ptr %26, align 4, !tbaa !9
  %222 = load i32, ptr %26, align 4, !tbaa !9
  %223 = mul nsw i32 %222, 2
  %224 = load i16, ptr %13, align 2, !tbaa !11
  %225 = load i16, ptr %14, align 2, !tbaa !11
  %226 = call { i16, i1 } @llvm.ssub.with.overflow.i16(i16 %224, i16 %225)
  %227 = extractvalue { i16, i1 } %226, 1
  %228 = extractvalue { i16, i1 } %226, 0
  store i16 %228, ptr %15, align 2
  %229 = zext i1 %227 to i32
  %230 = add nsw i32 %223, %229
  store i32 %230, ptr %26, align 4, !tbaa !9
  %231 = load i32, ptr %26, align 4, !tbaa !9
  %232 = mul nsw i32 %231, 2
  %233 = load i16, ptr %13, align 2, !tbaa !11
  %234 = load i16, ptr %14, align 2, !tbaa !11
  %235 = call { i16, i1 } @llvm.smul.with.overflow.i16(i16 %233, i16 %234)
  %236 = extractvalue { i16, i1 } %235, 1
  %237 = extractvalue { i16, i1 } %235, 0
  store i16 %237, ptr %15, align 2
  %238 = zext i1 %236 to i32
  %239 = add nsw i32 %232, %238
  store i32 %239, ptr %26, align 4, !tbaa !9
  %240 = load i32, ptr %26, align 4, !tbaa !9
  %241 = mul nsw i32 %240, 2
  %242 = load i32, ptr %16, align 4, !tbaa !9
  %243 = load i32, ptr %17, align 4, !tbaa !9
  %244 = call { i32, i1 } @llvm.sadd.with.overflow.i32(i32 %242, i32 %243)
  %245 = extractvalue { i32, i1 } %244, 1
  %246 = extractvalue { i32, i1 } %244, 0
  store i32 %246, ptr %18, align 4
  %247 = zext i1 %245 to i32
  %248 = add nsw i32 %241, %247
  store i32 %248, ptr %26, align 4, !tbaa !9
  %249 = load i32, ptr %26, align 4, !tbaa !9
  %250 = mul nsw i32 %249, 2
  %251 = load i32, ptr %16, align 4, !tbaa !9
  %252 = load i32, ptr %17, align 4, !tbaa !9
  %253 = call { i32, i1 } @llvm.ssub.with.overflow.i32(i32 %251, i32 %252)
  %254 = extractvalue { i32, i1 } %253, 1
  %255 = extractvalue { i32, i1 } %253, 0
  store i32 %255, ptr %18, align 4
  %256 = zext i1 %254 to i32
  %257 = add nsw i32 %250, %256
  store i32 %257, ptr %26, align 4, !tbaa !9
  %258 = load i32, ptr %26, align 4, !tbaa !9
  %259 = mul nsw i32 %258, 2
  %260 = load i32, ptr %16, align 4, !tbaa !9
  %261 = load i32, ptr %17, align 4, !tbaa !9
  %262 = call { i32, i1 } @llvm.smul.with.overflow.i32(i32 %260, i32 %261)
  %263 = extractvalue { i32, i1 } %262, 1
  %264 = extractvalue { i32, i1 } %262, 0
  store i32 %264, ptr %18, align 4
  %265 = zext i1 %263 to i32
  %266 = add nsw i32 %259, %265
  store i32 %266, ptr %26, align 4, !tbaa !9
  %267 = load i32, ptr %26, align 4, !tbaa !9
  %268 = mul nsw i32 %267, 2
  %269 = load i64, ptr %19, align 8, !tbaa !13
  %270 = load i64, ptr %20, align 8, !tbaa !13
  %271 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %269, i64 %270)
  %272 = extractvalue { i64, i1 } %271, 1
  %273 = extractvalue { i64, i1 } %271, 0
  store i64 %273, ptr %21, align 8
  %274 = zext i1 %272 to i32
  %275 = add nsw i32 %268, %274
  store i32 %275, ptr %26, align 4, !tbaa !9
  %276 = load i32, ptr %26, align 4, !tbaa !9
  %277 = mul nsw i32 %276, 2
  %278 = load i64, ptr %19, align 8, !tbaa !13
  %279 = load i64, ptr %20, align 8, !tbaa !13
  %280 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %278, i64 %279)
  %281 = extractvalue { i64, i1 } %280, 1
  %282 = extractvalue { i64, i1 } %280, 0
  store i64 %282, ptr %21, align 8
  %283 = zext i1 %281 to i32
  %284 = add nsw i32 %277, %283
  store i32 %284, ptr %26, align 4, !tbaa !9
  %285 = load i32, ptr %26, align 4, !tbaa !9
  %286 = mul nsw i32 %285, 2
  %287 = load i64, ptr %19, align 8, !tbaa !13
  %288 = load i64, ptr %20, align 8, !tbaa !13
  %289 = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %287, i64 %288)
  %290 = extractvalue { i64, i1 } %289, 1
  %291 = extractvalue { i64, i1 } %289, 0
  store i64 %291, ptr %21, align 8
  %292 = zext i1 %290 to i32
  %293 = add nsw i32 %286, %292
  store i32 %293, ptr %26, align 4, !tbaa !9
  %294 = load i32, ptr %26, align 4, !tbaa !9
  %295 = mul nsw i32 %294, 2
  %296 = load i32, ptr %7, align 4, !tbaa !9
  %297 = sext i32 %296 to i64
  %298 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %297
  %299 = load i8, ptr %298, align 1, !tbaa !10
  %300 = load i32, ptr %9, align 4, !tbaa !9
  %301 = sext i32 %300 to i64
  %302 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %301
  %303 = load i8, ptr %302, align 1, !tbaa !10
  %304 = call { i8, i1 } @llvm.uadd.with.overflow.i8(i8 %299, i8 %303)
  %305 = extractvalue { i8, i1 } %304, 1
  %306 = extractvalue { i8, i1 } %304, 0
  store i8 %306, ptr %22, align 1
  %307 = zext i1 %305 to i32
  %308 = add nsw i32 %295, %307
  store i32 %308, ptr %26, align 4, !tbaa !9
  %309 = load i32, ptr %26, align 4, !tbaa !9
  %310 = mul nsw i32 %309, 2
  %311 = load i32, ptr %7, align 4, !tbaa !9
  %312 = sext i32 %311 to i64
  %313 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %312
  %314 = load i8, ptr %313, align 1, !tbaa !10
  %315 = load i32, ptr %9, align 4, !tbaa !9
  %316 = sext i32 %315 to i64
  %317 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %316
  %318 = load i8, ptr %317, align 1, !tbaa !10
  %319 = call { i8, i1 } @llvm.usub.with.overflow.i8(i8 %314, i8 %318)
  %320 = extractvalue { i8, i1 } %319, 1
  %321 = extractvalue { i8, i1 } %319, 0
  store i8 %321, ptr %22, align 1
  %322 = zext i1 %320 to i32
  %323 = add nsw i32 %310, %322
  store i32 %323, ptr %26, align 4, !tbaa !9
  %324 = load i32, ptr %26, align 4, !tbaa !9
  %325 = mul nsw i32 %324, 2
  %326 = load i32, ptr %7, align 4, !tbaa !9
  %327 = sext i32 %326 to i64
  %328 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %327
  %329 = load i8, ptr %328, align 1, !tbaa !10
  %330 = load i32, ptr %9, align 4, !tbaa !9
  %331 = sext i32 %330 to i64
  %332 = getelementptr inbounds [6 x i8], ptr @c8, i64 0, i64 %331
  %333 = load i8, ptr %332, align 1, !tbaa !10
  %334 = call { i8, i1 } @llvm.umul.with.overflow.i8(i8 %329, i8 %333)
  %335 = extractvalue { i8, i1 } %334, 1
  %336 = extractvalue { i8, i1 } %334, 0
  store i8 %336, ptr %22, align 1
  %337 = zext i1 %335 to i32
  %338 = add nsw i32 %325, %337
  store i32 %338, ptr %26, align 4, !tbaa !9
  %339 = load i32, ptr %26, align 4, !tbaa !9
  %340 = mul nsw i32 %339, 2
  %341 = load i32, ptr %7, align 4, !tbaa !9
  %342 = sext i32 %341 to i64
  %343 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %342
  %344 = load i16, ptr %343, align 2, !tbaa !11
  %345 = load i32, ptr %9, align 4, !tbaa !9
  %346 = sext i32 %345 to i64
  %347 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %346
  %348 = load i16, ptr %347, align 2, !tbaa !11
  %349 = call { i16, i1 } @llvm.uadd.with.overflow.i16(i16 %344, i16 %348)
  %350 = extractvalue { i16, i1 } %349, 1
  %351 = extractvalue { i16, i1 } %349, 0
  store i16 %351, ptr %23, align 2
  %352 = zext i1 %350 to i32
  %353 = add nsw i32 %340, %352
  store i32 %353, ptr %26, align 4, !tbaa !9
  %354 = load i32, ptr %26, align 4, !tbaa !9
  %355 = mul nsw i32 %354, 2
  %356 = load i32, ptr %7, align 4, !tbaa !9
  %357 = sext i32 %356 to i64
  %358 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %357
  %359 = load i16, ptr %358, align 2, !tbaa !11
  %360 = load i32, ptr %9, align 4, !tbaa !9
  %361 = sext i32 %360 to i64
  %362 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %361
  %363 = load i16, ptr %362, align 2, !tbaa !11
  %364 = call { i16, i1 } @llvm.usub.with.overflow.i16(i16 %359, i16 %363)
  %365 = extractvalue { i16, i1 } %364, 1
  %366 = extractvalue { i16, i1 } %364, 0
  store i16 %366, ptr %23, align 2
  %367 = zext i1 %365 to i32
  %368 = add nsw i32 %355, %367
  store i32 %368, ptr %26, align 4, !tbaa !9
  %369 = load i32, ptr %26, align 4, !tbaa !9
  %370 = mul nsw i32 %369, 2
  %371 = load i32, ptr %7, align 4, !tbaa !9
  %372 = sext i32 %371 to i64
  %373 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %372
  %374 = load i16, ptr %373, align 2, !tbaa !11
  %375 = load i32, ptr %9, align 4, !tbaa !9
  %376 = sext i32 %375 to i64
  %377 = getelementptr inbounds [6 x i16], ptr @c16, i64 0, i64 %376
  %378 = load i16, ptr %377, align 2, !tbaa !11
  %379 = call { i16, i1 } @llvm.umul.with.overflow.i16(i16 %374, i16 %378)
  %380 = extractvalue { i16, i1 } %379, 1
  %381 = extractvalue { i16, i1 } %379, 0
  store i16 %381, ptr %23, align 2
  %382 = zext i1 %380 to i32
  %383 = add nsw i32 %370, %382
  store i32 %383, ptr %26, align 4, !tbaa !9
  %384 = load i32, ptr %26, align 4, !tbaa !9
  %385 = mul nsw i32 %384, 2
  %386 = load i32, ptr %7, align 4, !tbaa !9
  %387 = sext i32 %386 to i64
  %388 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %387
  %389 = load i32, ptr %388, align 4, !tbaa !9
  %390 = load i32, ptr %9, align 4, !tbaa !9
  %391 = sext i32 %390 to i64
  %392 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %391
  %393 = load i32, ptr %392, align 4, !tbaa !9
  %394 = call { i32, i1 } @llvm.uadd.with.overflow.i32(i32 %389, i32 %393)
  %395 = extractvalue { i32, i1 } %394, 1
  %396 = extractvalue { i32, i1 } %394, 0
  store i32 %396, ptr %24, align 4
  %397 = zext i1 %395 to i32
  %398 = add nsw i32 %385, %397
  store i32 %398, ptr %26, align 4, !tbaa !9
  %399 = load i32, ptr %26, align 4, !tbaa !9
  %400 = mul nsw i32 %399, 2
  %401 = load i32, ptr %7, align 4, !tbaa !9
  %402 = sext i32 %401 to i64
  %403 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %402
  %404 = load i32, ptr %403, align 4, !tbaa !9
  %405 = load i32, ptr %9, align 4, !tbaa !9
  %406 = sext i32 %405 to i64
  %407 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %406
  %408 = load i32, ptr %407, align 4, !tbaa !9
  %409 = call { i32, i1 } @llvm.usub.with.overflow.i32(i32 %404, i32 %408)
  %410 = extractvalue { i32, i1 } %409, 1
  %411 = extractvalue { i32, i1 } %409, 0
  store i32 %411, ptr %24, align 4
  %412 = zext i1 %410 to i32
  %413 = add nsw i32 %400, %412
  store i32 %413, ptr %26, align 4, !tbaa !9
  %414 = load i32, ptr %26, align 4, !tbaa !9
  %415 = mul nsw i32 %414, 2
  %416 = load i32, ptr %7, align 4, !tbaa !9
  %417 = sext i32 %416 to i64
  %418 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %417
  %419 = load i32, ptr %418, align 4, !tbaa !9
  %420 = load i32, ptr %9, align 4, !tbaa !9
  %421 = sext i32 %420 to i64
  %422 = getelementptr inbounds [6 x i32], ptr @c32, i64 0, i64 %421
  %423 = load i32, ptr %422, align 4, !tbaa !9
  %424 = call { i32, i1 } @llvm.umul.with.overflow.i32(i32 %419, i32 %423)
  %425 = extractvalue { i32, i1 } %424, 1
  %426 = extractvalue { i32, i1 } %424, 0
  store i32 %426, ptr %24, align 4
  %427 = zext i1 %425 to i32
  %428 = add nsw i32 %415, %427
  store i32 %428, ptr %26, align 4, !tbaa !9
  %429 = load i32, ptr %26, align 4, !tbaa !9
  %430 = mul nsw i32 %429, 2
  %431 = load i32, ptr %7, align 4, !tbaa !9
  %432 = sext i32 %431 to i64
  %433 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %432
  %434 = load i64, ptr %433, align 8, !tbaa !13
  %435 = load i32, ptr %9, align 4, !tbaa !9
  %436 = sext i32 %435 to i64
  %437 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %436
  %438 = load i64, ptr %437, align 8, !tbaa !13
  %439 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %434, i64 %438)
  %440 = extractvalue { i64, i1 } %439, 1
  %441 = extractvalue { i64, i1 } %439, 0
  store i64 %441, ptr %25, align 8
  %442 = zext i1 %440 to i32
  %443 = add nsw i32 %430, %442
  store i32 %443, ptr %26, align 4, !tbaa !9
  %444 = load i32, ptr %26, align 4, !tbaa !9
  %445 = mul nsw i32 %444, 2
  %446 = load i32, ptr %7, align 4, !tbaa !9
  %447 = sext i32 %446 to i64
  %448 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %447
  %449 = load i64, ptr %448, align 8, !tbaa !13
  %450 = load i32, ptr %9, align 4, !tbaa !9
  %451 = sext i32 %450 to i64
  %452 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %451
  %453 = load i64, ptr %452, align 8, !tbaa !13
  %454 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %449, i64 %453)
  %455 = extractvalue { i64, i1 } %454, 1
  %456 = extractvalue { i64, i1 } %454, 0
  store i64 %456, ptr %25, align 8
  %457 = zext i1 %455 to i32
  %458 = add nsw i32 %445, %457
  store i32 %458, ptr %26, align 4, !tbaa !9
  %459 = load i32, ptr %26, align 4, !tbaa !9
  %460 = mul nsw i32 %459, 2
  %461 = load i32, ptr %7, align 4, !tbaa !9
  %462 = sext i32 %461 to i64
  %463 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %462
  %464 = load i64, ptr %463, align 8, !tbaa !13
  %465 = load i32, ptr %9, align 4, !tbaa !9
  %466 = sext i32 %465 to i64
  %467 = getelementptr inbounds [6 x i64], ptr @c64, i64 0, i64 %466
  %468 = load i64, ptr %467, align 8, !tbaa !13
  %469 = call { i64, i1 } @llvm.umul.with.overflow.i64(i64 %464, i64 %468)
  %470 = extractvalue { i64, i1 } %469, 1
  %471 = extractvalue { i64, i1 } %469, 0
  store i64 %471, ptr %25, align 8
  %472 = zext i1 %470 to i32
  %473 = add nsw i32 %460, %472
  store i32 %473, ptr %26, align 4, !tbaa !9
  %474 = load i32, ptr %26, align 4, !tbaa !9
  %475 = load i8, ptr %12, align 1, !tbaa !10
  %476 = sext i8 %475 to i32
  %477 = load i16, ptr %15, align 2, !tbaa !11
  %478 = sext i16 %477 to i32
  %479 = add nsw i32 %476, %478
  %480 = load i32, ptr %18, align 4, !tbaa !9
  %481 = load i64, ptr %21, align 8, !tbaa !13
  %482 = load i8, ptr %22, align 1, !tbaa !10
  %483 = zext i8 %482 to i32
  %484 = load i16, ptr %23, align 2, !tbaa !11
  %485 = zext i16 %484 to i32
  %486 = add nsw i32 %483, %485
  %487 = load i32, ptr %24, align 4, !tbaa !9
  %488 = add i32 %486, %487
  %489 = load i64, ptr %25, align 8, !tbaa !13
  %490 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %474, i32 noundef %479, i32 noundef %480, i64 noundef %481, i32 noundef %488, i64 noundef %489)
  call void @llvm.lifetime.end.p0(ptr %26) #5
  call void @llvm.lifetime.end.p0(ptr %25) #5
  call void @llvm.lifetime.end.p0(ptr %24) #5
  call void @llvm.lifetime.end.p0(ptr %23) #5
  call void @llvm.lifetime.end.p0(ptr %22) #5
  call void @llvm.lifetime.end.p0(ptr %21) #5
  call void @llvm.lifetime.end.p0(ptr %20) #5
  call void @llvm.lifetime.end.p0(ptr %19) #5
  call void @llvm.lifetime.end.p0(ptr %18) #5
  call void @llvm.lifetime.end.p0(ptr %17) #5
  call void @llvm.lifetime.end.p0(ptr %16) #5
  call void @llvm.lifetime.end.p0(ptr %15) #5
  call void @llvm.lifetime.end.p0(ptr %14) #5
  call void @llvm.lifetime.end.p0(ptr %13) #5
  call void @llvm.lifetime.end.p0(ptr %12) #5
  call void @llvm.lifetime.end.p0(ptr %11) #5
  call void @llvm.lifetime.end.p0(ptr %10) #5
  br label %491

491:                                              ; preds = %153
  %492 = load i32, ptr %9, align 4, !tbaa !9
  %493 = add nsw i32 %492, 1
  store i32 %493, ptr %9, align 4, !tbaa !9
  br label %149, !llvm.loop !17

494:                                              ; preds = %152
  br label %495

495:                                              ; preds = %494
  %496 = load i32, ptr %7, align 4, !tbaa !9
  %497 = add nsw i32 %496, 1
  store i32 %497, ptr %7, align 4, !tbaa !9
  br label %144, !llvm.loop !18

498:                                              ; preds = %147
  call void @llvm.lifetime.start.p0(ptr %27) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %27, ptr align 16 @__const.main.vals, i64 24, i1 false)
  call void @llvm.lifetime.start.p0(ptr %28) #5
  store i32 0, ptr %28, align 4, !tbaa !9
  br label %499

499:                                              ; preds = %524, %498
  %500 = load i32, ptr %28, align 4, !tbaa !9
  %501 = icmp slt i32 %500, 6
  br i1 %501, label %503, label %502

502:                                              ; preds = %499
  store i32 11, ptr %8, align 4
  call void @llvm.lifetime.end.p0(ptr %28) #5
  br label %527

503:                                              ; preds = %499
  %504 = load i32, ptr %28, align 4, !tbaa !9
  %505 = sext i32 %504 to i64
  %506 = getelementptr inbounds [6 x i32], ptr %27, i64 0, i64 %505
  %507 = load i32, ptr %506, align 4, !tbaa !9
  %508 = call i32 @llvm.abs.i32(i32 %507, i1 true)
  %509 = load i32, ptr %28, align 4, !tbaa !9
  %510 = sext i32 %509 to i64
  %511 = getelementptr inbounds [6 x i32], ptr %27, i64 0, i64 %510
  %512 = load i32, ptr %511, align 4, !tbaa !9
  %513 = sext i32 %512 to i64
  %514 = mul nsw i64 %513, 3
  %515 = call i64 @llvm.abs.i64(i64 %514, i1 true)
  %516 = load i32, ptr %28, align 4, !tbaa !9
  %517 = sext i32 %516 to i64
  %518 = getelementptr inbounds [6 x i32], ptr %27, i64 0, i64 %517
  %519 = load i32, ptr %518, align 4, !tbaa !9
  %520 = sext i32 %519 to i64
  %521 = mul nsw i64 %520, -5
  %522 = call i64 @llvm.abs.i64(i64 %521, i1 true)
  %523 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %508, i64 noundef %515, i64 noundef %522)
  br label %524

524:                                              ; preds = %503
  %525 = load i32, ptr %28, align 4, !tbaa !9
  %526 = add nsw i32 %525, 1
  store i32 %526, ptr %28, align 4, !tbaa !9
  br label %499, !llvm.loop !19

527:                                              ; preds = %502
  %528 = call i32 (ptr, ...) @printf(ptr noundef @.str.7)
  store i32 0, ptr %1, align 4
  store i32 1, ptr %8, align 4
  call void @llvm.lifetime.end.p0(ptr %27) #5
  %529 = load i32, ptr %1, align 4
  ret i32 %529
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.cttz.i16(i16, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.ctlz.i16(i16, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bswap.i16(i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bswap.i32(i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bswap.i64(i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i8 @llvm.bitreverse.i8(i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i16 @llvm.bitreverse.i16(i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.bitreverse.i32(i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.bitreverse.i64(i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshl.i32(i32, i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.fshr.i32(i32, i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.fshl.i64(i64, i64, i64) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.sadd.with.overflow.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.ssub.with.overflow.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.smul.with.overflow.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.sadd.with.overflow.i16(i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.ssub.with.overflow.i16(i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.smul.with.overflow.i16(i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.sadd.with.overflow.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.ssub.with.overflow.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.smul.with.overflow.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.uadd.with.overflow.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.usub.with.overflow.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i8, i1 } @llvm.umul.with.overflow.i8(i8, i8) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.uadd.with.overflow.i16(i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.usub.with.overflow.i16(i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i16, i1 } @llvm.umul.with.overflow.i16(i16, i16) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.uadd.with.overflow.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.usub.with.overflow.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i32, i1 } @llvm.umul.with.overflow.i32(i32, i32) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.umul.with.overflow.i64(i64, i64) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.abs.i32(i32, i1 immarg) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.abs.i64(i64, i1 immarg) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}
!llvm.errno.tbaa = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!4 = !{!5, !6, i64 0}
!5 = !{!"__libc_errno", !6, i64 0}
!6 = !{!"int", !7, i64 0}
!7 = !{!"omnipotent char", !8, i64 0}
!8 = !{!"Simple C/C++ TBAA"}
!9 = !{!6, !6, i64 0}
!10 = !{!7, !7, i64 0}
!11 = !{!12, !12, i64 0}
!12 = !{!"short", !7, i64 0}
!13 = !{!14, !14, i64 0}
!14 = !{!"long long", !7, i64 0}
!15 = distinct !{!15, !16}
!16 = !{!"llvm.loop.mustprogress"}
!17 = distinct !{!17, !16}
!18 = distinct !{!18, !16}
!19 = distinct !{!19, !16}
