; @source: tests/e2e/src/arith/wide_compare_carry.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/wide_compare_carry.c'
source_filename = "tests/e2e/src/arith/wide_compare_carry.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [28 x i8] c"compares and carries: %llx\0A\00", align 1
@__const.main.a = private unnamed_addr constant [4 x i64] [i64 -1, i64 -1, i64 5, i64 0], align 16
@__const.main.b = private unnamed_addr constant [4 x i64] [i64 1, i64 0, i64 -1, i64 7], align 16
@.str.1 = private unnamed_addr constant [27 x i8] c"add4: %llx %llx %llx %llx\0A\00", align 1
@.str.2 = private unnamed_addr constant [27 x i8] c"sub4: %llx %llx %llx %llx\0A\00", align 1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca [7 x i64], align 16
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i128, align 16
  %10 = alloca i128, align 16
  %11 = alloca i128, align 8
  %12 = alloca i128, align 8
  %13 = alloca i128, align 8
  %14 = alloca i128, align 8
  %15 = alloca i128, align 8
  %16 = alloca i128, align 8
  %17 = alloca i32, align 4
  %18 = alloca [4 x i64], align 16
  %19 = alloca [4 x i64], align 16
  %20 = alloca [4 x i64], align 16
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #6
  call void @llvm.memset.p0.i64(ptr align 16 %2, i8 0, i64 56, i1 false)
  %21 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 1
  store i64 1, ptr %21, align 8
  %22 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 2
  store i64 2, ptr %22, align 16
  %23 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 3
  store i64 9223372036854775807, ptr %23, align 8
  %24 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 4
  store i64 -9223372036854775808, ptr %24, align 16
  %25 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 5
  store i64 -1, ptr %25, align 8
  %26 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 6
  store i64 81985529216486895, ptr %26, align 16
  call void @llvm.lifetime.start.p0(ptr %3) #6
  store i32 7, ptr %3, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %4) #6
  store i64 0, ptr %4, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %5) #6
  store i32 0, ptr %5, align 4, !tbaa !9
  br label %27

27:                                               ; preds = %176, %0
  %28 = load i32, ptr %5, align 4, !tbaa !9
  %29 = icmp slt i32 %28, 7
  br i1 %29, label %31, label %30

30:                                               ; preds = %27
  store i32 2, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #6
  br label %179

31:                                               ; preds = %27
  call void @llvm.lifetime.start.p0(ptr %7) #6
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %32

32:                                               ; preds = %172, %31
  %33 = load i32, ptr %7, align 4, !tbaa !9
  %34 = icmp slt i32 %33, 7
  br i1 %34, label %36, label %35

35:                                               ; preds = %32
  store i32 5, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %7) #6
  br label %175

36:                                               ; preds = %32
  call void @llvm.lifetime.start.p0(ptr %8) #6
  store i32 0, ptr %8, align 4, !tbaa !9
  br label %37

37:                                               ; preds = %168, %36
  %38 = load i32, ptr %8, align 4, !tbaa !9
  %39 = icmp slt i32 %38, 7
  br i1 %39, label %41, label %40

40:                                               ; preds = %37
  store i32 8, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #6
  br label %171

41:                                               ; preds = %37
  call void @llvm.lifetime.start.p0(ptr %9) #6
  %42 = load i32, ptr %5, align 4, !tbaa !9
  %43 = sext i32 %42 to i64
  %44 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %43
  %45 = load i64, ptr %44, align 8, !tbaa !10
  %46 = zext i64 %45 to i128
  %47 = shl i128 %46, 64
  %48 = load i32, ptr %7, align 4, !tbaa !9
  %49 = sext i32 %48 to i64
  %50 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %49
  %51 = load i64, ptr %50, align 8, !tbaa !10
  %52 = zext i64 %51 to i128
  %53 = or i128 %47, %52
  store i128 %53, ptr %9, align 16, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %10) #6
  %54 = load i32, ptr %7, align 4, !tbaa !9
  %55 = sext i32 %54 to i64
  %56 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %55
  %57 = load i64, ptr %56, align 8, !tbaa !10
  %58 = zext i64 %57 to i128
  %59 = shl i128 %58, 64
  %60 = load i32, ptr %8, align 4, !tbaa !9
  %61 = sext i32 %60 to i64
  %62 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %61
  %63 = load i64, ptr %62, align 8, !tbaa !10
  %64 = zext i64 %63 to i128
  %65 = or i128 %59, %64
  store i128 %65, ptr %10, align 16, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %11) #6
  %66 = load i128, ptr %9, align 16, !tbaa !12
  %67 = trunc i128 %66 to i72
  %68 = zext i72 %67 to i128
  store i128 %68, ptr %11, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %12) #6
  %69 = load i128, ptr %10, align 16, !tbaa !12
  %70 = trunc i128 %69 to i72
  %71 = zext i72 %70 to i128
  store i128 %71, ptr %12, align 8, !tbaa !14
  %72 = load i64, ptr %4, align 8, !tbaa !10
  %73 = mul i64 %72, 31
  %74 = load i128, ptr %11, align 8, !tbaa !14
  %75 = trunc i128 %74 to i72
  %76 = load i128, ptr %12, align 8, !tbaa !14
  %77 = trunc i128 %76 to i72
  %78 = zext i72 %75 to i128
  store i128 %78, ptr %13, align 8, !tbaa !14
  %79 = getelementptr inbounds nuw { i64, i64 }, ptr %13, i32 0, i32 0
  %80 = load i64, ptr %79, align 8
  %81 = getelementptr inbounds nuw { i64, i64 }, ptr %13, i32 0, i32 1
  %82 = load i64, ptr %81, align 8
  %83 = zext i72 %77 to i128
  store i128 %83, ptr %14, align 8, !tbaa !14
  %84 = getelementptr inbounds nuw { i64, i64 }, ptr %14, i32 0, i32 0
  %85 = load i64, ptr %84, align 8
  %86 = getelementptr inbounds nuw { i64, i64 }, ptr %14, i32 0, i32 1
  %87 = load i64, ptr %86, align 8
  %88 = call i32 @cmp72(i64 noundef %80, i64 noundef %82, i64 noundef %85, i64 noundef %87)
  %89 = zext i32 %88 to i64
  %90 = add i64 %73, %89
  store i64 %90, ptr %4, align 8, !tbaa !10
  %91 = load i64, ptr %4, align 8, !tbaa !10
  %92 = mul i64 %91, 31
  %93 = load i128, ptr %11, align 8, !tbaa !14
  %94 = trunc i128 %93 to i72
  %95 = load i128, ptr %11, align 8, !tbaa !14
  %96 = trunc i128 %95 to i72
  %97 = zext i72 %94 to i128
  store i128 %97, ptr %15, align 8, !tbaa !14
  %98 = getelementptr inbounds nuw { i64, i64 }, ptr %15, i32 0, i32 0
  %99 = load i64, ptr %98, align 8
  %100 = getelementptr inbounds nuw { i64, i64 }, ptr %15, i32 0, i32 1
  %101 = load i64, ptr %100, align 8
  %102 = zext i72 %96 to i128
  store i128 %102, ptr %16, align 8, !tbaa !14
  %103 = getelementptr inbounds nuw { i64, i64 }, ptr %16, i32 0, i32 0
  %104 = load i64, ptr %103, align 8
  %105 = getelementptr inbounds nuw { i64, i64 }, ptr %16, i32 0, i32 1
  %106 = load i64, ptr %105, align 8
  %107 = call i32 @cmp72(i64 noundef %99, i64 noundef %101, i64 noundef %104, i64 noundef %106)
  %108 = zext i32 %107 to i64
  %109 = add i64 %92, %108
  store i64 %109, ptr %4, align 8, !tbaa !10
  %110 = load i64, ptr %4, align 8, !tbaa !10
  %111 = mul i64 %110, 31
  %112 = load i128, ptr %9, align 16, !tbaa !12
  %113 = load i128, ptr %10, align 16, !tbaa !12
  %114 = call i32 @cmp128(i128 noundef %112, i128 noundef %113)
  %115 = zext i32 %114 to i64
  %116 = add i64 %111, %115
  store i64 %116, ptr %4, align 8, !tbaa !10
  %117 = load i64, ptr %4, align 8, !tbaa !10
  %118 = mul i64 %117, 31
  %119 = load i128, ptr %10, align 16, !tbaa !12
  %120 = load i128, ptr %10, align 16, !tbaa !12
  %121 = call i32 @cmp128(i128 noundef %119, i128 noundef %120)
  %122 = zext i32 %121 to i64
  %123 = add i64 %118, %122
  store i64 %123, ptr %4, align 8, !tbaa !10
  %124 = load i64, ptr %4, align 8, !tbaa !10
  %125 = mul i64 %124, 31
  %126 = load i128, ptr %9, align 16, !tbaa !12
  %127 = call i32 @kcmp128(i128 noundef %126)
  %128 = zext i32 %127 to i64
  %129 = add i64 %125, %128
  store i64 %129, ptr %4, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr %17) #6
  %130 = load i64, ptr %4, align 8, !tbaa !10
  %131 = mul i64 %130, 31
  %132 = load i32, ptr %5, align 4, !tbaa !9
  %133 = sext i32 %132 to i64
  %134 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %133
  %135 = load i64, ptr %134, align 8, !tbaa !10
  %136 = load i32, ptr %7, align 4, !tbaa !9
  %137 = sext i32 %136 to i64
  %138 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %137
  %139 = load i64, ptr %138, align 8, !tbaa !10
  %140 = load i32, ptr %8, align 4, !tbaa !9
  %141 = and i32 %140, 1
  %142 = call i64 @addc(i64 noundef %135, i64 noundef %139, i32 noundef %141, ptr noundef %17)
  %143 = add i64 %131, %142
  store i64 %143, ptr %4, align 8, !tbaa !10
  %144 = load i64, ptr %4, align 8, !tbaa !10
  %145 = mul i64 %144, 31
  %146 = load i32, ptr %17, align 4, !tbaa !9
  %147 = sext i32 %146 to i64
  %148 = add i64 %145, %147
  store i64 %148, ptr %4, align 8, !tbaa !10
  %149 = load i64, ptr %4, align 8, !tbaa !10
  %150 = mul i64 %149, 31
  %151 = load i32, ptr %5, align 4, !tbaa !9
  %152 = sext i32 %151 to i64
  %153 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %152
  %154 = load i64, ptr %153, align 8, !tbaa !10
  %155 = load i32, ptr %7, align 4, !tbaa !9
  %156 = sext i32 %155 to i64
  %157 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %156
  %158 = load i64, ptr %157, align 8, !tbaa !10
  %159 = load i32, ptr %8, align 4, !tbaa !9
  %160 = and i32 %159, 1
  %161 = call i64 @subb(i64 noundef %154, i64 noundef %158, i32 noundef %160, ptr noundef %17)
  %162 = add i64 %150, %161
  store i64 %162, ptr %4, align 8, !tbaa !10
  %163 = load i64, ptr %4, align 8, !tbaa !10
  %164 = mul i64 %163, 31
  %165 = load i32, ptr %17, align 4, !tbaa !9
  %166 = sext i32 %165 to i64
  %167 = add i64 %164, %166
  store i64 %167, ptr %4, align 8, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr %17) #6
  call void @llvm.lifetime.end.p0(ptr %12) #6
  call void @llvm.lifetime.end.p0(ptr %11) #6
  call void @llvm.lifetime.end.p0(ptr %10) #6
  call void @llvm.lifetime.end.p0(ptr %9) #6
  br label %168

168:                                              ; preds = %41
  %169 = load i32, ptr %8, align 4, !tbaa !9
  %170 = add nsw i32 %169, 1
  store i32 %170, ptr %8, align 4, !tbaa !9
  br label %37, !llvm.loop !16

171:                                              ; preds = %40
  br label %172

172:                                              ; preds = %171
  %173 = load i32, ptr %7, align 4, !tbaa !9
  %174 = add nsw i32 %173, 1
  store i32 %174, ptr %7, align 4, !tbaa !9
  br label %32, !llvm.loop !18

175:                                              ; preds = %35
  br label %176

176:                                              ; preds = %175
  %177 = load i32, ptr %5, align 4, !tbaa !9
  %178 = add nsw i32 %177, 1
  store i32 %178, ptr %5, align 4, !tbaa !9
  br label %27, !llvm.loop !19

179:                                              ; preds = %30
  %180 = load i64, ptr %4, align 8, !tbaa !10
  %181 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %180)
  call void @llvm.lifetime.start.p0(ptr %18) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %18, ptr align 16 @__const.main.a, i64 32, i1 false)
  call void @llvm.lifetime.start.p0(ptr %19) #6
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %19, ptr align 16 @__const.main.b, i64 32, i1 false)
  call void @llvm.lifetime.start.p0(ptr %20) #6
  %182 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 0
  %183 = getelementptr inbounds [4 x i64], ptr %18, i64 0, i64 0
  %184 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0
  call void @add4(ptr noundef %182, ptr noundef %183, ptr noundef %184)
  %185 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 3
  %186 = load i64, ptr %185, align 8, !tbaa !10
  %187 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 2
  %188 = load i64, ptr %187, align 16, !tbaa !10
  %189 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 1
  %190 = load i64, ptr %189, align 8, !tbaa !10
  %191 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 0
  %192 = load i64, ptr %191, align 16, !tbaa !10
  %193 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %186, i64 noundef %188, i64 noundef %190, i64 noundef %192)
  %194 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 0
  %195 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0
  %196 = getelementptr inbounds [4 x i64], ptr %18, i64 0, i64 0
  call void @sub4(ptr noundef %194, ptr noundef %195, ptr noundef %196)
  %197 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 3
  %198 = load i64, ptr %197, align 8, !tbaa !10
  %199 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 2
  %200 = load i64, ptr %199, align 16, !tbaa !10
  %201 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 1
  %202 = load i64, ptr %201, align 8, !tbaa !10
  %203 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 0
  %204 = load i64, ptr %203, align 16, !tbaa !10
  %205 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %198, i64 noundef %200, i64 noundef %202, i64 noundef %204)
  store i32 0, ptr %1, align 4
  store i32 1, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %20) #6
  call void @llvm.lifetime.end.p0(ptr %19) #6
  call void @llvm.lifetime.end.p0(ptr %18) #6
  call void @llvm.lifetime.end.p0(ptr %4) #6
  call void @llvm.lifetime.end.p0(ptr %3) #6
  call void @llvm.lifetime.end.p0(ptr %2) #6
  %206 = load i32, ptr %1, align 4
  ret i32 %206
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

; Function Attrs: noinline nounwind uwtable
define internal i32 @cmp72(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3) #3 {
  %5 = alloca i128, align 8
  %6 = alloca i128, align 8
  %7 = alloca i128, align 8
  %8 = alloca i128, align 8
  %9 = alloca i128, align 8
  %10 = alloca i128, align 8
  %11 = alloca i32, align 4
  %12 = getelementptr inbounds nuw { i64, i64 }, ptr %5, i32 0, i32 0
  store i64 %0, ptr %12, align 8
  %13 = getelementptr inbounds nuw { i64, i64 }, ptr %5, i32 0, i32 1
  store i64 %1, ptr %13, align 8
  %14 = load i128, ptr %5, align 8, !tbaa !14
  %15 = trunc i128 %14 to i72
  %16 = getelementptr inbounds nuw { i64, i64 }, ptr %6, i32 0, i32 0
  store i64 %2, ptr %16, align 8
  %17 = getelementptr inbounds nuw { i64, i64 }, ptr %6, i32 0, i32 1
  store i64 %3, ptr %17, align 8
  %18 = load i128, ptr %6, align 8, !tbaa !14
  %19 = trunc i128 %18 to i72
  %20 = zext i72 %15 to i128
  store i128 %20, ptr %7, align 8, !tbaa !14
  %21 = zext i72 %19 to i128
  store i128 %21, ptr %8, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %9) #6
  %22 = load i128, ptr %7, align 8, !tbaa !14
  %23 = trunc i128 %22 to i72
  %24 = sext i72 %23 to i128
  store i128 %24, ptr %9, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %10) #6
  %25 = load i128, ptr %8, align 8, !tbaa !14
  %26 = trunc i128 %25 to i72
  %27 = sext i72 %26 to i128
  store i128 %27, ptr %10, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr %11) #6
  %28 = load i128, ptr %7, align 8, !tbaa !14
  %29 = trunc i128 %28 to i72
  %30 = load i128, ptr %8, align 8, !tbaa !14
  %31 = trunc i128 %30 to i72
  %32 = icmp eq i72 %29, %31
  %33 = zext i1 %32 to i32
  store i32 %33, ptr %11, align 4, !tbaa !9
  %34 = load i32, ptr %11, align 4, !tbaa !9
  %35 = mul i32 %34, 3
  %36 = load i128, ptr %7, align 8, !tbaa !14
  %37 = trunc i128 %36 to i72
  %38 = load i128, ptr %8, align 8, !tbaa !14
  %39 = trunc i128 %38 to i72
  %40 = icmp ne i72 %37, %39
  %41 = zext i1 %40 to i32
  %42 = add i32 %35, %41
  store i32 %42, ptr %11, align 4, !tbaa !9
  %43 = load i32, ptr %11, align 4, !tbaa !9
  %44 = mul i32 %43, 3
  %45 = load i128, ptr %7, align 8, !tbaa !14
  %46 = trunc i128 %45 to i72
  %47 = load i128, ptr %8, align 8, !tbaa !14
  %48 = trunc i128 %47 to i72
  %49 = icmp ult i72 %46, %48
  %50 = zext i1 %49 to i32
  %51 = add i32 %44, %50
  store i32 %51, ptr %11, align 4, !tbaa !9
  %52 = load i32, ptr %11, align 4, !tbaa !9
  %53 = mul i32 %52, 3
  %54 = load i128, ptr %7, align 8, !tbaa !14
  %55 = trunc i128 %54 to i72
  %56 = load i128, ptr %8, align 8, !tbaa !14
  %57 = trunc i128 %56 to i72
  %58 = icmp ule i72 %55, %57
  %59 = zext i1 %58 to i32
  %60 = add i32 %53, %59
  store i32 %60, ptr %11, align 4, !tbaa !9
  %61 = load i32, ptr %11, align 4, !tbaa !9
  %62 = mul i32 %61, 3
  %63 = load i128, ptr %7, align 8, !tbaa !14
  %64 = trunc i128 %63 to i72
  %65 = load i128, ptr %8, align 8, !tbaa !14
  %66 = trunc i128 %65 to i72
  %67 = icmp ugt i72 %64, %66
  %68 = zext i1 %67 to i32
  %69 = add i32 %62, %68
  store i32 %69, ptr %11, align 4, !tbaa !9
  %70 = load i32, ptr %11, align 4, !tbaa !9
  %71 = mul i32 %70, 3
  %72 = load i128, ptr %7, align 8, !tbaa !14
  %73 = trunc i128 %72 to i72
  %74 = load i128, ptr %8, align 8, !tbaa !14
  %75 = trunc i128 %74 to i72
  %76 = icmp uge i72 %73, %75
  %77 = zext i1 %76 to i32
  %78 = add i32 %71, %77
  store i32 %78, ptr %11, align 4, !tbaa !9
  %79 = load i32, ptr %11, align 4, !tbaa !9
  %80 = mul i32 %79, 3
  %81 = load i128, ptr %9, align 8, !tbaa !14
  %82 = trunc i128 %81 to i72
  %83 = load i128, ptr %10, align 8, !tbaa !14
  %84 = trunc i128 %83 to i72
  %85 = icmp slt i72 %82, %84
  %86 = zext i1 %85 to i32
  %87 = add i32 %80, %86
  store i32 %87, ptr %11, align 4, !tbaa !9
  %88 = load i32, ptr %11, align 4, !tbaa !9
  %89 = mul i32 %88, 3
  %90 = load i128, ptr %9, align 8, !tbaa !14
  %91 = trunc i128 %90 to i72
  %92 = load i128, ptr %10, align 8, !tbaa !14
  %93 = trunc i128 %92 to i72
  %94 = icmp sle i72 %91, %93
  %95 = zext i1 %94 to i32
  %96 = add i32 %89, %95
  store i32 %96, ptr %11, align 4, !tbaa !9
  %97 = load i32, ptr %11, align 4, !tbaa !9
  %98 = mul i32 %97, 3
  %99 = load i128, ptr %9, align 8, !tbaa !14
  %100 = trunc i128 %99 to i72
  %101 = load i128, ptr %10, align 8, !tbaa !14
  %102 = trunc i128 %101 to i72
  %103 = icmp sgt i72 %100, %102
  %104 = zext i1 %103 to i32
  %105 = add i32 %98, %104
  store i32 %105, ptr %11, align 4, !tbaa !9
  %106 = load i32, ptr %11, align 4, !tbaa !9
  %107 = mul i32 %106, 3
  %108 = load i128, ptr %9, align 8, !tbaa !14
  %109 = trunc i128 %108 to i72
  %110 = load i128, ptr %10, align 8, !tbaa !14
  %111 = trunc i128 %110 to i72
  %112 = icmp sge i72 %109, %111
  %113 = zext i1 %112 to i32
  %114 = add i32 %107, %113
  call void @llvm.lifetime.end.p0(ptr %11) #6
  call void @llvm.lifetime.end.p0(ptr %10) #6
  call void @llvm.lifetime.end.p0(ptr %9) #6
  ret i32 %114
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @cmp128(i128 noundef %0, i128 noundef %1) #3 {
  %3 = alloca i128, align 16
  %4 = alloca i128, align 16
  %5 = alloca i128, align 16
  %6 = alloca i128, align 16
  %7 = alloca i32, align 4
  store i128 %0, ptr %3, align 16, !tbaa !12
  store i128 %1, ptr %4, align 16, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %5) #6
  %8 = load i128, ptr %3, align 16, !tbaa !12
  store i128 %8, ptr %5, align 16, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %6) #6
  %9 = load i128, ptr %4, align 16, !tbaa !12
  store i128 %9, ptr %6, align 16, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %7) #6
  %10 = load i128, ptr %3, align 16, !tbaa !12
  %11 = load i128, ptr %4, align 16, !tbaa !12
  %12 = icmp eq i128 %10, %11
  %13 = zext i1 %12 to i32
  store i32 %13, ptr %7, align 4, !tbaa !9
  %14 = load i32, ptr %7, align 4, !tbaa !9
  %15 = mul i32 %14, 3
  %16 = load i128, ptr %3, align 16, !tbaa !12
  %17 = load i128, ptr %4, align 16, !tbaa !12
  %18 = icmp ne i128 %16, %17
  %19 = zext i1 %18 to i32
  %20 = add i32 %15, %19
  store i32 %20, ptr %7, align 4, !tbaa !9
  %21 = load i32, ptr %7, align 4, !tbaa !9
  %22 = mul i32 %21, 3
  %23 = load i128, ptr %3, align 16, !tbaa !12
  %24 = load i128, ptr %4, align 16, !tbaa !12
  %25 = icmp ult i128 %23, %24
  %26 = zext i1 %25 to i32
  %27 = add i32 %22, %26
  store i32 %27, ptr %7, align 4, !tbaa !9
  %28 = load i32, ptr %7, align 4, !tbaa !9
  %29 = mul i32 %28, 3
  %30 = load i128, ptr %3, align 16, !tbaa !12
  %31 = load i128, ptr %4, align 16, !tbaa !12
  %32 = icmp ule i128 %30, %31
  %33 = zext i1 %32 to i32
  %34 = add i32 %29, %33
  store i32 %34, ptr %7, align 4, !tbaa !9
  %35 = load i32, ptr %7, align 4, !tbaa !9
  %36 = mul i32 %35, 3
  %37 = load i128, ptr %3, align 16, !tbaa !12
  %38 = load i128, ptr %4, align 16, !tbaa !12
  %39 = icmp ugt i128 %37, %38
  %40 = zext i1 %39 to i32
  %41 = add i32 %36, %40
  store i32 %41, ptr %7, align 4, !tbaa !9
  %42 = load i32, ptr %7, align 4, !tbaa !9
  %43 = mul i32 %42, 3
  %44 = load i128, ptr %3, align 16, !tbaa !12
  %45 = load i128, ptr %4, align 16, !tbaa !12
  %46 = icmp uge i128 %44, %45
  %47 = zext i1 %46 to i32
  %48 = add i32 %43, %47
  store i32 %48, ptr %7, align 4, !tbaa !9
  %49 = load i32, ptr %7, align 4, !tbaa !9
  %50 = mul i32 %49, 3
  %51 = load i128, ptr %5, align 16, !tbaa !12
  %52 = load i128, ptr %6, align 16, !tbaa !12
  %53 = icmp slt i128 %51, %52
  %54 = zext i1 %53 to i32
  %55 = add i32 %50, %54
  store i32 %55, ptr %7, align 4, !tbaa !9
  %56 = load i32, ptr %7, align 4, !tbaa !9
  %57 = mul i32 %56, 3
  %58 = load i128, ptr %5, align 16, !tbaa !12
  %59 = load i128, ptr %6, align 16, !tbaa !12
  %60 = icmp sle i128 %58, %59
  %61 = zext i1 %60 to i32
  %62 = add i32 %57, %61
  store i32 %62, ptr %7, align 4, !tbaa !9
  %63 = load i32, ptr %7, align 4, !tbaa !9
  %64 = mul i32 %63, 3
  %65 = load i128, ptr %5, align 16, !tbaa !12
  %66 = load i128, ptr %6, align 16, !tbaa !12
  %67 = icmp sgt i128 %65, %66
  %68 = zext i1 %67 to i32
  %69 = add i32 %64, %68
  store i32 %69, ptr %7, align 4, !tbaa !9
  %70 = load i32, ptr %7, align 4, !tbaa !9
  %71 = mul i32 %70, 3
  %72 = load i128, ptr %5, align 16, !tbaa !12
  %73 = load i128, ptr %6, align 16, !tbaa !12
  %74 = icmp sge i128 %72, %73
  %75 = zext i1 %74 to i32
  %76 = add i32 %71, %75
  call void @llvm.lifetime.end.p0(ptr %7) #6
  call void @llvm.lifetime.end.p0(ptr %6) #6
  call void @llvm.lifetime.end.p0(ptr %5) #6
  ret i32 %76
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @kcmp128(i128 noundef %0) #3 {
  %2 = alloca i128, align 16
  %3 = alloca i128, align 16
  %4 = alloca i32, align 4
  store i128 %0, ptr %2, align 16, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %3) #6
  store i128 18446744073709551616, ptr %3, align 16, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr %4) #6
  %5 = load i128, ptr %2, align 16, !tbaa !12
  %6 = icmp ult i128 %5, 18446744073709551616
  %7 = zext i1 %6 to i32
  store i32 %7, ptr %4, align 4, !tbaa !9
  %8 = load i32, ptr %4, align 4, !tbaa !9
  %9 = mul i32 %8, 3
  %10 = load i128, ptr %2, align 16, !tbaa !12
  %11 = icmp ule i128 %10, 18446744073709551616
  %12 = zext i1 %11 to i32
  %13 = add i32 %9, %12
  store i32 %13, ptr %4, align 4, !tbaa !9
  %14 = load i32, ptr %4, align 4, !tbaa !9
  %15 = mul i32 %14, 3
  %16 = load i128, ptr %2, align 16, !tbaa !12
  %17 = icmp ugt i128 %16, 18446744073709551616
  %18 = zext i1 %17 to i32
  %19 = add i32 %15, %18
  store i32 %19, ptr %4, align 4, !tbaa !9
  %20 = load i32, ptr %4, align 4, !tbaa !9
  %21 = mul i32 %20, 3
  %22 = load i128, ptr %2, align 16, !tbaa !12
  %23 = icmp uge i128 %22, 18446744073709551616
  %24 = zext i1 %23 to i32
  %25 = add i32 %21, %24
  store i32 %25, ptr %4, align 4, !tbaa !9
  %26 = load i32, ptr %4, align 4, !tbaa !9
  %27 = mul i32 %26, 3
  %28 = load i128, ptr %2, align 16, !tbaa !12
  %29 = icmp slt i128 %28, 0
  %30 = zext i1 %29 to i32
  %31 = add i32 %27, %30
  store i32 %31, ptr %4, align 4, !tbaa !9
  %32 = load i32, ptr %4, align 4, !tbaa !9
  %33 = mul i32 %32, 3
  %34 = load i128, ptr %2, align 16, !tbaa !12
  %35 = icmp sgt i128 %34, -1
  %36 = zext i1 %35 to i32
  %37 = add i32 %33, %36
  store i32 %37, ptr %4, align 4, !tbaa !9
  %38 = load i32, ptr %4, align 4, !tbaa !9
  %39 = mul i32 %38, 3
  %40 = load i128, ptr %2, align 16, !tbaa !12
  %41 = icmp eq i128 %40, -1
  %42 = zext i1 %41 to i32
  %43 = add i32 %39, %42
  store i32 %43, ptr %4, align 4, !tbaa !9
  %44 = load i32, ptr %4, align 4, !tbaa !9
  %45 = mul i32 %44, 3
  %46 = load i128, ptr %2, align 16, !tbaa !12
  %47 = icmp sgt i128 %46, 100
  %48 = zext i1 %47 to i32
  %49 = add i32 %45, %48
  store i32 %49, ptr %4, align 4, !tbaa !9
  %50 = load i32, ptr %4, align 4, !tbaa !9
  %51 = mul i32 %50, 3
  %52 = load i128, ptr %2, align 16, !tbaa !12
  %53 = icmp ult i128 %52, 5
  %54 = zext i1 %53 to i32
  %55 = add i32 %51, %54
  store i32 %55, ptr %4, align 4, !tbaa !9
  %56 = load i32, ptr %4, align 4, !tbaa !9
  %57 = mul i32 %56, 3
  %58 = load i128, ptr %2, align 16, !tbaa !12
  %59 = icmp uge i128 %58, 5
  %60 = zext i1 %59 to i32
  %61 = add i32 %57, %60
  call void @llvm.lifetime.end.p0(ptr %4) #6
  call void @llvm.lifetime.end.p0(ptr %3) #6
  ret i32 %61
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @addc(i64 noundef %0, i64 noundef %1, i32 noundef %2, ptr noundef %3) #3 {
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i64 %0, ptr %5, align 8, !tbaa !10
  store i64 %1, ptr %6, align 8, !tbaa !10
  store i32 %2, ptr %7, align 4, !tbaa !9
  store ptr %3, ptr %8, align 8, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr %9) #6
  call void @llvm.lifetime.start.p0(ptr %10) #6
  call void @llvm.lifetime.start.p0(ptr %11) #6
  %13 = load i64, ptr %5, align 8, !tbaa !10
  %14 = load i64, ptr %6, align 8, !tbaa !10
  %15 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %13, i64 %14)
  %16 = extractvalue { i64, i1 } %15, 1
  %17 = extractvalue { i64, i1 } %15, 0
  store i64 %17, ptr %9, align 8
  %18 = zext i1 %16 to i32
  store i32 %18, ptr %11, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %12) #6
  %19 = load i64, ptr %9, align 8, !tbaa !10
  %20 = load i32, ptr %7, align 4, !tbaa !9
  %21 = sext i32 %20 to i64
  %22 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %19, i64 %21)
  %23 = extractvalue { i64, i1 } %22, 1
  %24 = extractvalue { i64, i1 } %22, 0
  store i64 %24, ptr %10, align 8
  %25 = zext i1 %23 to i32
  store i32 %25, ptr %12, align 4, !tbaa !9
  %26 = load i32, ptr %11, align 4, !tbaa !9
  %27 = load i32, ptr %12, align 4, !tbaa !9
  %28 = or i32 %26, %27
  %29 = load ptr, ptr %8, align 8, !tbaa !20
  store i32 %28, ptr %29, align 4, !tbaa !9
  %30 = load i64, ptr %10, align 8, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr %12) #6
  call void @llvm.lifetime.end.p0(ptr %11) #6
  call void @llvm.lifetime.end.p0(ptr %10) #6
  call void @llvm.lifetime.end.p0(ptr %9) #6
  ret i64 %30
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @subb(i64 noundef %0, i64 noundef %1, i32 noundef %2, ptr noundef %3) #3 {
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i64 %0, ptr %5, align 8, !tbaa !10
  store i64 %1, ptr %6, align 8, !tbaa !10
  store i32 %2, ptr %7, align 4, !tbaa !9
  store ptr %3, ptr %8, align 8, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr %9) #6
  call void @llvm.lifetime.start.p0(ptr %10) #6
  call void @llvm.lifetime.start.p0(ptr %11) #6
  %13 = load i64, ptr %5, align 8, !tbaa !10
  %14 = load i64, ptr %6, align 8, !tbaa !10
  %15 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %13, i64 %14)
  %16 = extractvalue { i64, i1 } %15, 1
  %17 = extractvalue { i64, i1 } %15, 0
  store i64 %17, ptr %9, align 8
  %18 = zext i1 %16 to i32
  store i32 %18, ptr %11, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %12) #6
  %19 = load i64, ptr %9, align 8, !tbaa !10
  %20 = load i32, ptr %7, align 4, !tbaa !9
  %21 = sext i32 %20 to i64
  %22 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %19, i64 %21)
  %23 = extractvalue { i64, i1 } %22, 1
  %24 = extractvalue { i64, i1 } %22, 0
  store i64 %24, ptr %10, align 8
  %25 = zext i1 %23 to i32
  store i32 %25, ptr %12, align 4, !tbaa !9
  %26 = load i32, ptr %11, align 4, !tbaa !9
  %27 = load i32, ptr %12, align 4, !tbaa !9
  %28 = or i32 %26, %27
  %29 = load ptr, ptr %8, align 8, !tbaa !20
  store i32 %28, ptr %29, align 4, !tbaa !9
  %30 = load i64, ptr %10, align 8, !tbaa !10
  call void @llvm.lifetime.end.p0(ptr %12) #6
  call void @llvm.lifetime.end.p0(ptr %11) #6
  call void @llvm.lifetime.end.p0(ptr %10) #6
  call void @llvm.lifetime.end.p0(ptr %9) #6
  ret i64 %30
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare i32 @printf(ptr noundef, ...) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define internal void @add4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #3 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !23
  store ptr %1, ptr %5, align 8, !tbaa !23
  store ptr %2, ptr %6, align 8, !tbaa !23
  call void @llvm.lifetime.start.p0(ptr %7) #6
  store i32 0, ptr %7, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %8) #6
  store i32 0, ptr %8, align 4, !tbaa !9
  br label %9

9:                                                ; preds = %30, %3
  %10 = load i32, ptr %8, align 4, !tbaa !9
  %11 = icmp slt i32 %10, 4
  br i1 %11, label %13, label %12

12:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %8) #6
  br label %33

13:                                               ; preds = %9
  %14 = load ptr, ptr %5, align 8, !tbaa !23
  %15 = load i32, ptr %8, align 4, !tbaa !9
  %16 = sext i32 %15 to i64
  %17 = getelementptr inbounds i64, ptr %14, i64 %16
  %18 = load i64, ptr %17, align 8, !tbaa !10
  %19 = load ptr, ptr %6, align 8, !tbaa !23
  %20 = load i32, ptr %8, align 4, !tbaa !9
  %21 = sext i32 %20 to i64
  %22 = getelementptr inbounds i64, ptr %19, i64 %21
  %23 = load i64, ptr %22, align 8, !tbaa !10
  %24 = load i32, ptr %7, align 4, !tbaa !9
  %25 = call i64 @addc(i64 noundef %18, i64 noundef %23, i32 noundef %24, ptr noundef %7)
  %26 = load ptr, ptr %4, align 8, !tbaa !23
  %27 = load i32, ptr %8, align 4, !tbaa !9
  %28 = sext i32 %27 to i64
  %29 = getelementptr inbounds i64, ptr %26, i64 %28
  store i64 %25, ptr %29, align 8, !tbaa !10
  br label %30

30:                                               ; preds = %13
  %31 = load i32, ptr %8, align 4, !tbaa !9
  %32 = add nsw i32 %31, 1
  store i32 %32, ptr %8, align 4, !tbaa !9
  br label %9, !llvm.loop !25

33:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %7) #6
  ret void
}

; Function Attrs: noinline nounwind uwtable
define internal void @sub4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #3 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !23
  store ptr %1, ptr %5, align 8, !tbaa !23
  store ptr %2, ptr %6, align 8, !tbaa !23
  call void @llvm.lifetime.start.p0(ptr %7) #6
  store i32 0, ptr %7, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %8) #6
  store i32 0, ptr %8, align 4, !tbaa !9
  br label %9

9:                                                ; preds = %30, %3
  %10 = load i32, ptr %8, align 4, !tbaa !9
  %11 = icmp slt i32 %10, 4
  br i1 %11, label %13, label %12

12:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %8) #6
  br label %33

13:                                               ; preds = %9
  %14 = load ptr, ptr %5, align 8, !tbaa !23
  %15 = load i32, ptr %8, align 4, !tbaa !9
  %16 = sext i32 %15 to i64
  %17 = getelementptr inbounds i64, ptr %14, i64 %16
  %18 = load i64, ptr %17, align 8, !tbaa !10
  %19 = load ptr, ptr %6, align 8, !tbaa !23
  %20 = load i32, ptr %8, align 4, !tbaa !9
  %21 = sext i32 %20 to i64
  %22 = getelementptr inbounds i64, ptr %19, i64 %21
  %23 = load i64, ptr %22, align 8, !tbaa !10
  %24 = load i32, ptr %7, align 4, !tbaa !9
  %25 = call i64 @subb(i64 noundef %18, i64 noundef %23, i32 noundef %24, ptr noundef %7)
  %26 = load ptr, ptr %4, align 8, !tbaa !23
  %27 = load i32, ptr %8, align 4, !tbaa !9
  %28 = sext i32 %27 to i64
  %29 = getelementptr inbounds i64, ptr %26, i64 %28
  store i64 %25, ptr %29, align 8, !tbaa !10
  br label %30

30:                                               ; preds = %13
  %31 = load i32, ptr %8, align 4, !tbaa !9
  %32 = add nsw i32 %31, 1
  store i32 %32, ptr %8, align 4, !tbaa !9
  br label %9, !llvm.loop !26

33:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %7) #6
  ret void
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64) #5

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #5

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nounwind }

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
!10 = !{!11, !11, i64 0}
!11 = !{!"long long", !7, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"__int128", !7, i64 0}
!14 = !{!15, !15, i64 0}
!15 = !{!"_BitInt(72)", !7, i64 0}
!16 = distinct !{!16, !17}
!17 = !{!"llvm.loop.mustprogress"}
!18 = distinct !{!18, !17}
!19 = distinct !{!19, !17}
!20 = !{!21, !21, i64 0}
!21 = !{!"p1 int", !22, i64 0}
!22 = !{!"any pointer", !7, i64 0}
!23 = !{!24, !24, i64 0}
!24 = !{!"p1 long long", !22, i64 0}
!25 = distinct !{!25, !17}
!26 = distinct !{!26, !17}
