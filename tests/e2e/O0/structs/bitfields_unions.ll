; @source: tests/e2e/src/structs/bitfields_unions.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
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
  call void @llvm.memset.p0.i64(ptr align 8 %2, i8 0, i64 16, i1 false)
  store i32 0, ptr %3, align 4
  br label %12

12:                                               ; preds = %159, %0
  %13 = load i32, ptr %3, align 4
  %14 = icmp slt i32 %13, 20
  br i1 %14, label %15, label %162

15:                                               ; preds = %12
  %16 = load i64, ptr %2, align 8
  %17 = and i64 %16, 1
  %18 = trunc i64 %17 to i32
  %19 = add nsw i32 %18, 1
  %20 = zext i32 %19 to i64
  %21 = load i64, ptr %2, align 8
  %22 = and i64 %20, 1
  %23 = and i64 %21, -2
  %24 = or i64 %23, %22
  store i64 %24, ptr %2, align 8
  %25 = trunc i64 %22 to i32
  %26 = load i64, ptr %2, align 8
  %27 = shl i64 %26, 60
  %28 = ashr i64 %27, 61
  %29 = trunc i64 %28 to i32
  %30 = sub nsw i32 %29, 3
  %31 = zext i32 %30 to i64
  %32 = load i64, ptr %2, align 8
  %33 = and i64 %31, 7
  %34 = shl i64 %33, 1
  %35 = and i64 %32, -15
  %36 = or i64 %35, %34
  store i64 %36, ptr %2, align 8
  %37 = shl i64 %33, 61
  %38 = ashr i64 %37, 61
  %39 = trunc i64 %38 to i32
  %40 = load i64, ptr %2, align 8
  %41 = lshr i64 %40, 4
  %42 = and i64 %41, 127
  %43 = trunc i64 %42 to i32
  %44 = add nsw i32 %43, 11
  %45 = zext i32 %44 to i64
  %46 = load i64, ptr %2, align 8
  %47 = and i64 %45, 127
  %48 = shl i64 %47, 4
  %49 = and i64 %46, -2033
  %50 = or i64 %49, %48
  store i64 %50, ptr %2, align 8
  %51 = trunc i64 %47 to i32
  %52 = load i64, ptr %2, align 8
  %53 = shl i64 %52, 40
  %54 = ashr i64 %53, 51
  %55 = trunc i64 %54 to i32
  %56 = mul nsw i32 %55, 3
  %57 = add nsw i32 %56, 7
  %58 = zext i32 %57 to i64
  %59 = load i64, ptr %2, align 8
  %60 = and i64 %58, 8191
  %61 = shl i64 %60, 11
  %62 = and i64 %59, -16775169
  %63 = or i64 %62, %61
  store i64 %63, ptr %2, align 8
  %64 = shl i64 %60, 51
  %65 = ashr i64 %64, 51
  %66 = trunc i64 %65 to i32
  %67 = load i64, ptr %2, align 8
  %68 = lshr i64 %67, 24
  %69 = and i64 %68, 137438953471
  %70 = mul i64 %69, 5
  %71 = add i64 %70, 12345
  %72 = load i64, ptr %2, align 8
  %73 = and i64 %71, 137438953471
  %74 = shl i64 %73, 24
  %75 = and i64 %72, -2305843009196916737
  %76 = or i64 %75, %74
  store i64 %76, ptr %2, align 8
  %77 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %78 = load i64, ptr %77, align 8
  %79 = shl i64 %78, 37
  %80 = ashr i64 %79, 37
  %81 = trunc i64 %80 to i32
  %82 = sub nsw i32 %81, 777777
  %83 = sext i32 %82 to i64
  %84 = load i64, ptr %77, align 8
  %85 = and i64 %83, 134217727
  %86 = and i64 %84, -134217728
  %87 = or i64 %86, %85
  store i64 %87, ptr %77, align 8
  %88 = shl i64 %85, 37
  %89 = ashr i64 %88, 37
  %90 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %91 = load i64, ptr %90, align 8
  %92 = lshr i64 %91, 27
  %93 = and i64 %92, 3
  %94 = trunc i64 %93 to i8
  %95 = zext i8 %94 to i32
  %96 = add nsw i32 %95, 3
  %97 = trunc i32 %96 to i8
  %98 = zext i8 %97 to i64
  %99 = load i64, ptr %90, align 8
  %100 = and i64 %98, 3
  %101 = shl i64 %100, 27
  %102 = and i64 %99, -402653185
  %103 = or i64 %102, %101
  store i64 %103, ptr %90, align 8
  %104 = trunc i64 %100 to i8
  %105 = load i32, ptr %3, align 4
  %106 = mul nsw i32 %105, 37
  %107 = trunc i32 %106 to i16
  %108 = zext i16 %107 to i32
  %109 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %110 = load i64, ptr %109, align 8
  %111 = lshr i64 %110, 32
  %112 = and i64 %111, 511
  %113 = trunc i64 %112 to i16
  %114 = zext i16 %113 to i32
  %115 = xor i32 %114, %108
  %116 = trunc i32 %115 to i16
  %117 = zext i16 %116 to i64
  %118 = load i64, ptr %109, align 8
  %119 = and i64 %117, 511
  %120 = shl i64 %119, 32
  %121 = and i64 %118, -2194728288257
  %122 = or i64 %121, %120
  store i64 %122, ptr %109, align 8
  %123 = trunc i64 %119 to i16
  %124 = load i64, ptr %2, align 8
  %125 = and i64 %124, 1
  %126 = trunc i64 %125 to i32
  %127 = load i64, ptr %2, align 8
  %128 = shl i64 %127, 60
  %129 = ashr i64 %128, 61
  %130 = trunc i64 %129 to i32
  %131 = load i64, ptr %2, align 8
  %132 = lshr i64 %131, 4
  %133 = and i64 %132, 127
  %134 = trunc i64 %133 to i32
  %135 = load i64, ptr %2, align 8
  %136 = shl i64 %135, 40
  %137 = ashr i64 %136, 51
  %138 = trunc i64 %137 to i32
  %139 = load i64, ptr %2, align 8
  %140 = lshr i64 %139, 24
  %141 = and i64 %140, 137438953471
  %142 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %143 = load i64, ptr %142, align 8
  %144 = shl i64 %143, 37
  %145 = ashr i64 %144, 37
  %146 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %147 = load i64, ptr %146, align 8
  %148 = lshr i64 %147, 27
  %149 = and i64 %148, 3
  %150 = trunc i64 %149 to i8
  %151 = zext i8 %150 to i32
  %152 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1
  %153 = load i64, ptr %152, align 8
  %154 = lshr i64 %153, 32
  %155 = and i64 %154, 511
  %156 = trunc i64 %155 to i16
  %157 = zext i16 %156 to i32
  %158 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %126, i32 noundef %130, i32 noundef %134, i32 noundef %138, i64 noundef %141, i64 noundef %145, i32 noundef %151, i32 noundef %157)
  br label %159

159:                                              ; preds = %15
  %160 = load i32, ptr %3, align 4
  %161 = add nsw i32 %160, 1
  store i32 %161, ptr %3, align 4
  br label %12, !llvm.loop !5

162:                                              ; preds = %12
  %163 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef 16)
  store i32 -559038737, ptr %4, align 4
  %164 = load i32, ptr %4, align 4
  %165 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 0
  %166 = load i8, ptr %165, align 4
  %167 = zext i8 %166 to i32
  %168 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 3
  %169 = load i8, ptr %168, align 1
  %170 = zext i8 %169 to i32
  %171 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 0
  %172 = load i16, ptr %171, align 4
  %173 = zext i16 %172 to i32
  %174 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 1
  %175 = load i16, ptr %174, align 2
  %176 = zext i16 %175 to i32
  %177 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %164, i32 noundef %167, i32 noundef %170, i32 noundef %173, i32 noundef %176)
  %178 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 1
  store i8 17, ptr %178, align 1
  %179 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 1
  store i16 8755, ptr %179, align 2
  %180 = load i32, ptr %4, align 4
  %181 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %180)
  store i64 -9223372030412324862, ptr %5, align 8
  %182 = getelementptr inbounds [2 x i32], ptr %5, i64 0, i64 0
  %183 = load i32, ptr %182, align 8
  %184 = getelementptr inbounds [2 x i32], ptr %5, i64 0, i64 1
  %185 = load i32, ptr %184, align 4
  %186 = getelementptr inbounds [8 x i8], ptr %5, i64 0, i64 0
  %187 = load i8, ptr %186, align 8
  %188 = sext i8 %187 to i32
  %189 = getelementptr inbounds [8 x i8], ptr %5, i64 0, i64 7
  %190 = load i8, ptr %189, align 1
  %191 = sext i8 %190 to i32
  %192 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %183, i32 noundef %185, i32 noundef %188, i32 noundef %191)
  store i32 0, ptr %7, align 4
  br label %193

193:                                              ; preds = %202, %162
  %194 = load i32, ptr %7, align 4
  %195 = icmp slt i32 %194, 4
  br i1 %195, label %196, label %205

196:                                              ; preds = %193
  %197 = load i32, ptr %7, align 4
  %198 = sext i32 %197 to i64
  %199 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %198
  %200 = load i32, ptr %7, align 4
  %201 = add nsw i32 %200, 1
  call void @make(ptr dead_on_unwind writable sret(%struct.Outer) align 8 %8, i32 noundef %201)
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %199, ptr align 8 %8, i64 40, i1 false)
  br label %202

202:                                              ; preds = %196
  %203 = load i32, ptr %7, align 4
  %204 = add nsw i32 %203, 1
  store i32 %204, ptr %7, align 4
  br label %193, !llvm.loop !7

205:                                              ; preds = %193
  %206 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 1
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %9, ptr align 8 %206, i64 40, i1 false)
  %207 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 1
  %208 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 3
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %207, ptr align 8 %208, i64 40, i1 false)
  %209 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 3
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %209, ptr align 8 %9, i64 40, i1 false)
  store i32 0, ptr %10, align 4
  br label %210

210:                                              ; preds = %243, %205
  %211 = load i32, ptr %10, align 4
  %212 = icmp slt i32 %211, 4
  br i1 %212, label %213, label %246

213:                                              ; preds = %210
  %214 = load i32, ptr %10, align 4
  %215 = sext i32 %214 to i64
  %216 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %215
  %217 = getelementptr inbounds nuw %struct.Outer, ptr %216, i32 0, i32 1
  %218 = load i32, ptr %10, align 4
  %219 = srem i32 %218, 3
  %220 = sext i32 %219 to i64
  %221 = getelementptr inbounds [3 x %struct.Inner], ptr %217, i64 0, i64 %220
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %11, ptr align 2 %221, i64 6, i1 false)
  %222 = load i32, ptr %10, align 4
  %223 = sext i32 %222 to i64
  %224 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %223
  %225 = getelementptr inbounds nuw %struct.Outer, ptr %224, i32 0, i32 0
  %226 = load i32, ptr %225, align 8
  %227 = load i32, ptr %10, align 4
  %228 = sext i32 %227 to i64
  %229 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %228
  %230 = getelementptr inbounds nuw %struct.Outer, ptr %229, i32 0, i32 2
  %231 = load i64, ptr %230, align 8
  %232 = load i32, ptr %10, align 4
  %233 = sext i32 %232 to i64
  %234 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %233
  %235 = getelementptr inbounds nuw %struct.Outer, ptr %234, i32 0, i32 3
  %236 = load i32, ptr %235, align 8
  %237 = getelementptr inbounds nuw %struct.Inner, ptr %11, i32 0, i32 0
  %238 = load i16, ptr %237, align 2
  %239 = sext i16 %238 to i32
  %240 = getelementptr inbounds nuw %struct.Inner, ptr %11, i32 0, i32 1
  %241 = getelementptr inbounds [3 x i8], ptr %240, i64 0, i64 0
  %242 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %226, i64 noundef %231, i32 noundef %236, i32 noundef %239, ptr noundef %241)
  br label %243

243:                                              ; preds = %213
  %244 = load i32, ptr %10, align 4
  %245 = add nsw i32 %244, 1
  store i32 %245, ptr %10, align 4
  br label %210, !llvm.loop !8

246:                                              ; preds = %210
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define internal void @make(ptr dead_on_unwind noalias writable sret(%struct.Outer) align 8 %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %1, ptr %3, align 4
  call void @llvm.memset.p0.i64(ptr align 8 %0, i8 0, i64 40, i1 false)
  %5 = load i32, ptr %3, align 4
  %6 = mul nsw i32 %5, 3
  %7 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 0
  store i32 %6, ptr %7, align 8
  %8 = load i32, ptr %3, align 4
  %9 = sext i32 %8 to i64
  %10 = shl i64 %9, 33
  %11 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 2
  store i64 %10, ptr %11, align 8
  store i32 0, ptr %4, align 4
  br label %12

12:                                               ; preds = %50, %2
  %13 = load i32, ptr %4, align 4
  %14 = icmp slt i32 %13, 3
  br i1 %14, label %15, label %53

15:                                               ; preds = %12
  %16 = load i32, ptr %3, align 4
  %17 = mul nsw i32 %16, 100
  %18 = load i32, ptr %4, align 4
  %19 = add nsw i32 %17, %18
  %20 = trunc i32 %19 to i16
  %21 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1
  %22 = load i32, ptr %4, align 4
  %23 = sext i32 %22 to i64
  %24 = getelementptr inbounds [3 x %struct.Inner], ptr %21, i64 0, i64 %23
  %25 = getelementptr inbounds nuw %struct.Inner, ptr %24, i32 0, i32 0
  store i16 %20, ptr %25, align 2
  %26 = load i32, ptr %4, align 4
  %27 = add nsw i32 97, %26
  %28 = trunc i32 %27 to i8
  %29 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1
  %30 = load i32, ptr %4, align 4
  %31 = sext i32 %30 to i64
  %32 = getelementptr inbounds [3 x %struct.Inner], ptr %29, i64 0, i64 %31
  %33 = getelementptr inbounds nuw %struct.Inner, ptr %32, i32 0, i32 1
  %34 = getelementptr inbounds [3 x i8], ptr %33, i64 0, i64 0
  store i8 %28, ptr %34, align 2
  %35 = load i32, ptr %3, align 4
  %36 = add nsw i32 65, %35
  %37 = trunc i32 %36 to i8
  %38 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1
  %39 = load i32, ptr %4, align 4
  %40 = sext i32 %39 to i64
  %41 = getelementptr inbounds [3 x %struct.Inner], ptr %38, i64 0, i64 %40
  %42 = getelementptr inbounds nuw %struct.Inner, ptr %41, i32 0, i32 1
  %43 = getelementptr inbounds [3 x i8], ptr %42, i64 0, i64 1
  store i8 %37, ptr %43, align 1
  %44 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1
  %45 = load i32, ptr %4, align 4
  %46 = sext i32 %45 to i64
  %47 = getelementptr inbounds [3 x %struct.Inner], ptr %44, i64 0, i64 %46
  %48 = getelementptr inbounds nuw %struct.Inner, ptr %47, i32 0, i32 1
  %49 = getelementptr inbounds [3 x i8], ptr %48, i64 0, i64 2
  store i8 0, ptr %49, align 2
  br label %50

50:                                               ; preds = %15
  %51 = load i32, ptr %4, align 4
  %52 = add nsw i32 %51, 1
  store i32 %52, ptr %4, align 4
  br label %12, !llvm.loop !9

53:                                               ; preds = %12
  %54 = load i32, ptr %3, align 4
  %55 = mul i32 16909060, %54
  %56 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 3
  store i32 %55, ptr %56, align 8
  ret void
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }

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
