; @source: tests/e2e/src/memory/memops_sizes.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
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

; Function Attrs: nounwind uwtable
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
  store i32 %0, ptr %4, align 4, !tbaa !9
  store ptr %1, ptr %5, align 8, !tbaa !10
  %40 = load ptr, ptr %5, align 8, !tbaa !10
  br label %41

41:                                               ; preds = %2
  call void @llvm.lifetime.start.p0(ptr %6) #4
  call void @llvm.lifetime.start.p0(ptr %7) #4
  call void @llvm.memset.p0.i64(ptr align 1 %6, i8 0, i64 3, i1 false)
  call void @llvm.lifetime.start.p0(ptr %8) #4
  store i32 0, ptr %8, align 4, !tbaa !9
  br label %42

42:                                               ; preds = %55, %41
  %43 = load i32, ptr %8, align 4, !tbaa !9
  %44 = zext i32 %43 to i64
  %45 = icmp ult i64 %44, 3
  br i1 %45, label %47, label %46

46:                                               ; preds = %42
  call void @llvm.lifetime.end.p0(ptr %8) #4
  br label %58

47:                                               ; preds = %42
  %48 = load i32, ptr %8, align 4, !tbaa !9
  %49 = mul i32 %48, 7
  %50 = add i32 %49, 3
  %51 = trunc i32 %50 to i8
  %52 = load i32, ptr %8, align 4, !tbaa !9
  %53 = zext i32 %52 to i64
  %54 = getelementptr inbounds nuw i8, ptr %6, i64 %53
  store i8 %51, ptr %54, align 1, !tbaa !14
  br label %55

55:                                               ; preds = %47
  %56 = load i32, ptr %8, align 4, !tbaa !9
  %57 = add i32 %56, 1
  store i32 %57, ptr %8, align 4, !tbaa !9
  br label %42, !llvm.loop !15

58:                                               ; preds = %46
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %7, ptr align 1 %6, i64 3, i1 false), !tbaa.struct !17
  %59 = call i32 @sum(ptr noundef %7, i32 noundef 3)
  %60 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.1, i32 noundef 3, i32 noundef %59)
  call void @llvm.lifetime.end.p0(ptr %7) #4
  call void @llvm.lifetime.end.p0(ptr %6) #4
  br label %61

61:                                               ; preds = %58
  br label %62

62:                                               ; preds = %61
  call void @llvm.lifetime.start.p0(ptr %9) #4
  call void @llvm.lifetime.start.p0(ptr %10) #4
  call void @llvm.memset.p0.i64(ptr align 1 %9, i8 0, i64 7, i1 false)
  call void @llvm.lifetime.start.p0(ptr %11) #4
  store i32 0, ptr %11, align 4, !tbaa !9
  br label %63

63:                                               ; preds = %76, %62
  %64 = load i32, ptr %11, align 4, !tbaa !9
  %65 = zext i32 %64 to i64
  %66 = icmp ult i64 %65, 7
  br i1 %66, label %68, label %67

67:                                               ; preds = %63
  call void @llvm.lifetime.end.p0(ptr %11) #4
  br label %79

68:                                               ; preds = %63
  %69 = load i32, ptr %11, align 4, !tbaa !9
  %70 = mul i32 %69, 7
  %71 = add i32 %70, 3
  %72 = trunc i32 %71 to i8
  %73 = load i32, ptr %11, align 4, !tbaa !9
  %74 = zext i32 %73 to i64
  %75 = getelementptr inbounds nuw i8, ptr %9, i64 %74
  store i8 %72, ptr %75, align 1, !tbaa !14
  br label %76

76:                                               ; preds = %68
  %77 = load i32, ptr %11, align 4, !tbaa !9
  %78 = add i32 %77, 1
  store i32 %78, ptr %11, align 4, !tbaa !9
  br label %63, !llvm.loop !18

79:                                               ; preds = %67
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %10, ptr align 1 %9, i64 7, i1 false), !tbaa.struct !19
  %80 = call i32 @sum(ptr noundef %10, i32 noundef 7)
  %81 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.2, i32 noundef 7, i32 noundef %80)
  call void @llvm.lifetime.end.p0(ptr %10) #4
  call void @llvm.lifetime.end.p0(ptr %9) #4
  br label %82

82:                                               ; preds = %79
  br label %83

83:                                               ; preds = %82
  call void @llvm.lifetime.start.p0(ptr %12) #4
  call void @llvm.lifetime.start.p0(ptr %13) #4
  call void @llvm.memset.p0.i64(ptr align 4 %12, i8 0, i64 12, i1 false)
  call void @llvm.lifetime.start.p0(ptr %14) #4
  store i32 0, ptr %14, align 4, !tbaa !9
  br label %84

84:                                               ; preds = %97, %83
  %85 = load i32, ptr %14, align 4, !tbaa !9
  %86 = zext i32 %85 to i64
  %87 = icmp ult i64 %86, 12
  br i1 %87, label %89, label %88

88:                                               ; preds = %84
  call void @llvm.lifetime.end.p0(ptr %14) #4
  br label %100

89:                                               ; preds = %84
  %90 = load i32, ptr %14, align 4, !tbaa !9
  %91 = mul i32 %90, 7
  %92 = add i32 %91, 3
  %93 = trunc i32 %92 to i8
  %94 = load i32, ptr %14, align 4, !tbaa !9
  %95 = zext i32 %94 to i64
  %96 = getelementptr inbounds nuw i8, ptr %12, i64 %95
  store i8 %93, ptr %96, align 1, !tbaa !14
  br label %97

97:                                               ; preds = %89
  %98 = load i32, ptr %14, align 4, !tbaa !9
  %99 = add i32 %98, 1
  store i32 %99, ptr %14, align 4, !tbaa !9
  br label %84, !llvm.loop !20

100:                                              ; preds = %88
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %13, ptr align 4 %12, i64 12, i1 false), !tbaa.struct !21
  %101 = call i32 @sum(ptr noundef %13, i32 noundef 12)
  %102 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.3, i32 noundef 12, i32 noundef %101)
  call void @llvm.lifetime.end.p0(ptr %13) #4
  call void @llvm.lifetime.end.p0(ptr %12) #4
  br label %103

103:                                              ; preds = %100
  br label %104

104:                                              ; preds = %103
  call void @llvm.lifetime.start.p0(ptr %15) #4
  call void @llvm.lifetime.start.p0(ptr %16) #4
  call void @llvm.memset.p0.i64(ptr align 4 %15, i8 0, i64 20, i1 false)
  call void @llvm.lifetime.start.p0(ptr %17) #4
  store i32 0, ptr %17, align 4, !tbaa !9
  br label %105

105:                                              ; preds = %118, %104
  %106 = load i32, ptr %17, align 4, !tbaa !9
  %107 = zext i32 %106 to i64
  %108 = icmp ult i64 %107, 20
  br i1 %108, label %110, label %109

109:                                              ; preds = %105
  call void @llvm.lifetime.end.p0(ptr %17) #4
  br label %121

110:                                              ; preds = %105
  %111 = load i32, ptr %17, align 4, !tbaa !9
  %112 = mul i32 %111, 7
  %113 = add i32 %112, 3
  %114 = trunc i32 %113 to i8
  %115 = load i32, ptr %17, align 4, !tbaa !9
  %116 = zext i32 %115 to i64
  %117 = getelementptr inbounds nuw i8, ptr %15, i64 %116
  store i8 %114, ptr %117, align 1, !tbaa !14
  br label %118

118:                                              ; preds = %110
  %119 = load i32, ptr %17, align 4, !tbaa !9
  %120 = add i32 %119, 1
  store i32 %120, ptr %17, align 4, !tbaa !9
  br label %105, !llvm.loop !22

121:                                              ; preds = %109
  call void @llvm.memcpy.p0.p0.i64(ptr align 4 %16, ptr align 4 %15, i64 20, i1 false), !tbaa.struct !23
  %122 = call i32 @sum(ptr noundef %16, i32 noundef 20)
  %123 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.4, i32 noundef 20, i32 noundef %122)
  call void @llvm.lifetime.end.p0(ptr %16) #4
  call void @llvm.lifetime.end.p0(ptr %15) #4
  br label %124

124:                                              ; preds = %121
  br label %125

125:                                              ; preds = %124
  call void @llvm.lifetime.start.p0(ptr %18) #4
  call void @llvm.lifetime.start.p0(ptr %19) #4
  call void @llvm.memset.p0.i64(ptr align 8 %18, i8 0, i64 40, i1 false)
  call void @llvm.lifetime.start.p0(ptr %20) #4
  store i32 0, ptr %20, align 4, !tbaa !9
  br label %126

126:                                              ; preds = %139, %125
  %127 = load i32, ptr %20, align 4, !tbaa !9
  %128 = zext i32 %127 to i64
  %129 = icmp ult i64 %128, 40
  br i1 %129, label %131, label %130

130:                                              ; preds = %126
  call void @llvm.lifetime.end.p0(ptr %20) #4
  br label %142

131:                                              ; preds = %126
  %132 = load i32, ptr %20, align 4, !tbaa !9
  %133 = mul i32 %132, 7
  %134 = add i32 %133, 3
  %135 = trunc i32 %134 to i8
  %136 = load i32, ptr %20, align 4, !tbaa !9
  %137 = zext i32 %136 to i64
  %138 = getelementptr inbounds nuw i8, ptr %18, i64 %137
  store i8 %135, ptr %138, align 1, !tbaa !14
  br label %139

139:                                              ; preds = %131
  %140 = load i32, ptr %20, align 4, !tbaa !9
  %141 = add i32 %140, 1
  store i32 %141, ptr %20, align 4, !tbaa !9
  br label %126, !llvm.loop !24

142:                                              ; preds = %130
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %19, ptr align 8 %18, i64 40, i1 false), !tbaa.struct !25
  %143 = call i32 @sum(ptr noundef %19, i32 noundef 40)
  %144 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.5, i32 noundef 40, i32 noundef %143)
  call void @llvm.lifetime.end.p0(ptr %19) #4
  call void @llvm.lifetime.end.p0(ptr %18) #4
  br label %145

145:                                              ; preds = %142
  br label %146

146:                                              ; preds = %145
  call void @llvm.lifetime.start.p0(ptr %21) #4
  call void @llvm.lifetime.start.p0(ptr %22) #4
  call void @llvm.memset.p0.i64(ptr align 8 %21, i8 0, i64 72, i1 false)
  call void @llvm.lifetime.start.p0(ptr %23) #4
  store i32 0, ptr %23, align 4, !tbaa !9
  br label %147

147:                                              ; preds = %160, %146
  %148 = load i32, ptr %23, align 4, !tbaa !9
  %149 = zext i32 %148 to i64
  %150 = icmp ult i64 %149, 72
  br i1 %150, label %152, label %151

151:                                              ; preds = %147
  call void @llvm.lifetime.end.p0(ptr %23) #4
  br label %163

152:                                              ; preds = %147
  %153 = load i32, ptr %23, align 4, !tbaa !9
  %154 = mul i32 %153, 7
  %155 = add i32 %154, 3
  %156 = trunc i32 %155 to i8
  %157 = load i32, ptr %23, align 4, !tbaa !9
  %158 = zext i32 %157 to i64
  %159 = getelementptr inbounds nuw i8, ptr %21, i64 %158
  store i8 %156, ptr %159, align 1, !tbaa !14
  br label %160

160:                                              ; preds = %152
  %161 = load i32, ptr %23, align 4, !tbaa !9
  %162 = add i32 %161, 1
  store i32 %162, ptr %23, align 4, !tbaa !9
  br label %147, !llvm.loop !26

163:                                              ; preds = %151
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %22, ptr align 8 %21, i64 72, i1 false), !tbaa.struct !27
  %164 = call i32 @sum(ptr noundef %22, i32 noundef 72)
  %165 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.6, i32 noundef 72, i32 noundef %164)
  call void @llvm.lifetime.end.p0(ptr %22) #4
  call void @llvm.lifetime.end.p0(ptr %21) #4
  br label %166

166:                                              ; preds = %163
  br label %167

167:                                              ; preds = %166
  call void @llvm.lifetime.start.p0(ptr %24) #4
  call void @llvm.lifetime.start.p0(ptr %25) #4
  call void @llvm.memset.p0.i64(ptr align 1 %24, i8 0, i64 100, i1 false)
  call void @llvm.lifetime.start.p0(ptr %26) #4
  store i32 0, ptr %26, align 4, !tbaa !9
  br label %168

168:                                              ; preds = %181, %167
  %169 = load i32, ptr %26, align 4, !tbaa !9
  %170 = zext i32 %169 to i64
  %171 = icmp ult i64 %170, 100
  br i1 %171, label %173, label %172

172:                                              ; preds = %168
  call void @llvm.lifetime.end.p0(ptr %26) #4
  br label %184

173:                                              ; preds = %168
  %174 = load i32, ptr %26, align 4, !tbaa !9
  %175 = mul i32 %174, 7
  %176 = add i32 %175, 3
  %177 = trunc i32 %176 to i8
  %178 = load i32, ptr %26, align 4, !tbaa !9
  %179 = zext i32 %178 to i64
  %180 = getelementptr inbounds nuw i8, ptr %24, i64 %179
  store i8 %177, ptr %180, align 1, !tbaa !14
  br label %181

181:                                              ; preds = %173
  %182 = load i32, ptr %26, align 4, !tbaa !9
  %183 = add i32 %182, 1
  store i32 %183, ptr %26, align 4, !tbaa !9
  br label %168, !llvm.loop !28

184:                                              ; preds = %172
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %25, ptr align 1 %24, i64 100, i1 false), !tbaa.struct !29
  %185 = call i32 @sum(ptr noundef %25, i32 noundef 100)
  %186 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.7, i32 noundef 100, i32 noundef %185)
  call void @llvm.lifetime.end.p0(ptr %25) #4
  call void @llvm.lifetime.end.p0(ptr %24) #4
  br label %187

187:                                              ; preds = %184
  br label %188

188:                                              ; preds = %187
  call void @llvm.lifetime.start.p0(ptr %27) #4
  call void @llvm.lifetime.start.p0(ptr %28) #4
  call void @llvm.memset.p0.i64(ptr align 8 %27, i8 0, i64 200, i1 false)
  call void @llvm.lifetime.start.p0(ptr %29) #4
  store i32 0, ptr %29, align 4, !tbaa !9
  br label %189

189:                                              ; preds = %202, %188
  %190 = load i32, ptr %29, align 4, !tbaa !9
  %191 = zext i32 %190 to i64
  %192 = icmp ult i64 %191, 200
  br i1 %192, label %194, label %193

193:                                              ; preds = %189
  call void @llvm.lifetime.end.p0(ptr %29) #4
  br label %205

194:                                              ; preds = %189
  %195 = load i32, ptr %29, align 4, !tbaa !9
  %196 = mul i32 %195, 7
  %197 = add i32 %196, 3
  %198 = trunc i32 %197 to i8
  %199 = load i32, ptr %29, align 4, !tbaa !9
  %200 = zext i32 %199 to i64
  %201 = getelementptr inbounds nuw i8, ptr %27, i64 %200
  store i8 %198, ptr %201, align 1, !tbaa !14
  br label %202

202:                                              ; preds = %194
  %203 = load i32, ptr %29, align 4, !tbaa !9
  %204 = add i32 %203, 1
  store i32 %204, ptr %29, align 4, !tbaa !9
  br label %189, !llvm.loop !30

205:                                              ; preds = %193
  call void @llvm.memcpy.p0.p0.i64(ptr align 8 %28, ptr align 8 %27, i64 200, i1 false), !tbaa.struct !31
  %206 = call i32 @sum(ptr noundef %28, i32 noundef 200)
  %207 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.8, i32 noundef 200, i32 noundef %206)
  call void @llvm.lifetime.end.p0(ptr %28) #4
  call void @llvm.lifetime.end.p0(ptr %27) #4
  br label %208

208:                                              ; preds = %205
  br label %209

209:                                              ; preds = %208
  call void @llvm.lifetime.start.p0(ptr %30) #4
  call void @llvm.lifetime.start.p0(ptr %31) #4
  call void @llvm.memset.p0.i64(ptr align 1 %30, i8 0, i64 17, i1 false)
  call void @llvm.lifetime.start.p0(ptr %32) #4
  store i32 0, ptr %32, align 4, !tbaa !9
  br label %210

210:                                              ; preds = %223, %209
  %211 = load i32, ptr %32, align 4, !tbaa !9
  %212 = zext i32 %211 to i64
  %213 = icmp ult i64 %212, 17
  br i1 %213, label %215, label %214

214:                                              ; preds = %210
  call void @llvm.lifetime.end.p0(ptr %32) #4
  br label %226

215:                                              ; preds = %210
  %216 = load i32, ptr %32, align 4, !tbaa !9
  %217 = mul i32 %216, 7
  %218 = add i32 %217, 3
  %219 = trunc i32 %218 to i8
  %220 = load i32, ptr %32, align 4, !tbaa !9
  %221 = zext i32 %220 to i64
  %222 = getelementptr inbounds nuw i8, ptr %30, i64 %221
  store i8 %219, ptr %222, align 1, !tbaa !14
  br label %223

223:                                              ; preds = %215
  %224 = load i32, ptr %32, align 4, !tbaa !9
  %225 = add i32 %224, 1
  store i32 %225, ptr %32, align 4, !tbaa !9
  br label %210, !llvm.loop !32

226:                                              ; preds = %214
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %31, ptr align 1 %30, i64 17, i1 false), !tbaa.struct !33
  %227 = call i32 @sum(ptr noundef %31, i32 noundef 17)
  %228 = call i32 (ptr, ...) @printf(ptr noundef @.str, ptr noundef @.str.9, i32 noundef 17, i32 noundef %227)
  call void @llvm.lifetime.end.p0(ptr %31) #4
  call void @llvm.lifetime.end.p0(ptr %30) #4
  br label %229

229:                                              ; preds = %226
  call void @llvm.lifetime.start.p0(ptr %33) #4
  call void @llvm.lifetime.start.p0(ptr %34) #4
  store i32 0, ptr %34, align 4, !tbaa !9
  br label %230

230:                                              ; preds = %240, %229
  %231 = load i32, ptr %34, align 4, !tbaa !9
  %232 = icmp slt i32 %231, 256
  br i1 %232, label %234, label %233

233:                                              ; preds = %230
  call void @llvm.lifetime.end.p0(ptr %34) #4
  br label %243

234:                                              ; preds = %230
  %235 = load i32, ptr %34, align 4, !tbaa !9
  %236 = trunc i32 %235 to i8
  %237 = load i32, ptr %34, align 4, !tbaa !9
  %238 = sext i32 %237 to i64
  %239 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 %238
  store i8 %236, ptr %239, align 1, !tbaa !14
  br label %240

240:                                              ; preds = %234
  %241 = load i32, ptr %34, align 4, !tbaa !9
  %242 = add nsw i32 %241, 1
  store i32 %242, ptr %34, align 4, !tbaa !9
  br label %230, !llvm.loop !34

243:                                              ; preds = %233
  %244 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %245 = getelementptr inbounds i8, ptr %244, i64 1
  %246 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  call void @llvm.memmove.p0.p0.i64(ptr align 1 %245, ptr align 16 %246, i64 50, i1 false)
  %247 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %248 = call i32 @sum(ptr noundef %247, i32 noundef 256)
  %249 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i32 noundef %248)
  %250 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %251 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %252 = getelementptr inbounds i8, ptr %251, i64 3
  call void @llvm.memmove.p0.p0.i64(ptr align 16 %250, ptr align 1 %252, i64 33, i1 false)
  %253 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %254 = call i32 @sum(ptr noundef %253, i32 noundef 256)
  %255 = call i32 (ptr, ...) @printf(ptr noundef @.str.11, i32 noundef %254)
  %256 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %257 = getelementptr inbounds i8, ptr %256, i64 10
  %258 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  call void @llvm.memmove.p0.p0.i64(ptr align 2 %257, ptr align 16 %258, i64 7, i1 false)
  %259 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %260 = call i32 @sum(ptr noundef %259, i32 noundef 256)
  %261 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, i32 noundef %260)
  %262 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %263 = getelementptr inbounds i8, ptr %262, i64 100
  %264 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %265 = getelementptr inbounds i8, ptr %264, i64 90
  call void @llvm.memmove.p0.p0.i64(ptr align 4 %263, ptr align 2 %265, i64 120, i1 false)
  %266 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %267 = call i32 @sum(ptr noundef %266, i32 noundef 256)
  %268 = call i32 (ptr, ...) @printf(ptr noundef @.str.13, i32 noundef %267)
  call void @llvm.lifetime.start.p0(ptr %35) #4
  %269 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  call void @llvm.memset.p0.i64(ptr align 16 %269, i8 0, i64 256, i1 false)
  %270 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  %271 = call i32 @sum(ptr noundef %270, i32 noundef 256)
  %272 = call i32 (ptr, ...) @printf(ptr noundef @.str.14, i32 noundef %271)
  %273 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  call void @llvm.memset.p0.i64(ptr align 16 %273, i8 90, i64 72, i1 false)
  %274 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  %275 = call i32 @sum(ptr noundef %274, i32 noundef 256)
  %276 = call i32 (ptr, ...) @printf(ptr noundef @.str.15, i32 noundef %275)
  %277 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  %278 = getelementptr inbounds i8, ptr %277, i64 1
  call void @llvm.memset.p0.i64(ptr align 1 %278, i8 -91, i64 13, i1 false)
  %279 = getelementptr inbounds [32 x i64], ptr %35, i64 0, i64 0
  %280 = call i32 @sum(ptr noundef %279, i32 noundef 256)
  %281 = call i32 (ptr, ...) @printf(ptr noundef @.str.16, i32 noundef %280)
  %282 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %283 = load i32, ptr %4, align 4, !tbaa !9
  %284 = add nsw i32 %283, 64
  %285 = trunc i32 %284 to i8
  call void @llvm.memset.p0.i64(ptr align 16 %282, i8 %285, i64 100, i1 false)
  %286 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %287 = call i32 @sum(ptr noundef %286, i32 noundef 256)
  %288 = call i32 (ptr, ...) @printf(ptr noundef @.str.17, i32 noundef %287)
  %289 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %290 = getelementptr inbounds i8, ptr %289, i64 3
  %291 = load i32, ptr %4, align 4, !tbaa !9
  %292 = trunc i32 %291 to i8
  call void @llvm.memset.p0.i64(ptr align 1 %290, i8 %292, i64 5, i1 false)
  %293 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %294 = call i32 @sum(ptr noundef %293, i32 noundef 256)
  %295 = call i32 (ptr, ...) @printf(ptr noundef @.str.18, i32 noundef %294)
  call void @llvm.lifetime.start.p0(ptr %36) #4
  %296 = load i32, ptr %4, align 4, !tbaa !9
  %297 = mul nsw i32 %296, 37
  store i32 %297, ptr %36, align 4, !tbaa !9
  %298 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %299 = load i32, ptr %36, align 4, !tbaa !9
  %300 = sext i32 %299 to i64
  call void @llvm.memset.p0.i64(ptr align 16 %298, i8 1, i64 %300, i1 false)
  %301 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %302 = call i32 @sum(ptr noundef %301, i32 noundef 256)
  %303 = call i32 (ptr, ...) @printf(ptr noundef @.str.19, i32 noundef %302)
  %304 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %305 = getelementptr inbounds i8, ptr %304, i64 128
  %306 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %307 = load i32, ptr %36, align 4, !tbaa !9
  %308 = sext i32 %307 to i64
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %305, ptr align 16 %306, i64 %308, i1 false)
  %309 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %310 = call i32 @sum(ptr noundef %309, i32 noundef 256)
  %311 = call i32 (ptr, ...) @printf(ptr noundef @.str.20, i32 noundef %310)
  %312 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %313 = getelementptr inbounds i8, ptr %312, i64 1
  %314 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %315 = load i32, ptr %36, align 4, !tbaa !9
  %316 = add nsw i32 %315, 5
  %317 = sext i32 %316 to i64
  call void @llvm.memmove.p0.p0.i64(ptr align 1 %313, ptr align 16 %314, i64 %317, i1 false)
  %318 = getelementptr inbounds [256 x i8], ptr %33, i64 0, i64 0
  %319 = call i32 @sum(ptr noundef %318, i32 noundef 256)
  %320 = call i32 (ptr, ...) @printf(ptr noundef @.str.21, i32 noundef %319)
  call void @llvm.lifetime.start.p0(ptr %37) #4
  %321 = getelementptr inbounds [44 x i8], ptr %37, i64 0, i64 0
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %321, ptr align 16 @main.msg, i64 44, i1 false)
  %322 = getelementptr inbounds [44 x i8], ptr %37, i64 0, i64 0
  %323 = call i32 (ptr, ...) @printf(ptr noundef @.str.22, ptr noundef %322)
  call void @llvm.lifetime.start.p0(ptr %38) #4
  %324 = getelementptr inbounds [11 x i8], ptr %38, i64 0, i64 0
  call void @llvm.memcpy.p0.p0.i64(ptr align 1 %324, ptr align 1 @.str.23, i64 11, i1 false)
  %325 = getelementptr inbounds [11 x i8], ptr %38, i64 0, i64 0
  %326 = call i32 (ptr, ...) @printf(ptr noundef @.str.24, ptr noundef %325)
  call void @llvm.lifetime.start.p0(ptr %39) #4
  call void @llvm.memset.p0.i64(ptr align 16 %39, i8 0, i64 40, i1 false)
  %327 = getelementptr inbounds <{ i32, [9 x i32] }>, ptr %39, i32 0, i32 0
  store i32 1, ptr %327, align 16
  %328 = getelementptr inbounds [10 x i32], ptr %39, i64 0, i64 0
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %328, ptr align 16 @main.zeros, i64 40, i1 false)
  %329 = getelementptr inbounds [10 x i32], ptr %39, i64 0, i64 0
  %330 = call i32 @sum(ptr noundef %329, i32 noundef 40)
  %331 = call i32 (ptr, ...) @printf(ptr noundef @.str.25, i32 noundef %330)
  call void @llvm.lifetime.end.p0(ptr %39) #4
  call void @llvm.lifetime.end.p0(ptr %38) #4
  call void @llvm.lifetime.end.p0(ptr %37) #4
  call void @llvm.lifetime.end.p0(ptr %36) #4
  call void @llvm.lifetime.end.p0(ptr %35) #4
  call void @llvm.lifetime.end.p0(ptr %33) #4
  ret i32 0
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #3

; Function Attrs: nounwind uwtable
define internal i32 @sum(ptr noundef %0, i32 noundef %1) #0 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store ptr %0, ptr %3, align 8, !tbaa !35
  store i32 %1, ptr %4, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %5) #4
  %8 = load ptr, ptr %3, align 8, !tbaa !35
  store ptr %8, ptr %5, align 8, !tbaa !36
  call void @llvm.lifetime.start.p0(ptr %6) #4
  store i32 0, ptr %6, align 4, !tbaa !9
  call void @llvm.lifetime.start.p0(ptr %7) #4
  store i32 0, ptr %7, align 4, !tbaa !9
  br label %9

9:                                                ; preds = %24, %2
  %10 = load i32, ptr %7, align 4, !tbaa !9
  %11 = load i32, ptr %4, align 4, !tbaa !9
  %12 = icmp slt i32 %10, %11
  br i1 %12, label %14, label %13

13:                                               ; preds = %9
  call void @llvm.lifetime.end.p0(ptr %7) #4
  br label %27

14:                                               ; preds = %9
  %15 = load i32, ptr %6, align 4, !tbaa !9
  %16 = mul i32 %15, 31
  %17 = load ptr, ptr %5, align 8, !tbaa !36
  %18 = load i32, ptr %7, align 4, !tbaa !9
  %19 = sext i32 %18 to i64
  %20 = getelementptr inbounds i8, ptr %17, i64 %19
  %21 = load i8, ptr %20, align 1, !tbaa !14
  %22 = zext i8 %21 to i32
  %23 = add i32 %16, %22
  store i32 %23, ptr %6, align 4, !tbaa !9
  br label %24

24:                                               ; preds = %14
  %25 = load i32, ptr %7, align 4, !tbaa !9
  %26 = add nsw i32 %25, 1
  store i32 %26, ptr %7, align 4, !tbaa !9
  br label %9, !llvm.loop !38

27:                                               ; preds = %13
  %28 = load i32, ptr %6, align 4, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr %6) #4
  call void @llvm.lifetime.end.p0(ptr %5) #4
  ret i32 %28
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memmove.p0.p0.i64(ptr writeonly captures(none), ptr readonly captures(none), i64, i1 immarg) #1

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
!10 = !{!11, !11, i64 0}
!11 = !{!"p2 omnipotent char", !12, i64 0}
!12 = !{!"any p2 pointer", !13, i64 0}
!13 = !{!"any pointer", !7, i64 0}
!14 = !{!7, !7, i64 0}
!15 = distinct !{!15, !16}
!16 = !{!"llvm.loop.mustprogress"}
!17 = !{i64 0, i64 3, !14}
!18 = distinct !{!18, !16}
!19 = !{i64 0, i64 7, !14}
!20 = distinct !{!20, !16}
!21 = !{i64 0, i64 4, !9, i64 4, i64 4, !9, i64 8, i64 4, !9}
!22 = distinct !{!22, !16}
!23 = !{i64 0, i64 20, !14}
!24 = distinct !{!24, !16}
!25 = !{i64 0, i64 40, !14}
!26 = distinct !{!26, !16}
!27 = !{i64 0, i64 72, !14}
!28 = distinct !{!28, !16}
!29 = !{i64 0, i64 100, !14}
!30 = distinct !{!30, !16}
!31 = !{i64 0, i64 200, !14}
!32 = distinct !{!32, !16}
!33 = !{i64 0, i64 17, !14}
!34 = distinct !{!34, !16}
!35 = !{!13, !13, i64 0}
!36 = !{!37, !37, i64 0}
!37 = !{!"p1 omnipotent char", !13, i64 0}
!38 = distinct !{!38, !16}
