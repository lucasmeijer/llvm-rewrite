; @source: tests/e2e/src/structs/bitfields_unions.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/structs/bitfields_unions.c'
source_filename = "tests/e2e/src/structs/bitfields_unions.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.BF = type { i64, i64 }
%union.U = type { i32 }
%union.L = type { i64 }
%struct.Outer = type { i32, [3 x %struct.Inner], i64, %union.U }
%struct.Inner = type { i16, [3 x i8] }

@.str = private unnamed_addr constant [29 x i8] c"%u %d %u %d %llu %lld %u %u\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"sizeof %u\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [24 x i8] c"%d %02x %02x %04x %04x\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [6 x i8] c"%08x\0A\00", align 1, !dbg !17
@.str.4 = private unnamed_addr constant [13 x i8] c"%u %u %d %d\0A\00", align 1, !dbg !22
@.str.5 = private unnamed_addr constant [20 x i8] c"%d %lld %08x %d %s\0A\00", align 1, !dbg !27

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !51 {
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
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !118
    #dbg_declare(ptr %2, !56, !DIExpression(), !119)
  call void @llvm.memset.p0.i64(ptr align 8 %2, i8 0, i64 16, i1 false), !dbg !120
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !121
    #dbg_declare(ptr %3, !68, !DIExpression(), !122)
  store i32 0, ptr %3, align 4, !dbg !123, !tbaa !124
  br label %12, !dbg !121

12:                                               ; preds = %160, %0
  %13 = load i32, ptr %3, align 4, !dbg !125, !tbaa !124
  %14 = icmp slt i32 %13, 20, !dbg !127
  br i1 %14, label %16, label %15, !dbg !128

15:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !129
  br label %163

16:                                               ; preds = %12
  %17 = load i64, ptr %2, align 8, !dbg !130
  %18 = and i64 %17, 1, !dbg !130
  %19 = trunc i64 %18 to i32, !dbg !130
  %20 = add nsw i32 %19, 1, !dbg !130
  %21 = zext i32 %20 to i64, !dbg !130
  %22 = load i64, ptr %2, align 8, !dbg !130
  %23 = and i64 %21, 1, !dbg !130
  %24 = and i64 %22, -2, !dbg !130
  %25 = or i64 %24, %23, !dbg !132
  store i64 %25, ptr %2, align 8, !dbg !133
  %26 = trunc i64 %23 to i32, !dbg !130
  %27 = load i64, ptr %2, align 8, !dbg !134
  %28 = shl i64 %27, 60, !dbg !134
  %29 = ashr i64 %28, 61, !dbg !134
  %30 = trunc i64 %29 to i32, !dbg !134
  %31 = sub nsw i32 %30, 3, !dbg !134
  %32 = zext i32 %31 to i64, !dbg !134
  %33 = load i64, ptr %2, align 8, !dbg !134
  %34 = and i64 %32, 7, !dbg !134
  %35 = shl i64 %34, 1, !dbg !134
  %36 = and i64 %33, -15, !dbg !134
  %37 = or i64 %36, %35, !dbg !135
  store i64 %37, ptr %2, align 8, !dbg !136
  %38 = shl i64 %34, 61, !dbg !134
  %39 = ashr i64 %38, 61, !dbg !134
  %40 = trunc i64 %39 to i32, !dbg !134
  %41 = load i64, ptr %2, align 8, !dbg !137
  %42 = lshr i64 %41, 4, !dbg !137
  %43 = and i64 %42, 127, !dbg !137
  %44 = trunc i64 %43 to i32, !dbg !137
  %45 = add nsw i32 %44, 11, !dbg !137
  %46 = zext i32 %45 to i64, !dbg !137
  %47 = load i64, ptr %2, align 8, !dbg !137
  %48 = and i64 %46, 127, !dbg !137
  %49 = shl i64 %48, 4, !dbg !137
  %50 = and i64 %47, -2033, !dbg !137
  %51 = or i64 %50, %49, !dbg !138
  store i64 %51, ptr %2, align 8, !dbg !139
  %52 = trunc i64 %48 to i32, !dbg !137
  %53 = load i64, ptr %2, align 8, !dbg !140
  %54 = shl i64 %53, 40, !dbg !140
  %55 = ashr i64 %54, 51, !dbg !140
  %56 = trunc i64 %55 to i32, !dbg !140
  %57 = mul nsw i32 %56, 3, !dbg !141
  %58 = add nsw i32 %57, 7, !dbg !142
  %59 = zext i32 %58 to i64, !dbg !143
  %60 = load i64, ptr %2, align 8, !dbg !143
  %61 = and i64 %59, 8191, !dbg !143
  %62 = shl i64 %61, 11, !dbg !143
  %63 = and i64 %60, -16775169, !dbg !143
  %64 = or i64 %63, %62, !dbg !144
  store i64 %64, ptr %2, align 8, !dbg !145
  %65 = shl i64 %61, 51, !dbg !143
  %66 = ashr i64 %65, 51, !dbg !143
  %67 = trunc i64 %66 to i32, !dbg !143
  %68 = load i64, ptr %2, align 8, !dbg !146
  %69 = lshr i64 %68, 24, !dbg !146
  %70 = and i64 %69, 137438953471, !dbg !146
  %71 = mul i64 %70, 5, !dbg !147
  %72 = add i64 %71, 12345, !dbg !148
  %73 = load i64, ptr %2, align 8, !dbg !149
  %74 = and i64 %72, 137438953471, !dbg !149
  %75 = shl i64 %74, 24, !dbg !149
  %76 = and i64 %73, -2305843009196916737, !dbg !149
  %77 = or i64 %76, %75, !dbg !150
  store i64 %77, ptr %2, align 8, !dbg !151
  %78 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !152
  %79 = load i64, ptr %78, align 8, !dbg !153
  %80 = shl i64 %79, 37, !dbg !153
  %81 = ashr i64 %80, 37, !dbg !153
  %82 = trunc i64 %81 to i32, !dbg !153
  %83 = sub nsw i32 %82, 777777, !dbg !153
  %84 = sext i32 %83 to i64, !dbg !153
  %85 = load i64, ptr %78, align 8, !dbg !153
  %86 = and i64 %84, 134217727, !dbg !153
  %87 = and i64 %85, -134217728, !dbg !153
  %88 = or i64 %87, %86, !dbg !154
  store i64 %88, ptr %78, align 8, !dbg !155
  %89 = shl i64 %86, 37, !dbg !153
  %90 = ashr i64 %89, 37, !dbg !153
  %91 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !156
  %92 = load i64, ptr %91, align 8, !dbg !157
  %93 = lshr i64 %92, 27, !dbg !157
  %94 = and i64 %93, 3, !dbg !157
  %95 = trunc i64 %94 to i8, !dbg !157
  %96 = zext i8 %95 to i32, !dbg !157
  %97 = add nsw i32 %96, 3, !dbg !157
  %98 = trunc i32 %97 to i8, !dbg !157
  %99 = zext i8 %98 to i64, !dbg !157
  %100 = load i64, ptr %91, align 8, !dbg !157
  %101 = and i64 %99, 3, !dbg !157
  %102 = shl i64 %101, 27, !dbg !157
  %103 = and i64 %100, -402653185, !dbg !157
  %104 = or i64 %103, %102, !dbg !158
  store i64 %104, ptr %91, align 8, !dbg !159
  %105 = trunc i64 %101 to i8, !dbg !157
  %106 = load i32, ptr %3, align 4, !dbg !160, !tbaa !124
  %107 = mul nsw i32 %106, 37, !dbg !161
  %108 = trunc i32 %107 to i16, !dbg !162
  %109 = zext i16 %108 to i32, !dbg !162
  %110 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !163
  %111 = load i64, ptr %110, align 8, !dbg !164
  %112 = lshr i64 %111, 32, !dbg !164
  %113 = and i64 %112, 511, !dbg !164
  %114 = trunc i64 %113 to i16, !dbg !164
  %115 = zext i16 %114 to i32, !dbg !164
  %116 = xor i32 %115, %109, !dbg !164
  %117 = trunc i32 %116 to i16, !dbg !164
  %118 = zext i16 %117 to i64, !dbg !164
  %119 = load i64, ptr %110, align 8, !dbg !164
  %120 = and i64 %118, 511, !dbg !164
  %121 = shl i64 %120, 32, !dbg !164
  %122 = and i64 %119, -2194728288257, !dbg !164
  %123 = or i64 %122, %121, !dbg !165
  store i64 %123, ptr %110, align 8, !dbg !166
  %124 = trunc i64 %120 to i16, !dbg !164
  %125 = load i64, ptr %2, align 8, !dbg !167
  %126 = and i64 %125, 1, !dbg !167
  %127 = trunc i64 %126 to i32, !dbg !167
  %128 = load i64, ptr %2, align 8, !dbg !168
  %129 = shl i64 %128, 60, !dbg !168
  %130 = ashr i64 %129, 61, !dbg !168
  %131 = trunc i64 %130 to i32, !dbg !168
  %132 = load i64, ptr %2, align 8, !dbg !169
  %133 = lshr i64 %132, 4, !dbg !169
  %134 = and i64 %133, 127, !dbg !169
  %135 = trunc i64 %134 to i32, !dbg !169
  %136 = load i64, ptr %2, align 8, !dbg !170
  %137 = shl i64 %136, 40, !dbg !170
  %138 = ashr i64 %137, 51, !dbg !170
  %139 = trunc i64 %138 to i32, !dbg !170
  %140 = load i64, ptr %2, align 8, !dbg !171
  %141 = lshr i64 %140, 24, !dbg !171
  %142 = and i64 %141, 137438953471, !dbg !171
  %143 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !172
  %144 = load i64, ptr %143, align 8, !dbg !172
  %145 = shl i64 %144, 37, !dbg !172
  %146 = ashr i64 %145, 37, !dbg !172
  %147 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !173
  %148 = load i64, ptr %147, align 8, !dbg !173
  %149 = lshr i64 %148, 27, !dbg !173
  %150 = and i64 %149, 3, !dbg !173
  %151 = trunc i64 %150 to i8, !dbg !173
  %152 = zext i8 %151 to i32, !dbg !174
  %153 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !175
  %154 = load i64, ptr %153, align 8, !dbg !175
  %155 = lshr i64 %154, 32, !dbg !175
  %156 = and i64 %155, 511, !dbg !175
  %157 = trunc i64 %156 to i16, !dbg !175
  %158 = zext i16 %157 to i32, !dbg !176
  %159 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %127, i32 noundef %131, i32 noundef %135, i32 noundef %139, i64 noundef %142, i64 noundef %146, i32 noundef %152, i32 noundef %158), !dbg !177
  br label %160, !dbg !178

160:                                              ; preds = %16
  %161 = load i32, ptr %3, align 4, !dbg !179, !tbaa !124
  %162 = add nsw i32 %161, 1, !dbg !180
  store i32 %162, ptr %3, align 4, !dbg !181, !tbaa !124
  br label %12, !dbg !129, !llvm.loop !182

163:                                              ; preds = %15
  %164 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef 16), !dbg !186
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !187
    #dbg_declare(ptr %4, !70, !DIExpression(), !188)
  store i32 -559038737, ptr %4, align 4, !dbg !189, !tbaa !190
  %165 = load i32, ptr %4, align 4, !dbg !191, !tbaa !190
  %166 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 0, !dbg !192
  %167 = load i8, ptr %166, align 4, !dbg !192, !tbaa !190
  %168 = zext i8 %167 to i32, !dbg !192
  %169 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 3, !dbg !193
  %170 = load i8, ptr %169, align 1, !dbg !193, !tbaa !190
  %171 = zext i8 %170 to i32, !dbg !193
  %172 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 0, !dbg !194
  %173 = load i16, ptr %172, align 4, !dbg !194, !tbaa !190
  %174 = zext i16 %173 to i32, !dbg !194
  %175 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 1, !dbg !195
  %176 = load i16, ptr %175, align 2, !dbg !195, !tbaa !190
  %177 = zext i16 %176 to i32, !dbg !195
  %178 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %165, i32 noundef %168, i32 noundef %171, i32 noundef %174, i32 noundef %177), !dbg !196
  %179 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 1, !dbg !197
  store i8 17, ptr %179, align 1, !dbg !198, !tbaa !190
  %180 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 1, !dbg !199
  store i16 8755, ptr %180, align 2, !dbg !200, !tbaa !190
  %181 = load i32, ptr %4, align 4, !dbg !201, !tbaa !190
  %182 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %181), !dbg !202
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !203
    #dbg_declare(ptr %5, !83, !DIExpression(), !204)
  store i64 -9223372030412324862, ptr %5, align 8, !dbg !205, !tbaa !190
  %183 = getelementptr inbounds [2 x i32], ptr %5, i64 0, i64 0, !dbg !206
  %184 = load i32, ptr %183, align 8, !dbg !206, !tbaa !190
  %185 = getelementptr inbounds [2 x i32], ptr %5, i64 0, i64 1, !dbg !207
  %186 = load i32, ptr %185, align 4, !dbg !207, !tbaa !190
  %187 = getelementptr inbounds [8 x i8], ptr %5, i64 0, i64 0, !dbg !208
  %188 = load i8, ptr %187, align 8, !dbg !208, !tbaa !190
  %189 = sext i8 %188 to i32, !dbg !208
  %190 = getelementptr inbounds [8 x i8], ptr %5, i64 0, i64 7, !dbg !209
  %191 = load i8, ptr %190, align 1, !dbg !209, !tbaa !190
  %192 = sext i8 %191 to i32, !dbg !209
  %193 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %184, i32 noundef %186, i32 noundef %189, i32 noundef %192), !dbg !210
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !211
    #dbg_declare(ptr %6, !94, !DIExpression(), !212)
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !213
    #dbg_declare(ptr %7, !110, !DIExpression(), !214)
  store i32 0, ptr %7, align 4, !dbg !215, !tbaa !124
  br label %194, !dbg !213

194:                                              ; preds = %204, %163
  %195 = load i32, ptr %7, align 4, !dbg !216, !tbaa !124
  %196 = icmp slt i32 %195, 4, !dbg !218
  br i1 %196, label %198, label %197, !dbg !219

197:                                              ; preds = %194
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !220
  br label %207

198:                                              ; preds = %194
  %199 = load i32, ptr %7, align 4, !dbg !221, !tbaa !124
  %200 = sext i32 %199 to i64, !dbg !222
  %201 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %200, !dbg !222
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !223
  %202 = load i32, ptr %7, align 4, !dbg !224, !tbaa !124
  %203 = add nsw i32 %202, 1, !dbg !225
  call void @make(ptr dead_on_unwind writable sret(%struct.Outer) align 8 %8, i32 noundef %203), !dbg !223
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %201, ptr align 8 %8, i64 40, i1 false), !dbg !226, !tbaa.struct !227
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !223
  br label %204, !dbg !230

204:                                              ; preds = %198
  %205 = load i32, ptr %7, align 4, !dbg !231, !tbaa !124
  %206 = add nsw i32 %205, 1, !dbg !232
  store i32 %206, ptr %7, align 4, !dbg !233, !tbaa !124
  br label %194, !dbg !220, !llvm.loop !234

207:                                              ; preds = %197
  call void @llvm.lifetime.start.p0(ptr %9) #4, !dbg !237
    #dbg_declare(ptr %9, !112, !DIExpression(), !238)
  %208 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 1, !dbg !239
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %9, ptr align 8 %208, i64 40, i1 false), !dbg !240, !tbaa.struct !227
  %209 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 1, !dbg !241
  %210 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 3, !dbg !242
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %209, ptr align 8 %210, i64 40, i1 false), !dbg !243, !tbaa.struct !227
  %211 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 3, !dbg !244
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %211, ptr align 8 %9, i64 40, i1 false), !dbg !245, !tbaa.struct !227
  call void @llvm.lifetime.start.p0(ptr %10) #4, !dbg !246
    #dbg_declare(ptr %10, !113, !DIExpression(), !247)
  store i32 0, ptr %10, align 4, !dbg !248, !tbaa !124
  br label %212, !dbg !246

212:                                              ; preds = %246, %207
  %213 = load i32, ptr %10, align 4, !dbg !249, !tbaa !124
  %214 = icmp slt i32 %213, 4, !dbg !250
  br i1 %214, label %216, label %215, !dbg !251

215:                                              ; preds = %212
  call void @llvm.lifetime.end.p0(ptr %10) #4, !dbg !252
  br label %249

216:                                              ; preds = %212
  call void @llvm.lifetime.start.p0(ptr %11) #4, !dbg !253
    #dbg_declare(ptr %11, !115, !DIExpression(), !254)
  %217 = load i32, ptr %10, align 4, !dbg !255, !tbaa !124
  %218 = sext i32 %217 to i64, !dbg !256
  %219 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %218, !dbg !256
  %220 = getelementptr inbounds nuw %struct.Outer, ptr %219, i32 0, i32 1, !dbg !257
  %221 = load i32, ptr %10, align 4, !dbg !258, !tbaa !124
  %222 = srem i32 %221, 3, !dbg !259
  %223 = sext i32 %222 to i64, !dbg !256
  %224 = getelementptr inbounds [3 x %struct.Inner], ptr %220, i64 0, i64 %223, !dbg !256
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %11, ptr align 2 %224, i64 6, i1 false), !dbg !260, !tbaa.struct !261
  %225 = load i32, ptr %10, align 4, !dbg !264, !tbaa !124
  %226 = sext i32 %225 to i64, !dbg !265
  %227 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %226, !dbg !265
  %228 = getelementptr inbounds nuw %struct.Outer, ptr %227, i32 0, i32 0, !dbg !266
  %229 = load i32, ptr %228, align 8, !dbg !266, !tbaa !267
  %230 = load i32, ptr %10, align 4, !dbg !269, !tbaa !124
  %231 = sext i32 %230 to i64, !dbg !270
  %232 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %231, !dbg !270
  %233 = getelementptr inbounds nuw %struct.Outer, ptr %232, i32 0, i32 2, !dbg !271
  %234 = load i64, ptr %233, align 8, !dbg !271, !tbaa !272
  %235 = load i32, ptr %10, align 4, !dbg !273, !tbaa !124
  %236 = sext i32 %235 to i64, !dbg !274
  %237 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %236, !dbg !274
  %238 = getelementptr inbounds nuw %struct.Outer, ptr %237, i32 0, i32 3, !dbg !275
  %239 = load i32, ptr %238, align 8, !dbg !276, !tbaa !190
  %240 = getelementptr inbounds nuw %struct.Inner, ptr %11, i32 0, i32 0, !dbg !277
  %241 = load i16, ptr %240, align 2, !dbg !277, !tbaa !278
  %242 = sext i16 %241 to i32, !dbg !280
  %243 = getelementptr inbounds nuw %struct.Inner, ptr %11, i32 0, i32 1, !dbg !281
  %244 = getelementptr inbounds [3 x i8], ptr %243, i64 0, i64 0, !dbg !282
  %245 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %229, i64 noundef %234, i32 noundef %239, i32 noundef %242, ptr noundef %244), !dbg !283
  call void @llvm.lifetime.end.p0(ptr %11) #4, !dbg !284
  br label %246, !dbg !285

246:                                              ; preds = %216
  %247 = load i32, ptr %10, align 4, !dbg !286, !tbaa !124
  %248 = add nsw i32 %247, 1, !dbg !287
  store i32 %248, ptr %10, align 4, !dbg !288, !tbaa !124
  br label %212, !dbg !252, !llvm.loop !289

249:                                              ; preds = %215
  call void @llvm.lifetime.end.p0(ptr %9) #4, !dbg !292
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !292
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !292
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !292
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !292
  ret i32 0, !dbg !293
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

declare !dbg !294 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal void @make(ptr dead_on_unwind noalias writable sret(%struct.Outer) align 8 %0, i32 noundef %1) #0 !dbg !301 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %1, ptr %3, align 4, !tbaa !124
    #dbg_declare(ptr %3, !305, !DIExpression(), !309)
    #dbg_declare(ptr %0, !306, !DIExpression(), !310)
  call void @llvm.memset.p0.i64(ptr align 8 %0, i8 0, i64 40, i1 false), !dbg !311
  %5 = load i32, ptr %3, align 4, !dbg !312, !tbaa !124
  %6 = mul nsw i32 %5, 3, !dbg !313
  %7 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 0, !dbg !314
  store i32 %6, ptr %7, align 8, !dbg !315, !tbaa !267
  %8 = load i32, ptr %3, align 4, !dbg !316, !tbaa !124
  %9 = sext i32 %8 to i64, !dbg !317
  %10 = shl i64 %9, 33, !dbg !318
  %11 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 2, !dbg !319
  store i64 %10, ptr %11, align 8, !dbg !320, !tbaa !272
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !321
    #dbg_declare(ptr %4, !307, !DIExpression(), !322)
  store i32 0, ptr %4, align 4, !dbg !323, !tbaa !124
  br label %12, !dbg !321

12:                                               ; preds = %51, %2
  %13 = load i32, ptr %4, align 4, !dbg !324, !tbaa !124
  %14 = icmp slt i32 %13, 3, !dbg !326
  br i1 %14, label %16, label %15, !dbg !327

15:                                               ; preds = %12
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !328
  br label %54

16:                                               ; preds = %12
  %17 = load i32, ptr %3, align 4, !dbg !329, !tbaa !124
  %18 = mul nsw i32 %17, 100, !dbg !331
  %19 = load i32, ptr %4, align 4, !dbg !332, !tbaa !124
  %20 = add nsw i32 %18, %19, !dbg !333
  %21 = trunc i32 %20 to i16, !dbg !334
  %22 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1, !dbg !335
  %23 = load i32, ptr %4, align 4, !dbg !336, !tbaa !124
  %24 = sext i32 %23 to i64, !dbg !337
  %25 = getelementptr inbounds [3 x %struct.Inner], ptr %22, i64 0, i64 %24, !dbg !337
  %26 = getelementptr inbounds nuw %struct.Inner, ptr %25, i32 0, i32 0, !dbg !338
  store i16 %21, ptr %26, align 2, !dbg !339, !tbaa !278
  %27 = load i32, ptr %4, align 4, !dbg !340, !tbaa !124
  %28 = add nsw i32 97, %27, !dbg !341
  %29 = trunc i32 %28 to i8, !dbg !342
  %30 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1, !dbg !343
  %31 = load i32, ptr %4, align 4, !dbg !344, !tbaa !124
  %32 = sext i32 %31 to i64, !dbg !345
  %33 = getelementptr inbounds [3 x %struct.Inner], ptr %30, i64 0, i64 %32, !dbg !345
  %34 = getelementptr inbounds nuw %struct.Inner, ptr %33, i32 0, i32 1, !dbg !346
  %35 = getelementptr inbounds [3 x i8], ptr %34, i64 0, i64 0, !dbg !345
  store i8 %29, ptr %35, align 2, !dbg !347, !tbaa !190
  %36 = load i32, ptr %3, align 4, !dbg !348, !tbaa !124
  %37 = add nsw i32 65, %36, !dbg !349
  %38 = trunc i32 %37 to i8, !dbg !350
  %39 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1, !dbg !351
  %40 = load i32, ptr %4, align 4, !dbg !352, !tbaa !124
  %41 = sext i32 %40 to i64, !dbg !353
  %42 = getelementptr inbounds [3 x %struct.Inner], ptr %39, i64 0, i64 %41, !dbg !353
  %43 = getelementptr inbounds nuw %struct.Inner, ptr %42, i32 0, i32 1, !dbg !354
  %44 = getelementptr inbounds [3 x i8], ptr %43, i64 0, i64 1, !dbg !353
  store i8 %38, ptr %44, align 1, !dbg !355, !tbaa !190
  %45 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1, !dbg !356
  %46 = load i32, ptr %4, align 4, !dbg !357, !tbaa !124
  %47 = sext i32 %46 to i64, !dbg !358
  %48 = getelementptr inbounds [3 x %struct.Inner], ptr %45, i64 0, i64 %47, !dbg !358
  %49 = getelementptr inbounds nuw %struct.Inner, ptr %48, i32 0, i32 1, !dbg !359
  %50 = getelementptr inbounds [3 x i8], ptr %49, i64 0, i64 2, !dbg !358
  store i8 0, ptr %50, align 2, !dbg !360, !tbaa !190
  br label %51, !dbg !361

51:                                               ; preds = %16
  %52 = load i32, ptr %4, align 4, !dbg !362, !tbaa !124
  %53 = add nsw i32 %52, 1, !dbg !363
  store i32 %53, ptr %4, align 4, !dbg !364, !tbaa !124
  br label %12, !dbg !328, !llvm.loop !365

54:                                               ; preds = %15
  %55 = load i32, ptr %3, align 4, !dbg !368, !tbaa !124
  %56 = mul i32 16909060, %55, !dbg !369
  %57 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 3, !dbg !370
  store i32 %56, ptr %57, align 8, !dbg !371, !tbaa !190
  ret void, !dbg !372
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!32}
!llvm.module.flags = !{!40, !41, !42, !43, !44}
!llvm.ident = !{!45}
!llvm.errno.tbaa = !{!46}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 37, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/structs/bitfields_unions.c", directory: ".", checksumkind: CSK_MD5, checksum: "393a1786c0e3cfc3ab667567765f3c66")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 232, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 29)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 39, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 11)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 42, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 192, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 24)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 44, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 6)
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 46, type: !24, isLocal: true, isDefinition: true)
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !25)
!25 = !{!26}
!26 = !DISubrange(count: 13)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(scope: null, file: !2, line: 53, type: !29, isLocal: true, isDefinition: true)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 160, elements: !30)
!30 = !{!31}
!31 = !DISubrange(count: 20)
!32 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !33, globals: !39, splitDebugInlining: false, nameTableKind: None)
!33 = !{!34, !35, !36, !37, !38}
!34 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!35 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!36 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!37 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!38 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!39 = !{!0, !7, !12, !17, !22, !27}
!40 = !{i32 7, !"Dwarf Version", i32 5}
!41 = !{i32 2, !"Debug Info Version", i32 3}
!42 = !{i32 8, !"PIC Level", i32 2}
!43 = !{i32 7, !"PIE Level", i32 2}
!44 = !{i32 7, !"uwtable", i32 2}
!45 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!46 = !{!47, !48, i64 0}
!47 = !{!"__libc_errno", !48, i64 0}
!48 = !{!"int", !49, i64 0}
!49 = !{!"omnipotent char", !50, i64 0}
!50 = !{!"Simple C/C++ TBAA"}
!51 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 32, type: !52, scopeLine: 32, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !32, retainedNodes: !55, keyInstructions: true)
!52 = !DISubroutineType(types: !53)
!53 = !{!54}
!54 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!55 = !{!56, !68, !70, !83, !94, !110, !112, !113, !115}
!56 = !DILocalVariable(name: "bf", scope: !51, file: !2, line: 33, type: !57)
!57 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "BF", file: !2, line: 6, size: 128, elements: !58)
!58 = !{!59, !60, !61, !62, !63, !64, !65, !67}
!59 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !57, file: !2, line: 7, baseType: !37, size: 1, flags: DIFlagBitField, extraData: i64 0)
!60 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !57, file: !2, line: 8, baseType: !54, size: 3, offset: 1, flags: DIFlagBitField, extraData: i64 0)
!61 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !57, file: !2, line: 9, baseType: !37, size: 7, offset: 4, flags: DIFlagBitField, extraData: i64 0)
!62 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !57, file: !2, line: 10, baseType: !54, size: 13, offset: 11, flags: DIFlagBitField, extraData: i64 0)
!63 = !DIDerivedType(tag: DW_TAG_member, name: "e", scope: !57, file: !2, line: 11, baseType: !35, size: 37, offset: 24, flags: DIFlagBitField, extraData: i64 0)
!64 = !DIDerivedType(tag: DW_TAG_member, name: "f", scope: !57, file: !2, line: 12, baseType: !36, size: 27, offset: 64, flags: DIFlagBitField, extraData: i64 64)
!65 = !DIDerivedType(tag: DW_TAG_member, name: "g", scope: !57, file: !2, line: 13, baseType: !66, size: 2, offset: 91, flags: DIFlagBitField, extraData: i64 64)
!66 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!67 = !DIDerivedType(tag: DW_TAG_member, name: "h", scope: !57, file: !2, line: 14, baseType: !34, size: 9, offset: 96, flags: DIFlagBitField, extraData: i64 64)
!68 = !DILocalVariable(name: "i", scope: !69, file: !2, line: 35, type: !54)
!69 = distinct !DILexicalBlock(scope: !51, file: !2, line: 35, column: 3)
!70 = !DILocalVariable(name: "u", scope: !51, file: !2, line: 41, type: !71)
!71 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "U", file: !2, line: 17, size: 32, elements: !72)
!72 = !{!73, !74, !75, !79}
!73 = !DIDerivedType(tag: DW_TAG_member, name: "u", scope: !71, file: !2, line: 17, baseType: !37, size: 32)
!74 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !71, file: !2, line: 17, baseType: !54, size: 32)
!75 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !71, file: !2, line: 17, baseType: !76, size: 32)
!76 = !DICompositeType(tag: DW_TAG_array_type, baseType: !66, size: 32, elements: !77)
!77 = !{!78}
!78 = !DISubrange(count: 4)
!79 = !DIDerivedType(tag: DW_TAG_member, name: "h", scope: !71, file: !2, line: 17, baseType: !80, size: 32)
!80 = !DICompositeType(tag: DW_TAG_array_type, baseType: !34, size: 32, elements: !81)
!81 = !{!82}
!82 = !DISubrange(count: 2)
!83 = !DILocalVariable(name: "l", scope: !51, file: !2, line: 45, type: !84)
!84 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "L", file: !2, line: 18, size: 64, elements: !85)
!85 = !{!86, !87, !89}
!86 = !DIDerivedType(tag: DW_TAG_member, name: "q", scope: !84, file: !2, line: 18, baseType: !35, size: 64)
!87 = !DIDerivedType(tag: DW_TAG_member, name: "u", scope: !84, file: !2, line: 18, baseType: !88, size: 64)
!88 = !DICompositeType(tag: DW_TAG_array_type, baseType: !37, size: 64, elements: !81)
!89 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !84, file: !2, line: 18, baseType: !90, size: 64)
!90 = !DICompositeType(tag: DW_TAG_array_type, baseType: !91, size: 64, elements: !92)
!91 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!92 = !{!93}
!93 = !DISubrange(count: 8)
!94 = !DILocalVariable(name: "arr", scope: !51, file: !2, line: 48, type: !95)
!95 = !DICompositeType(tag: DW_TAG_array_type, baseType: !96, size: 1280, elements: !77)
!96 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "Outer", file: !2, line: 21, size: 320, elements: !97)
!97 = !{!98, !99, !108, !109}
!98 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !96, file: !2, line: 21, baseType: !54, size: 32)
!99 = !DIDerivedType(tag: DW_TAG_member, name: "in", scope: !96, file: !2, line: 21, baseType: !100, size: 144, offset: 32)
!100 = !DICompositeType(tag: DW_TAG_array_type, baseType: !101, size: 144, elements: !106)
!101 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "Inner", file: !2, line: 20, size: 48, elements: !102)
!102 = !{!103, !104}
!103 = !DIDerivedType(tag: DW_TAG_member, name: "s", scope: !101, file: !2, line: 20, baseType: !38, size: 16)
!104 = !DIDerivedType(tag: DW_TAG_member, name: "t", scope: !101, file: !2, line: 20, baseType: !105, size: 24, offset: 16)
!105 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !106)
!106 = !{!107}
!107 = !DISubrange(count: 3)
!108 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !96, file: !2, line: 21, baseType: !36, size: 64, offset: 192)
!109 = !DIDerivedType(tag: DW_TAG_member, name: "u", scope: !96, file: !2, line: 21, baseType: !71, size: 32, offset: 256)
!110 = !DILocalVariable(name: "k", scope: !111, file: !2, line: 49, type: !54)
!111 = distinct !DILexicalBlock(scope: !51, file: !2, line: 49, column: 3)
!112 = !DILocalVariable(name: "t", scope: !51, file: !2, line: 50, type: !96)
!113 = !DILocalVariable(name: "k", scope: !114, file: !2, line: 51, type: !54)
!114 = distinct !DILexicalBlock(scope: !51, file: !2, line: 51, column: 3)
!115 = !DILocalVariable(name: "in", scope: !116, file: !2, line: 52, type: !101)
!116 = distinct !DILexicalBlock(scope: !117, file: !2, line: 51, column: 31)
!117 = distinct !DILexicalBlock(scope: !114, file: !2, line: 51, column: 3)
!118 = !DILocation(line: 33, column: 3, scope: !51)
!119 = !DILocation(line: 33, column: 13, scope: !51)
!120 = !DILocation(line: 34, column: 3, scope: !51, atomGroup: 1, atomRank: 1)
!121 = !DILocation(line: 35, column: 8, scope: !69)
!122 = !DILocation(line: 35, column: 12, scope: !69)
!123 = !DILocation(line: 35, column: 12, scope: !69, atomGroup: 2, atomRank: 1)
!124 = !{!48, !48, i64 0}
!125 = !DILocation(line: 35, column: 19, scope: !126)
!126 = distinct !DILexicalBlock(scope: !69, file: !2, line: 35, column: 3)
!127 = !DILocation(line: 35, column: 21, scope: !126, atomGroup: 3, atomRank: 1)
!128 = !DILocation(line: 35, column: 3, scope: !69, atomGroup: 4, atomRank: 1)
!129 = !DILocation(line: 35, column: 3, scope: !126)
!130 = !DILocation(line: 36, column: 10, scope: !131)
!131 = distinct !DILexicalBlock(scope: !126, file: !2, line: 35, column: 32)
!132 = !DILocation(line: 36, column: 10, scope: !131, atomGroup: 5, atomRank: 2)
!133 = !DILocation(line: 36, column: 10, scope: !131, atomGroup: 5, atomRank: 1)
!134 = !DILocation(line: 36, column: 21, scope: !131)
!135 = !DILocation(line: 36, column: 21, scope: !131, atomGroup: 6, atomRank: 2)
!136 = !DILocation(line: 36, column: 21, scope: !131, atomGroup: 6, atomRank: 1)
!137 = !DILocation(line: 36, column: 32, scope: !131)
!138 = !DILocation(line: 36, column: 32, scope: !131, atomGroup: 7, atomRank: 2)
!139 = !DILocation(line: 36, column: 32, scope: !131, atomGroup: 7, atomRank: 1)
!140 = !DILocation(line: 36, column: 49, scope: !131)
!141 = !DILocation(line: 36, column: 51, scope: !131)
!142 = !DILocation(line: 36, column: 55, scope: !131)
!143 = !DILocation(line: 36, column: 44, scope: !131)
!144 = !DILocation(line: 36, column: 44, scope: !131, atomGroup: 8, atomRank: 2)
!145 = !DILocation(line: 36, column: 44, scope: !131, atomGroup: 8, atomRank: 1)
!146 = !DILocation(line: 36, column: 70, scope: !131)
!147 = !DILocation(line: 36, column: 72, scope: !131)
!148 = !DILocation(line: 36, column: 76, scope: !131)
!149 = !DILocation(line: 36, column: 65, scope: !131)
!150 = !DILocation(line: 36, column: 65, scope: !131, atomGroup: 9, atomRank: 2)
!151 = !DILocation(line: 36, column: 65, scope: !131, atomGroup: 9, atomRank: 1)
!152 = !DILocation(line: 36, column: 88, scope: !131)
!153 = !DILocation(line: 36, column: 90, scope: !131)
!154 = !DILocation(line: 36, column: 90, scope: !131, atomGroup: 10, atomRank: 2)
!155 = !DILocation(line: 36, column: 90, scope: !131, atomGroup: 10, atomRank: 1)
!156 = !DILocation(line: 36, column: 104, scope: !131)
!157 = !DILocation(line: 36, column: 106, scope: !131)
!158 = !DILocation(line: 36, column: 106, scope: !131, atomGroup: 11, atomRank: 2)
!159 = !DILocation(line: 36, column: 106, scope: !131, atomGroup: 11, atomRank: 1)
!160 = !DILocation(line: 36, column: 137, scope: !131)
!161 = !DILocation(line: 36, column: 139, scope: !131)
!162 = !DILocation(line: 36, column: 120, scope: !131)
!163 = !DILocation(line: 36, column: 115, scope: !131)
!164 = !DILocation(line: 36, column: 117, scope: !131)
!165 = !DILocation(line: 36, column: 117, scope: !131, atomGroup: 12, atomRank: 2)
!166 = !DILocation(line: 36, column: 117, scope: !131, atomGroup: 12, atomRank: 1)
!167 = !DILocation(line: 37, column: 48, scope: !131)
!168 = !DILocation(line: 37, column: 54, scope: !131)
!169 = !DILocation(line: 37, column: 60, scope: !131)
!170 = !DILocation(line: 37, column: 66, scope: !131)
!171 = !DILocation(line: 37, column: 92, scope: !131)
!172 = !DILocation(line: 37, column: 109, scope: !131)
!173 = !DILocation(line: 37, column: 115, scope: !131)
!174 = !DILocation(line: 37, column: 112, scope: !131)
!175 = !DILocation(line: 37, column: 121, scope: !131)
!176 = !DILocation(line: 37, column: 118, scope: !131)
!177 = !DILocation(line: 37, column: 5, scope: !131)
!178 = !DILocation(line: 38, column: 3, scope: !131, atomGroup: 14, atomRank: 1)
!179 = !DILocation(line: 35, column: 28, scope: !126)
!180 = !DILocation(line: 35, column: 28, scope: !126, atomGroup: 13, atomRank: 2)
!181 = !DILocation(line: 35, column: 28, scope: !126, atomGroup: 13, atomRank: 1)
!182 = distinct !{!182, !183, !184, !185}
!183 = !DILocation(line: 35, column: 3, scope: !69)
!184 = !DILocation(line: 38, column: 3, scope: !69)
!185 = !{!"llvm.loop.mustprogress"}
!186 = !DILocation(line: 39, column: 3, scope: !51)
!187 = !DILocation(line: 41, column: 3, scope: !51)
!188 = !DILocation(line: 41, column: 11, scope: !51)
!189 = !DILocation(line: 41, column: 18, scope: !51, atomGroup: 15, atomRank: 1)
!190 = !{!49, !49, i64 0}
!191 = !DILocation(line: 42, column: 40, scope: !51)
!192 = !DILocation(line: 42, column: 43, scope: !51)
!193 = !DILocation(line: 42, column: 51, scope: !51)
!194 = !DILocation(line: 42, column: 59, scope: !51)
!195 = !DILocation(line: 42, column: 67, scope: !51)
!196 = !DILocation(line: 42, column: 3, scope: !51)
!197 = !DILocation(line: 43, column: 3, scope: !51)
!198 = !DILocation(line: 43, column: 10, scope: !51, atomGroup: 16, atomRank: 1)
!199 = !DILocation(line: 43, column: 18, scope: !51)
!200 = !DILocation(line: 43, column: 25, scope: !51, atomGroup: 17, atomRank: 1)
!201 = !DILocation(line: 44, column: 22, scope: !51)
!202 = !DILocation(line: 44, column: 3, scope: !51)
!203 = !DILocation(line: 45, column: 3, scope: !51)
!204 = !DILocation(line: 45, column: 11, scope: !51)
!205 = !DILocation(line: 45, column: 18, scope: !51, atomGroup: 18, atomRank: 1)
!206 = !DILocation(line: 46, column: 27, scope: !51)
!207 = !DILocation(line: 46, column: 35, scope: !51)
!208 = !DILocation(line: 46, column: 43, scope: !51)
!209 = !DILocation(line: 46, column: 51, scope: !51)
!210 = !DILocation(line: 46, column: 3, scope: !51)
!211 = !DILocation(line: 48, column: 3, scope: !51)
!212 = !DILocation(line: 48, column: 16, scope: !51)
!213 = !DILocation(line: 49, column: 8, scope: !111)
!214 = !DILocation(line: 49, column: 12, scope: !111)
!215 = !DILocation(line: 49, column: 12, scope: !111, atomGroup: 19, atomRank: 1)
!216 = !DILocation(line: 49, column: 19, scope: !217)
!217 = distinct !DILexicalBlock(scope: !111, file: !2, line: 49, column: 3)
!218 = !DILocation(line: 49, column: 21, scope: !217, atomGroup: 20, atomRank: 1)
!219 = !DILocation(line: 49, column: 3, scope: !111, atomGroup: 21, atomRank: 1)
!220 = !DILocation(line: 49, column: 3, scope: !217)
!221 = !DILocation(line: 49, column: 35, scope: !217)
!222 = !DILocation(line: 49, column: 31, scope: !217)
!223 = !DILocation(line: 49, column: 40, scope: !217)
!224 = !DILocation(line: 49, column: 45, scope: !217)
!225 = !DILocation(line: 49, column: 47, scope: !217)
!226 = !DILocation(line: 49, column: 40, scope: !217, atomGroup: 22, atomRank: 1)
!227 = !{i64 0, i64 4, !124, i64 4, i64 18, !190, i64 24, i64 8, !228, i64 32, i64 4, !190}
!228 = !{!229, !229, i64 0}
!229 = !{!"long long", !49, i64 0}
!230 = !DILocation(line: 49, column: 31, scope: !217, atomGroup: 24, atomRank: 1)
!231 = !DILocation(line: 49, column: 27, scope: !217)
!232 = !DILocation(line: 49, column: 27, scope: !217, atomGroup: 23, atomRank: 2)
!233 = !DILocation(line: 49, column: 27, scope: !217, atomGroup: 23, atomRank: 1)
!234 = distinct !{!234, !235, !236, !185}
!235 = !DILocation(line: 49, column: 3, scope: !111)
!236 = !DILocation(line: 49, column: 50, scope: !111)
!237 = !DILocation(line: 50, column: 3, scope: !51)
!238 = !DILocation(line: 50, column: 16, scope: !51)
!239 = !DILocation(line: 50, column: 20, scope: !51)
!240 = !DILocation(line: 50, column: 20, scope: !51, atomGroup: 25, atomRank: 1)
!241 = !DILocation(line: 50, column: 28, scope: !51)
!242 = !DILocation(line: 50, column: 37, scope: !51)
!243 = !DILocation(line: 50, column: 37, scope: !51, atomGroup: 26, atomRank: 1)
!244 = !DILocation(line: 50, column: 45, scope: !51)
!245 = !DILocation(line: 50, column: 54, scope: !51, atomGroup: 27, atomRank: 1)
!246 = !DILocation(line: 51, column: 8, scope: !114)
!247 = !DILocation(line: 51, column: 12, scope: !114)
!248 = !DILocation(line: 51, column: 12, scope: !114, atomGroup: 28, atomRank: 1)
!249 = !DILocation(line: 51, column: 19, scope: !117)
!250 = !DILocation(line: 51, column: 21, scope: !117, atomGroup: 29, atomRank: 1)
!251 = !DILocation(line: 51, column: 3, scope: !114, atomGroup: 30, atomRank: 1)
!252 = !DILocation(line: 51, column: 3, scope: !117)
!253 = !DILocation(line: 52, column: 5, scope: !116)
!254 = !DILocation(line: 52, column: 18, scope: !116)
!255 = !DILocation(line: 52, column: 27, scope: !116)
!256 = !DILocation(line: 52, column: 23, scope: !116)
!257 = !DILocation(line: 52, column: 30, scope: !116)
!258 = !DILocation(line: 52, column: 33, scope: !116)
!259 = !DILocation(line: 52, column: 35, scope: !116)
!260 = !DILocation(line: 52, column: 23, scope: !116, atomGroup: 31, atomRank: 1)
!261 = !{i64 0, i64 2, !262, i64 2, i64 3, !190}
!262 = !{!263, !263, i64 0}
!263 = !{!"short", !49, i64 0}
!264 = !DILocation(line: 53, column: 40, scope: !116)
!265 = !DILocation(line: 53, column: 36, scope: !116)
!266 = !DILocation(line: 53, column: 43, scope: !116)
!267 = !{!268, !48, i64 0}
!268 = !{!"Outer", !48, i64 0, !49, i64 4, !229, i64 24, !49, i64 32}
!269 = !DILocation(line: 53, column: 50, scope: !116)
!270 = !DILocation(line: 53, column: 46, scope: !116)
!271 = !DILocation(line: 53, column: 53, scope: !116)
!272 = !{!268, !229, i64 24}
!273 = !DILocation(line: 53, column: 60, scope: !116)
!274 = !DILocation(line: 53, column: 56, scope: !116)
!275 = !DILocation(line: 53, column: 63, scope: !116)
!276 = !DILocation(line: 53, column: 65, scope: !116)
!277 = !DILocation(line: 53, column: 71, scope: !116)
!278 = !{!279, !263, i64 0}
!279 = !{!"Inner", !263, i64 0, !49, i64 2}
!280 = !DILocation(line: 53, column: 68, scope: !116)
!281 = !DILocation(line: 53, column: 77, scope: !116)
!282 = !DILocation(line: 53, column: 74, scope: !116)
!283 = !DILocation(line: 53, column: 5, scope: !116)
!284 = !DILocation(line: 54, column: 3, scope: !117)
!285 = !DILocation(line: 54, column: 3, scope: !116, atomGroup: 33, atomRank: 1)
!286 = !DILocation(line: 51, column: 27, scope: !117)
!287 = !DILocation(line: 51, column: 27, scope: !117, atomGroup: 32, atomRank: 2)
!288 = !DILocation(line: 51, column: 27, scope: !117, atomGroup: 32, atomRank: 1)
!289 = distinct !{!289, !290, !291, !185}
!290 = !DILocation(line: 51, column: 3, scope: !114)
!291 = !DILocation(line: 54, column: 3, scope: !114)
!292 = !DILocation(line: 56, column: 1, scope: !51)
!293 = !DILocation(line: 55, column: 3, scope: !51, atomGroup: 35, atomRank: 1)
!294 = !DISubprogram(name: "printf", scope: !295, file: !295, line: 370, type: !296, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!295 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!296 = !DISubroutineType(types: !297)
!297 = !{!54, !298, null}
!298 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !299)
!299 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !300, size: 64)
!300 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!301 = distinct !DISubprogram(name: "make", scope: !2, file: !2, line: 23, type: !302, scopeLine: 23, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !32, retainedNodes: !304, keyInstructions: true)
!302 = !DISubroutineType(types: !303)
!303 = !{!96, !54}
!304 = !{!305, !306, !307}
!305 = !DILocalVariable(name: "k", arg: 1, scope: !301, file: !2, line: 23, type: !54)
!306 = !DILocalVariable(name: "o", scope: !301, file: !2, line: 24, type: !96)
!307 = !DILocalVariable(name: "i", scope: !308, file: !2, line: 27, type: !54)
!308 = distinct !DILexicalBlock(scope: !301, file: !2, line: 27, column: 3)
!309 = !DILocation(line: 23, column: 30, scope: !301)
!310 = !DILocation(line: 24, column: 16, scope: !301)
!311 = !DILocation(line: 25, column: 3, scope: !301, atomGroup: 1, atomRank: 1)
!312 = !DILocation(line: 26, column: 9, scope: !301)
!313 = !DILocation(line: 26, column: 11, scope: !301, atomGroup: 2, atomRank: 2)
!314 = !DILocation(line: 26, column: 5, scope: !301)
!315 = !DILocation(line: 26, column: 7, scope: !301, atomGroup: 2, atomRank: 1)
!316 = !DILocation(line: 26, column: 33, scope: !301)
!317 = !DILocation(line: 26, column: 22, scope: !301)
!318 = !DILocation(line: 26, column: 35, scope: !301, atomGroup: 3, atomRank: 2)
!319 = !DILocation(line: 26, column: 18, scope: !301)
!320 = !DILocation(line: 26, column: 20, scope: !301, atomGroup: 3, atomRank: 1)
!321 = !DILocation(line: 27, column: 8, scope: !308)
!322 = !DILocation(line: 27, column: 12, scope: !308)
!323 = !DILocation(line: 27, column: 12, scope: !308, atomGroup: 4, atomRank: 1)
!324 = !DILocation(line: 27, column: 19, scope: !325)
!325 = distinct !DILexicalBlock(scope: !308, file: !2, line: 27, column: 3)
!326 = !DILocation(line: 27, column: 21, scope: !325, atomGroup: 5, atomRank: 1)
!327 = !DILocation(line: 27, column: 3, scope: !308, atomGroup: 6, atomRank: 1)
!328 = !DILocation(line: 27, column: 3, scope: !325)
!329 = !DILocation(line: 27, column: 53, scope: !330)
!330 = distinct !DILexicalBlock(scope: !325, file: !2, line: 27, column: 31)
!331 = !DILocation(line: 27, column: 55, scope: !330)
!332 = !DILocation(line: 27, column: 63, scope: !330)
!333 = !DILocation(line: 27, column: 61, scope: !330, atomGroup: 7, atomRank: 3)
!334 = !DILocation(line: 27, column: 45, scope: !330, atomGroup: 7, atomRank: 2)
!335 = !DILocation(line: 27, column: 35, scope: !330)
!336 = !DILocation(line: 27, column: 38, scope: !330)
!337 = !DILocation(line: 27, column: 33, scope: !330)
!338 = !DILocation(line: 27, column: 41, scope: !330)
!339 = !DILocation(line: 27, column: 43, scope: !330, atomGroup: 7, atomRank: 1)
!340 = !DILocation(line: 27, column: 88, scope: !330)
!341 = !DILocation(line: 27, column: 86, scope: !330, atomGroup: 8, atomRank: 3)
!342 = !DILocation(line: 27, column: 82, scope: !330, atomGroup: 8, atomRank: 2)
!343 = !DILocation(line: 27, column: 69, scope: !330)
!344 = !DILocation(line: 27, column: 72, scope: !330)
!345 = !DILocation(line: 27, column: 67, scope: !330)
!346 = !DILocation(line: 27, column: 75, scope: !330)
!347 = !DILocation(line: 27, column: 80, scope: !330, atomGroup: 8, atomRank: 1)
!348 = !DILocation(line: 27, column: 112, scope: !330)
!349 = !DILocation(line: 27, column: 110, scope: !330, atomGroup: 9, atomRank: 3)
!350 = !DILocation(line: 27, column: 106, scope: !330, atomGroup: 9, atomRank: 2)
!351 = !DILocation(line: 27, column: 93, scope: !330)
!352 = !DILocation(line: 27, column: 96, scope: !330)
!353 = !DILocation(line: 27, column: 91, scope: !330)
!354 = !DILocation(line: 27, column: 99, scope: !330)
!355 = !DILocation(line: 27, column: 104, scope: !330, atomGroup: 9, atomRank: 1)
!356 = !DILocation(line: 27, column: 117, scope: !330)
!357 = !DILocation(line: 27, column: 120, scope: !330)
!358 = !DILocation(line: 27, column: 115, scope: !330)
!359 = !DILocation(line: 27, column: 123, scope: !330)
!360 = !DILocation(line: 27, column: 128, scope: !330, atomGroup: 10, atomRank: 1)
!361 = !DILocation(line: 27, column: 133, scope: !330, atomGroup: 12, atomRank: 1)
!362 = !DILocation(line: 27, column: 27, scope: !325)
!363 = !DILocation(line: 27, column: 27, scope: !325, atomGroup: 11, atomRank: 2)
!364 = !DILocation(line: 27, column: 27, scope: !325, atomGroup: 11, atomRank: 1)
!365 = distinct !{!365, !366, !367, !185}
!366 = !DILocation(line: 27, column: 3, scope: !308)
!367 = !DILocation(line: 27, column: 133, scope: !308)
!368 = !DILocation(line: 28, column: 35, scope: !301)
!369 = !DILocation(line: 28, column: 23, scope: !301, atomGroup: 13, atomRank: 2)
!370 = !DILocation(line: 28, column: 5, scope: !301)
!371 = !DILocation(line: 28, column: 9, scope: !301, atomGroup: 13, atomRank: 1)
!372 = !DILocation(line: 29, column: 3, scope: !301, atomGroup: 14, atomRank: 1)
