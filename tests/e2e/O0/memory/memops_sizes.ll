; @source: tests/e2e/src/memory/memops_sizes.c
; @llc: -O0
; @generated: clang -O0 -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/memops_sizes.c'
source_filename = "tests/e2e/src/memory/memops_sizes.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S3 = type { [3 x i8] }
%struct.S7 = type { [7 x i8] }
%struct.S12 = type { i32, i32, i32 }
%struct.S20 = type { [5 x i32] }
%struct.S40 = type { [5 x i64] }
%struct.S72 = type { [9 x i64] }
%struct.S100 = type { [100 x i8] }
%struct.S200 = type { [25 x i64] }
%struct.S17 = type { [17 x i8] }

@.str = private unnamed_addr constant [10 x i8] c"%s %u %u\0A\00", align 1
@.str.1 = private unnamed_addr constant [10 x i8] c"struct S3\00", align 1
@.str.2 = private unnamed_addr constant [10 x i8] c"struct S7\00", align 1
@.str.3 = private unnamed_addr constant [11 x i8] c"struct S12\00", align 1
@.str.4 = private unnamed_addr constant [11 x i8] c"struct S20\00", align 1
@.str.5 = private unnamed_addr constant [11 x i8] c"struct S40\00", align 1
@.str.6 = private unnamed_addr constant [11 x i8] c"struct S72\00", align 1
@.str.7 = private unnamed_addr constant [12 x i8] c"struct S100\00", align 1
@.str.8 = private unnamed_addr constant [12 x i8] c"struct S200\00", align 1
@.str.9 = private unnamed_addr constant [11 x i8] c"struct S17\00", align 1
@.str.10 = private unnamed_addr constant [8 x i8] c"mm1 %u\0A\00", align 1
@.str.11 = private unnamed_addr constant [8 x i8] c"mm2 %u\0A\00", align 1
@.str.12 = private unnamed_addr constant [8 x i8] c"mm3 %u\0A\00", align 1
@.str.13 = private unnamed_addr constant [8 x i8] c"mm4 %u\0A\00", align 1
@.str.14 = private unnamed_addr constant [8 x i8] c"ms0 %u\0A\00", align 1
@.str.15 = private unnamed_addr constant [8 x i8] c"ms1 %u\0A\00", align 1
@.str.16 = private unnamed_addr constant [8 x i8] c"ms2 %u\0A\00", align 1
@.str.17 = private unnamed_addr constant [8 x i8] c"ms3 %u\0A\00", align 1
@.str.18 = private unnamed_addr constant [8 x i8] c"ms4 %u\0A\00", align 1
@.str.19 = private unnamed_addr constant [8 x i8] c"ms5 %u\0A\00", align 1
@.str.20 = private unnamed_addr constant [8 x i8] c"mc1 %u\0A\00", align 1
@.str.21 = private unnamed_addr constant [8 x i8] c"mc2 %u\0A\00", align 1
@main.msg = internal constant [44 x i8] c"The quick brown fox jumps over the lazy dog\00", align 16
@.str.22 = private unnamed_addr constant [4 x i8] c"%s\0A\00", align 1
@.str.23 = private unnamed_addr constant [12 x i8] c"hello world\00", align 1
@.str.24 = private unnamed_addr constant [7 x i8] c"%.11s\0A\00", align 1
@main.zeros = internal constant [10 x i32] zeroinitializer, align 16
@.str.25 = private unnamed_addr constant [6 x i8] c"z %u\0A\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca %struct.S3, align 1
  %7 = alloca %struct.S3, align 1
  %8 = alloca i32, align 4
  %9 = alloca %struct.S7, align 1
  %10 = alloca %struct.S7, align 1
  %11 = alloca i32, align 4
  %12 = alloca %struct.S12, align 4
  %13 = alloca %struct.S12, align 4
  %14 = alloca i32, align 4
  %15 = alloca %struct.S20, align 4
  %16 = alloca %struct.S20, align 4
  %17 = alloca i32, align 4
  %18 = alloca %struct.S40, align 8
  %19 = alloca %struct.S40, align 8
  %20 = alloca i32, align 4
  %21 = alloca %struct.S72, align 8
  %22 = alloca %struct.S72, align 8
  %23 = alloca i32, align 4
  %24 = alloca %struct.S100, align 1
  %25 = alloca %struct.S100, align 1
  %26 = alloca i32, align 4
  %27 = alloca %struct.S200, align 8
  %28 = alloca %struct.S200, align 8
  %29 = alloca i32, align 4
  %30 = alloca %struct.S17, align 1
  %31 = alloca %struct.S17, align 1
  %32 = alloca i32, align 4
  %33 = alloca [256 x i8], align 16
  %34 = alloca i32, align 4
  %35 = alloca [32 x i64], align 16
  %36 = alloca i32, align 4
  %37 = alloca [44 x i8], align 16
  %38 = alloca [11 x i8], align 1
  %39 = alloca [10 x i32], align 16
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
  store ptr %1, ptr %5, align 8
  %40 = load ptr, ptr %5, align 8
  br label %41

41:                                               ; preds = %2
  call void @llvm.memset.p0.i64(ptr align 1 %6, i8 0, i64 3, i1 false)
  store i32 0, ptr %8, align 4
  br label %42

42:                                               ; preds = %54, %41
  %43 = load i32, ptr %8, align 4
  %44 = zext i32 %43 to i64
  %45 = icmp ult i64 %44, 3
  br i1 %45, label %46, label %57

46:                                               ; preds = %42
  %47 = load i32, ptr %8, align 4
  %48 = mul i32 %47, 7
  %49 = add i32 %48, 3
  %50 = trunc i32 %49 to i8
  %51 = load i32, ptr %8, align 4
  %52 = zext i32 %51 to i64
  %53 = getelementptr inbounds nuw i8, ptr %6, i64 %52
  store i8 %50, ptr %53, align 1
  br label %54

54:                                               ; preds = %46
  %55 = load i32, ptr %8, align 4
  %56 = add i32 %55, 1
  store i32 %56, ptr %8, align 4
  br label %42, !llvm.loop !5

57:                                               ; preds = %42
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %7, ptr align 1 %6, i64 3, i1 false)
  %58 = call i32 @sum(ptr noundef %7, i32 noundef 3)
  %59 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.1, i32 noundef 3, i32 noundef %58)
  br label %60

60:                                               ; preds = %57
  br label %61

61:                                               ; preds = %60
  call void @llvm.memset.p0.i64(ptr align 1 %9, i8 0, i64 7, i1 false)
  store i32 0, ptr %11, align 4
  br label %62

62:                                               ; preds = %74, %61
  %63 = load i32, ptr %11, align 4
  %64 = zext i32 %63 to i64
  %65 = icmp ult i64 %64, 7
  br i1 %65, label %66, label %77

66:                                               ; preds = %62
  %67 = load i32, ptr %11, align 4
  %68 = mul i32 %67, 7
  %69 = add i32 %68, 3
  %70 = trunc i32 %69 to i8
  %71 = load i32, ptr %11, align 4
  %72 = zext i32 %71 to i64
  %73 = getelementptr inbounds nuw i8, ptr %9, i64 %72
  store i8 %70, ptr %73, align 1
  br label %74

74:                                               ; preds = %66
  %75 = load i32, ptr %11, align 4
  %76 = add i32 %75, 1
  store i32 %76, ptr %11, align 4
  br label %62, !llvm.loop !7

77:                                               ; preds = %62
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %10, ptr align 1 %9, i64 7, i1 false)
  %78 = call i32 @sum(ptr noundef %10, i32 noundef 7)
  %79 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.2, i32 noundef 7, i32 noundef %78)
  br label %80

80:                                               ; preds = %77
  br label %81

81:                                               ; preds = %80
  call void @llvm.memset.p0.i64(ptr align 4 %12, i8 0, i64 12, i1 false)
  store i32 0, ptr %14, align 4
  br label %82

82:                                               ; preds = %94, %81
  %83 = load i32, ptr %14, align 4
  %84 = zext i32 %83 to i64
  %85 = icmp ult i64 %84, 12
  br i1 %85, label %86, label %97

86:                                               ; preds = %82
  %87 = load i32, ptr %14, align 4
  %88 = mul i32 %87, 7
  %89 = add i32 %88, 3
  %90 = trunc i32 %89 to i8
  %91 = load i32, ptr %14, align 4
  %92 = zext i32 %91 to i64
  %93 = getelementptr inbounds nuw i8, ptr %12, i64 %92
  store i8 %90, ptr %93, align 1
  br label %94

94:                                               ; preds = %86
  %95 = load i32, ptr %14, align 4
  %96 = add i32 %95, 1
  store i32 %96, ptr %14, align 4
  br label %82, !llvm.loop !8

97:                                               ; preds = %82
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %13, ptr align 4 %12, i64 12, i1 false)
  %98 = call i32 @sum(ptr noundef %13, i32 noundef 12)
  %99 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.3, i32 noundef 12, i32 noundef %98)
  br label %100

100:                                              ; preds = %97
  br label %101

101:                                              ; preds = %100
  call void @llvm.memset.p0.i64(ptr align 4 %15, i8 0, i64 20, i1 false)
  store i32 0, ptr %17, align 4
  br label %102

102:                                              ; preds = %114, %101
  %103 = load i32, ptr %17, align 4
  %104 = zext i32 %103 to i64
  %105 = icmp ult i64 %104, 20
  br i1 %105, label %106, label %117

106:                                              ; preds = %102
  %107 = load i32, ptr %17, align 4
  %108 = mul i32 %107, 7
  %109 = add i32 %108, 3
  %110 = trunc i32 %109 to i8
  %111 = load i32, ptr %17, align 4
  %112 = zext i32 %111 to i64
  %113 = getelementptr inbounds nuw i8, ptr %15, i64 %112
  store i8 %110, ptr %113, align 1
  br label %114

114:                                              ; preds = %106
  %115 = load i32, ptr %17, align 4
  %116 = add i32 %115, 1
  store i32 %116, ptr %17, align 4
  br label %102, !llvm.loop !9

117:                                              ; preds = %102
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %16, ptr align 4 %15, i64 20, i1 false)
  %118 = call i32 @sum(ptr noundef %16, i32 noundef 20)
  %119 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.4, i32 noundef 20, i32 noundef %118)
  br label %120

120:                                              ; preds = %117
  br label %121

121:                                              ; preds = %120
  call void @llvm.memset.p0.i64(ptr align 8 %18, i8 0, i64 40, i1 false)
  store i32 0, ptr %20, align 4
  br label %122

122:                                              ; preds = %134, %121
  %123 = load i32, ptr %20, align 4
  %124 = zext i32 %123 to i64
  %125 = icmp ult i64 %124, 40
  br i1 %125, label %126, label %137

126:                                              ; preds = %122
  %127 = load i32, ptr %20, align 4
  %128 = mul i32 %127, 7
  %129 = add i32 %128, 3
  %130 = trunc i32 %129 to i8
  %131 = load i32, ptr %20, align 4
  %132 = zext i32 %131 to i64
  %133 = getelementptr inbounds nuw i8, ptr %18, i64 %132
  store i8 %130, ptr %133, align 1
  br label %134

134:                                              ; preds = %126
  %135 = load i32, ptr %20, align 4
  %136 = add i32 %135, 1
  store i32 %136, ptr %20, align 4
  br label %122, !llvm.loop !10

137:                                              ; preds = %122
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %19, ptr align 8 %18, i64 40, i1 false)
  %138 = call i32 @sum(ptr noundef %19, i32 noundef 40)
  %139 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.5, i32 noundef 40, i32 noundef %138)
  br label %140

140:                                              ; preds = %137
  br label %141

141:                                              ; preds = %140
  call void @llvm.memset.p0.i64(ptr align 8 %21, i8 0, i64 72, i1 false)
  store i32 0, ptr %23, align 4
  br label %142

142:                                              ; preds = %154, %141
  %143 = load i32, ptr %23, align 4
  %144 = zext i32 %143 to i64
  %145 = icmp ult i64 %144, 72
  br i1 %145, label %146, label %157

146:                                              ; preds = %142
  %147 = load i32, ptr %23, align 4
  %148 = mul i32 %147, 7
  %149 = add i32 %148, 3
  %150 = trunc i32 %149 to i8
  %151 = load i32, ptr %23, align 4
  %152 = zext i32 %151 to i64
  %153 = getelementptr inbounds nuw i8, ptr %21, i64 %152
  store i8 %150, ptr %153, align 1
  br label %154

154:                                              ; preds = %146
  %155 = load i32, ptr %23, align 4
  %156 = add i32 %155, 1
  store i32 %156, ptr %23, align 4
  br label %142, !llvm.loop !11

157:                                              ; preds = %142
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %22, ptr align 8 %21, i64 72, i1 false)
  %158 = call i32 @sum(ptr noundef %22, i32 noundef 72)
  %159 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.6, i32 noundef 72, i32 noundef %158)
  br label %160

160:                                              ; preds = %157
  br label %161

161:                                              ; preds = %160
  call void @llvm.memset.p0.i64(ptr align 1 %24, i8 0, i64 100, i1 false)
  store i32 0, ptr %26, align 4
  br label %162

162:                                              ; preds = %174, %161
  %163 = load i32, ptr %26, align 4
  %164 = zext i32 %163 to i64
  %165 = icmp ult i64 %164, 100
  br i1 %165, label %166, label %177

166:                                              ; preds = %162
  %167 = load i32, ptr %26, align 4
  %168 = mul i32 %167, 7
  %169 = add i32 %168, 3
  %170 = trunc i32 %169 to i8
  %171 = load i32, ptr %26, align 4
  %172 = zext i32 %171 to i64
  %173 = getelementptr inbounds nuw i8, ptr %24, i64 %172
  store i8 %170, ptr %173, align 1
  br label %174

174:                                              ; preds = %166
  %175 = load i32, ptr %26, align 4
  %176 = add i32 %175, 1
  store i32 %176, ptr %26, align 4
  br label %162, !llvm.loop !12

177:                                              ; preds = %162
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %25, ptr align 1 %24, i64 100, i1 false)
  %178 = call i32 @sum(ptr noundef %25, i32 noundef 100)
  %179 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.7, i32 noundef 100, i32 noundef %178)
  br label %180

180:                                              ; preds = %177
  br label %181

181:                                              ; preds = %180
  call void @llvm.memset.p0.i64(ptr align 8 %27, i8 0, i64 200, i1 false)
  store i32 0, ptr %29, align 4
  br label %182

182:                                              ; preds = %194, %181
  %183 = load i32, ptr %29, align 4
  %184 = zext i32 %183 to i64
  %185 = icmp ult i64 %184, 200
  br i1 %185, label %186, label %197

186:                                              ; preds = %182
  %187 = load i32, ptr %29, align 4
  %188 = mul i32 %187, 7
  %189 = add i32 %188, 3
  %190 = trunc i32 %189 to i8
  %191 = load i32, ptr %29, align 4
  %192 = zext i32 %191 to i64
  %193 = getelementptr inbounds nuw i8, ptr %27, i64 %192
  store i8 %190, ptr %193, align 1
  br label %194

194:                                              ; preds = %186
  %195 = load i32, ptr %29, align 4
  %196 = add i32 %195, 1
  store i32 %196, ptr %29, align 4
  br label %182, !llvm.loop !13

197:                                              ; preds = %182
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %28, ptr align 8 %27, i64 200, i1 false)
  %198 = call i32 @sum(ptr noundef %28, i32 noundef 200)
  %199 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.8, i32 noundef 200, i32 noundef %198)
  br label %200

200:                                              ; preds = %197
  br label %201

201:                                              ; preds = %200
  call void @llvm.memset.p0.i64(ptr align 1 %30, i8 0, i64 17, i1 false)
  store i32 0, ptr %32, align 4
  br label %202

202:                                              ; preds = %214, %201
  %203 = load i32, ptr %32, align 4
  %204 = zext i32 %203 to i64
  %205 = icmp ult i64 %204, 17
  br i1 %205, label %206, label %217

206:                                              ; preds = %202
  %207 = load i32, ptr %32, align 4
  %208 = mul i32 %207, 7
  %209 = add i32 %208, 3
  %210 = trunc i32 %209 to i8
  %211 = load i32, ptr %32, align 4
  %212 = zext i32 %211 to i64
  %213 = getelementptr inbounds nuw i8, ptr %30, i64 %212
  store i8 %210, ptr %213, align 1
  br label %214

214:                                              ; preds = %206
  %215 = load i32, ptr %32, align 4
  %216 = add i32 %215, 1
  store i32 %216, ptr %32, align 4
  br label %202, !llvm.loop !14

217:                                              ; preds = %202
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %31, ptr align 1 %30, i64 17, i1 false)
  %218 = call i32 @sum(ptr noundef %31, i32 noundef 17)
  %219 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.9, i32 noundef 17, i32 noundef %218)
  br label %220

220:                                              ; preds = %217
  store i32 0, ptr %34, align 4
  br label %221

221:                                              ; preds = %230, %220
  %222 = load i32, ptr %34, align 4
  %223 = icmp slt i32 %222, 256
  br i1 %223, label %224, label %233

224:                                              ; preds = %221
  %225 = load i32, ptr %34, align 4
  %226 = trunc i32 %225 to i8
  %227 = load i32, ptr %34, align 4
  %228 = sext i32 %227 to i64
  %229 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 %228
  store i8 %226, ptr %229, align 1
  br label %230

230:                                              ; preds = %224
  %231 = load i32, ptr %34, align 4
  %232 = add nsw i32 %231, 1
  store i32 %232, ptr %34, align 4
  br label %221, !llvm.loop !15

233:                                              ; preds = %221
  %234 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %235 = getelementptr inbounds i8, ptr %234, i64 1
  %236 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  call void @llvm.memmove.p0.p0.i64(ptr align 1 %235, ptr align 16 %236, i64 50, i1 false)
  %237 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %238 = call i32 @sum(ptr noundef %237, i32 noundef 256)
  %239 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i32 noundef %238)
  %240 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %241 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %242 = getelementptr inbounds i8, ptr %241, i64 3
  call void @llvm.memmove.p0.p0.i64(ptr align 16 %240, ptr align 1 %242, i64 33, i1 false)
  %243 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %244 = call i32 @sum(ptr noundef %243, i32 noundef 256)
  %245 = call i32 (ptr, ...) @printf(ptr noundef @.str.11, i32 noundef %244)
  %246 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %247 = getelementptr inbounds i8, ptr %246, i64 10
  %248 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  call void @llvm.memmove.p0.p0.i64(ptr align 2 %247, ptr align 16 %248, i64 7, i1 false)
  %249 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %250 = call i32 @sum(ptr noundef %249, i32 noundef 256)
  %251 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, i32 noundef %250)
  %252 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %253 = getelementptr inbounds i8, ptr %252, i64 100
  %254 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %255 = getelementptr inbounds i8, ptr %254, i64 90
  call void @llvm.memmove.p0.p0.i64(ptr align 4 %253, ptr align 2 %255, i64 120, i1 false)
  %256 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %257 = call i32 @sum(ptr noundef %256, i32 noundef 256)
  %258 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, i32 noundef %257)
  %259 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  call void @llvm.memset.p0.i64(ptr align 16 %259, i8 0, i64 256, i1 false)
  %260 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  %261 = call i32 @sum(ptr noundef %260, i32 noundef 256)
  %262 = call i32 (ptr, ...) @printf(ptr noundef @.str.14, i32 noundef %261)
  %263 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  call void @llvm.memset.p0.i64(ptr align 16 %263, i8 90, i64 72, i1 false)
  %264 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  %265 = call i32 @sum(ptr noundef %264, i32 noundef 256)
  %266 = call i32 (ptr, ...) @printf(ptr noundef @.str.15, i32 noundef %265)
  %267 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  %268 = getelementptr inbounds i8, ptr %267, i64 1
  call void @llvm.memset.p0.i64(ptr align 1 %268, i8 -91, i64 13, i1 false)
  %269 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  %270 = call i32 @sum(ptr noundef %269, i32 noundef 256)
  %271 = call i32 (ptr, ...) @printf(ptr noundef @.str.16, i32 noundef %270)
  %272 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %273 = load i32, ptr %4, align 4
  %274 = add nsw i32 %273, 64
  %275 = trunc i32 %274 to i8
  call void @llvm.memset.p0.i64(ptr align 16 %272, i8 %275, i64 100, i1 false)
  %276 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %277 = call i32 @sum(ptr noundef %276, i32 noundef 256)
  %278 = call i32 (ptr, ...) @printf(ptr noundef @.str.17, i32 noundef %277)
  %279 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %280 = getelementptr inbounds i8, ptr %279, i64 3
  %281 = load i32, ptr %4, align 4
  %282 = trunc i32 %281 to i8
  call void @llvm.memset.p0.i64(ptr align 1 %280, i8 %282, i64 5, i1 false)
  %283 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %284 = call i32 @sum(ptr noundef %283, i32 noundef 256)
  %285 = call i32 (ptr, ...) @printf(ptr noundef @.str.18, i32 noundef %284)
  %286 = load i32, ptr %4, align 4
  %287 = mul nsw i32 %286, 37
  store i32 %287, ptr %36, align 4
  %288 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %289 = load i32, ptr %36, align 4
  %290 = sext i32 %289 to i64
  call void @llvm.memset.p0.i64(ptr align 16 %288, i8 1, i64 %290, i1 false)
  %291 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %292 = call i32 @sum(ptr noundef %291, i32 noundef 256)
  %293 = call i32 (ptr, ...) @printf(ptr noundef @.str.19, i32 noundef %292)
  %294 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %295 = getelementptr inbounds i8, ptr %294, i64 128
  %296 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %297 = load i32, ptr %36, align 4
  %298 = sext i32 %297 to i64
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %295, ptr align 16 %296, i64 %298, i1 false)
  %299 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %300 = call i32 @sum(ptr noundef %299, i32 noundef 256)
  %301 = call i32 (ptr, ...) @printf(ptr noundef @.str.20, i32 noundef %300)
  %302 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %303 = getelementptr inbounds i8, ptr %302, i64 1
  %304 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %305 = load i32, ptr %36, align 4
  %306 = add nsw i32 %305, 5
  %307 = sext i32 %306 to i64
  call void @llvm.memmove.p0.p0.i64(ptr align 1 %303, ptr align 16 %304, i64 %307, i1 false)
  %308 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %309 = call i32 @sum(ptr noundef %308, i32 noundef 256)
  %310 = call i32 (ptr, ...) @printf(ptr noundef @.str.21, i32 noundef %309)
  %311 = getelementptr inbounds [44 x i8], ptr %37, i64 0, i64 0
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %311, ptr align 16 @main.msg, i64 44, i1 false)
  %312 = getelementptr inbounds [44 x i8], ptr %37, i64 0, i64 0
  %313 = call i32 (ptr, ...) @printf(ptr noundef @.str.22, ptr noundef %312)
  %314 = getelementptr inbounds [11 x i8], ptr %38, i64 0, i64 0
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %314, ptr align 1 @.str.23, i64 11, i1 false)
  %315 = getelementptr inbounds [11 x i8], ptr %38, i64 0, i64 0
  %316 = call i32 (ptr, ...) @printf(ptr noundef @.str.24, ptr noundef %315)
  call void @llvm.memset.p0.i64(ptr align 16 %39, i8 0, i64 40, i1 false)
  %317 = getelementptr inbounds <{ i32, [9 x i32] }>, ptr %39, i32 0, i32 0
  store i32 1, ptr %317, align 16
  %318 = getelementptr inbounds [10 x i32], ptr %39, i64 0, i64 0
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %318, ptr align 16 @main.zeros, i64 40, i1 false)
  %319 = getelementptr inbounds [10 x i32], ptr %39, i64 0, i64 0
  %320 = call i32 @sum(ptr noundef %319, i32 noundef 40)
  %321 = call i32 (ptr, ...) @printf(ptr noundef @.str.25, i32 noundef %320)
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

declare i32 @printf(ptr noundef, ...) #3

; Function Attrs: noinline nounwind uwtable
define internal i32 @sum(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
  store i32 %1, ptr %4, align 4
  %8 = load ptr, ptr %3, align 8
  store ptr %8, ptr %5, align 8
  store i32 0, ptr %6, align 4
  store i32 0, ptr %7, align 4
  br label %9

9:                                                ; preds = %23, %2
  %10 = load i32, ptr %7, align 4
  %11 = load i32, ptr %4, align 4
  %12 = icmp slt i32 %10, %11
  br i1 %12, label %13, label %26

13:                                               ; preds = %9
  %14 = load i32, ptr %6, align 4
  %15 = mul i32 %14, 31
  %16 = load ptr, ptr %5, align 8
  %17 = load i32, ptr %7, align 4
  %18 = sext i32 %17 to i64
  %19 = getelementptr inbounds i8, ptr %16, i64 %18
  %20 = load i8, ptr %19, align 1
  %21 = zext i8 %20 to i32
  %22 = add i32 %15, %21
  store i32 %22, ptr %6, align 4
  br label %23

23:                                               ; preds = %13
  %24 = load i32, ptr %7, align 4
  %25 = add nsw i32 %24, 1
  store i32 %25, ptr %7, align 4
  br label %9, !llvm.loop !16

26:                                               ; preds = %9
  %27 = load i32, ptr %6, align 4
  ret i32 %27
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memmove.p0.p0.i64(ptr writeonly captures(none), ptr readonly captures(none), i64, i1 immarg) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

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
!11 = distinct !{!11, !6}
!12 = distinct !{!12, !6}
!13 = distinct !{!13, !6}
!14 = distinct !{!14, !6}
!15 = distinct !{!15, !6}
!16 = distinct !{!16, !6}
