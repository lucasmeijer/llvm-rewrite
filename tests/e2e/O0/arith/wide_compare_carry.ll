; @source: tests/e2e/src/arith/wide_compare_carry.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/wide_compare_carry.c'
source_filename = "tests/e2e/src/arith/wide_compare_carry.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [28 x i8] c"compares and carries: %llx\0A\00", align 1
@__const.main.a = private unnamed_addr constant [4 x i64] [i64 -1, i64 -1, i64 5, i64 0], align 16
@__const.main.b = private unnamed_addr constant [4 x i64] [i64 1, i64 0, i64 -1, i64 7], align 16
@.str.1 = private unnamed_addr constant [27 x i8] c"add4: %llx %llx %llx %llx\0A\00", align 1
@.str.2 = private unnamed_addr constant [27 x i8] c"sub4: %llx %llx %llx %llx\0A\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 {
  %1 = alloca i32, align 4
  %2 = alloca [7 x i64], align 16
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i128, align 16
  %9 = alloca i128, align 16
  %10 = alloca i128, align 8
  %11 = alloca i128, align 8
  %12 = alloca i128, align 8
  %13 = alloca i128, align 8
  %14 = alloca i128, align 8
  %15 = alloca i128, align 8
  %16 = alloca i32, align 4
  %17 = alloca [4 x i64], align 16
  %18 = alloca [4 x i64], align 16
  %19 = alloca [4 x i64], align 16
  store i32 0, ptr %1, align 4
  call void @llvm.memset.p0.i64(ptr align 16 %2, i8 0, i64 56, i1 false)
  %20 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 1
  store i64 1, ptr %20, align 8
  %21 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 2
  store i64 2, ptr %21, align 16
  %22 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 3
  store i64 9223372036854775807, ptr %22, align 8
  %23 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 4
  store i64 -9223372036854775808, ptr %23, align 16
  %24 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 5
  store i64 -1, ptr %24, align 8
  %25 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 6
  store i64 81985529216486895, ptr %25, align 16
  store i32 7, ptr %3, align 4
  store i64 0, ptr %4, align 8
  store i32 0, ptr %5, align 4
  br label %26

26:                                               ; preds = %172, %0
  %27 = load i32, ptr %5, align 4
  %28 = icmp slt i32 %27, 7
  br i1 %28, label %29, label %175

29:                                               ; preds = %26
  store i32 0, ptr %6, align 4
  br label %30

30:                                               ; preds = %168, %29
  %31 = load i32, ptr %6, align 4
  %32 = icmp slt i32 %31, 7
  br i1 %32, label %33, label %171

33:                                               ; preds = %30
  store i32 0, ptr %7, align 4
  br label %34

34:                                               ; preds = %164, %33
  %35 = load i32, ptr %7, align 4
  %36 = icmp slt i32 %35, 7
  br i1 %36, label %37, label %167

37:                                               ; preds = %34
  %38 = load i32, ptr %5, align 4
  %39 = sext i32 %38 to i64
  %40 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %39
  %41 = load i64, ptr %40, align 8
  %42 = zext i64 %41 to i128
  %43 = shl i128 %42, 64
  %44 = load i32, ptr %6, align 4
  %45 = sext i32 %44 to i64
  %46 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %45
  %47 = load i64, ptr %46, align 8
  %48 = zext i64 %47 to i128
  %49 = or i128 %43, %48
  store i128 %49, ptr %8, align 16
  %50 = load i32, ptr %6, align 4
  %51 = sext i32 %50 to i64
  %52 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %51
  %53 = load i64, ptr %52, align 8
  %54 = zext i64 %53 to i128
  %55 = shl i128 %54, 64
  %56 = load i32, ptr %7, align 4
  %57 = sext i32 %56 to i64
  %58 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %57
  %59 = load i64, ptr %58, align 8
  %60 = zext i64 %59 to i128
  %61 = or i128 %55, %60
  store i128 %61, ptr %9, align 16
  %62 = load i128, ptr %8, align 16
  %63 = trunc i128 %62 to i72
  %64 = zext i72 %63 to i128
  store i128 %64, ptr %10, align 8
  %65 = load i128, ptr %9, align 16
  %66 = trunc i128 %65 to i72
  %67 = zext i72 %66 to i128
  store i128 %67, ptr %11, align 8
  %68 = load i64, ptr %4, align 8
  %69 = mul i64 %68, 31
  %70 = load i128, ptr %10, align 8
  %71 = trunc i128 %70 to i72
  %72 = load i128, ptr %11, align 8
  %73 = trunc i128 %72 to i72
  %74 = zext i72 %71 to i128
  store i128 %74, ptr %12, align 8
  %75 = getelementptr inbounds nuw { i64, i64 }, ptr %12, i32 0, i32 0
  %76 = load i64, ptr %75, align 8
  %77 = getelementptr inbounds nuw { i64, i64 }, ptr %12, i32 0, i32 1
  %78 = load i64, ptr %77, align 8
  %79 = zext i72 %73 to i128
  store i128 %79, ptr %13, align 8
  %80 = getelementptr inbounds nuw { i64, i64 }, ptr %13, i32 0, i32 0
  %81 = load i64, ptr %80, align 8
  %82 = getelementptr inbounds nuw { i64, i64 }, ptr %13, i32 0, i32 1
  %83 = load i64, ptr %82, align 8
  %84 = call i32 @cmp72(i64 noundef %76, i64 noundef %78, i64 noundef %81, i64 noundef %83)
  %85 = zext i32 %84 to i64
  %86 = add i64 %69, %85
  store i64 %86, ptr %4, align 8
  %87 = load i64, ptr %4, align 8
  %88 = mul i64 %87, 31
  %89 = load i128, ptr %10, align 8
  %90 = trunc i128 %89 to i72
  %91 = load i128, ptr %10, align 8
  %92 = trunc i128 %91 to i72
  %93 = zext i72 %90 to i128
  store i128 %93, ptr %14, align 8
  %94 = getelementptr inbounds nuw { i64, i64 }, ptr %14, i32 0, i32 0
  %95 = load i64, ptr %94, align 8
  %96 = getelementptr inbounds nuw { i64, i64 }, ptr %14, i32 0, i32 1
  %97 = load i64, ptr %96, align 8
  %98 = zext i72 %92 to i128
  store i128 %98, ptr %15, align 8
  %99 = getelementptr inbounds nuw { i64, i64 }, ptr %15, i32 0, i32 0
  %100 = load i64, ptr %99, align 8
  %101 = getelementptr inbounds nuw { i64, i64 }, ptr %15, i32 0, i32 1
  %102 = load i64, ptr %101, align 8
  %103 = call i32 @cmp72(i64 noundef %95, i64 noundef %97, i64 noundef %100, i64 noundef %102)
  %104 = zext i32 %103 to i64
  %105 = add i64 %88, %104
  store i64 %105, ptr %4, align 8
  %106 = load i64, ptr %4, align 8
  %107 = mul i64 %106, 31
  %108 = load i128, ptr %8, align 16
  %109 = load i128, ptr %9, align 16
  %110 = call i32 @cmp128(i128 noundef %108, i128 noundef %109)
  %111 = zext i32 %110 to i64
  %112 = add i64 %107, %111
  store i64 %112, ptr %4, align 8
  %113 = load i64, ptr %4, align 8
  %114 = mul i64 %113, 31
  %115 = load i128, ptr %9, align 16
  %116 = load i128, ptr %9, align 16
  %117 = call i32 @cmp128(i128 noundef %115, i128 noundef %116)
  %118 = zext i32 %117 to i64
  %119 = add i64 %114, %118
  store i64 %119, ptr %4, align 8
  %120 = load i64, ptr %4, align 8
  %121 = mul i64 %120, 31
  %122 = load i128, ptr %8, align 16
  %123 = call i32 @kcmp128(i128 noundef %122)
  %124 = zext i32 %123 to i64
  %125 = add i64 %121, %124
  store i64 %125, ptr %4, align 8
  %126 = load i64, ptr %4, align 8
  %127 = mul i64 %126, 31
  %128 = load i32, ptr %5, align 4
  %129 = sext i32 %128 to i64
  %130 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %129
  %131 = load i64, ptr %130, align 8
  %132 = load i32, ptr %6, align 4
  %133 = sext i32 %132 to i64
  %134 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %133
  %135 = load i64, ptr %134, align 8
  %136 = load i32, ptr %7, align 4
  %137 = and i32 %136, 1
  %138 = call i64 @addc(i64 noundef %131, i64 noundef %135, i32 noundef %137, ptr noundef %16)
  %139 = add i64 %127, %138
  store i64 %139, ptr %4, align 8
  %140 = load i64, ptr %4, align 8
  %141 = mul i64 %140, 31
  %142 = load i32, ptr %16, align 4
  %143 = sext i32 %142 to i64
  %144 = add i64 %141, %143
  store i64 %144, ptr %4, align 8
  %145 = load i64, ptr %4, align 8
  %146 = mul i64 %145, 31
  %147 = load i32, ptr %5, align 4
  %148 = sext i32 %147 to i64
  %149 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %148
  %150 = load i64, ptr %149, align 8
  %151 = load i32, ptr %6, align 4
  %152 = sext i32 %151 to i64
  %153 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %152
  %154 = load i64, ptr %153, align 8
  %155 = load i32, ptr %7, align 4
  %156 = and i32 %155, 1
  %157 = call i64 @subb(i64 noundef %150, i64 noundef %154, i32 noundef %156, ptr noundef %16)
  %158 = add i64 %146, %157
  store i64 %158, ptr %4, align 8
  %159 = load i64, ptr %4, align 8
  %160 = mul i64 %159, 31
  %161 = load i32, ptr %16, align 4
  %162 = sext i32 %161 to i64
  %163 = add i64 %160, %162
  store i64 %163, ptr %4, align 8
  br label %164

164:                                              ; preds = %37
  %165 = load i32, ptr %7, align 4
  %166 = add nsw i32 %165, 1
  store i32 %166, ptr %7, align 4
  br label %34, !llvm.loop !5

167:                                              ; preds = %34
  br label %168

168:                                              ; preds = %167
  %169 = load i32, ptr %6, align 4
  %170 = add nsw i32 %169, 1
  store i32 %170, ptr %6, align 4
  br label %30, !llvm.loop !7

171:                                              ; preds = %30
  br label %172

172:                                              ; preds = %171
  %173 = load i32, ptr %5, align 4
  %174 = add nsw i32 %173, 1
  store i32 %174, ptr %5, align 4
  br label %26, !llvm.loop !8

175:                                              ; preds = %26
  %176 = load i64, ptr %4, align 8
  %177 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %176)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %17, ptr align 16 @__const.main.a, i64 32, i1 false)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %18, ptr align 16 @__const.main.b, i64 32, i1 false)
  %178 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0
  %179 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0
  %180 = getelementptr inbounds [4 x i64], ptr %18, i64 0, i64 0
  call void @add4(ptr noundef %178, ptr noundef %179, ptr noundef %180)
  %181 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 3
  %182 = load i64, ptr %181, align 8
  %183 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 2
  %184 = load i64, ptr %183, align 16
  %185 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 1
  %186 = load i64, ptr %185, align 8
  %187 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0
  %188 = load i64, ptr %187, align 16
  %189 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %182, i64 noundef %184, i64 noundef %186, i64 noundef %188)
  %190 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0
  %191 = getelementptr inbounds [4 x i64], ptr %18, i64 0, i64 0
  %192 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0
  call void @sub4(ptr noundef %190, ptr noundef %191, ptr noundef %192)
  %193 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 3
  %194 = load i64, ptr %193, align 8
  %195 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 2
  %196 = load i64, ptr %195, align 16
  %197 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 1
  %198 = load i64, ptr %197, align 8
  %199 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0
  %200 = load i64, ptr %199, align 16
  %201 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %194, i64 noundef %196, i64 noundef %198, i64 noundef %200)
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @cmp72(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3) #0 {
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
  %14 = load i128, ptr %5, align 8
  %15 = trunc i128 %14 to i72
  %16 = getelementptr inbounds nuw { i64, i64 }, ptr %6, i32 0, i32 0
  store i64 %2, ptr %16, align 8
  %17 = getelementptr inbounds nuw { i64, i64 }, ptr %6, i32 0, i32 1
  store i64 %3, ptr %17, align 8
  %18 = load i128, ptr %6, align 8
  %19 = trunc i128 %18 to i72
  %20 = zext i72 %15 to i128
  store i128 %20, ptr %7, align 8
  %21 = zext i72 %19 to i128
  store i128 %21, ptr %8, align 8
  %22 = load i128, ptr %7, align 8
  %23 = trunc i128 %22 to i72
  %24 = sext i72 %23 to i128
  store i128 %24, ptr %9, align 8
  %25 = load i128, ptr %8, align 8
  %26 = trunc i128 %25 to i72
  %27 = sext i72 %26 to i128
  store i128 %27, ptr %10, align 8
  %28 = load i128, ptr %7, align 8
  %29 = trunc i128 %28 to i72
  %30 = load i128, ptr %8, align 8
  %31 = trunc i128 %30 to i72
  %32 = icmp eq i72 %29, %31
  %33 = zext i1 %32 to i32
  store i32 %33, ptr %11, align 4
  %34 = load i32, ptr %11, align 4
  %35 = mul i32 %34, 3
  %36 = load i128, ptr %7, align 8
  %37 = trunc i128 %36 to i72
  %38 = load i128, ptr %8, align 8
  %39 = trunc i128 %38 to i72
  %40 = icmp ne i72 %37, %39
  %41 = zext i1 %40 to i32
  %42 = add i32 %35, %41
  store i32 %42, ptr %11, align 4
  %43 = load i32, ptr %11, align 4
  %44 = mul i32 %43, 3
  %45 = load i128, ptr %7, align 8
  %46 = trunc i128 %45 to i72
  %47 = load i128, ptr %8, align 8
  %48 = trunc i128 %47 to i72
  %49 = icmp ult i72 %46, %48
  %50 = zext i1 %49 to i32
  %51 = add i32 %44, %50
  store i32 %51, ptr %11, align 4
  %52 = load i32, ptr %11, align 4
  %53 = mul i32 %52, 3
  %54 = load i128, ptr %7, align 8
  %55 = trunc i128 %54 to i72
  %56 = load i128, ptr %8, align 8
  %57 = trunc i128 %56 to i72
  %58 = icmp ule i72 %55, %57
  %59 = zext i1 %58 to i32
  %60 = add i32 %53, %59
  store i32 %60, ptr %11, align 4
  %61 = load i32, ptr %11, align 4
  %62 = mul i32 %61, 3
  %63 = load i128, ptr %7, align 8
  %64 = trunc i128 %63 to i72
  %65 = load i128, ptr %8, align 8
  %66 = trunc i128 %65 to i72
  %67 = icmp ugt i72 %64, %66
  %68 = zext i1 %67 to i32
  %69 = add i32 %62, %68
  store i32 %69, ptr %11, align 4
  %70 = load i32, ptr %11, align 4
  %71 = mul i32 %70, 3
  %72 = load i128, ptr %7, align 8
  %73 = trunc i128 %72 to i72
  %74 = load i128, ptr %8, align 8
  %75 = trunc i128 %74 to i72
  %76 = icmp uge i72 %73, %75
  %77 = zext i1 %76 to i32
  %78 = add i32 %71, %77
  store i32 %78, ptr %11, align 4
  %79 = load i32, ptr %11, align 4
  %80 = mul i32 %79, 3
  %81 = load i128, ptr %9, align 8
  %82 = trunc i128 %81 to i72
  %83 = load i128, ptr %10, align 8
  %84 = trunc i128 %83 to i72
  %85 = icmp slt i72 %82, %84
  %86 = zext i1 %85 to i32
  %87 = add i32 %80, %86
  store i32 %87, ptr %11, align 4
  %88 = load i32, ptr %11, align 4
  %89 = mul i32 %88, 3
  %90 = load i128, ptr %9, align 8
  %91 = trunc i128 %90 to i72
  %92 = load i128, ptr %10, align 8
  %93 = trunc i128 %92 to i72
  %94 = icmp sle i72 %91, %93
  %95 = zext i1 %94 to i32
  %96 = add i32 %89, %95
  store i32 %96, ptr %11, align 4
  %97 = load i32, ptr %11, align 4
  %98 = mul i32 %97, 3
  %99 = load i128, ptr %9, align 8
  %100 = trunc i128 %99 to i72
  %101 = load i128, ptr %10, align 8
  %102 = trunc i128 %101 to i72
  %103 = icmp sgt i72 %100, %102
  %104 = zext i1 %103 to i32
  %105 = add i32 %98, %104
  store i32 %105, ptr %11, align 4
  %106 = load i32, ptr %11, align 4
  %107 = mul i32 %106, 3
  %108 = load i128, ptr %9, align 8
  %109 = trunc i128 %108 to i72
  %110 = load i128, ptr %10, align 8
  %111 = trunc i128 %110 to i72
  %112 = icmp sge i72 %109, %111
  %113 = zext i1 %112 to i32
  %114 = add i32 %107, %113
  ret i32 %114
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @cmp128(i128 noundef %0, i128 noundef %1) #0 {
  %3 = alloca i128, align 16
  %4 = alloca i128, align 16
  %5 = alloca i128, align 16
  %6 = alloca i128, align 16
  %7 = alloca i32, align 4
  store i128 %0, ptr %3, align 16
  store i128 %1, ptr %4, align 16
  %8 = load i128, ptr %3, align 16
  store i128 %8, ptr %5, align 16
  %9 = load i128, ptr %4, align 16
  store i128 %9, ptr %6, align 16
  %10 = load i128, ptr %3, align 16
  %11 = load i128, ptr %4, align 16
  %12 = icmp eq i128 %10, %11
  %13 = zext i1 %12 to i32
  store i32 %13, ptr %7, align 4
  %14 = load i32, ptr %7, align 4
  %15 = mul i32 %14, 3
  %16 = load i128, ptr %3, align 16
  %17 = load i128, ptr %4, align 16
  %18 = icmp ne i128 %16, %17
  %19 = zext i1 %18 to i32
  %20 = add i32 %15, %19
  store i32 %20, ptr %7, align 4
  %21 = load i32, ptr %7, align 4
  %22 = mul i32 %21, 3
  %23 = load i128, ptr %3, align 16
  %24 = load i128, ptr %4, align 16
  %25 = icmp ult i128 %23, %24
  %26 = zext i1 %25 to i32
  %27 = add i32 %22, %26
  store i32 %27, ptr %7, align 4
  %28 = load i32, ptr %7, align 4
  %29 = mul i32 %28, 3
  %30 = load i128, ptr %3, align 16
  %31 = load i128, ptr %4, align 16
  %32 = icmp ule i128 %30, %31
  %33 = zext i1 %32 to i32
  %34 = add i32 %29, %33
  store i32 %34, ptr %7, align 4
  %35 = load i32, ptr %7, align 4
  %36 = mul i32 %35, 3
  %37 = load i128, ptr %3, align 16
  %38 = load i128, ptr %4, align 16
  %39 = icmp ugt i128 %37, %38
  %40 = zext i1 %39 to i32
  %41 = add i32 %36, %40
  store i32 %41, ptr %7, align 4
  %42 = load i32, ptr %7, align 4
  %43 = mul i32 %42, 3
  %44 = load i128, ptr %3, align 16
  %45 = load i128, ptr %4, align 16
  %46 = icmp uge i128 %44, %45
  %47 = zext i1 %46 to i32
  %48 = add i32 %43, %47
  store i32 %48, ptr %7, align 4
  %49 = load i32, ptr %7, align 4
  %50 = mul i32 %49, 3
  %51 = load i128, ptr %5, align 16
  %52 = load i128, ptr %6, align 16
  %53 = icmp slt i128 %51, %52
  %54 = zext i1 %53 to i32
  %55 = add i32 %50, %54
  store i32 %55, ptr %7, align 4
  %56 = load i32, ptr %7, align 4
  %57 = mul i32 %56, 3
  %58 = load i128, ptr %5, align 16
  %59 = load i128, ptr %6, align 16
  %60 = icmp sle i128 %58, %59
  %61 = zext i1 %60 to i32
  %62 = add i32 %57, %61
  store i32 %62, ptr %7, align 4
  %63 = load i32, ptr %7, align 4
  %64 = mul i32 %63, 3
  %65 = load i128, ptr %5, align 16
  %66 = load i128, ptr %6, align 16
  %67 = icmp sgt i128 %65, %66
  %68 = zext i1 %67 to i32
  %69 = add i32 %64, %68
  store i32 %69, ptr %7, align 4
  %70 = load i32, ptr %7, align 4
  %71 = mul i32 %70, 3
  %72 = load i128, ptr %5, align 16
  %73 = load i128, ptr %6, align 16
  %74 = icmp sge i128 %72, %73
  %75 = zext i1 %74 to i32
  %76 = add i32 %71, %75
  ret i32 %76
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @kcmp128(i128 noundef %0) #0 {
  %2 = alloca i128, align 16
  %3 = alloca i128, align 16
  %4 = alloca i32, align 4
  store i128 %0, ptr %2, align 16
  store i128 18446744073709551616, ptr %3, align 16
  %5 = load i128, ptr %2, align 16
  %6 = icmp ult i128 %5, 18446744073709551616
  %7 = zext i1 %6 to i32
  store i32 %7, ptr %4, align 4
  %8 = load i32, ptr %4, align 4
  %9 = mul i32 %8, 3
  %10 = load i128, ptr %2, align 16
  %11 = icmp ule i128 %10, 18446744073709551616
  %12 = zext i1 %11 to i32
  %13 = add i32 %9, %12
  store i32 %13, ptr %4, align 4
  %14 = load i32, ptr %4, align 4
  %15 = mul i32 %14, 3
  %16 = load i128, ptr %2, align 16
  %17 = icmp ugt i128 %16, 18446744073709551616
  %18 = zext i1 %17 to i32
  %19 = add i32 %15, %18
  store i32 %19, ptr %4, align 4
  %20 = load i32, ptr %4, align 4
  %21 = mul i32 %20, 3
  %22 = load i128, ptr %2, align 16
  %23 = icmp uge i128 %22, 18446744073709551616
  %24 = zext i1 %23 to i32
  %25 = add i32 %21, %24
  store i32 %25, ptr %4, align 4
  %26 = load i32, ptr %4, align 4
  %27 = mul i32 %26, 3
  %28 = load i128, ptr %2, align 16
  %29 = icmp slt i128 %28, 0
  %30 = zext i1 %29 to i32
  %31 = add i32 %27, %30
  store i32 %31, ptr %4, align 4
  %32 = load i32, ptr %4, align 4
  %33 = mul i32 %32, 3
  %34 = load i128, ptr %2, align 16
  %35 = icmp sgt i128 %34, -1
  %36 = zext i1 %35 to i32
  %37 = add i32 %33, %36
  store i32 %37, ptr %4, align 4
  %38 = load i32, ptr %4, align 4
  %39 = mul i32 %38, 3
  %40 = load i128, ptr %2, align 16
  %41 = icmp eq i128 %40, -1
  %42 = zext i1 %41 to i32
  %43 = add i32 %39, %42
  store i32 %43, ptr %4, align 4
  %44 = load i32, ptr %4, align 4
  %45 = mul i32 %44, 3
  %46 = load i128, ptr %2, align 16
  %47 = icmp sgt i128 %46, 100
  %48 = zext i1 %47 to i32
  %49 = add i32 %45, %48
  store i32 %49, ptr %4, align 4
  %50 = load i32, ptr %4, align 4
  %51 = mul i32 %50, 3
  %52 = load i128, ptr %2, align 16
  %53 = icmp ult i128 %52, 5
  %54 = zext i1 %53 to i32
  %55 = add i32 %51, %54
  store i32 %55, ptr %4, align 4
  %56 = load i32, ptr %4, align 4
  %57 = mul i32 %56, 3
  %58 = load i128, ptr %2, align 16
  %59 = icmp uge i128 %58, 5
  %60 = zext i1 %59 to i32
  %61 = add i32 %57, %60
  ret i32 %61
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @addc(i64 noundef %0, i64 noundef %1, i32 noundef %2, ptr noundef %3) #0 {
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i64 %0, ptr %5, align 8
  store i64 %1, ptr %6, align 8
  store i32 %2, ptr %7, align 4
  store ptr %3, ptr %8, align 8
  %13 = load i64, ptr %5, align 8
  %14 = load i64, ptr %6, align 8
  %15 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %13, i64 %14)
  %16 = extractvalue { i64, i1 } %15, 1
  %17 = extractvalue { i64, i1 } %15, 0
  store i64 %17, ptr %9, align 8
  %18 = zext i1 %16 to i32
  store i32 %18, ptr %11, align 4
  %19 = load i64, ptr %9, align 8
  %20 = load i32, ptr %7, align 4
  %21 = sext i32 %20 to i64
  %22 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %19, i64 %21)
  %23 = extractvalue { i64, i1 } %22, 1
  %24 = extractvalue { i64, i1 } %22, 0
  store i64 %24, ptr %10, align 8
  %25 = zext i1 %23 to i32
  store i32 %25, ptr %12, align 4
  %26 = load i32, ptr %11, align 4
  %27 = load i32, ptr %12, align 4
  %28 = or i32 %26, %27
  %29 = load ptr, ptr %8, align 8
  store i32 %28, ptr %29, align 4
  %30 = load i64, ptr %10, align 8
  ret i64 %30
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @subb(i64 noundef %0, i64 noundef %1, i32 noundef %2, ptr noundef %3) #0 {
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i64 %0, ptr %5, align 8
  store i64 %1, ptr %6, align 8
  store i32 %2, ptr %7, align 4
  store ptr %3, ptr %8, align 8
  %13 = load i64, ptr %5, align 8
  %14 = load i64, ptr %6, align 8
  %15 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %13, i64 %14)
  %16 = extractvalue { i64, i1 } %15, 1
  %17 = extractvalue { i64, i1 } %15, 0
  store i64 %17, ptr %9, align 8
  %18 = zext i1 %16 to i32
  store i32 %18, ptr %11, align 4
  %19 = load i64, ptr %9, align 8
  %20 = load i32, ptr %7, align 4
  %21 = sext i32 %20 to i64
  %22 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %19, i64 %21)
  %23 = extractvalue { i64, i1 } %22, 1
  %24 = extractvalue { i64, i1 } %22, 0
  store i64 %24, ptr %10, align 8
  %25 = zext i1 %23 to i32
  store i32 %25, ptr %12, align 4
  %26 = load i32, ptr %11, align 4
  %27 = load i32, ptr %12, align 4
  %28 = or i32 %26, %27
  %29 = load ptr, ptr %8, align 8
  store i32 %28, ptr %29, align 4
  %30 = load i64, ptr %10, align 8
  ret i64 %30
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

; Function Attrs: noinline nounwind uwtable
define internal void @add4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #0 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store ptr %1, ptr %5, align 8
  store ptr %2, ptr %6, align 8
  store i32 0, ptr %7, align 4
  store i32 0, ptr %8, align 4
  br label %9

9:                                                ; preds = %29, %3
  %10 = load i32, ptr %8, align 4
  %11 = icmp slt i32 %10, 4
  br i1 %11, label %12, label %32

12:                                               ; preds = %9
  %13 = load ptr, ptr %5, align 8
  %14 = load i32, ptr %8, align 4
  %15 = sext i32 %14 to i64
  %16 = getelementptr inbounds i64, ptr %13, i64 %15
  %17 = load i64, ptr %16, align 8
  %18 = load ptr, ptr %6, align 8
  %19 = load i32, ptr %8, align 4
  %20 = sext i32 %19 to i64
  %21 = getelementptr inbounds i64, ptr %18, i64 %20
  %22 = load i64, ptr %21, align 8
  %23 = load i32, ptr %7, align 4
  %24 = call i64 @addc(i64 noundef %17, i64 noundef %22, i32 noundef %23, ptr noundef %7)
  %25 = load ptr, ptr %4, align 8
  %26 = load i32, ptr %8, align 4
  %27 = sext i32 %26 to i64
  %28 = getelementptr inbounds i64, ptr %25, i64 %27
  store i64 %24, ptr %28, align 8
  br label %29

29:                                               ; preds = %12
  %30 = load i32, ptr %8, align 4
  %31 = add nsw i32 %30, 1
  store i32 %31, ptr %8, align 4
  br label %9, !llvm.loop !9

32:                                               ; preds = %9
  ret void
}

; Function Attrs: noinline nounwind uwtable
define internal void @sub4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #0 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
  store ptr %1, ptr %5, align 8
  store ptr %2, ptr %6, align 8
  store i32 0, ptr %7, align 4
  store i32 0, ptr %8, align 4
  br label %9

9:                                                ; preds = %29, %3
  %10 = load i32, ptr %8, align 4
  %11 = icmp slt i32 %10, 4
  br i1 %11, label %12, label %32

12:                                               ; preds = %9
  %13 = load ptr, ptr %5, align 8
  %14 = load i32, ptr %8, align 4
  %15 = sext i32 %14 to i64
  %16 = getelementptr inbounds i64, ptr %13, i64 %15
  %17 = load i64, ptr %16, align 8
  %18 = load ptr, ptr %6, align 8
  %19 = load i32, ptr %8, align 4
  %20 = sext i32 %19 to i64
  %21 = getelementptr inbounds i64, ptr %18, i64 %20
  %22 = load i64, ptr %21, align 8
  %23 = load i32, ptr %7, align 4
  %24 = call i64 @subb(i64 noundef %17, i64 noundef %22, i32 noundef %23, ptr noundef %7)
  %25 = load ptr, ptr %4, align 8
  %26 = load i32, ptr %8, align 4
  %27 = sext i32 %26 to i64
  %28 = getelementptr inbounds i64, ptr %25, i64 %27
  store i64 %24, ptr %28, align 8
  br label %29

29:                                               ; preds = %12
  %30 = load i32, ptr %8, align 4
  %31 = add nsw i32 %30, 1
  store i32 %31, ptr %8, align 4
  br label %9, !llvm.loop !10

32:                                               ; preds = %9
  ret void
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #4

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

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
!10 = distinct !{!10, !6}
