; @source: tests/e2e/src/structs/bitfields_unions.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !47 {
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
    #dbg_declare(ptr %2, !52, !DIExpression(), !64)
  call void @llvm.memset.p0.i64(ptr align 8 %2, i8 0, i64 16, i1 false), !dbg !65
    #dbg_declare(ptr %3, !66, !DIExpression(), !68)
  store i32 0, ptr %3, align 4, !dbg !68
  br label %12, !dbg !69

12:                                               ; preds = %159, %0
  %13 = load i32, ptr %3, align 4, !dbg !70
  %14 = icmp slt i32 %13, 20, !dbg !72
  br i1 %14, label %15, label %162, !dbg !73

15:                                               ; preds = %12
  %16 = load i64, ptr %2, align 8, !dbg !74
  %17 = and i64 %16, 1, !dbg !74
  %18 = trunc i64 %17 to i32, !dbg !74
  %19 = add nsw i32 %18, 1, !dbg !74
  %20 = zext i32 %19 to i64, !dbg !74
  %21 = load i64, ptr %2, align 8, !dbg !74
  %22 = and i64 %20, 1, !dbg !74
  %23 = and i64 %21, -2, !dbg !74
  %24 = or i64 %23, %22, !dbg !74
  store i64 %24, ptr %2, align 8, !dbg !74
  %25 = trunc i64 %22 to i32, !dbg !74
  %26 = load i64, ptr %2, align 8, !dbg !76
  %27 = shl i64 %26, 60, !dbg !76
  %28 = ashr i64 %27, 61, !dbg !76
  %29 = trunc i64 %28 to i32, !dbg !76
  %30 = sub nsw i32 %29, 3, !dbg !76
  %31 = zext i32 %30 to i64, !dbg !76
  %32 = load i64, ptr %2, align 8, !dbg !76
  %33 = and i64 %31, 7, !dbg !76
  %34 = shl i64 %33, 1, !dbg !76
  %35 = and i64 %32, -15, !dbg !76
  %36 = or i64 %35, %34, !dbg !76
  store i64 %36, ptr %2, align 8, !dbg !76
  %37 = shl i64 %33, 61, !dbg !76
  %38 = ashr i64 %37, 61, !dbg !76
  %39 = trunc i64 %38 to i32, !dbg !76
  %40 = load i64, ptr %2, align 8, !dbg !77
  %41 = lshr i64 %40, 4, !dbg !77
  %42 = and i64 %41, 127, !dbg !77
  %43 = trunc i64 %42 to i32, !dbg !77
  %44 = add nsw i32 %43, 11, !dbg !77
  %45 = zext i32 %44 to i64, !dbg !77
  %46 = load i64, ptr %2, align 8, !dbg !77
  %47 = and i64 %45, 127, !dbg !77
  %48 = shl i64 %47, 4, !dbg !77
  %49 = and i64 %46, -2033, !dbg !77
  %50 = or i64 %49, %48, !dbg !77
  store i64 %50, ptr %2, align 8, !dbg !77
  %51 = trunc i64 %47 to i32, !dbg !77
  %52 = load i64, ptr %2, align 8, !dbg !78
  %53 = shl i64 %52, 40, !dbg !78
  %54 = ashr i64 %53, 51, !dbg !78
  %55 = trunc i64 %54 to i32, !dbg !78
  %56 = mul nsw i32 %55, 3, !dbg !79
  %57 = add nsw i32 %56, 7, !dbg !80
  %58 = zext i32 %57 to i64, !dbg !81
  %59 = load i64, ptr %2, align 8, !dbg !81
  %60 = and i64 %58, 8191, !dbg !81
  %61 = shl i64 %60, 11, !dbg !81
  %62 = and i64 %59, -16775169, !dbg !81
  %63 = or i64 %62, %61, !dbg !81
  store i64 %63, ptr %2, align 8, !dbg !81
  %64 = shl i64 %60, 51, !dbg !81
  %65 = ashr i64 %64, 51, !dbg !81
  %66 = trunc i64 %65 to i32, !dbg !81
  %67 = load i64, ptr %2, align 8, !dbg !82
  %68 = lshr i64 %67, 24, !dbg !82
  %69 = and i64 %68, 137438953471, !dbg !82
  %70 = mul i64 %69, 5, !dbg !83
  %71 = add i64 %70, 12345, !dbg !84
  %72 = load i64, ptr %2, align 8, !dbg !85
  %73 = and i64 %71, 137438953471, !dbg !85
  %74 = shl i64 %73, 24, !dbg !85
  %75 = and i64 %72, -2305843009196916737, !dbg !85
  %76 = or i64 %75, %74, !dbg !85
  store i64 %76, ptr %2, align 8, !dbg !85
  %77 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !86
  %78 = load i64, ptr %77, align 8, !dbg !87
  %79 = shl i64 %78, 37, !dbg !87
  %80 = ashr i64 %79, 37, !dbg !87
  %81 = trunc i64 %80 to i32, !dbg !87
  %82 = sub nsw i32 %81, 777777, !dbg !87
  %83 = sext i32 %82 to i64, !dbg !87
  %84 = load i64, ptr %77, align 8, !dbg !87
  %85 = and i64 %83, 134217727, !dbg !87
  %86 = and i64 %84, -134217728, !dbg !87
  %87 = or i64 %86, %85, !dbg !87
  store i64 %87, ptr %77, align 8, !dbg !87
  %88 = shl i64 %85, 37, !dbg !87
  %89 = ashr i64 %88, 37, !dbg !87
  %90 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !88
  %91 = load i64, ptr %90, align 8, !dbg !89
  %92 = lshr i64 %91, 27, !dbg !89
  %93 = and i64 %92, 3, !dbg !89
  %94 = trunc i64 %93 to i8, !dbg !89
  %95 = zext i8 %94 to i32, !dbg !89
  %96 = add nsw i32 %95, 3, !dbg !89
  %97 = trunc i32 %96 to i8, !dbg !89
  %98 = zext i8 %97 to i64, !dbg !89
  %99 = load i64, ptr %90, align 8, !dbg !89
  %100 = and i64 %98, 3, !dbg !89
  %101 = shl i64 %100, 27, !dbg !89
  %102 = and i64 %99, -402653185, !dbg !89
  %103 = or i64 %102, %101, !dbg !89
  store i64 %103, ptr %90, align 8, !dbg !89
  %104 = trunc i64 %100 to i8, !dbg !89
  %105 = load i32, ptr %3, align 4, !dbg !90
  %106 = mul nsw i32 %105, 37, !dbg !91
  %107 = trunc i32 %106 to i16, !dbg !92
  %108 = zext i16 %107 to i32, !dbg !92
  %109 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !93
  %110 = load i64, ptr %109, align 8, !dbg !94
  %111 = lshr i64 %110, 32, !dbg !94
  %112 = and i64 %111, 511, !dbg !94
  %113 = trunc i64 %112 to i16, !dbg !94
  %114 = zext i16 %113 to i32, !dbg !94
  %115 = xor i32 %114, %108, !dbg !94
  %116 = trunc i32 %115 to i16, !dbg !94
  %117 = zext i16 %116 to i64, !dbg !94
  %118 = load i64, ptr %109, align 8, !dbg !94
  %119 = and i64 %117, 511, !dbg !94
  %120 = shl i64 %119, 32, !dbg !94
  %121 = and i64 %118, -2194728288257, !dbg !94
  %122 = or i64 %121, %120, !dbg !94
  store i64 %122, ptr %109, align 8, !dbg !94
  %123 = trunc i64 %119 to i16, !dbg !94
  %124 = load i64, ptr %2, align 8, !dbg !95
  %125 = and i64 %124, 1, !dbg !95
  %126 = trunc i64 %125 to i32, !dbg !95
  %127 = load i64, ptr %2, align 8, !dbg !96
  %128 = shl i64 %127, 60, !dbg !96
  %129 = ashr i64 %128, 61, !dbg !96
  %130 = trunc i64 %129 to i32, !dbg !96
  %131 = load i64, ptr %2, align 8, !dbg !97
  %132 = lshr i64 %131, 4, !dbg !97
  %133 = and i64 %132, 127, !dbg !97
  %134 = trunc i64 %133 to i32, !dbg !97
  %135 = load i64, ptr %2, align 8, !dbg !98
  %136 = shl i64 %135, 40, !dbg !98
  %137 = ashr i64 %136, 51, !dbg !98
  %138 = trunc i64 %137 to i32, !dbg !98
  %139 = load i64, ptr %2, align 8, !dbg !99
  %140 = lshr i64 %139, 24, !dbg !99
  %141 = and i64 %140, 137438953471, !dbg !99
  %142 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !100
  %143 = load i64, ptr %142, align 8, !dbg !100
  %144 = shl i64 %143, 37, !dbg !100
  %145 = ashr i64 %144, 37, !dbg !100
  %146 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !101
  %147 = load i64, ptr %146, align 8, !dbg !101
  %148 = lshr i64 %147, 27, !dbg !101
  %149 = and i64 %148, 3, !dbg !101
  %150 = trunc i64 %149 to i8, !dbg !101
  %151 = zext i8 %150 to i32, !dbg !102
  %152 = getelementptr inbounds nuw %struct.BF, ptr %2, i32 0, i32 1, !dbg !103
  %153 = load i64, ptr %152, align 8, !dbg !103
  %154 = lshr i64 %153, 32, !dbg !103
  %155 = and i64 %154, 511, !dbg !103
  %156 = trunc i64 %155 to i16, !dbg !103
  %157 = zext i16 %156 to i32, !dbg !104
  %158 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %126, i32 noundef %130, i32 noundef %134, i32 noundef %138, i64 noundef %141, i64 noundef %145, i32 noundef %151, i32 noundef %157), !dbg !105
  br label %159, !dbg !106

159:                                              ; preds = %15
  %160 = load i32, ptr %3, align 4, !dbg !107
  %161 = add nsw i32 %160, 1, !dbg !107
  store i32 %161, ptr %3, align 4, !dbg !107
  br label %12, !dbg !108, !llvm.loop !109

162:                                              ; preds = %12
  %163 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef 16), !dbg !112
    #dbg_declare(ptr %4, !113, !DIExpression(), !126)
  store i32 -559038737, ptr %4, align 4, !dbg !127
  %164 = load i32, ptr %4, align 4, !dbg !128
  %165 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 0, !dbg !129
  %166 = load i8, ptr %165, align 4, !dbg !129
  %167 = zext i8 %166 to i32, !dbg !129
  %168 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 3, !dbg !130
  %169 = load i8, ptr %168, align 1, !dbg !130
  %170 = zext i8 %169 to i32, !dbg !130
  %171 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 0, !dbg !131
  %172 = load i16, ptr %171, align 4, !dbg !131
  %173 = zext i16 %172 to i32, !dbg !131
  %174 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 1, !dbg !132
  %175 = load i16, ptr %174, align 2, !dbg !132
  %176 = zext i16 %175 to i32, !dbg !132
  %177 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %164, i32 noundef %167, i32 noundef %170, i32 noundef %173, i32 noundef %176), !dbg !133
  %178 = getelementptr inbounds [4 x i8], ptr %4, i64 0, i64 1, !dbg !134
  store i8 17, ptr %178, align 1, !dbg !135
  %179 = getelementptr inbounds [2 x i16], ptr %4, i64 0, i64 1, !dbg !136
  store i16 8755, ptr %179, align 2, !dbg !137
  %180 = load i32, ptr %4, align 4, !dbg !138
  %181 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %180), !dbg !139
    #dbg_declare(ptr %5, !140, !DIExpression(), !151)
  store i64 -9223372030412324862, ptr %5, align 8, !dbg !152
  %182 = getelementptr inbounds [2 x i32], ptr %5, i64 0, i64 0, !dbg !153
  %183 = load i32, ptr %182, align 8, !dbg !153
  %184 = getelementptr inbounds [2 x i32], ptr %5, i64 0, i64 1, !dbg !154
  %185 = load i32, ptr %184, align 4, !dbg !154
  %186 = getelementptr inbounds [8 x i8], ptr %5, i64 0, i64 0, !dbg !155
  %187 = load i8, ptr %186, align 8, !dbg !155
  %188 = sext i8 %187 to i32, !dbg !155
  %189 = getelementptr inbounds [8 x i8], ptr %5, i64 0, i64 7, !dbg !156
  %190 = load i8, ptr %189, align 1, !dbg !156
  %191 = sext i8 %190 to i32, !dbg !156
  %192 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i32 noundef %183, i32 noundef %185, i32 noundef %188, i32 noundef %191), !dbg !157
    #dbg_declare(ptr %6, !158, !DIExpression(), !174)
    #dbg_declare(ptr %7, !175, !DIExpression(), !177)
  store i32 0, ptr %7, align 4, !dbg !177
  br label %193, !dbg !178

193:                                              ; preds = %202, %162
  %194 = load i32, ptr %7, align 4, !dbg !179
  %195 = icmp slt i32 %194, 4, !dbg !181
  br i1 %195, label %196, label %205, !dbg !182

196:                                              ; preds = %193
  %197 = load i32, ptr %7, align 4, !dbg !183
  %198 = sext i32 %197 to i64, !dbg !184
  %199 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %198, !dbg !184
  %200 = load i32, ptr %7, align 4, !dbg !185
  %201 = add nsw i32 %200, 1, !dbg !186
  call void @make(ptr dead_on_unwind writable sret(%struct.Outer) align 8 %8, i32 noundef %201), !dbg !187
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %199, ptr align 8 %8, i64 40, i1 false), !dbg !187
  br label %202, !dbg !184

202:                                              ; preds = %196
  %203 = load i32, ptr %7, align 4, !dbg !188
  %204 = add nsw i32 %203, 1, !dbg !188
  store i32 %204, ptr %7, align 4, !dbg !188
  br label %193, !dbg !189, !llvm.loop !190

205:                                              ; preds = %193
    #dbg_declare(ptr %9, !192, !DIExpression(), !193)
  %206 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 1, !dbg !194
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %9, ptr align 8 %206, i64 40, i1 false), !dbg !194
  %207 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 1, !dbg !195
  %208 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 3, !dbg !196
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %207, ptr align 8 %208, i64 40, i1 false), !dbg !196
  %209 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 3, !dbg !197
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %209, ptr align 8 %9, i64 40, i1 false), !dbg !198
    #dbg_declare(ptr %10, !199, !DIExpression(), !201)
  store i32 0, ptr %10, align 4, !dbg !201
  br label %210, !dbg !202

210:                                              ; preds = %243, %205
  %211 = load i32, ptr %10, align 4, !dbg !203
  %212 = icmp slt i32 %211, 4, !dbg !205
  br i1 %212, label %213, label %246, !dbg !206

213:                                              ; preds = %210
    #dbg_declare(ptr %11, !207, !DIExpression(), !209)
  %214 = load i32, ptr %10, align 4, !dbg !210
  %215 = sext i32 %214 to i64, !dbg !211
  %216 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %215, !dbg !211
  %217 = getelementptr inbounds nuw %struct.Outer, ptr %216, i32 0, i32 1, !dbg !212
  %218 = load i32, ptr %10, align 4, !dbg !213
  %219 = srem i32 %218, 3, !dbg !214
  %220 = sext i32 %219 to i64, !dbg !211
  %221 = getelementptr inbounds [3 x %struct.Inner], ptr %217, i64 0, i64 %220, !dbg !211
  call void @llvm.memcpy.p0.p0.i64(ptr align 2 %11, ptr align 2 %221, i64 6, i1 false), !dbg !211
  %222 = load i32, ptr %10, align 4, !dbg !215
  %223 = sext i32 %222 to i64, !dbg !216
  %224 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %223, !dbg !216
  %225 = getelementptr inbounds nuw %struct.Outer, ptr %224, i32 0, i32 0, !dbg !217
  %226 = load i32, ptr %225, align 8, !dbg !217
  %227 = load i32, ptr %10, align 4, !dbg !218
  %228 = sext i32 %227 to i64, !dbg !219
  %229 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %228, !dbg !219
  %230 = getelementptr inbounds nuw %struct.Outer, ptr %229, i32 0, i32 2, !dbg !220
  %231 = load i64, ptr %230, align 8, !dbg !220
  %232 = load i32, ptr %10, align 4, !dbg !221
  %233 = sext i32 %232 to i64, !dbg !222
  %234 = getelementptr inbounds [4 x %struct.Outer], ptr %6, i64 0, i64 %233, !dbg !222
  %235 = getelementptr inbounds nuw %struct.Outer, ptr %234, i32 0, i32 3, !dbg !223
  %236 = load i32, ptr %235, align 8, !dbg !224
  %237 = getelementptr inbounds nuw %struct.Inner, ptr %11, i32 0, i32 0, !dbg !225
  %238 = load i16, ptr %237, align 2, !dbg !225
  %239 = sext i16 %238 to i32, !dbg !226
  %240 = getelementptr inbounds nuw %struct.Inner, ptr %11, i32 0, i32 1, !dbg !227
  %241 = getelementptr inbounds [3 x i8], ptr %240, i64 0, i64 0, !dbg !228
  %242 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %226, i64 noundef %231, i32 noundef %236, i32 noundef %239, ptr noundef %241), !dbg !229
  br label %243, !dbg !230

243:                                              ; preds = %213
  %244 = load i32, ptr %10, align 4, !dbg !231
  %245 = add nsw i32 %244, 1, !dbg !231
  store i32 %245, ptr %10, align 4, !dbg !231
  br label %210, !dbg !232, !llvm.loop !233

246:                                              ; preds = %210
  ret i32 0, !dbg !235
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: noinline nounwind uwtable
define internal void @make(ptr dead_on_unwind noalias writable sret(%struct.Outer) align 8 %0, i32 noundef %1) #0 !dbg !236 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %1, ptr %3, align 4
    #dbg_declare(ptr %3, !239, !DIExpression(), !240)
    #dbg_declare(ptr %0, !241, !DIExpression(), !242)
  call void @llvm.memset.p0.i64(ptr align 8 %0, i8 0, i64 40, i1 false), !dbg !243
  %5 = load i32, ptr %3, align 4, !dbg !244
  %6 = mul nsw i32 %5, 3, !dbg !245
  %7 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 0, !dbg !246
  store i32 %6, ptr %7, align 8, !dbg !247
  %8 = load i32, ptr %3, align 4, !dbg !248
  %9 = sext i32 %8 to i64, !dbg !249
  %10 = shl i64 %9, 33, !dbg !250
  %11 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 2, !dbg !251
  store i64 %10, ptr %11, align 8, !dbg !252
    #dbg_declare(ptr %4, !253, !DIExpression(), !255)
  store i32 0, ptr %4, align 4, !dbg !255
  br label %12, !dbg !256

12:                                               ; preds = %50, %2
  %13 = load i32, ptr %4, align 4, !dbg !257
  %14 = icmp slt i32 %13, 3, !dbg !259
  br i1 %14, label %15, label %53, !dbg !260

15:                                               ; preds = %12
  %16 = load i32, ptr %3, align 4, !dbg !261
  %17 = mul nsw i32 %16, 100, !dbg !263
  %18 = load i32, ptr %4, align 4, !dbg !264
  %19 = add nsw i32 %17, %18, !dbg !265
  %20 = trunc i32 %19 to i16, !dbg !266
  %21 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1, !dbg !267
  %22 = load i32, ptr %4, align 4, !dbg !268
  %23 = sext i32 %22 to i64, !dbg !269
  %24 = getelementptr inbounds [3 x %struct.Inner], ptr %21, i64 0, i64 %23, !dbg !269
  %25 = getelementptr inbounds nuw %struct.Inner, ptr %24, i32 0, i32 0, !dbg !270
  store i16 %20, ptr %25, align 2, !dbg !271
  %26 = load i32, ptr %4, align 4, !dbg !272
  %27 = add nsw i32 97, %26, !dbg !273
  %28 = trunc i32 %27 to i8, !dbg !274
  %29 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1, !dbg !275
  %30 = load i32, ptr %4, align 4, !dbg !276
  %31 = sext i32 %30 to i64, !dbg !277
  %32 = getelementptr inbounds [3 x %struct.Inner], ptr %29, i64 0, i64 %31, !dbg !277
  %33 = getelementptr inbounds nuw %struct.Inner, ptr %32, i32 0, i32 1, !dbg !278
  %34 = getelementptr inbounds [3 x i8], ptr %33, i64 0, i64 0, !dbg !277
  store i8 %28, ptr %34, align 2, !dbg !279
  %35 = load i32, ptr %3, align 4, !dbg !280
  %36 = add nsw i32 65, %35, !dbg !281
  %37 = trunc i32 %36 to i8, !dbg !282
  %38 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1, !dbg !283
  %39 = load i32, ptr %4, align 4, !dbg !284
  %40 = sext i32 %39 to i64, !dbg !285
  %41 = getelementptr inbounds [3 x %struct.Inner], ptr %38, i64 0, i64 %40, !dbg !285
  %42 = getelementptr inbounds nuw %struct.Inner, ptr %41, i32 0, i32 1, !dbg !286
  %43 = getelementptr inbounds [3 x i8], ptr %42, i64 0, i64 1, !dbg !285
  store i8 %37, ptr %43, align 1, !dbg !287
  %44 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 1, !dbg !288
  %45 = load i32, ptr %4, align 4, !dbg !289
  %46 = sext i32 %45 to i64, !dbg !290
  %47 = getelementptr inbounds [3 x %struct.Inner], ptr %44, i64 0, i64 %46, !dbg !290
  %48 = getelementptr inbounds nuw %struct.Inner, ptr %47, i32 0, i32 1, !dbg !291
  %49 = getelementptr inbounds [3 x i8], ptr %48, i64 0, i64 2, !dbg !290
  store i8 0, ptr %49, align 2, !dbg !292
  br label %50, !dbg !293

50:                                               ; preds = %15
  %51 = load i32, ptr %4, align 4, !dbg !294
  %52 = add nsw i32 %51, 1, !dbg !294
  store i32 %52, ptr %4, align 4, !dbg !294
  br label %12, !dbg !295, !llvm.loop !296

53:                                               ; preds = %12
  %54 = load i32, ptr %3, align 4, !dbg !298
  %55 = mul i32 16909060, %54, !dbg !299
  %56 = getelementptr inbounds nuw %struct.Outer, ptr %0, i32 0, i32 3, !dbg !300
  store i32 %55, ptr %56, align 8, !dbg !301
  ret void, !dbg !302
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }

!llvm.dbg.cu = !{!32}
!llvm.module.flags = !{!40, !41, !42, !43, !44, !45}
!llvm.ident = !{!46}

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
!32 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !33, globals: !39, splitDebugInlining: false, nameTableKind: None)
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
!45 = !{i32 7, !"frame-pointer", i32 2}
!46 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!47 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 32, type: !48, scopeLine: 32, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !32, retainedNodes: !51)
!48 = !DISubroutineType(types: !49)
!49 = !{!50}
!50 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!51 = !{}
!52 = !DILocalVariable(name: "bf", scope: !47, file: !2, line: 33, type: !53)
!53 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "BF", file: !2, line: 6, size: 128, elements: !54)
!54 = !{!55, !56, !57, !58, !59, !60, !61, !63}
!55 = !DIDerivedType(tag: DW_TAG_member, name: "a", scope: !53, file: !2, line: 7, baseType: !37, size: 1, flags: DIFlagBitField, extraData: i64 0)
!56 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !53, file: !2, line: 8, baseType: !50, size: 3, offset: 1, flags: DIFlagBitField, extraData: i64 0)
!57 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !53, file: !2, line: 9, baseType: !37, size: 7, offset: 4, flags: DIFlagBitField, extraData: i64 0)
!58 = !DIDerivedType(tag: DW_TAG_member, name: "d", scope: !53, file: !2, line: 10, baseType: !50, size: 13, offset: 11, flags: DIFlagBitField, extraData: i64 0)
!59 = !DIDerivedType(tag: DW_TAG_member, name: "e", scope: !53, file: !2, line: 11, baseType: !35, size: 37, offset: 24, flags: DIFlagBitField, extraData: i64 0)
!60 = !DIDerivedType(tag: DW_TAG_member, name: "f", scope: !53, file: !2, line: 12, baseType: !36, size: 27, offset: 64, flags: DIFlagBitField, extraData: i64 64)
!61 = !DIDerivedType(tag: DW_TAG_member, name: "g", scope: !53, file: !2, line: 13, baseType: !62, size: 2, offset: 91, flags: DIFlagBitField, extraData: i64 64)
!62 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!63 = !DIDerivedType(tag: DW_TAG_member, name: "h", scope: !53, file: !2, line: 14, baseType: !34, size: 9, offset: 96, flags: DIFlagBitField, extraData: i64 64)
!64 = !DILocation(line: 33, column: 13, scope: !47)
!65 = !DILocation(line: 34, column: 3, scope: !47)
!66 = !DILocalVariable(name: "i", scope: !67, file: !2, line: 35, type: !50)
!67 = distinct !DILexicalBlock(scope: !47, file: !2, line: 35, column: 3)
!68 = !DILocation(line: 35, column: 12, scope: !67)
!69 = !DILocation(line: 35, column: 8, scope: !67)
!70 = !DILocation(line: 35, column: 19, scope: !71)
!71 = distinct !DILexicalBlock(scope: !67, file: !2, line: 35, column: 3)
!72 = !DILocation(line: 35, column: 21, scope: !71)
!73 = !DILocation(line: 35, column: 3, scope: !67)
!74 = !DILocation(line: 36, column: 10, scope: !75)
!75 = distinct !DILexicalBlock(scope: !71, file: !2, line: 35, column: 32)
!76 = !DILocation(line: 36, column: 21, scope: !75)
!77 = !DILocation(line: 36, column: 32, scope: !75)
!78 = !DILocation(line: 36, column: 49, scope: !75)
!79 = !DILocation(line: 36, column: 51, scope: !75)
!80 = !DILocation(line: 36, column: 55, scope: !75)
!81 = !DILocation(line: 36, column: 44, scope: !75)
!82 = !DILocation(line: 36, column: 70, scope: !75)
!83 = !DILocation(line: 36, column: 72, scope: !75)
!84 = !DILocation(line: 36, column: 76, scope: !75)
!85 = !DILocation(line: 36, column: 65, scope: !75)
!86 = !DILocation(line: 36, column: 88, scope: !75)
!87 = !DILocation(line: 36, column: 90, scope: !75)
!88 = !DILocation(line: 36, column: 104, scope: !75)
!89 = !DILocation(line: 36, column: 106, scope: !75)
!90 = !DILocation(line: 36, column: 137, scope: !75)
!91 = !DILocation(line: 36, column: 139, scope: !75)
!92 = !DILocation(line: 36, column: 120, scope: !75)
!93 = !DILocation(line: 36, column: 115, scope: !75)
!94 = !DILocation(line: 36, column: 117, scope: !75)
!95 = !DILocation(line: 37, column: 48, scope: !75)
!96 = !DILocation(line: 37, column: 54, scope: !75)
!97 = !DILocation(line: 37, column: 60, scope: !75)
!98 = !DILocation(line: 37, column: 66, scope: !75)
!99 = !DILocation(line: 37, column: 92, scope: !75)
!100 = !DILocation(line: 37, column: 109, scope: !75)
!101 = !DILocation(line: 37, column: 115, scope: !75)
!102 = !DILocation(line: 37, column: 112, scope: !75)
!103 = !DILocation(line: 37, column: 121, scope: !75)
!104 = !DILocation(line: 37, column: 118, scope: !75)
!105 = !DILocation(line: 37, column: 5, scope: !75)
!106 = !DILocation(line: 38, column: 3, scope: !75)
!107 = !DILocation(line: 35, column: 28, scope: !71)
!108 = !DILocation(line: 35, column: 3, scope: !71)
!109 = distinct !{!109, !73, !110, !111}
!110 = !DILocation(line: 38, column: 3, scope: !67)
!111 = !{!"llvm.loop.mustprogress"}
!112 = !DILocation(line: 39, column: 3, scope: !47)
!113 = !DILocalVariable(name: "u", scope: !47, file: !2, line: 41, type: !114)
!114 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "U", file: !2, line: 17, size: 32, elements: !115)
!115 = !{!116, !117, !118, !122}
!116 = !DIDerivedType(tag: DW_TAG_member, name: "u", scope: !114, file: !2, line: 17, baseType: !37, size: 32)
!117 = !DIDerivedType(tag: DW_TAG_member, name: "i", scope: !114, file: !2, line: 17, baseType: !50, size: 32)
!118 = !DIDerivedType(tag: DW_TAG_member, name: "b", scope: !114, file: !2, line: 17, baseType: !119, size: 32)
!119 = !DICompositeType(tag: DW_TAG_array_type, baseType: !62, size: 32, elements: !120)
!120 = !{!121}
!121 = !DISubrange(count: 4)
!122 = !DIDerivedType(tag: DW_TAG_member, name: "h", scope: !114, file: !2, line: 17, baseType: !123, size: 32)
!123 = !DICompositeType(tag: DW_TAG_array_type, baseType: !34, size: 32, elements: !124)
!124 = !{!125}
!125 = !DISubrange(count: 2)
!126 = !DILocation(line: 41, column: 11, scope: !47)
!127 = !DILocation(line: 41, column: 18, scope: !47)
!128 = !DILocation(line: 42, column: 40, scope: !47)
!129 = !DILocation(line: 42, column: 43, scope: !47)
!130 = !DILocation(line: 42, column: 51, scope: !47)
!131 = !DILocation(line: 42, column: 59, scope: !47)
!132 = !DILocation(line: 42, column: 67, scope: !47)
!133 = !DILocation(line: 42, column: 3, scope: !47)
!134 = !DILocation(line: 43, column: 3, scope: !47)
!135 = !DILocation(line: 43, column: 10, scope: !47)
!136 = !DILocation(line: 43, column: 18, scope: !47)
!137 = !DILocation(line: 43, column: 25, scope: !47)
!138 = !DILocation(line: 44, column: 22, scope: !47)
!139 = !DILocation(line: 44, column: 3, scope: !47)
!140 = !DILocalVariable(name: "l", scope: !47, file: !2, line: 45, type: !141)
!141 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "L", file: !2, line: 18, size: 64, elements: !142)
!142 = !{!143, !144, !146}
!143 = !DIDerivedType(tag: DW_TAG_member, name: "q", scope: !141, file: !2, line: 18, baseType: !35, size: 64)
!144 = !DIDerivedType(tag: DW_TAG_member, name: "u", scope: !141, file: !2, line: 18, baseType: !145, size: 64)
!145 = !DICompositeType(tag: DW_TAG_array_type, baseType: !37, size: 64, elements: !124)
!146 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !141, file: !2, line: 18, baseType: !147, size: 64)
!147 = !DICompositeType(tag: DW_TAG_array_type, baseType: !148, size: 64, elements: !149)
!148 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!149 = !{!150}
!150 = !DISubrange(count: 8)
!151 = !DILocation(line: 45, column: 11, scope: !47)
!152 = !DILocation(line: 45, column: 18, scope: !47)
!153 = !DILocation(line: 46, column: 27, scope: !47)
!154 = !DILocation(line: 46, column: 35, scope: !47)
!155 = !DILocation(line: 46, column: 43, scope: !47)
!156 = !DILocation(line: 46, column: 51, scope: !47)
!157 = !DILocation(line: 46, column: 3, scope: !47)
!158 = !DILocalVariable(name: "arr", scope: !47, file: !2, line: 48, type: !159)
!159 = !DICompositeType(tag: DW_TAG_array_type, baseType: !160, size: 1280, elements: !120)
!160 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "Outer", file: !2, line: 21, size: 320, elements: !161)
!161 = !{!162, !163, !172, !173}
!162 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !160, file: !2, line: 21, baseType: !50, size: 32)
!163 = !DIDerivedType(tag: DW_TAG_member, name: "in", scope: !160, file: !2, line: 21, baseType: !164, size: 144, offset: 32)
!164 = !DICompositeType(tag: DW_TAG_array_type, baseType: !165, size: 144, elements: !170)
!165 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "Inner", file: !2, line: 20, size: 48, elements: !166)
!166 = !{!167, !168}
!167 = !DIDerivedType(tag: DW_TAG_member, name: "s", scope: !165, file: !2, line: 20, baseType: !38, size: 16)
!168 = !DIDerivedType(tag: DW_TAG_member, name: "t", scope: !165, file: !2, line: 20, baseType: !169, size: 24, offset: 16)
!169 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 24, elements: !170)
!170 = !{!171}
!171 = !DISubrange(count: 3)
!172 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !160, file: !2, line: 21, baseType: !36, size: 64, offset: 192)
!173 = !DIDerivedType(tag: DW_TAG_member, name: "u", scope: !160, file: !2, line: 21, baseType: !114, size: 32, offset: 256)
!174 = !DILocation(line: 48, column: 16, scope: !47)
!175 = !DILocalVariable(name: "k", scope: !176, file: !2, line: 49, type: !50)
!176 = distinct !DILexicalBlock(scope: !47, file: !2, line: 49, column: 3)
!177 = !DILocation(line: 49, column: 12, scope: !176)
!178 = !DILocation(line: 49, column: 8, scope: !176)
!179 = !DILocation(line: 49, column: 19, scope: !180)
!180 = distinct !DILexicalBlock(scope: !176, file: !2, line: 49, column: 3)
!181 = !DILocation(line: 49, column: 21, scope: !180)
!182 = !DILocation(line: 49, column: 3, scope: !176)
!183 = !DILocation(line: 49, column: 35, scope: !180)
!184 = !DILocation(line: 49, column: 31, scope: !180)
!185 = !DILocation(line: 49, column: 45, scope: !180)
!186 = !DILocation(line: 49, column: 47, scope: !180)
!187 = !DILocation(line: 49, column: 40, scope: !180)
!188 = !DILocation(line: 49, column: 27, scope: !180)
!189 = !DILocation(line: 49, column: 3, scope: !180)
!190 = distinct !{!190, !182, !191, !111}
!191 = !DILocation(line: 49, column: 50, scope: !176)
!192 = !DILocalVariable(name: "t", scope: !47, file: !2, line: 50, type: !160)
!193 = !DILocation(line: 50, column: 16, scope: !47)
!194 = !DILocation(line: 50, column: 20, scope: !47)
!195 = !DILocation(line: 50, column: 28, scope: !47)
!196 = !DILocation(line: 50, column: 37, scope: !47)
!197 = !DILocation(line: 50, column: 45, scope: !47)
!198 = !DILocation(line: 50, column: 54, scope: !47)
!199 = !DILocalVariable(name: "k", scope: !200, file: !2, line: 51, type: !50)
!200 = distinct !DILexicalBlock(scope: !47, file: !2, line: 51, column: 3)
!201 = !DILocation(line: 51, column: 12, scope: !200)
!202 = !DILocation(line: 51, column: 8, scope: !200)
!203 = !DILocation(line: 51, column: 19, scope: !204)
!204 = distinct !DILexicalBlock(scope: !200, file: !2, line: 51, column: 3)
!205 = !DILocation(line: 51, column: 21, scope: !204)
!206 = !DILocation(line: 51, column: 3, scope: !200)
!207 = !DILocalVariable(name: "in", scope: !208, file: !2, line: 52, type: !165)
!208 = distinct !DILexicalBlock(scope: !204, file: !2, line: 51, column: 31)
!209 = !DILocation(line: 52, column: 18, scope: !208)
!210 = !DILocation(line: 52, column: 27, scope: !208)
!211 = !DILocation(line: 52, column: 23, scope: !208)
!212 = !DILocation(line: 52, column: 30, scope: !208)
!213 = !DILocation(line: 52, column: 33, scope: !208)
!214 = !DILocation(line: 52, column: 35, scope: !208)
!215 = !DILocation(line: 53, column: 40, scope: !208)
!216 = !DILocation(line: 53, column: 36, scope: !208)
!217 = !DILocation(line: 53, column: 43, scope: !208)
!218 = !DILocation(line: 53, column: 50, scope: !208)
!219 = !DILocation(line: 53, column: 46, scope: !208)
!220 = !DILocation(line: 53, column: 53, scope: !208)
!221 = !DILocation(line: 53, column: 60, scope: !208)
!222 = !DILocation(line: 53, column: 56, scope: !208)
!223 = !DILocation(line: 53, column: 63, scope: !208)
!224 = !DILocation(line: 53, column: 65, scope: !208)
!225 = !DILocation(line: 53, column: 71, scope: !208)
!226 = !DILocation(line: 53, column: 68, scope: !208)
!227 = !DILocation(line: 53, column: 77, scope: !208)
!228 = !DILocation(line: 53, column: 74, scope: !208)
!229 = !DILocation(line: 53, column: 5, scope: !208)
!230 = !DILocation(line: 54, column: 3, scope: !208)
!231 = !DILocation(line: 51, column: 27, scope: !204)
!232 = !DILocation(line: 51, column: 3, scope: !204)
!233 = distinct !{!233, !206, !234, !111}
!234 = !DILocation(line: 54, column: 3, scope: !200)
!235 = !DILocation(line: 55, column: 3, scope: !47)
!236 = distinct !DISubprogram(name: "make", scope: !2, file: !2, line: 23, type: !237, scopeLine: 23, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !32, retainedNodes: !51)
!237 = !DISubroutineType(types: !238)
!238 = !{!160, !50}
!239 = !DILocalVariable(name: "k", arg: 1, scope: !236, file: !2, line: 23, type: !50)
!240 = !DILocation(line: 23, column: 30, scope: !236)
!241 = !DILocalVariable(name: "o", scope: !236, file: !2, line: 24, type: !160)
!242 = !DILocation(line: 24, column: 16, scope: !236)
!243 = !DILocation(line: 25, column: 3, scope: !236)
!244 = !DILocation(line: 26, column: 9, scope: !236)
!245 = !DILocation(line: 26, column: 11, scope: !236)
!246 = !DILocation(line: 26, column: 5, scope: !236)
!247 = !DILocation(line: 26, column: 7, scope: !236)
!248 = !DILocation(line: 26, column: 33, scope: !236)
!249 = !DILocation(line: 26, column: 22, scope: !236)
!250 = !DILocation(line: 26, column: 35, scope: !236)
!251 = !DILocation(line: 26, column: 18, scope: !236)
!252 = !DILocation(line: 26, column: 20, scope: !236)
!253 = !DILocalVariable(name: "i", scope: !254, file: !2, line: 27, type: !50)
!254 = distinct !DILexicalBlock(scope: !236, file: !2, line: 27, column: 3)
!255 = !DILocation(line: 27, column: 12, scope: !254)
!256 = !DILocation(line: 27, column: 8, scope: !254)
!257 = !DILocation(line: 27, column: 19, scope: !258)
!258 = distinct !DILexicalBlock(scope: !254, file: !2, line: 27, column: 3)
!259 = !DILocation(line: 27, column: 21, scope: !258)
!260 = !DILocation(line: 27, column: 3, scope: !254)
!261 = !DILocation(line: 27, column: 53, scope: !262)
!262 = distinct !DILexicalBlock(scope: !258, file: !2, line: 27, column: 31)
!263 = !DILocation(line: 27, column: 55, scope: !262)
!264 = !DILocation(line: 27, column: 63, scope: !262)
!265 = !DILocation(line: 27, column: 61, scope: !262)
!266 = !DILocation(line: 27, column: 45, scope: !262)
!267 = !DILocation(line: 27, column: 35, scope: !262)
!268 = !DILocation(line: 27, column: 38, scope: !262)
!269 = !DILocation(line: 27, column: 33, scope: !262)
!270 = !DILocation(line: 27, column: 41, scope: !262)
!271 = !DILocation(line: 27, column: 43, scope: !262)
!272 = !DILocation(line: 27, column: 88, scope: !262)
!273 = !DILocation(line: 27, column: 86, scope: !262)
!274 = !DILocation(line: 27, column: 82, scope: !262)
!275 = !DILocation(line: 27, column: 69, scope: !262)
!276 = !DILocation(line: 27, column: 72, scope: !262)
!277 = !DILocation(line: 27, column: 67, scope: !262)
!278 = !DILocation(line: 27, column: 75, scope: !262)
!279 = !DILocation(line: 27, column: 80, scope: !262)
!280 = !DILocation(line: 27, column: 112, scope: !262)
!281 = !DILocation(line: 27, column: 110, scope: !262)
!282 = !DILocation(line: 27, column: 106, scope: !262)
!283 = !DILocation(line: 27, column: 93, scope: !262)
!284 = !DILocation(line: 27, column: 96, scope: !262)
!285 = !DILocation(line: 27, column: 91, scope: !262)
!286 = !DILocation(line: 27, column: 99, scope: !262)
!287 = !DILocation(line: 27, column: 104, scope: !262)
!288 = !DILocation(line: 27, column: 117, scope: !262)
!289 = !DILocation(line: 27, column: 120, scope: !262)
!290 = !DILocation(line: 27, column: 115, scope: !262)
!291 = !DILocation(line: 27, column: 123, scope: !262)
!292 = !DILocation(line: 27, column: 128, scope: !262)
!293 = !DILocation(line: 27, column: 133, scope: !262)
!294 = !DILocation(line: 27, column: 27, scope: !258)
!295 = !DILocation(line: 27, column: 3, scope: !258)
!296 = distinct !{!296, !260, !297, !111}
!297 = !DILocation(line: 27, column: 133, scope: !254)
!298 = !DILocation(line: 28, column: 35, scope: !236)
!299 = !DILocation(line: 28, column: 23, scope: !236)
!300 = !DILocation(line: 28, column: 5, scope: !236)
!301 = !DILocation(line: 28, column: 9, scope: !236)
!302 = !DILocation(line: 29, column: 3, scope: !236)
