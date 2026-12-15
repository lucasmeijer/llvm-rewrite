; @source: tests/e2e/src/structs/bitfields_unions.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/structs/bitfields_unions.c'
source_filename = "tests/e2e/src/structs/bitfields_unions.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.BF = type { i64, i64 }
%union.U = type { i32 }
%union.L = type { i64 }
%struct.Outer = type { i32, [3 x %struct.Inner], i64, %union.U }
%struct.Inner = type { i16, [3 x i8] }

@.str = private unnamed_addr constant [29 x i8] c"%u %d %u %d %llu %lld %u %u\0A\00", align 1
@.str.1 = private unnamed_addr constant [11 x i8] c"sizeof %u\0A\00", align 1
@.str.2 = private unnamed_addr constant [24 x i8] c"%d %02x %02x %04x %04x\0A\00", align 1
@.str.3 = private unnamed_addr constant [6 x i8] c"%08x\0A\00", align 1
@.str.4 = private unnamed_addr constant [13 x i8] c"%u %u %d %d\0A\00", align 1
@.str.5 = private unnamed_addr constant [20 x i8] c"%d %lld %08x %d %s\0A\00", align 1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.BF, align 8
  %3 = alloca i32, align 4
  %4 = alloca %union.U, align 4
  %5 = alloca %union.L, align 8
  %6 = alloca [4 x %struct.Outer], align 16
  %7 = alloca i32, align 4
  %8 = alloca %struct.Outer, align 8
  %9 = alloca %struct.Outer, align 8
  %10 = alloca i32, align 4
  %11 = alloca %struct.Inner, align 2
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4
  call void @llvm.memset.p0.i64(ptr align 8 %2, i8 0, i64 16, i1 false)
  call void @llvm.lifetime.start.p0(ptr %3) #4
  store i32 0, ptr %3, align 4, !tbaa !9
  br label %12

12:                                               ; preds = %160, %0
  %13 = load i32, ptr %3, align 4, !tbaa !9
  %14 = icmp slt i32 %13, 20
  br i1 %14, label %16, label %15

15:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %3) #4
  br label %163

16:                                               ; preds = %12
  %17 = load i64, ptr %2, align 8
  %18 = and i64 %17, 1
  %19 = trunc i64 %18 to i32
  %20 = add nsw i32 %19, 1
  %21 = zext i32 %20 to i64
  %22 = load i64, ptr %2, align 8
  %23 = and i64 %21, 1
  %24 = and i64 %22, -2
  %25 = or i64 %24, %23
  store i64 %25, ptr %2, align 8
  %26 = trunc i64 %23 to i32
  %27 = load i64, ptr %2, align 8
  %28 = shl i64 %27, 60
  %29 = ashr i64 %28, 61
  %30 = trunc i64 %29 to i32
  %31 = sub nsw i32 %30, 3
  %32 = zext i32 %31 to i64
  %33 = load i64, ptr %2, align 8
  %34 = and i64 %32, 7
  %35 = shl i64 %34, 1
  %36 = and i64 %33, -15
  %37 = or i64 %36, %35
  store i64 %37, ptr %2, align 8
  %38 = shl i64 %34, 61
  %39 = ashr i64 %38, 61
  %40 = trunc i64 %39 to i32
  %41 = load i64, ptr %2, align 8
  %42 = lshr i64 %41, 4
  %43 = and i64 %42, 127
  %44 = trunc i64 %43 to i32
  %45 = add nsw i32 %44, 11
  %46 = zext i32 %45 to i64
  %47 = load i64, ptr %2, align 8
  %48 = and i64 %46, 127
  %49 = shl i64 %48, 4
  %50 = and i64 %47, -2033
  %51 = or i64 %50, %49
  store i64 %51, ptr %2, align 8
  %52 = trunc i64 %48 to i32
  %53 = load i64, ptr %2, align 8
  %54 = shl i64 %53, 40
  %55 = ashr i64 %54, 51
  %56 = trunc i64 %55 to i32
  %57 = mul nsw i32 %56, 3
  %58 = add nsw i32 %57, 7
  %59 = zext i32 %58 to i64
  %60 = load i64, ptr %2, align 8
  %61 = and i64 %59, 8191
  %62 = shl i64 %61, 11
  %63 = and i64 %60, -16775169
  %64 = or i64 %63, %62
  store i64 %64, ptr %2, align 8
  %65 = shl i64 %61, 51
  %66 = ashr i64 %65, 51
  %67 = trunc i64 %66 to i32
  %68 = load i64, ptr %2, align 8
  %69 = lshr i64 %68, 24
  %70 = and i64 %69, 137438953471
  %71 = mul i64 %70, 5
  %72 = add i64 %71, 12345
  %73 = load i64, ptr %2, align 8
  %74 = and i64 %72, 137438953471
  %75 = shl i64 %74, 24
  %76 = and i64 %73, -2305843009196916737
  %77 = or i64 %76, %75
  store i64 %77, ptr %2, align 8
  %78 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %79 = load i64, ptr %78, align 8
  %80 = shl i64 %79, 37
  %81 = ashr i64 %80, 37
  %82 = trunc i64 %81 to i32
  %83 = sub nsw i32 %82, 777777
  %84 = sext i32 %83 to i64
  %85 = load i64, ptr %78, align 8
  %86 = and i64 %84, 134217727
  %87 = and i64 %85, -134217728
  %88 = or i64 %87, %86
  store i64 %88, ptr %78, align 8
  %89 = shl i64 %86, 37
  %90 = ashr i64 %89, 37
  %91 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %92 = load i64, ptr %91, align 8
  %93 = lshr i64 %92, 27
  %94 = and i64 %93, 3
  %95 = trunc i64 %94 to i8
  %96 = zext i8 %95 to i32
  %97 = add nsw i32 %96, 3
  %98 = trunc i32 %97 to i8
  %99 = zext i8 %98 to i64
  %100 = load i64, ptr %91, align 8
  %101 = and i64 %99, 3
  %102 = shl i64 %101, 27
  %103 = and i64 %100, -402653185
  %104 = or i64 %103, %102
  store i64 %104, ptr %91, align 8
  %105 = trunc i64 %101 to i8
  %106 = load i32, ptr %3, align 4, !tbaa !9
  %107 = mul nsw i32 %106, 37
  %108 = trunc i32 %107 to i16
  %109 = zext i16 %108 to i32
  %110 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %111 = load i64, ptr %110, align 8
  %112 = lshr i64 %111, 32
  %113 = and i64 %112, 511
  %114 = trunc i64 %113 to i16
  %115 = zext i16 %114 to i32
  %116 = xor i32 %115, %109
  %117 = trunc i32 %116 to i16
  %118 = zext i16 %117 to i64
  %119 = load i64, ptr %110, align 8
  %120 = and i64 %118, 511
  %121 = shl i64 %120, 32
  %122 = and i64 %119, -2194728288257
  %123 = or i64 %122, %121
  store i64 %123, ptr %110, align 8
  %124 = trunc i64 %120 to i16
  %125 = load i64, ptr %2, align 8
  %126 = and i64 %125, 1
  %127 = trunc i64 %126 to i32
  %128 = load i64, ptr %2, align 8
  %129 = shl i64 %128, 60
  %130 = ashr i64 %129, 61
  %131 = trunc i64 %130 to i32
  %132 = load i64, ptr %2, align 8
  %133 = lshr i64 %132, 4
  %134 = and i64 %133, 127
  %135 = trunc i64 %134 to i32
  %136 = load i64, ptr %2, align 8
  %137 = shl i64 %136, 40
  %138 = ashr i64 %137, 51
  %139 = trunc i64 %138 to i32
  %140 = load i64, ptr %2, align 8
  %141 = lshr i64 %140, 24
  %142 = and i64 %141, 137438953471
  %143 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %144 = load i64, ptr %143, align 8
  %145 = shl i64 %144, 37
  %146 = ashr i64 %145, 37
  %147 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %148 = load i64, ptr %147, align 8
  %149 = lshr i64 %148, 27
  %150 = and i64 %149, 3
  %151 = trunc i64 %150 to i8
  %152 = zext i8 %151 to i32
  %153 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %154 = load i64, ptr %153, align 8
  %155 = lshr i64 %154, 32
  %156 = and i64 %155, 511
  %157 = trunc i64 %156 to i16
  %158 = zext i16 %157 to i32
  %159 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %127, i32 noundef %131, i32 noundef %135, i32 noundef %139, i64 noundef %142, i64 noundef %146, i32 noundef %152, i32 noundef %158)
  br label %160

160:                                              ; preds = %16
  %161 = load i32, ptr %3, align 4, !tbaa !9
  %162 = add nsw i32 %161, 1
  store i32 %162, ptr %3, align 4, !tbaa !9
  br label %12, !llvm.loop !10

163:                                              ; preds = %15
  %164 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef 16)
  call void @llvm.lifetime.start.p0(ptr %4) #4
  store i32 -559038737, ptr %4, align 4, !tbaa !12
  %165 = load i32, ptr %4, align 4, !tbaa !12
  %166 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 0
  %167 = load i8, ptr %166, align 4, !tbaa !12
  %168 = zext i8 %167 to i32
  %169 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 3
  %170 = load i8, ptr %169, align 1, !tbaa !12
  %171 = zext i8 %170 to i32
  %172 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 0
  %173 = load i16, ptr %172, align 4, !tbaa !12
  %174 = zext i16 %173 to i32
  %175 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 1
  %176 = load i16, ptr %175, align 2, !tbaa !12
  %177 = zext i16 %176 to i32
  %178 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %165, i32 noundef %168, i32 noundef %171, i32 noundef %174, i32 noundef %177)
  %179 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 1
  store i8 17, ptr %179, align 1, !tbaa !12
  %180 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 1
  store i16 8755, ptr %180, align 2, !tbaa !12
  %181 = load i32, ptr %4, align 4, !tbaa !12
  %182 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %181)
  call void @llvm.lifetime.start.p0(ptr %5) #4
  store i64 -9223372030412324862, ptr %5, align 8, !tbaa !12
  %183 = getelementptr inbounds [2 x i32], ptr %5, i64 0, i64 0
  %184 = load i32, ptr %183, align 8, !tbaa !12
  %185 = getelementptr inbounds [2 x i32], ptr %5, i64 0, i64 1
  %186 = load i32, ptr %185, align 4, !tbaa !12
  %187 = getelementptr inbounds [8 x i8], ptr %5, i64 0, i64 0
  %188 = load i8, ptr %187, align 8, !tbaa !12
  %189 = sext i8 %188 to i32
  %190 = getelementptr inbounds [8 x i8], ptr %5, i64 0, i64 7
  %191 = load i8, ptr %190, align 1, !tbaa !12
  %192 = sext i8 %191 to i32
  %193 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %184, i32 noundef %186, i32 noundef %189, i32 noundef %192)
  call void @llvm.lifetime.start.p0(ptr %6) #4
  call void @llvm.lifetime.start.p0(ptr %7) #4
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %194

194:                                              ; preds = %204, %163
  %195 = load i32, ptr %7, align 4, !tbaa !9
  %196 = icmp slt i32 %195, 4
  br i1 %196, label %198, label %197

197:                                              ; preds = %194
  call void @llvm.lifetime.end.p0(ptr %7) #4
  br label %207

198:                                              ; preds = %194
  %199 = load i32, ptr %7, align 4, !tbaa !9
  %200 = sext i32 %199 to i64
  %201 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %200
  call void @llvm.lifetime.start.p0(ptr %8) #4
  %202 = load i32, ptr %7, align 4, !tbaa !9
  %203 = add nsw i32 %202, 1
  call void @make(ptr dead_on_unwind writable sret(%struct.Outer) align 8 %8, i32 noundef %203)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %201, ptr align 8 %8, i64 40, i1 false), !tbaa.struct !13
  call void @llvm.lifetime.end.p0(ptr %8) #4
  br label %204

204:                                              ; preds = %198
  %205 = load i32, ptr %7, align 4, !tbaa !9
  %206 = add nsw i32 %205, 1
  store i32 %206, ptr %7, align 4, !tbaa !9
  br label %194, !llvm.loop !16

207:                                              ; preds = %197
  call void @llvm.lifetime.start.p0(ptr %9) #4
  %208 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 1
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %9, ptr align 8 %208, i64 40, i1 false), !tbaa.struct !13
  %209 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 1
  %210 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 3
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %209, ptr align 8 %210, i64 40, i1 false), !tbaa.struct !13
  %211 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 3
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %211, ptr align 8 %9, i64 40, i1 false), !tbaa.struct !13
  call void @llvm.lifetime.start.p0(ptr %10) #4
  store i32 0, ptr %10, align 4, !tbaa !9
  br label %212

212:                                              ; preds = %246, %207
  %213 = load i32, ptr %10, align 4, !tbaa !9
  %214 = icmp slt i32 %213, 4
  br i1 %214, label %216, label %215

215:                                              ; preds = %212
  call void @llvm.lifetime.end.p0(ptr %10) #4
  br label %249

216:                                              ; preds = %212
  call void @llvm.lifetime.start.p0(ptr %11) #4
  %217 = load i32, ptr %10, align 4, !tbaa !9
  %218 = sext i32 %217 to i64
  %219 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %218
  %220 = getelementptr inbounds nuw %struct.Outer, ptr %219, i32 0, i32 1
  %221 = load i32, ptr %10, align 4, !tbaa !9
  %222 = srem i32 %221, 3
  %223 = sext i32 %222 to i64
  %224 = getelementptr inbounds [3 x %struct.Inner], ptr %220, i64 0, i64 %223
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %11, ptr align 2 %224, i64 6, i1 false), !tbaa.struct !17
  %225 = load i32, ptr %10, align 4, !tbaa !9
  %226 = sext i32 %225 to i64
  %227 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %226
  %228 = getelementptr inbounds nuw %struct.Outer, ptr %227, i32 0, i32 0
  %229 = load i32, ptr %228, align 8, !tbaa !20
  %230 = load i32, ptr %10, align 4, !tbaa !9
  %231 = sext i32 %230 to i64
  %232 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %231
  %233 = getelementptr inbounds nuw %struct.Outer, ptr %232, i32 0, i32 2
  %234 = load i64, ptr %233, align 8, !tbaa !22
  %235 = load i32, ptr %10, align 4, !tbaa !9
  %236 = sext i32 %235 to i64
  %237 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %236
  %238 = getelementptr inbounds nuw %struct.Outer, ptr %237, i32 0, i32 3
  %239 = load i32, ptr %238, align 8, !tbaa !12
  %240 = getelementptr inbounds nuw %struct.Inner, ptr %11, i32 0, i32 0
  %241 = load i16, ptr %240, align 2, !tbaa !23
  %242 = sext i16 %241 to i32
  %243 = getelementptr inbounds nuw %struct.Inner, ptr %11, i32 0, i32 1
  %244 = getelementptr inbounds [3 x i8], ptr %243, i64 0, i64 0
  %245 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %229, i64 noundef %234, i32 noundef %239, i32 noundef %242, ptr noundef %244)
  call void @llvm.lifetime.end.p0(ptr %11) #4
  br label %246

246:                                              ; preds = %216
  %247 = load i32, ptr %10, align 4, !tbaa !9
  %248 = add nsw i32 %247, 1
  store i32 %248, ptr %10, align 4, !tbaa !9
  br label %212, !llvm.loop !25

249:                                              ; preds = %215
  call void @llvm.lifetime.end.p0(ptr %9) #4
  call void @llvm.lifetime.end.p0(ptr %6) #4
  call void @llvm.lifetime.end.p0(ptr %5) #4
  call void @llvm.lifetime.end.p0(ptr %4) #4
  call void @llvm.lifetime.end.p0(ptr %2) #4
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

declare i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal void @make(ptr dead_on_unwind noalias writable sret(%struct.Outer) align 8 %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %1, ptr %3, align 4, !tbaa !9
  call void @llvm.memset.p0.i64(ptr align 8 %0, i8 0, i64 40, i1 false)
  %5 = load i32, ptr %3, align 4, !tbaa !9
  %6 = mul nsw i32 %5, 3
  %7 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 0
  store i32 %6, ptr %7, align 8, !tbaa !20
  %8 = load i32, ptr %3, align 4, !tbaa !9
  %9 = sext i32 %8 to i64
  %10 = shl i64 %9, 33
  %11 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 2
  store i64 %10, ptr %11, align 8, !tbaa !22
  call void @llvm.lifetime.start.p0(ptr %4) #4
  store i32 0, ptr %4, align 4, !tbaa !9
  br label %12

12:                                               ; preds = %51, %2
  %13 = load i32, ptr %4, align 4, !tbaa !9
  %14 = icmp slt i32 %13, 3
  br i1 %14, label %16, label %15

15:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %4) #4
  br label %54

16:                                               ; preds = %12
  %17 = load i32, ptr %3, align 4, !tbaa !9
  %18 = mul nsw i32 %17, 100
  %19 = load i32, ptr %4, align 4, !tbaa !9
  %20 = add nsw i32 %18, %19
  %21 = trunc i32 %20 to i16
  %22 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1
  %23 = load i32, ptr %4, align 4, !tbaa !9
  %24 = sext i32 %23 to i64
  %25 = getelementptr inbounds [3 x %struct.Inner], ptr %22, i64 0, i64 %24
  %26 = getelementptr inbounds nuw %struct.Inner, ptr %25, i32 0, i32 0
  store i16 %21, ptr %26, align 2, !tbaa !23
  %27 = load i32, ptr %4, align 4, !tbaa !9
  %28 = add nsw i32 97, %27
  %29 = trunc i32 %28 to i8
  %30 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1
  %31 = load i32, ptr %4, align 4, !tbaa !9
  %32 = sext i32 %31 to i64
  %33 = getelementptr inbounds [3 x %struct.Inner], ptr %30, i64 0, i64 %32
  %34 = getelementptr inbounds nuw %struct.Inner, ptr %33, i32 0, i32 1
  %35 = getelementptr inbounds [3 x i8], ptr %34, i64 0, i64 0
  store i8 %29, ptr %35, align 2, !tbaa !12
  %36 = load i32, ptr %3, align 4, !tbaa !9
  %37 = add nsw i32 65, %36
  %38 = trunc i32 %37 to i8
  %39 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1
  %40 = load i32, ptr %4, align 4, !tbaa !9
  %41 = sext i32 %40 to i64
  %42 = getelementptr inbounds [3 x %struct.Inner], ptr %39, i64 0, i64 %41
  %43 = getelementptr inbounds nuw %struct.Inner, ptr %42, i32 0, i32 1
  %44 = getelementptr inbounds [3 x i8], ptr %43, i64 0, i64 1
  store i8 %38, ptr %44, align 1, !tbaa !12
  %45 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1
  %46 = load i32, ptr %4, align 4, !tbaa !9
  %47 = sext i32 %46 to i64
  %48 = getelementptr inbounds [3 x %struct.Inner], ptr %45, i64 0, i64 %47
  %49 = getelementptr inbounds nuw %struct.Inner, ptr %48, i32 0, i32 1
  %50 = getelementptr inbounds [3 x i8], ptr %49, i64 0, i64 2
  store i8 0, ptr %50, align 2, !tbaa !12
  br label %51

51:                                               ; preds = %16
  %52 = load i32, ptr %4, align 4, !tbaa !9
  %53 = add nsw i32 %52, 1
  store i32 %53, ptr %4, align 4, !tbaa !9
  br label %12, !llvm.loop !26

54:                                               ; preds = %15
  %55 = load i32, ptr %3, align 4, !tbaa !9
  %56 = mul i32 16909060, %55
  %57 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 3
  store i32 %56, ptr %57, align 8, !tbaa !12
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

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
!10 = distinct !{!10, !11}
!11 = !{!"llvm.loop.mustprogress"}
!12 = !{!7, !7, i64 0}
!13 = !{i64 0, i64 4, !9, i64 4, i64 18, !12, i64 24, i64 8, !14, i64 32, i64 4, !12}
!14 = !{!15, !15, i64 0}
!15 = !{!"long long", !7, i64 0}
!16 = distinct !{!16, !11}
!17 = !{i64 0, i64 2, !18, i64 2, i64 3, !12}
!18 = !{!19, !19, i64 0}
!19 = !{!"short", !7, i64 0}
!20 = !{!21, !6, i64 0}
!21 = !{!"Outer", !6, i64 0, !7, i64 4, !15, i64 24, !7, i64 32}
!22 = !{!21, !15, i64 24}
!23 = !{!24, !19, i64 0}
!24 = !{!"Inner", !19, i64 0, !7, i64 2}
!25 = distinct !{!25, !11}
!26 = distinct !{!26, !11}
