; @source: tests/e2e/src/arith/wide_compare_carry.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/wide_compare_carry.c'
source_filename = "tests/e2e/src/arith/wide_compare_carry.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [28 x i8] c"compares and carries: %llx\0A\00", align 1, !dbg !0
@__const.main.a = private unnamed_addr constant [4 x i64] [i64 -1, i64 -1, i64 5, i64 0], align 16
@__const.main.b = private unnamed_addr constant [4 x i64] [i64 1, i64 0, i64 -1, i64 7], align 16
@.str.1 = private unnamed_addr constant [27 x i8] c"add4: %llx %llx %llx %llx\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [27 x i8] c"sub4: %llx %llx %llx %llx\0A\00", align 1, !dbg !12

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !37 {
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
  call void @llvm.lifetime.start.p0(ptr %2) #6, !dbg !71
    #dbg_declare(ptr %2, !42, !DIExpression(), !72)
  call void @llvm.memset.p0.i64(ptr align 16 %2, i8 0, i64 56, i1 false), !dbg !73
  %21 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 1, !dbg !72
  store i64 1, ptr %21, align 8, !dbg !73
  %22 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 2, !dbg !72
  store i64 2, ptr %22, align 16, !dbg !73
  %23 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 3, !dbg !72
  store i64 9223372036854775807, ptr %23, align 8, !dbg !73
  %24 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 4, !dbg !72
  store i64 -9223372036854775808, ptr %24, align 16, !dbg !73
  %25 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 5, !dbg !72
  store i64 -1, ptr %25, align 8, !dbg !73
  %26 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 6, !dbg !72
  store i64 81985529216486895, ptr %26, align 16, !dbg !73
  call void @llvm.lifetime.start.p0(ptr %3) #6, !dbg !74
    #dbg_declare(ptr %3, !47, !DIExpression(), !75)
  store i32 7, ptr %3, align 4, !dbg !76, !tbaa !77
  call void @llvm.lifetime.start.p0(ptr %4) #6, !dbg !78
    #dbg_declare(ptr %4, !49, !DIExpression(), !79)
  store i64 0, ptr %4, align 8, !dbg !80, !tbaa !81
  call void @llvm.lifetime.start.p0(ptr %5) #6, !dbg !83
    #dbg_declare(ptr %5, !50, !DIExpression(), !84)
  store i32 0, ptr %5, align 4, !dbg !85, !tbaa !77
  br label %27, !dbg !83

27:                                               ; preds = %176, %0
  %28 = load i32, ptr %5, align 4, !dbg !86, !tbaa !77
  %29 = icmp slt i32 %28, 7, !dbg !87
  br i1 %29, label %31, label %30, !dbg !88

30:                                               ; preds = %27
  store i32 2, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %5) #6, !dbg !89
  br label %179

31:                                               ; preds = %27
  call void @llvm.lifetime.start.p0(ptr %7) #6, !dbg !90
    #dbg_declare(ptr %7, !52, !DIExpression(), !91)
  store i32 0, ptr %7, align 4, !dbg !92, !tbaa !77
  br label %32, !dbg !90

32:                                               ; preds = %172, %31
  %33 = load i32, ptr %7, align 4, !dbg !93, !tbaa !77
  %34 = icmp slt i32 %33, 7, !dbg !94
  br i1 %34, label %36, label %35, !dbg !95

35:                                               ; preds = %32
  store i32 5, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %7) #6, !dbg !96
  br label %175

36:                                               ; preds = %32
  call void @llvm.lifetime.start.p0(ptr %8) #6, !dbg !97
    #dbg_declare(ptr %8, !55, !DIExpression(), !98)
  store i32 0, ptr %8, align 4, !dbg !99, !tbaa !77
  br label %37, !dbg !97

37:                                               ; preds = %168, %36
  %38 = load i32, ptr %8, align 4, !dbg !100, !tbaa !77
  %39 = icmp slt i32 %38, 7, !dbg !101
  br i1 %39, label %41, label %40, !dbg !102

40:                                               ; preds = %37
  store i32 8, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %8) #6, !dbg !103
  br label %171

41:                                               ; preds = %37
  call void @llvm.lifetime.start.p0(ptr %9) #6, !dbg !104
    #dbg_declare(ptr %9, !58, !DIExpression(), !105)
  %42 = load i32, ptr %5, align 4, !dbg !106, !tbaa !77
  %43 = sext i32 %42 to i64, !dbg !107
  %44 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %43, !dbg !107
  %45 = load i64, ptr %44, align 8, !dbg !107, !tbaa !81
  %46 = zext i64 %45 to i128, !dbg !108
  %47 = shl i128 %46, 64, !dbg !109
  %48 = load i32, ptr %7, align 4, !dbg !110, !tbaa !77
  %49 = sext i32 %48 to i64, !dbg !111
  %50 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %49, !dbg !111
  %51 = load i64, ptr %50, align 8, !dbg !111, !tbaa !81
  %52 = zext i64 %51 to i128, !dbg !111
  %53 = or i128 %47, %52, !dbg !112
  store i128 %53, ptr %9, align 16, !dbg !113, !tbaa !114
  call void @llvm.lifetime.start.p0(ptr %10) #6, !dbg !104
    #dbg_declare(ptr %10, !61, !DIExpression(), !116)
  %54 = load i32, ptr %7, align 4, !dbg !117, !tbaa !77
  %55 = sext i32 %54 to i64, !dbg !118
  %56 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %55, !dbg !118
  %57 = load i64, ptr %56, align 8, !dbg !118, !tbaa !81
  %58 = zext i64 %57 to i128, !dbg !119
  %59 = shl i128 %58, 64, !dbg !120
  %60 = load i32, ptr %8, align 4, !dbg !121, !tbaa !77
  %61 = sext i32 %60 to i64, !dbg !122
  %62 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %61, !dbg !122
  %63 = load i64, ptr %62, align 8, !dbg !122, !tbaa !81
  %64 = zext i64 %63 to i128, !dbg !122
  %65 = or i128 %59, %64, !dbg !123
  store i128 %65, ptr %10, align 16, !dbg !124, !tbaa !114
  call void @llvm.lifetime.start.p0(ptr %11) #6, !dbg !125
    #dbg_declare(ptr %11, !62, !DIExpression(), !126)
  %66 = load i128, ptr %9, align 16, !dbg !127, !tbaa !114
  %67 = trunc i128 %66 to i72, !dbg !128
  %68 = zext i72 %67 to i128, !dbg !129
  store i128 %68, ptr %11, align 8, !dbg !130, !tbaa !131
  call void @llvm.lifetime.start.p0(ptr %12) #6, !dbg !125
    #dbg_declare(ptr %12, !63, !DIExpression(), !133)
  %69 = load i128, ptr %10, align 16, !dbg !134, !tbaa !114
  %70 = trunc i128 %69 to i72, !dbg !135
  %71 = zext i72 %70 to i128, !dbg !136
  store i128 %71, ptr %12, align 8, !dbg !137, !tbaa !131
  %72 = load i64, ptr %4, align 8, !dbg !138, !tbaa !81
  %73 = mul i64 %72, 31, !dbg !139
  %74 = load i128, ptr %11, align 8, !dbg !140, !tbaa !131
  %75 = trunc i128 %74 to i72, !dbg !141
  %76 = load i128, ptr %12, align 8, !dbg !142, !tbaa !131
  %77 = trunc i128 %76 to i72, !dbg !143
  %78 = zext i72 %75 to i128, !dbg !144
  store i128 %78, ptr %13, align 8, !dbg !145, !tbaa !131
  %79 = getelementptr inbounds nuw { i64, i64 }, ptr %13, i32 0, i32 0, !dbg !146
  %80 = load i64, ptr %79, align 8, !dbg !146
  %81 = getelementptr inbounds nuw { i64, i64 }, ptr %13, i32 0, i32 1, !dbg !146
  %82 = load i64, ptr %81, align 8, !dbg !146
  %83 = zext i72 %77 to i128, !dbg !144
  store i128 %83, ptr %14, align 8, !dbg !145, !tbaa !131
  %84 = getelementptr inbounds nuw { i64, i64 }, ptr %14, i32 0, i32 0, !dbg !146
  %85 = load i64, ptr %84, align 8, !dbg !146
  %86 = getelementptr inbounds nuw { i64, i64 }, ptr %14, i32 0, i32 1, !dbg !146
  %87 = load i64, ptr %86, align 8, !dbg !146
  %88 = call i32 @cmp72(i64 noundef %80, i64 noundef %82, i64 noundef %85, i64 noundef %87), !dbg !146
  %89 = zext i32 %88 to i64, !dbg !146
  %90 = add i64 %73, %89, !dbg !147
  store i64 %90, ptr %4, align 8, !dbg !148, !tbaa !81
  %91 = load i64, ptr %4, align 8, !dbg !149, !tbaa !81
  %92 = mul i64 %91, 31, !dbg !150
  %93 = load i128, ptr %11, align 8, !dbg !151, !tbaa !131
  %94 = trunc i128 %93 to i72, !dbg !152
  %95 = load i128, ptr %11, align 8, !dbg !153, !tbaa !131
  %96 = trunc i128 %95 to i72, !dbg !154
  %97 = zext i72 %94 to i128, !dbg !155
  store i128 %97, ptr %15, align 8, !dbg !156, !tbaa !131
  %98 = getelementptr inbounds nuw { i64, i64 }, ptr %15, i32 0, i32 0, !dbg !157
  %99 = load i64, ptr %98, align 8, !dbg !157
  %100 = getelementptr inbounds nuw { i64, i64 }, ptr %15, i32 0, i32 1, !dbg !157
  %101 = load i64, ptr %100, align 8, !dbg !157
  %102 = zext i72 %96 to i128, !dbg !155
  store i128 %102, ptr %16, align 8, !dbg !156, !tbaa !131
  %103 = getelementptr inbounds nuw { i64, i64 }, ptr %16, i32 0, i32 0, !dbg !157
  %104 = load i64, ptr %103, align 8, !dbg !157
  %105 = getelementptr inbounds nuw { i64, i64 }, ptr %16, i32 0, i32 1, !dbg !157
  %106 = load i64, ptr %105, align 8, !dbg !157
  %107 = call i32 @cmp72(i64 noundef %99, i64 noundef %101, i64 noundef %104, i64 noundef %106), !dbg !157
  %108 = zext i32 %107 to i64, !dbg !157
  %109 = add i64 %92, %108, !dbg !158
  store i64 %109, ptr %4, align 8, !dbg !159, !tbaa !81
  %110 = load i64, ptr %4, align 8, !dbg !160, !tbaa !81
  %111 = mul i64 %110, 31, !dbg !161
  %112 = load i128, ptr %9, align 16, !dbg !162, !tbaa !114
  %113 = load i128, ptr %10, align 16, !dbg !163, !tbaa !114
  %114 = call i32 @cmp128(i128 noundef %112, i128 noundef %113), !dbg !164
  %115 = zext i32 %114 to i64, !dbg !164
  %116 = add i64 %111, %115, !dbg !165
  store i64 %116, ptr %4, align 8, !dbg !166, !tbaa !81
  %117 = load i64, ptr %4, align 8, !dbg !167, !tbaa !81
  %118 = mul i64 %117, 31, !dbg !168
  %119 = load i128, ptr %10, align 16, !dbg !169, !tbaa !114
  %120 = load i128, ptr %10, align 16, !dbg !170, !tbaa !114
  %121 = call i32 @cmp128(i128 noundef %119, i128 noundef %120), !dbg !171
  %122 = zext i32 %121 to i64, !dbg !171
  %123 = add i64 %118, %122, !dbg !172
  store i64 %123, ptr %4, align 8, !dbg !173, !tbaa !81
  %124 = load i64, ptr %4, align 8, !dbg !174, !tbaa !81
  %125 = mul i64 %124, 31, !dbg !175
  %126 = load i128, ptr %9, align 16, !dbg !176, !tbaa !114
  %127 = call i32 @kcmp128(i128 noundef %126), !dbg !177
  %128 = zext i32 %127 to i64, !dbg !177
  %129 = add i64 %125, %128, !dbg !178
  store i64 %129, ptr %4, align 8, !dbg !179, !tbaa !81
  call void @llvm.lifetime.start.p0(ptr %17) #6, !dbg !180
    #dbg_declare(ptr %17, !64, !DIExpression(), !181)
  %130 = load i64, ptr %4, align 8, !dbg !182, !tbaa !81
  %131 = mul i64 %130, 31, !dbg !183
  %132 = load i32, ptr %5, align 4, !dbg !184, !tbaa !77
  %133 = sext i32 %132 to i64, !dbg !185
  %134 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %133, !dbg !185
  %135 = load i64, ptr %134, align 8, !dbg !185, !tbaa !81
  %136 = load i32, ptr %7, align 4, !dbg !186, !tbaa !77
  %137 = sext i32 %136 to i64, !dbg !187
  %138 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %137, !dbg !187
  %139 = load i64, ptr %138, align 8, !dbg !187, !tbaa !81
  %140 = load i32, ptr %8, align 4, !dbg !188, !tbaa !77
  %141 = and i32 %140, 1, !dbg !189
  %142 = call i64 @addc(i64 noundef %135, i64 noundef %139, i32 noundef %141, ptr noundef %17), !dbg !190
  %143 = add i64 %131, %142, !dbg !191
  store i64 %143, ptr %4, align 8, !dbg !192, !tbaa !81
  %144 = load i64, ptr %4, align 8, !dbg !193, !tbaa !81
  %145 = mul i64 %144, 31, !dbg !194
  %146 = load i32, ptr %17, align 4, !dbg !195, !tbaa !77
  %147 = sext i32 %146 to i64, !dbg !195
  %148 = add i64 %145, %147, !dbg !196
  store i64 %148, ptr %4, align 8, !dbg !197, !tbaa !81
  %149 = load i64, ptr %4, align 8, !dbg !198, !tbaa !81
  %150 = mul i64 %149, 31, !dbg !199
  %151 = load i32, ptr %5, align 4, !dbg !200, !tbaa !77
  %152 = sext i32 %151 to i64, !dbg !201
  %153 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %152, !dbg !201
  %154 = load i64, ptr %153, align 8, !dbg !201, !tbaa !81
  %155 = load i32, ptr %7, align 4, !dbg !202, !tbaa !77
  %156 = sext i32 %155 to i64, !dbg !203
  %157 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %156, !dbg !203
  %158 = load i64, ptr %157, align 8, !dbg !203, !tbaa !81
  %159 = load i32, ptr %8, align 4, !dbg !204, !tbaa !77
  %160 = and i32 %159, 1, !dbg !205
  %161 = call i64 @subb(i64 noundef %154, i64 noundef %158, i32 noundef %160, ptr noundef %17), !dbg !206
  %162 = add i64 %150, %161, !dbg !207
  store i64 %162, ptr %4, align 8, !dbg !208, !tbaa !81
  %163 = load i64, ptr %4, align 8, !dbg !209, !tbaa !81
  %164 = mul i64 %163, 31, !dbg !210
  %165 = load i32, ptr %17, align 4, !dbg !211, !tbaa !77
  %166 = sext i32 %165 to i64, !dbg !211
  %167 = add i64 %164, %166, !dbg !212
  store i64 %167, ptr %4, align 8, !dbg !213, !tbaa !81
  call void @llvm.lifetime.end.p0(ptr %17) #6, !dbg !214
  call void @llvm.lifetime.end.p0(ptr %12) #6, !dbg !214
  call void @llvm.lifetime.end.p0(ptr %11) #6, !dbg !214
  call void @llvm.lifetime.end.p0(ptr %10) #6, !dbg !214
  call void @llvm.lifetime.end.p0(ptr %9) #6, !dbg !214
  br label %168, !dbg !215

168:                                              ; preds = %41
  %169 = load i32, ptr %8, align 4, !dbg !216, !tbaa !77
  %170 = add nsw i32 %169, 1, !dbg !217
  store i32 %170, ptr %8, align 4, !dbg !218, !tbaa !77
  br label %37, !dbg !103, !llvm.loop !219

171:                                              ; preds = %40
  br label %172, !dbg !223

172:                                              ; preds = %171
  %173 = load i32, ptr %7, align 4, !dbg !224, !tbaa !77
  %174 = add nsw i32 %173, 1, !dbg !225
  store i32 %174, ptr %7, align 4, !dbg !226, !tbaa !77
  br label %32, !dbg !96, !llvm.loop !227

175:                                              ; preds = %35
  br label %176, !dbg !230

176:                                              ; preds = %175
  %177 = load i32, ptr %5, align 4, !dbg !231, !tbaa !77
  %178 = add nsw i32 %177, 1, !dbg !232
  store i32 %178, ptr %5, align 4, !dbg !233, !tbaa !77
  br label %27, !dbg !89, !llvm.loop !234

179:                                              ; preds = %30
  %180 = load i64, ptr %4, align 8, !dbg !237, !tbaa !81
  %181 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %180), !dbg !238
  call void @llvm.lifetime.start.p0(ptr %18) #6, !dbg !239
    #dbg_declare(ptr %18, !65, !DIExpression(), !240)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %18, ptr align 16 @__const.main.a, i64 32, i1 false), !dbg !241
  call void @llvm.lifetime.start.p0(ptr %19) #6, !dbg !239
    #dbg_declare(ptr %19, !69, !DIExpression(), !242)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %19, ptr align 16 @__const.main.b, i64 32, i1 false), !dbg !243
  call void @llvm.lifetime.start.p0(ptr %20) #6, !dbg !239
    #dbg_declare(ptr %20, !70, !DIExpression(), !244)
  %182 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 0, !dbg !245
  %183 = getelementptr inbounds [4 x i64], ptr %18, i64 0, i64 0, !dbg !246
  %184 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0, !dbg !247
  call void @add4(ptr noundef %182, ptr noundef %183, ptr noundef %184), !dbg !248
  %185 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 3, !dbg !249
  %186 = load i64, ptr %185, align 8, !dbg !249, !tbaa !81
  %187 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 2, !dbg !250
  %188 = load i64, ptr %187, align 16, !dbg !250, !tbaa !81
  %189 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 1, !dbg !251
  %190 = load i64, ptr %189, align 8, !dbg !251, !tbaa !81
  %191 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 0, !dbg !252
  %192 = load i64, ptr %191, align 16, !dbg !252, !tbaa !81
  %193 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %186, i64 noundef %188, i64 noundef %190, i64 noundef %192), !dbg !253
  %194 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 0, !dbg !254
  %195 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0, !dbg !255
  %196 = getelementptr inbounds [4 x i64], ptr %18, i64 0, i64 0, !dbg !256
  call void @sub4(ptr noundef %194, ptr noundef %195, ptr noundef %196), !dbg !257
  %197 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 3, !dbg !258
  %198 = load i64, ptr %197, align 8, !dbg !258, !tbaa !81
  %199 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 2, !dbg !259
  %200 = load i64, ptr %199, align 16, !dbg !259, !tbaa !81
  %201 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 1, !dbg !260
  %202 = load i64, ptr %201, align 8, !dbg !260, !tbaa !81
  %203 = getelementptr inbounds [4 x i64], ptr %20, i64 0, i64 0, !dbg !261
  %204 = load i64, ptr %203, align 16, !dbg !261, !tbaa !81
  %205 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %198, i64 noundef %200, i64 noundef %202, i64 noundef %204), !dbg !262
  store i32 0, ptr %1, align 4, !dbg !263
  store i32 1, ptr %6, align 4
  call void @llvm.lifetime.end.p0(ptr %20) #6, !dbg !264
  call void @llvm.lifetime.end.p0(ptr %19) #6, !dbg !264
  call void @llvm.lifetime.end.p0(ptr %18) #6, !dbg !264
  call void @llvm.lifetime.end.p0(ptr %4) #6, !dbg !264
  call void @llvm.lifetime.end.p0(ptr %3) #6, !dbg !264
  call void @llvm.lifetime.end.p0(ptr %2) #6, !dbg !264
  %206 = load i32, ptr %1, align 4, !dbg !265
  ret i32 %206, !dbg !266
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

; Function Attrs: noinline nounwind uwtable
define internal i32 @cmp72(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3) #3 !dbg !267 {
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
  %14 = load i128, ptr %5, align 8, !tbaa !131
  %15 = trunc i128 %14 to i72
  %16 = getelementptr inbounds nuw { i64, i64 }, ptr %6, i32 0, i32 0
  store i64 %2, ptr %16, align 8
  %17 = getelementptr inbounds nuw { i64, i64 }, ptr %6, i32 0, i32 1
  store i64 %3, ptr %17, align 8
  %18 = load i128, ptr %6, align 8, !tbaa !131
  %19 = trunc i128 %18 to i72
  %20 = zext i72 %15 to i128
  store i128 %20, ptr %7, align 8, !tbaa !131
    #dbg_declare(ptr %7, !272, !DIExpression(), !277)
  %21 = zext i72 %19 to i128
  store i128 %21, ptr %8, align 8, !tbaa !131
    #dbg_declare(ptr %8, !273, !DIExpression(), !277)
  call void @llvm.lifetime.start.p0(ptr %9) #6, !dbg !278
    #dbg_declare(ptr %9, !274, !DIExpression(), !277)
  %22 = load i128, ptr %7, align 8, !dbg !279, !tbaa !131
  %23 = trunc i128 %22 to i72, !dbg !280
  %24 = sext i72 %23 to i128, !dbg !281
  store i128 %24, ptr %9, align 8, !dbg !282, !tbaa !131
  call void @llvm.lifetime.start.p0(ptr %10) #6, !dbg !278
    #dbg_declare(ptr %10, !275, !DIExpression(), !277)
  %25 = load i128, ptr %8, align 8, !dbg !283, !tbaa !131
  %26 = trunc i128 %25 to i72, !dbg !284
  %27 = sext i72 %26 to i128, !dbg !285
  store i128 %27, ptr %10, align 8, !dbg !286, !tbaa !131
  call void @llvm.lifetime.start.p0(ptr %11) #6, !dbg !277
    #dbg_declare(ptr %11, !276, !DIExpression(), !277)
  %28 = load i128, ptr %7, align 8, !dbg !277, !tbaa !131
  %29 = trunc i128 %28 to i72, !dbg !277
  %30 = load i128, ptr %8, align 8, !dbg !277, !tbaa !131
  %31 = trunc i128 %30 to i72, !dbg !277
  %32 = icmp eq i72 %29, %31, !dbg !287
  %33 = zext i1 %32 to i32, !dbg !288
  store i32 %33, ptr %11, align 4, !dbg !289, !tbaa !77
  %34 = load i32, ptr %11, align 4, !dbg !277, !tbaa !77
  %35 = mul i32 %34, 3, !dbg !277
  %36 = load i128, ptr %7, align 8, !dbg !277, !tbaa !131
  %37 = trunc i128 %36 to i72, !dbg !277
  %38 = load i128, ptr %8, align 8, !dbg !277, !tbaa !131
  %39 = trunc i128 %38 to i72, !dbg !277
  %40 = icmp ne i72 %37, %39, !dbg !277
  %41 = zext i1 %40 to i32, !dbg !277
  %42 = add i32 %35, %41, !dbg !290
  store i32 %42, ptr %11, align 4, !dbg !291, !tbaa !77
  %43 = load i32, ptr %11, align 4, !dbg !277, !tbaa !77
  %44 = mul i32 %43, 3, !dbg !277
  %45 = load i128, ptr %7, align 8, !dbg !277, !tbaa !131
  %46 = trunc i128 %45 to i72, !dbg !277
  %47 = load i128, ptr %8, align 8, !dbg !277, !tbaa !131
  %48 = trunc i128 %47 to i72, !dbg !277
  %49 = icmp ult i72 %46, %48, !dbg !277
  %50 = zext i1 %49 to i32, !dbg !277
  %51 = add i32 %44, %50, !dbg !292
  store i32 %51, ptr %11, align 4, !dbg !293, !tbaa !77
  %52 = load i32, ptr %11, align 4, !dbg !277, !tbaa !77
  %53 = mul i32 %52, 3, !dbg !277
  %54 = load i128, ptr %7, align 8, !dbg !277, !tbaa !131
  %55 = trunc i128 %54 to i72, !dbg !277
  %56 = load i128, ptr %8, align 8, !dbg !277, !tbaa !131
  %57 = trunc i128 %56 to i72, !dbg !277
  %58 = icmp ule i72 %55, %57, !dbg !277
  %59 = zext i1 %58 to i32, !dbg !277
  %60 = add i32 %53, %59, !dbg !294
  store i32 %60, ptr %11, align 4, !dbg !295, !tbaa !77
  %61 = load i32, ptr %11, align 4, !dbg !277, !tbaa !77
  %62 = mul i32 %61, 3, !dbg !277
  %63 = load i128, ptr %7, align 8, !dbg !277, !tbaa !131
  %64 = trunc i128 %63 to i72, !dbg !277
  %65 = load i128, ptr %8, align 8, !dbg !277, !tbaa !131
  %66 = trunc i128 %65 to i72, !dbg !277
  %67 = icmp ugt i72 %64, %66, !dbg !277
  %68 = zext i1 %67 to i32, !dbg !277
  %69 = add i32 %62, %68, !dbg !296
  store i32 %69, ptr %11, align 4, !dbg !297, !tbaa !77
  %70 = load i32, ptr %11, align 4, !dbg !277, !tbaa !77
  %71 = mul i32 %70, 3, !dbg !277
  %72 = load i128, ptr %7, align 8, !dbg !277, !tbaa !131
  %73 = trunc i128 %72 to i72, !dbg !277
  %74 = load i128, ptr %8, align 8, !dbg !277, !tbaa !131
  %75 = trunc i128 %74 to i72, !dbg !277
  %76 = icmp uge i72 %73, %75, !dbg !277
  %77 = zext i1 %76 to i32, !dbg !277
  %78 = add i32 %71, %77, !dbg !298
  store i32 %78, ptr %11, align 4, !dbg !299, !tbaa !77
  %79 = load i32, ptr %11, align 4, !dbg !277, !tbaa !77
  %80 = mul i32 %79, 3, !dbg !277
  %81 = load i128, ptr %9, align 8, !dbg !277, !tbaa !131
  %82 = trunc i128 %81 to i72, !dbg !277
  %83 = load i128, ptr %10, align 8, !dbg !277, !tbaa !131
  %84 = trunc i128 %83 to i72, !dbg !277
  %85 = icmp slt i72 %82, %84, !dbg !277
  %86 = zext i1 %85 to i32, !dbg !277
  %87 = add i32 %80, %86, !dbg !300
  store i32 %87, ptr %11, align 4, !dbg !301, !tbaa !77
  %88 = load i32, ptr %11, align 4, !dbg !277, !tbaa !77
  %89 = mul i32 %88, 3, !dbg !277
  %90 = load i128, ptr %9, align 8, !dbg !277, !tbaa !131
  %91 = trunc i128 %90 to i72, !dbg !277
  %92 = load i128, ptr %10, align 8, !dbg !277, !tbaa !131
  %93 = trunc i128 %92 to i72, !dbg !277
  %94 = icmp sle i72 %91, %93, !dbg !277
  %95 = zext i1 %94 to i32, !dbg !277
  %96 = add i32 %89, %95, !dbg !302
  store i32 %96, ptr %11, align 4, !dbg !303, !tbaa !77
  %97 = load i32, ptr %11, align 4, !dbg !277, !tbaa !77
  %98 = mul i32 %97, 3, !dbg !277
  %99 = load i128, ptr %9, align 8, !dbg !277, !tbaa !131
  %100 = trunc i128 %99 to i72, !dbg !277
  %101 = load i128, ptr %10, align 8, !dbg !277, !tbaa !131
  %102 = trunc i128 %101 to i72, !dbg !277
  %103 = icmp sgt i72 %100, %102, !dbg !277
  %104 = zext i1 %103 to i32, !dbg !277
  %105 = add i32 %98, %104, !dbg !304
  store i32 %105, ptr %11, align 4, !dbg !305, !tbaa !77
  %106 = load i32, ptr %11, align 4, !dbg !277, !tbaa !77
  %107 = mul i32 %106, 3, !dbg !277
  %108 = load i128, ptr %9, align 8, !dbg !277, !tbaa !131
  %109 = trunc i128 %108 to i72, !dbg !277
  %110 = load i128, ptr %10, align 8, !dbg !277, !tbaa !131
  %111 = trunc i128 %110 to i72, !dbg !277
  %112 = icmp sge i72 %109, %111, !dbg !277
  %113 = zext i1 %112 to i32, !dbg !277
  %114 = add i32 %107, %113, !dbg !306
  call void @llvm.lifetime.end.p0(ptr %11) #6, !dbg !277
  call void @llvm.lifetime.end.p0(ptr %10) #6, !dbg !277
  call void @llvm.lifetime.end.p0(ptr %9) #6, !dbg !277
  ret i32 %114, !dbg !307
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @cmp128(i128 noundef %0, i128 noundef %1) #3 !dbg !308 {
  %3 = alloca i128, align 16
  %4 = alloca i128, align 16
  %5 = alloca i128, align 16
  %6 = alloca i128, align 16
  %7 = alloca i32, align 4
  store i128 %0, ptr %3, align 16, !tbaa !114
    #dbg_declare(ptr %3, !312, !DIExpression(), !317)
  store i128 %1, ptr %4, align 16, !tbaa !114
    #dbg_declare(ptr %4, !313, !DIExpression(), !317)
  call void @llvm.lifetime.start.p0(ptr %5) #6, !dbg !318
    #dbg_declare(ptr %5, !314, !DIExpression(), !317)
  %8 = load i128, ptr %3, align 16, !dbg !319, !tbaa !114
  store i128 %8, ptr %5, align 16, !dbg !320, !tbaa !114
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !318
    #dbg_declare(ptr %6, !315, !DIExpression(), !317)
  %9 = load i128, ptr %4, align 16, !dbg !321, !tbaa !114
  store i128 %9, ptr %6, align 16, !dbg !322, !tbaa !114
  call void @llvm.lifetime.start.p0(ptr %7) #6, !dbg !317
    #dbg_declare(ptr %7, !316, !DIExpression(), !317)
  %10 = load i128, ptr %3, align 16, !dbg !317, !tbaa !114
  %11 = load i128, ptr %4, align 16, !dbg !317, !tbaa !114
  %12 = icmp eq i128 %10, %11, !dbg !323
  %13 = zext i1 %12 to i32, !dbg !324
  store i32 %13, ptr %7, align 4, !dbg !325, !tbaa !77
  %14 = load i32, ptr %7, align 4, !dbg !317, !tbaa !77
  %15 = mul i32 %14, 3, !dbg !317
  %16 = load i128, ptr %3, align 16, !dbg !317, !tbaa !114
  %17 = load i128, ptr %4, align 16, !dbg !317, !tbaa !114
  %18 = icmp ne i128 %16, %17, !dbg !317
  %19 = zext i1 %18 to i32, !dbg !317
  %20 = add i32 %15, %19, !dbg !326
  store i32 %20, ptr %7, align 4, !dbg !327, !tbaa !77
  %21 = load i32, ptr %7, align 4, !dbg !317, !tbaa !77
  %22 = mul i32 %21, 3, !dbg !317
  %23 = load i128, ptr %3, align 16, !dbg !317, !tbaa !114
  %24 = load i128, ptr %4, align 16, !dbg !317, !tbaa !114
  %25 = icmp ult i128 %23, %24, !dbg !317
  %26 = zext i1 %25 to i32, !dbg !317
  %27 = add i32 %22, %26, !dbg !328
  store i32 %27, ptr %7, align 4, !dbg !329, !tbaa !77
  %28 = load i32, ptr %7, align 4, !dbg !317, !tbaa !77
  %29 = mul i32 %28, 3, !dbg !317
  %30 = load i128, ptr %3, align 16, !dbg !317, !tbaa !114
  %31 = load i128, ptr %4, align 16, !dbg !317, !tbaa !114
  %32 = icmp ule i128 %30, %31, !dbg !317
  %33 = zext i1 %32 to i32, !dbg !317
  %34 = add i32 %29, %33, !dbg !330
  store i32 %34, ptr %7, align 4, !dbg !331, !tbaa !77
  %35 = load i32, ptr %7, align 4, !dbg !317, !tbaa !77
  %36 = mul i32 %35, 3, !dbg !317
  %37 = load i128, ptr %3, align 16, !dbg !317, !tbaa !114
  %38 = load i128, ptr %4, align 16, !dbg !317, !tbaa !114
  %39 = icmp ugt i128 %37, %38, !dbg !317
  %40 = zext i1 %39 to i32, !dbg !317
  %41 = add i32 %36, %40, !dbg !332
  store i32 %41, ptr %7, align 4, !dbg !333, !tbaa !77
  %42 = load i32, ptr %7, align 4, !dbg !317, !tbaa !77
  %43 = mul i32 %42, 3, !dbg !317
  %44 = load i128, ptr %3, align 16, !dbg !317, !tbaa !114
  %45 = load i128, ptr %4, align 16, !dbg !317, !tbaa !114
  %46 = icmp uge i128 %44, %45, !dbg !317
  %47 = zext i1 %46 to i32, !dbg !317
  %48 = add i32 %43, %47, !dbg !334
  store i32 %48, ptr %7, align 4, !dbg !335, !tbaa !77
  %49 = load i32, ptr %7, align 4, !dbg !317, !tbaa !77
  %50 = mul i32 %49, 3, !dbg !317
  %51 = load i128, ptr %5, align 16, !dbg !317, !tbaa !114
  %52 = load i128, ptr %6, align 16, !dbg !317, !tbaa !114
  %53 = icmp slt i128 %51, %52, !dbg !317
  %54 = zext i1 %53 to i32, !dbg !317
  %55 = add i32 %50, %54, !dbg !336
  store i32 %55, ptr %7, align 4, !dbg !337, !tbaa !77
  %56 = load i32, ptr %7, align 4, !dbg !317, !tbaa !77
  %57 = mul i32 %56, 3, !dbg !317
  %58 = load i128, ptr %5, align 16, !dbg !317, !tbaa !114
  %59 = load i128, ptr %6, align 16, !dbg !317, !tbaa !114
  %60 = icmp sle i128 %58, %59, !dbg !317
  %61 = zext i1 %60 to i32, !dbg !317
  %62 = add i32 %57, %61, !dbg !338
  store i32 %62, ptr %7, align 4, !dbg !339, !tbaa !77
  %63 = load i32, ptr %7, align 4, !dbg !317, !tbaa !77
  %64 = mul i32 %63, 3, !dbg !317
  %65 = load i128, ptr %5, align 16, !dbg !317, !tbaa !114
  %66 = load i128, ptr %6, align 16, !dbg !317, !tbaa !114
  %67 = icmp sgt i128 %65, %66, !dbg !317
  %68 = zext i1 %67 to i32, !dbg !317
  %69 = add i32 %64, %68, !dbg !340
  store i32 %69, ptr %7, align 4, !dbg !341, !tbaa !77
  %70 = load i32, ptr %7, align 4, !dbg !317, !tbaa !77
  %71 = mul i32 %70, 3, !dbg !317
  %72 = load i128, ptr %5, align 16, !dbg !317, !tbaa !114
  %73 = load i128, ptr %6, align 16, !dbg !317, !tbaa !114
  %74 = icmp sge i128 %72, %73, !dbg !317
  %75 = zext i1 %74 to i32, !dbg !317
  %76 = add i32 %71, %75, !dbg !342
  call void @llvm.lifetime.end.p0(ptr %7) #6, !dbg !317
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !317
  call void @llvm.lifetime.end.p0(ptr %5) #6, !dbg !317
  ret i32 %76, !dbg !343
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @kcmp128(i128 noundef %0) #3 !dbg !344 {
  %2 = alloca i128, align 16
  %3 = alloca i128, align 16
  %4 = alloca i32, align 4
  store i128 %0, ptr %2, align 16, !tbaa !114
    #dbg_declare(ptr %2, !348, !DIExpression(), !352)
  call void @llvm.lifetime.start.p0(ptr %3) #6, !dbg !353
    #dbg_declare(ptr %3, !349, !DIExpression(), !354)
  store i128 18446744073709551616, ptr %3, align 16, !dbg !355, !tbaa !114
  call void @llvm.lifetime.start.p0(ptr %4) #6, !dbg !356
    #dbg_declare(ptr %4, !351, !DIExpression(), !357)
  %5 = load i128, ptr %2, align 16, !dbg !358, !tbaa !114
  %6 = icmp ult i128 %5, 18446744073709551616, !dbg !359
  %7 = zext i1 %6 to i32, !dbg !360
  store i32 %7, ptr %4, align 4, !dbg !361, !tbaa !77
  %8 = load i32, ptr %4, align 4, !dbg !362, !tbaa !77
  %9 = mul i32 %8, 3, !dbg !363
  %10 = load i128, ptr %2, align 16, !dbg !364, !tbaa !114
  %11 = icmp ule i128 %10, 18446744073709551616, !dbg !365
  %12 = zext i1 %11 to i32, !dbg !365
  %13 = add i32 %9, %12, !dbg !366
  store i32 %13, ptr %4, align 4, !dbg !367, !tbaa !77
  %14 = load i32, ptr %4, align 4, !dbg !368, !tbaa !77
  %15 = mul i32 %14, 3, !dbg !369
  %16 = load i128, ptr %2, align 16, !dbg !370, !tbaa !114
  %17 = icmp ugt i128 %16, 18446744073709551616, !dbg !371
  %18 = zext i1 %17 to i32, !dbg !371
  %19 = add i32 %15, %18, !dbg !372
  store i32 %19, ptr %4, align 4, !dbg !373, !tbaa !77
  %20 = load i32, ptr %4, align 4, !dbg !374, !tbaa !77
  %21 = mul i32 %20, 3, !dbg !375
  %22 = load i128, ptr %2, align 16, !dbg !376, !tbaa !114
  %23 = icmp uge i128 %22, 18446744073709551616, !dbg !377
  %24 = zext i1 %23 to i32, !dbg !377
  %25 = add i32 %21, %24, !dbg !378
  store i32 %25, ptr %4, align 4, !dbg !379, !tbaa !77
  %26 = load i32, ptr %4, align 4, !dbg !380, !tbaa !77
  %27 = mul i32 %26, 3, !dbg !381
  %28 = load i128, ptr %2, align 16, !dbg !382, !tbaa !114
  %29 = icmp slt i128 %28, 0, !dbg !383
  %30 = zext i1 %29 to i32, !dbg !383
  %31 = add i32 %27, %30, !dbg !384
  store i32 %31, ptr %4, align 4, !dbg !385, !tbaa !77
  %32 = load i32, ptr %4, align 4, !dbg !386, !tbaa !77
  %33 = mul i32 %32, 3, !dbg !387
  %34 = load i128, ptr %2, align 16, !dbg !388, !tbaa !114
  %35 = icmp sgt i128 %34, -1, !dbg !389
  %36 = zext i1 %35 to i32, !dbg !389
  %37 = add i32 %33, %36, !dbg !390
  store i32 %37, ptr %4, align 4, !dbg !391, !tbaa !77
  %38 = load i32, ptr %4, align 4, !dbg !392, !tbaa !77
  %39 = mul i32 %38, 3, !dbg !393
  %40 = load i128, ptr %2, align 16, !dbg !394, !tbaa !114
  %41 = icmp eq i128 %40, -1, !dbg !395
  %42 = zext i1 %41 to i32, !dbg !395
  %43 = add i32 %39, %42, !dbg !396
  store i32 %43, ptr %4, align 4, !dbg !397, !tbaa !77
  %44 = load i32, ptr %4, align 4, !dbg !398, !tbaa !77
  %45 = mul i32 %44, 3, !dbg !399
  %46 = load i128, ptr %2, align 16, !dbg !400, !tbaa !114
  %47 = icmp sgt i128 %46, 100, !dbg !401
  %48 = zext i1 %47 to i32, !dbg !401
  %49 = add i32 %45, %48, !dbg !402
  store i32 %49, ptr %4, align 4, !dbg !403, !tbaa !77
  %50 = load i32, ptr %4, align 4, !dbg !404, !tbaa !77
  %51 = mul i32 %50, 3, !dbg !405
  %52 = load i128, ptr %2, align 16, !dbg !406, !tbaa !114
  %53 = icmp ult i128 %52, 5, !dbg !407
  %54 = zext i1 %53 to i32, !dbg !407
  %55 = add i32 %51, %54, !dbg !408
  store i32 %55, ptr %4, align 4, !dbg !409, !tbaa !77
  %56 = load i32, ptr %4, align 4, !dbg !410, !tbaa !77
  %57 = mul i32 %56, 3, !dbg !411
  %58 = load i128, ptr %2, align 16, !dbg !412, !tbaa !114
  %59 = icmp uge i128 %58, 5, !dbg !413
  %60 = zext i1 %59 to i32, !dbg !413
  %61 = add i32 %57, %60, !dbg !414
  call void @llvm.lifetime.end.p0(ptr %4) #6, !dbg !415
  call void @llvm.lifetime.end.p0(ptr %3) #6, !dbg !415
  ret i32 %61, !dbg !416
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @addc(i64 noundef %0, i64 noundef %1, i32 noundef %2, ptr noundef %3) #3 !dbg !417 {
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i64 %0, ptr %5, align 8, !tbaa !81
    #dbg_declare(ptr %5, !422, !DIExpression(), !430)
  store i64 %1, ptr %6, align 8, !tbaa !81
    #dbg_declare(ptr %6, !423, !DIExpression(), !431)
  store i32 %2, ptr %7, align 4, !tbaa !77
    #dbg_declare(ptr %7, !424, !DIExpression(), !432)
  store ptr %3, ptr %8, align 8, !tbaa !433
    #dbg_declare(ptr %8, !425, !DIExpression(), !436)
  call void @llvm.lifetime.start.p0(ptr %9) #6, !dbg !437
    #dbg_declare(ptr %9, !426, !DIExpression(), !438)
  call void @llvm.lifetime.start.p0(ptr %10) #6, !dbg !437
    #dbg_declare(ptr %10, !427, !DIExpression(), !439)
  call void @llvm.lifetime.start.p0(ptr %11) #6, !dbg !440
    #dbg_declare(ptr %11, !428, !DIExpression(), !441)
  %13 = load i64, ptr %5, align 8, !dbg !442, !tbaa !81
  %14 = load i64, ptr %6, align 8, !dbg !443, !tbaa !81
  %15 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %13, i64 %14), !dbg !444
  %16 = extractvalue { i64, i1 } %15, 1, !dbg !445
  %17 = extractvalue { i64, i1 } %15, 0, !dbg !444
  store i64 %17, ptr %9, align 8, !dbg !444
  %18 = zext i1 %16 to i32, !dbg !446
  store i32 %18, ptr %11, align 4, !dbg !447, !tbaa !77
  call void @llvm.lifetime.start.p0(ptr %12) #6, !dbg !448
    #dbg_declare(ptr %12, !429, !DIExpression(), !449)
  %19 = load i64, ptr %9, align 8, !dbg !450, !tbaa !81
  %20 = load i32, ptr %7, align 4, !dbg !451, !tbaa !77
  %21 = sext i32 %20 to i64, !dbg !452
  %22 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %19, i64 %21), !dbg !453
  %23 = extractvalue { i64, i1 } %22, 1, !dbg !454
  %24 = extractvalue { i64, i1 } %22, 0, !dbg !453
  store i64 %24, ptr %10, align 8, !dbg !453
  %25 = zext i1 %23 to i32, !dbg !455
  store i32 %25, ptr %12, align 4, !dbg !456, !tbaa !77
  %26 = load i32, ptr %11, align 4, !dbg !457, !tbaa !77
  %27 = load i32, ptr %12, align 4, !dbg !458, !tbaa !77
  %28 = or i32 %26, %27, !dbg !459
  %29 = load ptr, ptr %8, align 8, !dbg !460, !tbaa !433
  store i32 %28, ptr %29, align 4, !dbg !461, !tbaa !77
  %30 = load i64, ptr %10, align 8, !dbg !462, !tbaa !81
  call void @llvm.lifetime.end.p0(ptr %12) #6, !dbg !463
  call void @llvm.lifetime.end.p0(ptr %11) #6, !dbg !463
  call void @llvm.lifetime.end.p0(ptr %10) #6, !dbg !463
  call void @llvm.lifetime.end.p0(ptr %9) #6, !dbg !463
  ret i64 %30, !dbg !464
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @subb(i64 noundef %0, i64 noundef %1, i32 noundef %2, ptr noundef %3) #3 !dbg !465 {
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i64 %0, ptr %5, align 8, !tbaa !81
    #dbg_declare(ptr %5, !467, !DIExpression(), !475)
  store i64 %1, ptr %6, align 8, !tbaa !81
    #dbg_declare(ptr %6, !468, !DIExpression(), !476)
  store i32 %2, ptr %7, align 4, !tbaa !77
    #dbg_declare(ptr %7, !469, !DIExpression(), !477)
  store ptr %3, ptr %8, align 8, !tbaa !433
    #dbg_declare(ptr %8, !470, !DIExpression(), !478)
  call void @llvm.lifetime.start.p0(ptr %9) #6, !dbg !479
    #dbg_declare(ptr %9, !471, !DIExpression(), !480)
  call void @llvm.lifetime.start.p0(ptr %10) #6, !dbg !479
    #dbg_declare(ptr %10, !472, !DIExpression(), !481)
  call void @llvm.lifetime.start.p0(ptr %11) #6, !dbg !482
    #dbg_declare(ptr %11, !473, !DIExpression(), !483)
  %13 = load i64, ptr %5, align 8, !dbg !484, !tbaa !81
  %14 = load i64, ptr %6, align 8, !dbg !485, !tbaa !81
  %15 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %13, i64 %14), !dbg !486
  %16 = extractvalue { i64, i1 } %15, 1, !dbg !487
  %17 = extractvalue { i64, i1 } %15, 0, !dbg !486
  store i64 %17, ptr %9, align 8, !dbg !486
  %18 = zext i1 %16 to i32, !dbg !488
  store i32 %18, ptr %11, align 4, !dbg !489, !tbaa !77
  call void @llvm.lifetime.start.p0(ptr %12) #6, !dbg !490
    #dbg_declare(ptr %12, !474, !DIExpression(), !491)
  %19 = load i64, ptr %9, align 8, !dbg !492, !tbaa !81
  %20 = load i32, ptr %7, align 4, !dbg !493, !tbaa !77
  %21 = sext i32 %20 to i64, !dbg !494
  %22 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %19, i64 %21), !dbg !495
  %23 = extractvalue { i64, i1 } %22, 1, !dbg !496
  %24 = extractvalue { i64, i1 } %22, 0, !dbg !495
  store i64 %24, ptr %10, align 8, !dbg !495
  %25 = zext i1 %23 to i32, !dbg !497
  store i32 %25, ptr %12, align 4, !dbg !498, !tbaa !77
  %26 = load i32, ptr %11, align 4, !dbg !499, !tbaa !77
  %27 = load i32, ptr %12, align 4, !dbg !500, !tbaa !77
  %28 = or i32 %26, %27, !dbg !501
  %29 = load ptr, ptr %8, align 8, !dbg !502, !tbaa !433
  store i32 %28, ptr %29, align 4, !dbg !503, !tbaa !77
  %30 = load i64, ptr %10, align 8, !dbg !504, !tbaa !81
  call void @llvm.lifetime.end.p0(ptr %12) #6, !dbg !505
  call void @llvm.lifetime.end.p0(ptr %11) #6, !dbg !505
  call void @llvm.lifetime.end.p0(ptr %10) #6, !dbg !505
  call void @llvm.lifetime.end.p0(ptr %9) #6, !dbg !505
  ret i64 %30, !dbg !506
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !507 i32 @printf(ptr noundef, ...) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define internal void @add4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #3 !dbg !514 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !526
    #dbg_declare(ptr %4, !520, !DIExpression(), !528)
  store ptr %1, ptr %5, align 8, !tbaa !526
    #dbg_declare(ptr %5, !521, !DIExpression(), !529)
  store ptr %2, ptr %6, align 8, !tbaa !526
    #dbg_declare(ptr %6, !522, !DIExpression(), !530)
  call void @llvm.lifetime.start.p0(ptr %7) #6, !dbg !531
    #dbg_declare(ptr %7, !523, !DIExpression(), !532)
  store i32 0, ptr %7, align 4, !dbg !533, !tbaa !77
  call void @llvm.lifetime.start.p0(ptr %8) #6, !dbg !534
    #dbg_declare(ptr %8, !524, !DIExpression(), !535)
  store i32 0, ptr %8, align 4, !dbg !536, !tbaa !77
  br label %9, !dbg !534

9:                                                ; preds = %30, %3
  %10 = load i32, ptr %8, align 4, !dbg !537, !tbaa !77
  %11 = icmp slt i32 %10, 4, !dbg !539
  br i1 %11, label %13, label %12, !dbg !540

12:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %8) #6, !dbg !541
  br label %33

13:                                               ; preds = %9
  %14 = load ptr, ptr %5, align 8, !dbg !542, !tbaa !526
  %15 = load i32, ptr %8, align 4, !dbg !543, !tbaa !77
  %16 = sext i32 %15 to i64, !dbg !542
  %17 = getelementptr inbounds i64, ptr %14, i64 %16, !dbg !542
  %18 = load i64, ptr %17, align 8, !dbg !542, !tbaa !81
  %19 = load ptr, ptr %6, align 8, !dbg !544, !tbaa !526
  %20 = load i32, ptr %8, align 4, !dbg !545, !tbaa !77
  %21 = sext i32 %20 to i64, !dbg !544
  %22 = getelementptr inbounds i64, ptr %19, i64 %21, !dbg !544
  %23 = load i64, ptr %22, align 8, !dbg !544, !tbaa !81
  %24 = load i32, ptr %7, align 4, !dbg !546, !tbaa !77
  %25 = call i64 @addc(i64 noundef %18, i64 noundef %23, i32 noundef %24, ptr noundef %7), !dbg !547
  %26 = load ptr, ptr %4, align 8, !dbg !548, !tbaa !526
  %27 = load i32, ptr %8, align 4, !dbg !549, !tbaa !77
  %28 = sext i32 %27 to i64, !dbg !548
  %29 = getelementptr inbounds i64, ptr %26, i64 %28, !dbg !548
  store i64 %25, ptr %29, align 8, !dbg !550, !tbaa !81
  br label %30, !dbg !551

30:                                               ; preds = %13
  %31 = load i32, ptr %8, align 4, !dbg !552, !tbaa !77
  %32 = add nsw i32 %31, 1, !dbg !553
  store i32 %32, ptr %8, align 4, !dbg !554, !tbaa !77
  br label %9, !dbg !541, !llvm.loop !555

33:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %7) #6, !dbg !558
  ret void, !dbg !559
}

; Function Attrs: noinline nounwind uwtable
define internal void @sub4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #3 !dbg !560 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8, !tbaa !526
    #dbg_declare(ptr %4, !562, !DIExpression(), !568)
  store ptr %1, ptr %5, align 8, !tbaa !526
    #dbg_declare(ptr %5, !563, !DIExpression(), !569)
  store ptr %2, ptr %6, align 8, !tbaa !526
    #dbg_declare(ptr %6, !564, !DIExpression(), !570)
  call void @llvm.lifetime.start.p0(ptr %7) #6, !dbg !571
    #dbg_declare(ptr %7, !565, !DIExpression(), !572)
  store i32 0, ptr %7, align 4, !dbg !573, !tbaa !77
  call void @llvm.lifetime.start.p0(ptr %8) #6, !dbg !574
    #dbg_declare(ptr %8, !566, !DIExpression(), !575)
  store i32 0, ptr %8, align 4, !dbg !576, !tbaa !77
  br label %9, !dbg !574

9:                                                ; preds = %30, %3
  %10 = load i32, ptr %8, align 4, !dbg !577, !tbaa !77
  %11 = icmp slt i32 %10, 4, !dbg !579
  br i1 %11, label %13, label %12, !dbg !580

12:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %8) #6, !dbg !581
  br label %33

13:                                               ; preds = %9
  %14 = load ptr, ptr %5, align 8, !dbg !582, !tbaa !526
  %15 = load i32, ptr %8, align 4, !dbg !583, !tbaa !77
  %16 = sext i32 %15 to i64, !dbg !582
  %17 = getelementptr inbounds i64, ptr %14, i64 %16, !dbg !582
  %18 = load i64, ptr %17, align 8, !dbg !582, !tbaa !81
  %19 = load ptr, ptr %6, align 8, !dbg !584, !tbaa !526
  %20 = load i32, ptr %8, align 4, !dbg !585, !tbaa !77
  %21 = sext i32 %20 to i64, !dbg !584
  %22 = getelementptr inbounds i64, ptr %19, i64 %21, !dbg !584
  %23 = load i64, ptr %22, align 8, !dbg !584, !tbaa !81
  %24 = load i32, ptr %7, align 4, !dbg !586, !tbaa !77
  %25 = call i64 @subb(i64 noundef %18, i64 noundef %23, i32 noundef %24, ptr noundef %7), !dbg !587
  %26 = load ptr, ptr %4, align 8, !dbg !588, !tbaa !526
  %27 = load i32, ptr %8, align 4, !dbg !589, !tbaa !77
  %28 = sext i32 %27 to i64, !dbg !588
  %29 = getelementptr inbounds i64, ptr %26, i64 %28, !dbg !588
  store i64 %25, ptr %29, align 8, !dbg !590, !tbaa !81
  br label %30, !dbg !591

30:                                               ; preds = %13
  %31 = load i32, ptr %8, align 4, !dbg !592, !tbaa !77
  %32 = add nsw i32 %31, 1, !dbg !593
  store i32 %32, ptr %8, align 4, !dbg !594, !tbaa !77
  br label %9, !dbg !581, !llvm.loop !595

33:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %7) #6, !dbg !598
  ret void, !dbg !599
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

!llvm.dbg.cu = !{!14}
!llvm.module.flags = !{!26, !27, !28, !29, !30}
!llvm.ident = !{!31}
!llvm.errno.tbaa = !{!32}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 83, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/wide_compare_carry.c", directory: ".", checksumkind: CSK_MD5, checksum: "b19becfb07b5a0a958fcb434f6d16fa9")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 28)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 86, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 216, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 27)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 88, type: !9, isLocal: true, isDefinition: true)
!14 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !15, globals: !25, splitDebugInlining: false, nameTableKind: None)
!15 = !{!16, !18, !20, !22, !24}
!16 = !DIDerivedType(tag: DW_TAG_typedef, name: "u128", file: !2, line: 9, baseType: !17)
!17 = !DIBasicType(name: "unsigned __int128", size: 128, encoding: DW_ATE_unsigned)
!18 = !DIDerivedType(tag: DW_TAG_typedef, name: "u72", file: !2, line: 7, baseType: !19)
!19 = !DIBasicType(name: "unsigned _BitInt(72)", size: 128, dataSize: 72, encoding: DW_ATE_unsigned)
!20 = !DIDerivedType(tag: DW_TAG_typedef, name: "s72", file: !2, line: 8, baseType: !21)
!21 = !DIBasicType(name: "_BitInt(72)", size: 128, dataSize: 72, encoding: DW_ATE_signed)
!22 = !DIDerivedType(tag: DW_TAG_typedef, name: "s128", file: !2, line: 10, baseType: !23)
!23 = !DIBasicType(name: "__int128", size: 128, encoding: DW_ATE_signed)
!24 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!25 = !{!0, !7, !12}
!26 = !{i32 7, !"Dwarf Version", i32 5}
!27 = !{i32 2, !"Debug Info Version", i32 3}
!28 = !{i32 8, !"PIC Level", i32 2}
!29 = !{i32 7, !"PIE Level", i32 2}
!30 = !{i32 7, !"uwtable", i32 2}
!31 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!32 = !{!33, !34, i64 0}
!33 = !{!"__libc_errno", !34, i64 0}
!34 = !{!"int", !35, i64 0}
!35 = !{!"omnipotent char", !36, i64 0}
!36 = !{!"Simple C/C++ TBAA"}
!37 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 62, type: !38, scopeLine: 62, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !41, keyInstructions: true)
!38 = !DISubroutineType(types: !39)
!39 = !{!40}
!40 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!41 = !{!42, !47, !49, !50, !52, !55, !58, !61, !62, !63, !64, !65, !69, !70}
!42 = !DILocalVariable(name: "w", scope: !37, file: !2, line: 63, type: !43)
!43 = !DICompositeType(tag: DW_TAG_array_type, baseType: !44, size: 448, elements: !45)
!44 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !24)
!45 = !{!46}
!46 = !DISubrange(count: 7)
!47 = !DILocalVariable(name: "nw", scope: !37, file: !2, line: 65, type: !48)
!48 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !40)
!49 = !DILocalVariable(name: "h", scope: !37, file: !2, line: 66, type: !24)
!50 = !DILocalVariable(name: "i", scope: !51, file: !2, line: 67, type: !40)
!51 = distinct !DILexicalBlock(scope: !37, file: !2, line: 67, column: 3)
!52 = !DILocalVariable(name: "j", scope: !53, file: !2, line: 68, type: !40)
!53 = distinct !DILexicalBlock(scope: !54, file: !2, line: 68, column: 5)
!54 = distinct !DILexicalBlock(scope: !51, file: !2, line: 67, column: 3)
!55 = !DILocalVariable(name: "k", scope: !56, file: !2, line: 69, type: !40)
!56 = distinct !DILexicalBlock(scope: !57, file: !2, line: 69, column: 7)
!57 = distinct !DILexicalBlock(scope: !53, file: !2, line: 68, column: 5)
!58 = !DILocalVariable(name: "a", scope: !59, file: !2, line: 70, type: !16)
!59 = distinct !DILexicalBlock(scope: !60, file: !2, line: 69, column: 36)
!60 = distinct !DILexicalBlock(scope: !56, file: !2, line: 69, column: 7)
!61 = !DILocalVariable(name: "b", scope: !59, file: !2, line: 70, type: !16)
!62 = !DILocalVariable(name: "a72", scope: !59, file: !2, line: 71, type: !18)
!63 = !DILocalVariable(name: "b72", scope: !59, file: !2, line: 71, type: !18)
!64 = !DILocalVariable(name: "c", scope: !59, file: !2, line: 77, type: !40)
!65 = !DILocalVariable(name: "a", scope: !37, file: !2, line: 84, type: !66)
!66 = !DICompositeType(tag: DW_TAG_array_type, baseType: !24, size: 256, elements: !67)
!67 = !{!68}
!68 = !DISubrange(count: 4)
!69 = !DILocalVariable(name: "b", scope: !37, file: !2, line: 84, type: !66)
!70 = !DILocalVariable(name: "r", scope: !37, file: !2, line: 84, type: !66)
!71 = !DILocation(line: 63, column: 3, scope: !37)
!72 = !DILocation(line: 63, column: 28, scope: !37)
!73 = !DILocation(line: 63, column: 28, scope: !37, atomGroup: 1, atomRank: 1)
!74 = !DILocation(line: 65, column: 3, scope: !37)
!75 = !DILocation(line: 65, column: 13, scope: !37)
!76 = !DILocation(line: 65, column: 13, scope: !37, atomGroup: 2, atomRank: 1)
!77 = !{!34, !34, i64 0}
!78 = !DILocation(line: 66, column: 3, scope: !37)
!79 = !DILocation(line: 66, column: 22, scope: !37)
!80 = !DILocation(line: 66, column: 22, scope: !37, atomGroup: 3, atomRank: 1)
!81 = !{!82, !82, i64 0}
!82 = !{!"long long", !35, i64 0}
!83 = !DILocation(line: 67, column: 8, scope: !51)
!84 = !DILocation(line: 67, column: 12, scope: !51)
!85 = !DILocation(line: 67, column: 12, scope: !51, atomGroup: 4, atomRank: 1)
!86 = !DILocation(line: 67, column: 19, scope: !54)
!87 = !DILocation(line: 67, column: 21, scope: !54, atomGroup: 5, atomRank: 1)
!88 = !DILocation(line: 67, column: 3, scope: !51, atomGroup: 6, atomRank: 1)
!89 = !DILocation(line: 67, column: 3, scope: !54)
!90 = !DILocation(line: 68, column: 10, scope: !53)
!91 = !DILocation(line: 68, column: 14, scope: !53)
!92 = !DILocation(line: 68, column: 14, scope: !53, atomGroup: 7, atomRank: 1)
!93 = !DILocation(line: 68, column: 21, scope: !57)
!94 = !DILocation(line: 68, column: 23, scope: !57, atomGroup: 8, atomRank: 1)
!95 = !DILocation(line: 68, column: 5, scope: !53, atomGroup: 9, atomRank: 1)
!96 = !DILocation(line: 68, column: 5, scope: !57)
!97 = !DILocation(line: 69, column: 12, scope: !56)
!98 = !DILocation(line: 69, column: 16, scope: !56)
!99 = !DILocation(line: 69, column: 16, scope: !56, atomGroup: 10, atomRank: 1)
!100 = !DILocation(line: 69, column: 23, scope: !60)
!101 = !DILocation(line: 69, column: 25, scope: !60, atomGroup: 11, atomRank: 1)
!102 = !DILocation(line: 69, column: 7, scope: !56, atomGroup: 12, atomRank: 1)
!103 = !DILocation(line: 69, column: 7, scope: !60)
!104 = !DILocation(line: 70, column: 9, scope: !59)
!105 = !DILocation(line: 70, column: 14, scope: !59)
!106 = !DILocation(line: 70, column: 26, scope: !59)
!107 = !DILocation(line: 70, column: 24, scope: !59)
!108 = !DILocation(line: 70, column: 18, scope: !59)
!109 = !DILocation(line: 70, column: 29, scope: !59)
!110 = !DILocation(line: 70, column: 39, scope: !59)
!111 = !DILocation(line: 70, column: 37, scope: !59)
!112 = !DILocation(line: 70, column: 35, scope: !59, atomGroup: 13, atomRank: 2)
!113 = !DILocation(line: 70, column: 14, scope: !59, atomGroup: 13, atomRank: 1)
!114 = !{!115, !115, i64 0}
!115 = !{!"__int128", !35, i64 0}
!116 = !DILocation(line: 70, column: 43, scope: !59)
!117 = !DILocation(line: 70, column: 55, scope: !59)
!118 = !DILocation(line: 70, column: 53, scope: !59)
!119 = !DILocation(line: 70, column: 47, scope: !59)
!120 = !DILocation(line: 70, column: 58, scope: !59)
!121 = !DILocation(line: 70, column: 68, scope: !59)
!122 = !DILocation(line: 70, column: 66, scope: !59)
!123 = !DILocation(line: 70, column: 64, scope: !59, atomGroup: 14, atomRank: 2)
!124 = !DILocation(line: 70, column: 43, scope: !59, atomGroup: 14, atomRank: 1)
!125 = !DILocation(line: 71, column: 9, scope: !59)
!126 = !DILocation(line: 71, column: 13, scope: !59)
!127 = !DILocation(line: 71, column: 24, scope: !59, atomGroup: 15, atomRank: 4)
!128 = !DILocation(line: 71, column: 19, scope: !59, atomGroup: 15, atomRank: 3)
!129 = !DILocation(line: 71, column: 13, scope: !59, atomGroup: 15, atomRank: 2)
!130 = !DILocation(line: 71, column: 13, scope: !59, atomGroup: 15, atomRank: 1)
!131 = !{!132, !132, i64 0}
!132 = !{!"_BitInt(72)", !35, i64 0}
!133 = !DILocation(line: 71, column: 27, scope: !59)
!134 = !DILocation(line: 71, column: 38, scope: !59, atomGroup: 16, atomRank: 4)
!135 = !DILocation(line: 71, column: 33, scope: !59, atomGroup: 16, atomRank: 3)
!136 = !DILocation(line: 71, column: 27, scope: !59, atomGroup: 16, atomRank: 2)
!137 = !DILocation(line: 71, column: 27, scope: !59, atomGroup: 16, atomRank: 1)
!138 = !DILocation(line: 72, column: 13, scope: !59)
!139 = !DILocation(line: 72, column: 15, scope: !59)
!140 = !DILocation(line: 72, column: 28, scope: !59, atomGroup: 17, atomRank: 4)
!141 = !DILocation(line: 72, column: 28, scope: !59, atomGroup: 17, atomRank: 3)
!142 = !DILocation(line: 72, column: 33, scope: !59, atomGroup: 17, atomRank: 4)
!143 = !DILocation(line: 72, column: 33, scope: !59, atomGroup: 17, atomRank: 3)
!144 = !DILocation(line: 72, column: 22, scope: !59, atomGroup: 17, atomRank: 2)
!145 = !DILocation(line: 72, column: 22, scope: !59, atomGroup: 17, atomRank: 1)
!146 = !DILocation(line: 72, column: 22, scope: !59)
!147 = !DILocation(line: 72, column: 20, scope: !59, atomGroup: 17, atomRank: 2)
!148 = !DILocation(line: 72, column: 11, scope: !59, atomGroup: 17, atomRank: 1)
!149 = !DILocation(line: 73, column: 13, scope: !59)
!150 = !DILocation(line: 73, column: 15, scope: !59)
!151 = !DILocation(line: 73, column: 28, scope: !59, atomGroup: 18, atomRank: 4)
!152 = !DILocation(line: 73, column: 28, scope: !59, atomGroup: 18, atomRank: 3)
!153 = !DILocation(line: 73, column: 33, scope: !59, atomGroup: 18, atomRank: 4)
!154 = !DILocation(line: 73, column: 33, scope: !59, atomGroup: 18, atomRank: 3)
!155 = !DILocation(line: 73, column: 22, scope: !59, atomGroup: 18, atomRank: 2)
!156 = !DILocation(line: 73, column: 22, scope: !59, atomGroup: 18, atomRank: 1)
!157 = !DILocation(line: 73, column: 22, scope: !59)
!158 = !DILocation(line: 73, column: 20, scope: !59, atomGroup: 18, atomRank: 2)
!159 = !DILocation(line: 73, column: 11, scope: !59, atomGroup: 18, atomRank: 1)
!160 = !DILocation(line: 74, column: 13, scope: !59)
!161 = !DILocation(line: 74, column: 15, scope: !59)
!162 = !DILocation(line: 74, column: 29, scope: !59)
!163 = !DILocation(line: 74, column: 32, scope: !59)
!164 = !DILocation(line: 74, column: 22, scope: !59)
!165 = !DILocation(line: 74, column: 20, scope: !59, atomGroup: 19, atomRank: 2)
!166 = !DILocation(line: 74, column: 11, scope: !59, atomGroup: 19, atomRank: 1)
!167 = !DILocation(line: 75, column: 13, scope: !59)
!168 = !DILocation(line: 75, column: 15, scope: !59)
!169 = !DILocation(line: 75, column: 29, scope: !59)
!170 = !DILocation(line: 75, column: 32, scope: !59)
!171 = !DILocation(line: 75, column: 22, scope: !59)
!172 = !DILocation(line: 75, column: 20, scope: !59, atomGroup: 20, atomRank: 2)
!173 = !DILocation(line: 75, column: 11, scope: !59, atomGroup: 20, atomRank: 1)
!174 = !DILocation(line: 76, column: 13, scope: !59)
!175 = !DILocation(line: 76, column: 15, scope: !59)
!176 = !DILocation(line: 76, column: 30, scope: !59)
!177 = !DILocation(line: 76, column: 22, scope: !59)
!178 = !DILocation(line: 76, column: 20, scope: !59, atomGroup: 21, atomRank: 2)
!179 = !DILocation(line: 76, column: 11, scope: !59, atomGroup: 21, atomRank: 1)
!180 = !DILocation(line: 77, column: 9, scope: !59)
!181 = !DILocation(line: 77, column: 13, scope: !59)
!182 = !DILocation(line: 78, column: 13, scope: !59)
!183 = !DILocation(line: 78, column: 15, scope: !59)
!184 = !DILocation(line: 78, column: 29, scope: !59)
!185 = !DILocation(line: 78, column: 27, scope: !59)
!186 = !DILocation(line: 78, column: 35, scope: !59)
!187 = !DILocation(line: 78, column: 33, scope: !59)
!188 = !DILocation(line: 78, column: 39, scope: !59)
!189 = !DILocation(line: 78, column: 41, scope: !59)
!190 = !DILocation(line: 78, column: 22, scope: !59)
!191 = !DILocation(line: 78, column: 20, scope: !59, atomGroup: 22, atomRank: 2)
!192 = !DILocation(line: 78, column: 11, scope: !59, atomGroup: 22, atomRank: 1)
!193 = !DILocation(line: 79, column: 13, scope: !59)
!194 = !DILocation(line: 79, column: 15, scope: !59)
!195 = !DILocation(line: 79, column: 22, scope: !59)
!196 = !DILocation(line: 79, column: 20, scope: !59, atomGroup: 23, atomRank: 2)
!197 = !DILocation(line: 79, column: 11, scope: !59, atomGroup: 23, atomRank: 1)
!198 = !DILocation(line: 80, column: 13, scope: !59)
!199 = !DILocation(line: 80, column: 15, scope: !59)
!200 = !DILocation(line: 80, column: 29, scope: !59)
!201 = !DILocation(line: 80, column: 27, scope: !59)
!202 = !DILocation(line: 80, column: 35, scope: !59)
!203 = !DILocation(line: 80, column: 33, scope: !59)
!204 = !DILocation(line: 80, column: 39, scope: !59)
!205 = !DILocation(line: 80, column: 41, scope: !59)
!206 = !DILocation(line: 80, column: 22, scope: !59)
!207 = !DILocation(line: 80, column: 20, scope: !59, atomGroup: 24, atomRank: 2)
!208 = !DILocation(line: 80, column: 11, scope: !59, atomGroup: 24, atomRank: 1)
!209 = !DILocation(line: 81, column: 13, scope: !59)
!210 = !DILocation(line: 81, column: 15, scope: !59)
!211 = !DILocation(line: 81, column: 22, scope: !59)
!212 = !DILocation(line: 81, column: 20, scope: !59, atomGroup: 25, atomRank: 2)
!213 = !DILocation(line: 81, column: 11, scope: !59, atomGroup: 25, atomRank: 1)
!214 = !DILocation(line: 82, column: 7, scope: !60)
!215 = !DILocation(line: 82, column: 7, scope: !59, atomGroup: 27, atomRank: 1)
!216 = !DILocation(line: 69, column: 32, scope: !60)
!217 = !DILocation(line: 69, column: 32, scope: !60, atomGroup: 26, atomRank: 2)
!218 = !DILocation(line: 69, column: 32, scope: !60, atomGroup: 26, atomRank: 1)
!219 = distinct !{!219, !220, !221, !222}
!220 = !DILocation(line: 69, column: 7, scope: !56)
!221 = !DILocation(line: 82, column: 7, scope: !56)
!222 = !{!"llvm.loop.mustprogress"}
!223 = !DILocation(line: 82, column: 7, scope: !56, atomGroup: 29, atomRank: 1)
!224 = !DILocation(line: 68, column: 30, scope: !57)
!225 = !DILocation(line: 68, column: 30, scope: !57, atomGroup: 28, atomRank: 2)
!226 = !DILocation(line: 68, column: 30, scope: !57, atomGroup: 28, atomRank: 1)
!227 = distinct !{!227, !228, !229, !222}
!228 = !DILocation(line: 68, column: 5, scope: !53)
!229 = !DILocation(line: 82, column: 7, scope: !53)
!230 = !DILocation(line: 82, column: 7, scope: !53, atomGroup: 31, atomRank: 1)
!231 = !DILocation(line: 67, column: 28, scope: !54)
!232 = !DILocation(line: 67, column: 28, scope: !54, atomGroup: 30, atomRank: 2)
!233 = !DILocation(line: 67, column: 28, scope: !54, atomGroup: 30, atomRank: 1)
!234 = distinct !{!234, !235, !236, !222}
!235 = !DILocation(line: 67, column: 3, scope: !51)
!236 = !DILocation(line: 82, column: 7, scope: !51)
!237 = !DILocation(line: 83, column: 42, scope: !37)
!238 = !DILocation(line: 83, column: 3, scope: !37)
!239 = !DILocation(line: 84, column: 3, scope: !37)
!240 = !DILocation(line: 84, column: 22, scope: !37)
!241 = !DILocation(line: 84, column: 22, scope: !37, atomGroup: 32, atomRank: 1)
!242 = !DILocation(line: 84, column: 51, scope: !37)
!243 = !DILocation(line: 84, column: 51, scope: !37, atomGroup: 33, atomRank: 1)
!244 = !DILocation(line: 84, column: 76, scope: !37)
!245 = !DILocation(line: 85, column: 8, scope: !37)
!246 = !DILocation(line: 85, column: 11, scope: !37)
!247 = !DILocation(line: 85, column: 14, scope: !37)
!248 = !DILocation(line: 85, column: 3, scope: !37)
!249 = !DILocation(line: 86, column: 41, scope: !37)
!250 = !DILocation(line: 86, column: 47, scope: !37)
!251 = !DILocation(line: 86, column: 53, scope: !37)
!252 = !DILocation(line: 86, column: 59, scope: !37)
!253 = !DILocation(line: 86, column: 3, scope: !37)
!254 = !DILocation(line: 87, column: 8, scope: !37)
!255 = !DILocation(line: 87, column: 11, scope: !37)
!256 = !DILocation(line: 87, column: 14, scope: !37)
!257 = !DILocation(line: 87, column: 3, scope: !37)
!258 = !DILocation(line: 88, column: 41, scope: !37)
!259 = !DILocation(line: 88, column: 47, scope: !37)
!260 = !DILocation(line: 88, column: 53, scope: !37)
!261 = !DILocation(line: 88, column: 59, scope: !37)
!262 = !DILocation(line: 88, column: 3, scope: !37)
!263 = !DILocation(line: 89, column: 3, scope: !37, atomGroup: 34, atomRank: 1)
!264 = !DILocation(line: 90, column: 1, scope: !37)
!265 = !DILocation(line: 90, column: 1, scope: !37, atomGroup: 35, atomRank: 2)
!266 = !DILocation(line: 90, column: 1, scope: !37, atomGroup: 35, atomRank: 1)
!267 = distinct !DISubprogram(name: "cmp72", scope: !2, file: !2, line: 21, type: !268, scopeLine: 21, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !271, keyInstructions: true)
!268 = !DISubroutineType(types: !269)
!269 = !{!270, !18, !18}
!270 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!271 = !{!272, !273, !274, !275, !276}
!272 = !DILocalVariable(name: "a", arg: 1, scope: !267, file: !2, line: 21, type: !18)
!273 = !DILocalVariable(name: "b", arg: 2, scope: !267, file: !2, line: 21, type: !18)
!274 = !DILocalVariable(name: "sa", scope: !267, file: !2, line: 21, type: !20)
!275 = !DILocalVariable(name: "sb", scope: !267, file: !2, line: 21, type: !20)
!276 = !DILocalVariable(name: "r", scope: !267, file: !2, line: 21, type: !270)
!277 = !DILocation(line: 21, column: 1, scope: !267)
!278 = !DILocation(line: 21, column: 11, scope: !267)
!279 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 1, atomRank: 4)
!280 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 1, atomRank: 3)
!281 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 1, atomRank: 2)
!282 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 1, atomRank: 1)
!283 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 2, atomRank: 4)
!284 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 2, atomRank: 3)
!285 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 2, atomRank: 2)
!286 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 2, atomRank: 1)
!287 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 3, atomRank: 3)
!288 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 3, atomRank: 2)
!289 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 3, atomRank: 1)
!290 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 4, atomRank: 2)
!291 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 4, atomRank: 1)
!292 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 5, atomRank: 2)
!293 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 5, atomRank: 1)
!294 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 6, atomRank: 2)
!295 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 6, atomRank: 1)
!296 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 7, atomRank: 2)
!297 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 7, atomRank: 1)
!298 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 8, atomRank: 2)
!299 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 8, atomRank: 1)
!300 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 9, atomRank: 2)
!301 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 9, atomRank: 1)
!302 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 10, atomRank: 2)
!303 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 10, atomRank: 1)
!304 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 11, atomRank: 2)
!305 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 11, atomRank: 1)
!306 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 13, atomRank: 2)
!307 = !DILocation(line: 21, column: 1, scope: !267, atomGroup: 13, atomRank: 1)
!308 = distinct !DISubprogram(name: "cmp128", scope: !2, file: !2, line: 22, type: !309, scopeLine: 22, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !311, keyInstructions: true)
!309 = !DISubroutineType(types: !310)
!310 = !{!270, !16, !16}
!311 = !{!312, !313, !314, !315, !316}
!312 = !DILocalVariable(name: "a", arg: 1, scope: !308, file: !2, line: 22, type: !16)
!313 = !DILocalVariable(name: "b", arg: 2, scope: !308, file: !2, line: 22, type: !16)
!314 = !DILocalVariable(name: "sa", scope: !308, file: !2, line: 22, type: !22)
!315 = !DILocalVariable(name: "sb", scope: !308, file: !2, line: 22, type: !22)
!316 = !DILocalVariable(name: "r", scope: !308, file: !2, line: 22, type: !270)
!317 = !DILocation(line: 22, column: 1, scope: !308)
!318 = !DILocation(line: 22, column: 12, scope: !308)
!319 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 1, atomRank: 2)
!320 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 1, atomRank: 1)
!321 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 2, atomRank: 2)
!322 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 2, atomRank: 1)
!323 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 3, atomRank: 3)
!324 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 3, atomRank: 2)
!325 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 3, atomRank: 1)
!326 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 4, atomRank: 2)
!327 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 4, atomRank: 1)
!328 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 5, atomRank: 2)
!329 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 5, atomRank: 1)
!330 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 6, atomRank: 2)
!331 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 6, atomRank: 1)
!332 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 7, atomRank: 2)
!333 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 7, atomRank: 1)
!334 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 8, atomRank: 2)
!335 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 8, atomRank: 1)
!336 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 9, atomRank: 2)
!337 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 9, atomRank: 1)
!338 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 10, atomRank: 2)
!339 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 10, atomRank: 1)
!340 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 11, atomRank: 2)
!341 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 11, atomRank: 1)
!342 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 13, atomRank: 2)
!343 = !DILocation(line: 22, column: 1, scope: !308, atomGroup: 13, atomRank: 1)
!344 = distinct !DISubprogram(name: "kcmp128", scope: !2, file: !2, line: 25, type: !345, scopeLine: 25, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !347, keyInstructions: true)
!345 = !DISubroutineType(types: !346)
!346 = !{!270, !16}
!347 = !{!348, !349, !351}
!348 = !DILocalVariable(name: "a", arg: 1, scope: !344, file: !2, line: 25, type: !16)
!349 = !DILocalVariable(name: "k", scope: !344, file: !2, line: 26, type: !350)
!350 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !16)
!351 = !DILocalVariable(name: "r", scope: !344, file: !2, line: 27, type: !270)
!352 = !DILocation(line: 25, column: 56, scope: !344)
!353 = !DILocation(line: 26, column: 3, scope: !344)
!354 = !DILocation(line: 26, column: 14, scope: !344)
!355 = !DILocation(line: 26, column: 14, scope: !344, atomGroup: 1, atomRank: 1)
!356 = !DILocation(line: 27, column: 3, scope: !344)
!357 = !DILocation(line: 27, column: 12, scope: !344)
!358 = !DILocation(line: 27, column: 17, scope: !344)
!359 = !DILocation(line: 27, column: 19, scope: !344, atomGroup: 2, atomRank: 3)
!360 = !DILocation(line: 27, column: 19, scope: !344, atomGroup: 2, atomRank: 2)
!361 = !DILocation(line: 27, column: 12, scope: !344, atomGroup: 2, atomRank: 1)
!362 = !DILocation(line: 28, column: 7, scope: !344)
!363 = !DILocation(line: 28, column: 9, scope: !344)
!364 = !DILocation(line: 28, column: 16, scope: !344)
!365 = !DILocation(line: 28, column: 18, scope: !344)
!366 = !DILocation(line: 28, column: 13, scope: !344, atomGroup: 3, atomRank: 2)
!367 = !DILocation(line: 28, column: 5, scope: !344, atomGroup: 3, atomRank: 1)
!368 = !DILocation(line: 28, column: 29, scope: !344)
!369 = !DILocation(line: 28, column: 31, scope: !344)
!370 = !DILocation(line: 28, column: 38, scope: !344)
!371 = !DILocation(line: 28, column: 40, scope: !344)
!372 = !DILocation(line: 28, column: 35, scope: !344, atomGroup: 4, atomRank: 2)
!373 = !DILocation(line: 28, column: 27, scope: !344, atomGroup: 4, atomRank: 1)
!374 = !DILocation(line: 28, column: 50, scope: !344)
!375 = !DILocation(line: 28, column: 52, scope: !344)
!376 = !DILocation(line: 28, column: 59, scope: !344)
!377 = !DILocation(line: 28, column: 61, scope: !344)
!378 = !DILocation(line: 28, column: 56, scope: !344, atomGroup: 5, atomRank: 2)
!379 = !DILocation(line: 28, column: 48, scope: !344, atomGroup: 5, atomRank: 1)
!380 = !DILocation(line: 28, column: 72, scope: !344)
!381 = !DILocation(line: 28, column: 74, scope: !344)
!382 = !DILocation(line: 28, column: 87, scope: !344)
!383 = !DILocation(line: 28, column: 89, scope: !344)
!384 = !DILocation(line: 28, column: 78, scope: !344, atomGroup: 6, atomRank: 2)
!385 = !DILocation(line: 28, column: 70, scope: !344, atomGroup: 6, atomRank: 1)
!386 = !DILocation(line: 29, column: 7, scope: !344)
!387 = !DILocation(line: 29, column: 9, scope: !344)
!388 = !DILocation(line: 29, column: 22, scope: !344)
!389 = !DILocation(line: 29, column: 24, scope: !344)
!390 = !DILocation(line: 29, column: 13, scope: !344, atomGroup: 7, atomRank: 2)
!391 = !DILocation(line: 29, column: 5, scope: !344, atomGroup: 7, atomRank: 1)
!392 = !DILocation(line: 29, column: 35, scope: !344)
!393 = !DILocation(line: 29, column: 37, scope: !344)
!394 = !DILocation(line: 29, column: 44, scope: !344)
!395 = !DILocation(line: 29, column: 46, scope: !344)
!396 = !DILocation(line: 29, column: 41, scope: !344, atomGroup: 8, atomRank: 2)
!397 = !DILocation(line: 29, column: 33, scope: !344, atomGroup: 8, atomRank: 1)
!398 = !DILocation(line: 29, column: 64, scope: !344)
!399 = !DILocation(line: 29, column: 66, scope: !344)
!400 = !DILocation(line: 29, column: 79, scope: !344)
!401 = !DILocation(line: 29, column: 81, scope: !344)
!402 = !DILocation(line: 29, column: 70, scope: !344, atomGroup: 9, atomRank: 2)
!403 = !DILocation(line: 29, column: 62, scope: !344, atomGroup: 9, atomRank: 1)
!404 = !DILocation(line: 29, column: 93, scope: !344)
!405 = !DILocation(line: 29, column: 95, scope: !344)
!406 = !DILocation(line: 29, column: 102, scope: !344)
!407 = !DILocation(line: 29, column: 104, scope: !344)
!408 = !DILocation(line: 29, column: 99, scope: !344, atomGroup: 10, atomRank: 2)
!409 = !DILocation(line: 29, column: 91, scope: !344, atomGroup: 10, atomRank: 1)
!410 = !DILocation(line: 30, column: 10, scope: !344)
!411 = !DILocation(line: 30, column: 12, scope: !344)
!412 = !DILocation(line: 30, column: 19, scope: !344)
!413 = !DILocation(line: 30, column: 21, scope: !344)
!414 = !DILocation(line: 30, column: 16, scope: !344, atomGroup: 12, atomRank: 2)
!415 = !DILocation(line: 31, column: 1, scope: !344)
!416 = !DILocation(line: 30, column: 3, scope: !344, atomGroup: 12, atomRank: 1)
!417 = distinct !DISubprogram(name: "addc", scope: !2, file: !2, line: 34, type: !418, scopeLine: 35, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !421, keyInstructions: true)
!418 = !DISubroutineType(types: !419)
!419 = !{!24, !24, !24, !40, !420}
!420 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !40, size: 64)
!421 = !{!422, !423, !424, !425, !426, !427, !428, !429}
!422 = !DILocalVariable(name: "a", arg: 1, scope: !417, file: !2, line: 34, type: !24)
!423 = !DILocalVariable(name: "b", arg: 2, scope: !417, file: !2, line: 34, type: !24)
!424 = !DILocalVariable(name: "cin", arg: 3, scope: !417, file: !2, line: 34, type: !40)
!425 = !DILocalVariable(name: "cout", arg: 4, scope: !417, file: !2, line: 35, type: !420)
!426 = !DILocalVariable(name: "s", scope: !417, file: !2, line: 36, type: !24)
!427 = !DILocalVariable(name: "t", scope: !417, file: !2, line: 36, type: !24)
!428 = !DILocalVariable(name: "c1", scope: !417, file: !2, line: 37, type: !40)
!429 = !DILocalVariable(name: "c2", scope: !417, file: !2, line: 38, type: !40)
!430 = !DILocation(line: 34, column: 77, scope: !417)
!431 = !DILocation(line: 34, column: 99, scope: !417)
!432 = !DILocation(line: 34, column: 106, scope: !417)
!433 = !{!434, !434, i64 0}
!434 = !{!"p1 int", !435, i64 0}
!435 = !{!"any pointer", !35, i64 0}
!436 = !DILocation(line: 35, column: 62, scope: !417)
!437 = !DILocation(line: 36, column: 3, scope: !417)
!438 = !DILocation(line: 36, column: 22, scope: !417)
!439 = !DILocation(line: 36, column: 25, scope: !417)
!440 = !DILocation(line: 37, column: 3, scope: !417)
!441 = !DILocation(line: 37, column: 7, scope: !417)
!442 = !DILocation(line: 37, column: 35, scope: !417)
!443 = !DILocation(line: 37, column: 38, scope: !417)
!444 = !DILocation(line: 37, column: 12, scope: !417)
!445 = !DILocation(line: 37, column: 12, scope: !417, atomGroup: 1, atomRank: 3)
!446 = !DILocation(line: 37, column: 12, scope: !417, atomGroup: 1, atomRank: 2)
!447 = !DILocation(line: 37, column: 7, scope: !417, atomGroup: 1, atomRank: 1)
!448 = !DILocation(line: 38, column: 3, scope: !417)
!449 = !DILocation(line: 38, column: 7, scope: !417)
!450 = !DILocation(line: 38, column: 35, scope: !417)
!451 = !DILocation(line: 38, column: 58, scope: !417)
!452 = !DILocation(line: 38, column: 38, scope: !417)
!453 = !DILocation(line: 38, column: 12, scope: !417)
!454 = !DILocation(line: 38, column: 12, scope: !417, atomGroup: 2, atomRank: 3)
!455 = !DILocation(line: 38, column: 12, scope: !417, atomGroup: 2, atomRank: 2)
!456 = !DILocation(line: 38, column: 7, scope: !417, atomGroup: 2, atomRank: 1)
!457 = !DILocation(line: 39, column: 11, scope: !417)
!458 = !DILocation(line: 39, column: 16, scope: !417)
!459 = !DILocation(line: 39, column: 14, scope: !417, atomGroup: 3, atomRank: 2)
!460 = !DILocation(line: 39, column: 4, scope: !417)
!461 = !DILocation(line: 39, column: 9, scope: !417, atomGroup: 3, atomRank: 1)
!462 = !DILocation(line: 40, column: 10, scope: !417, atomGroup: 5, atomRank: 2)
!463 = !DILocation(line: 41, column: 1, scope: !417)
!464 = !DILocation(line: 40, column: 3, scope: !417, atomGroup: 5, atomRank: 1)
!465 = distinct !DISubprogram(name: "subb", scope: !2, file: !2, line: 42, type: !418, scopeLine: 43, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !466, keyInstructions: true)
!466 = !{!467, !468, !469, !470, !471, !472, !473, !474}
!467 = !DILocalVariable(name: "a", arg: 1, scope: !465, file: !2, line: 42, type: !24)
!468 = !DILocalVariable(name: "b", arg: 2, scope: !465, file: !2, line: 42, type: !24)
!469 = !DILocalVariable(name: "bin", arg: 3, scope: !465, file: !2, line: 42, type: !40)
!470 = !DILocalVariable(name: "bout", arg: 4, scope: !465, file: !2, line: 43, type: !420)
!471 = !DILocalVariable(name: "s", scope: !465, file: !2, line: 44, type: !24)
!472 = !DILocalVariable(name: "t", scope: !465, file: !2, line: 44, type: !24)
!473 = !DILocalVariable(name: "c1", scope: !465, file: !2, line: 45, type: !40)
!474 = !DILocalVariable(name: "c2", scope: !465, file: !2, line: 46, type: !40)
!475 = !DILocation(line: 42, column: 77, scope: !465)
!476 = !DILocation(line: 42, column: 99, scope: !465)
!477 = !DILocation(line: 42, column: 106, scope: !465)
!478 = !DILocation(line: 43, column: 62, scope: !465)
!479 = !DILocation(line: 44, column: 3, scope: !465)
!480 = !DILocation(line: 44, column: 22, scope: !465)
!481 = !DILocation(line: 44, column: 25, scope: !465)
!482 = !DILocation(line: 45, column: 3, scope: !465)
!483 = !DILocation(line: 45, column: 7, scope: !465)
!484 = !DILocation(line: 45, column: 35, scope: !465)
!485 = !DILocation(line: 45, column: 38, scope: !465)
!486 = !DILocation(line: 45, column: 12, scope: !465)
!487 = !DILocation(line: 45, column: 12, scope: !465, atomGroup: 1, atomRank: 3)
!488 = !DILocation(line: 45, column: 12, scope: !465, atomGroup: 1, atomRank: 2)
!489 = !DILocation(line: 45, column: 7, scope: !465, atomGroup: 1, atomRank: 1)
!490 = !DILocation(line: 46, column: 3, scope: !465)
!491 = !DILocation(line: 46, column: 7, scope: !465)
!492 = !DILocation(line: 46, column: 35, scope: !465)
!493 = !DILocation(line: 46, column: 58, scope: !465)
!494 = !DILocation(line: 46, column: 38, scope: !465)
!495 = !DILocation(line: 46, column: 12, scope: !465)
!496 = !DILocation(line: 46, column: 12, scope: !465, atomGroup: 2, atomRank: 3)
!497 = !DILocation(line: 46, column: 12, scope: !465, atomGroup: 2, atomRank: 2)
!498 = !DILocation(line: 46, column: 7, scope: !465, atomGroup: 2, atomRank: 1)
!499 = !DILocation(line: 47, column: 11, scope: !465)
!500 = !DILocation(line: 47, column: 16, scope: !465)
!501 = !DILocation(line: 47, column: 14, scope: !465, atomGroup: 3, atomRank: 2)
!502 = !DILocation(line: 47, column: 4, scope: !465)
!503 = !DILocation(line: 47, column: 9, scope: !465, atomGroup: 3, atomRank: 1)
!504 = !DILocation(line: 48, column: 10, scope: !465, atomGroup: 5, atomRank: 2)
!505 = !DILocation(line: 49, column: 1, scope: !465)
!506 = !DILocation(line: 48, column: 3, scope: !465, atomGroup: 5, atomRank: 1)
!507 = !DISubprogram(name: "printf", scope: !508, file: !508, line: 370, type: !509, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!508 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!509 = !DISubroutineType(types: !510)
!510 = !{!40, !511, null}
!511 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !512)
!512 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !513, size: 64)
!513 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!514 = distinct !DISubprogram(name: "add4", scope: !2, file: !2, line: 51, type: !515, scopeLine: 52, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !519, keyInstructions: true)
!515 = !DISubroutineType(types: !516)
!516 = !{null, !517, !518, !518}
!517 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !24, size: 64)
!518 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !44, size: 64)
!519 = !{!520, !521, !522, !523, !524}
!520 = !DILocalVariable(name: "r", arg: 1, scope: !514, file: !2, line: 51, type: !517)
!521 = !DILocalVariable(name: "a", arg: 2, scope: !514, file: !2, line: 51, type: !518)
!522 = !DILocalVariable(name: "b", arg: 3, scope: !514, file: !2, line: 52, type: !518)
!523 = !DILocalVariable(name: "c", scope: !514, file: !2, line: 53, type: !40)
!524 = !DILocalVariable(name: "i", scope: !525, file: !2, line: 54, type: !40)
!525 = distinct !DILexicalBlock(scope: !514, file: !2, line: 54, column: 3)
!526 = !{!527, !527, i64 0}
!527 = !{!"p1 long long", !435, i64 0}
!528 = !DILocation(line: 51, column: 64, scope: !514)
!529 = !DILocation(line: 51, column: 93, scope: !514)
!530 = !DILocation(line: 52, column: 70, scope: !514)
!531 = !DILocation(line: 53, column: 3, scope: !514)
!532 = !DILocation(line: 53, column: 7, scope: !514)
!533 = !DILocation(line: 53, column: 7, scope: !514, atomGroup: 1, atomRank: 1)
!534 = !DILocation(line: 54, column: 8, scope: !525)
!535 = !DILocation(line: 54, column: 12, scope: !525)
!536 = !DILocation(line: 54, column: 12, scope: !525, atomGroup: 2, atomRank: 1)
!537 = !DILocation(line: 54, column: 19, scope: !538)
!538 = distinct !DILexicalBlock(scope: !525, file: !2, line: 54, column: 3)
!539 = !DILocation(line: 54, column: 21, scope: !538, atomGroup: 3, atomRank: 1)
!540 = !DILocation(line: 54, column: 3, scope: !525, atomGroup: 4, atomRank: 1)
!541 = !DILocation(line: 54, column: 3, scope: !538)
!542 = !DILocation(line: 54, column: 43, scope: !538)
!543 = !DILocation(line: 54, column: 45, scope: !538)
!544 = !DILocation(line: 54, column: 49, scope: !538)
!545 = !DILocation(line: 54, column: 51, scope: !538)
!546 = !DILocation(line: 54, column: 55, scope: !538)
!547 = !DILocation(line: 54, column: 38, scope: !538, atomGroup: 5, atomRank: 2)
!548 = !DILocation(line: 54, column: 31, scope: !538)
!549 = !DILocation(line: 54, column: 33, scope: !538)
!550 = !DILocation(line: 54, column: 36, scope: !538, atomGroup: 5, atomRank: 1)
!551 = !DILocation(line: 54, column: 31, scope: !538, atomGroup: 7, atomRank: 1)
!552 = !DILocation(line: 54, column: 27, scope: !538)
!553 = !DILocation(line: 54, column: 27, scope: !538, atomGroup: 6, atomRank: 2)
!554 = !DILocation(line: 54, column: 27, scope: !538, atomGroup: 6, atomRank: 1)
!555 = distinct !{!555, !556, !557, !222}
!556 = !DILocation(line: 54, column: 3, scope: !525)
!557 = !DILocation(line: 54, column: 60, scope: !525)
!558 = !DILocation(line: 55, column: 1, scope: !514)
!559 = !DILocation(line: 55, column: 1, scope: !514, atomGroup: 8, atomRank: 1)
!560 = distinct !DISubprogram(name: "sub4", scope: !2, file: !2, line: 56, type: !515, scopeLine: 57, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !14, retainedNodes: !561, keyInstructions: true)
!561 = !{!562, !563, !564, !565, !566}
!562 = !DILocalVariable(name: "r", arg: 1, scope: !560, file: !2, line: 56, type: !517)
!563 = !DILocalVariable(name: "a", arg: 2, scope: !560, file: !2, line: 56, type: !518)
!564 = !DILocalVariable(name: "b", arg: 3, scope: !560, file: !2, line: 57, type: !518)
!565 = !DILocalVariable(name: "c", scope: !560, file: !2, line: 58, type: !40)
!566 = !DILocalVariable(name: "i", scope: !567, file: !2, line: 59, type: !40)
!567 = distinct !DILexicalBlock(scope: !560, file: !2, line: 59, column: 3)
!568 = !DILocation(line: 56, column: 64, scope: !560)
!569 = !DILocation(line: 56, column: 93, scope: !560)
!570 = !DILocation(line: 57, column: 70, scope: !560)
!571 = !DILocation(line: 58, column: 3, scope: !560)
!572 = !DILocation(line: 58, column: 7, scope: !560)
!573 = !DILocation(line: 58, column: 7, scope: !560, atomGroup: 1, atomRank: 1)
!574 = !DILocation(line: 59, column: 8, scope: !567)
!575 = !DILocation(line: 59, column: 12, scope: !567)
!576 = !DILocation(line: 59, column: 12, scope: !567, atomGroup: 2, atomRank: 1)
!577 = !DILocation(line: 59, column: 19, scope: !578)
!578 = distinct !DILexicalBlock(scope: !567, file: !2, line: 59, column: 3)
!579 = !DILocation(line: 59, column: 21, scope: !578, atomGroup: 3, atomRank: 1)
!580 = !DILocation(line: 59, column: 3, scope: !567, atomGroup: 4, atomRank: 1)
!581 = !DILocation(line: 59, column: 3, scope: !578)
!582 = !DILocation(line: 59, column: 43, scope: !578)
!583 = !DILocation(line: 59, column: 45, scope: !578)
!584 = !DILocation(line: 59, column: 49, scope: !578)
!585 = !DILocation(line: 59, column: 51, scope: !578)
!586 = !DILocation(line: 59, column: 55, scope: !578)
!587 = !DILocation(line: 59, column: 38, scope: !578, atomGroup: 5, atomRank: 2)
!588 = !DILocation(line: 59, column: 31, scope: !578)
!589 = !DILocation(line: 59, column: 33, scope: !578)
!590 = !DILocation(line: 59, column: 36, scope: !578, atomGroup: 5, atomRank: 1)
!591 = !DILocation(line: 59, column: 31, scope: !578, atomGroup: 7, atomRank: 1)
!592 = !DILocation(line: 59, column: 27, scope: !578)
!593 = !DILocation(line: 59, column: 27, scope: !578, atomGroup: 6, atomRank: 2)
!594 = !DILocation(line: 59, column: 27, scope: !578, atomGroup: 6, atomRank: 1)
!595 = distinct !{!595, !596, !597, !222}
!596 = !DILocation(line: 59, column: 3, scope: !567)
!597 = !DILocation(line: 59, column: 60, scope: !567)
!598 = !DILocation(line: 60, column: 1, scope: !560)
!599 = !DILocation(line: 60, column: 1, scope: !560, atomGroup: 8, atomRank: 1)
