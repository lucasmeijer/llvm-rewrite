; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/perlin.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/perlin.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/perlin.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%e\0A\00", align 1, !dbg !0
@permutation = internal global [256 x i32] [i32 151, i32 160, i32 137, i32 91, i32 90, i32 15, i32 131, i32 13, i32 201, i32 95, i32 96, i32 53, i32 194, i32 233, i32 7, i32 225, i32 140, i32 36, i32 103, i32 30, i32 69, i32 142, i32 8, i32 99, i32 37, i32 240, i32 21, i32 10, i32 23, i32 190, i32 6, i32 148, i32 247, i32 120, i32 234, i32 75, i32 0, i32 26, i32 197, i32 62, i32 94, i32 252, i32 219, i32 203, i32 117, i32 35, i32 11, i32 32, i32 57, i32 177, i32 33, i32 88, i32 237, i32 149, i32 56, i32 87, i32 174, i32 20, i32 125, i32 136, i32 171, i32 168, i32 68, i32 175, i32 74, i32 165, i32 71, i32 134, i32 139, i32 48, i32 27, i32 166, i32 77, i32 146, i32 158, i32 231, i32 83, i32 111, i32 229, i32 122, i32 60, i32 211, i32 133, i32 230, i32 220, i32 105, i32 92, i32 41, i32 55, i32 46, i32 245, i32 40, i32 244, i32 102, i32 143, i32 54, i32 65, i32 25, i32 63, i32 161, i32 1, i32 216, i32 80, i32 73, i32 209, i32 76, i32 132, i32 187, i32 208, i32 89, i32 18, i32 169, i32 200, i32 196, i32 135, i32 130, i32 116, i32 188, i32 159, i32 86, i32 164, i32 100, i32 109, i32 198, i32 173, i32 186, i32 3, i32 64, i32 52, i32 217, i32 226, i32 250, i32 124, i32 123, i32 5, i32 202, i32 38, i32 147, i32 118, i32 126, i32 255, i32 82, i32 85, i32 212, i32 207, i32 206, i32 59, i32 227, i32 47, i32 16, i32 58, i32 17, i32 182, i32 189, i32 28, i32 42, i32 223, i32 183, i32 170, i32 213, i32 119, i32 248, i32 152, i32 2, i32 44, i32 154, i32 163, i32 70, i32 221, i32 153, i32 101, i32 155, i32 167, i32 43, i32 172, i32 9, i32 129, i32 22, i32 39, i32 253, i32 19, i32 98, i32 108, i32 110, i32 79, i32 113, i32 224, i32 232, i32 178, i32 185, i32 112, i32 104, i32 218, i32 246, i32 97, i32 228, i32 251, i32 34, i32 242, i32 193, i32 238, i32 210, i32 144, i32 12, i32 191, i32 179, i32 162, i32 241, i32 81, i32 51, i32 145, i32 235, i32 249, i32 14, i32 239, i32 107, i32 49, i32 192, i32 214, i32 31, i32 181, i32 199, i32 106, i32 157, i32 184, i32 84, i32 204, i32 176, i32 115, i32 121, i32 50, i32 45, i32 127, i32 4, i32 150, i32 254, i32 138, i32 236, i32 205, i32 93, i32 222, i32 114, i32 67, i32 29, i32 24, i32 72, i32 243, i32 141, i32 128, i32 195, i32 78, i32 66, i32 215, i32 61, i32 156, i32 180], align 16, !dbg !7
@p = internal global [512 x i32] zeroinitializer, align 16, !dbg !13

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !28 {
  %1 = alloca i32, align 4
  %2 = alloca double, align 8
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  store i32 0, ptr %1, align 4
  %6 = call i32 @init(), !dbg !31
    #dbg_declare(ptr %2, !32, !DIExpression(), !34)
    #dbg_declare(ptr %3, !35, !DIExpression(), !36)
    #dbg_declare(ptr %4, !37, !DIExpression(), !38)
    #dbg_declare(ptr %5, !39, !DIExpression(), !40)
  store double 0.000000e+00, ptr %5, align 8, !dbg !40
  store double f0xC0C62C48F5C28F5C, ptr %2, align 8, !dbg !41
  br label %7, !dbg !43

7:                                                ; preds = %33, %0
  %8 = load double, ptr %2, align 8, !dbg !44
  %9 = fcmp olt double %8, f0x40D702647AE147AE, !dbg !46
  br i1 %9, label %10, label %36, !dbg !47

10:                                               ; preds = %7
  store double f0xC075A1F9DB22D0E5, ptr %3, align 8, !dbg !48
  br label %11, !dbg !50

11:                                               ; preds = %29, %10
  %12 = load double, ptr %3, align 8, !dbg !51
  %13 = fcmp olt double %12, 1.241240e+02, !dbg !53
  br i1 %13, label %14, label %32, !dbg !54

14:                                               ; preds = %11
  store double -1.562350e+02, ptr %4, align 8, !dbg !55
  br label %15, !dbg !57

15:                                               ; preds = %25, %14
  %16 = load double, ptr %3, align 8, !dbg !58
  %17 = fcmp olt double %16, 2.323450e+01, !dbg !60
  br i1 %17, label %18, label %28, !dbg !61

18:                                               ; preds = %15
  %19 = load double, ptr %2, align 8, !dbg !62
  %20 = load double, ptr %3, align 8, !dbg !63
  %21 = load double, ptr %4, align 8, !dbg !64
  %22 = call double @noise(double noundef %19, double noundef %20, double noundef %21), !dbg !65
  %23 = load double, ptr %5, align 8, !dbg !66
  %24 = fadd double %23, %22, !dbg !66
  store double %24, ptr %5, align 8, !dbg !66
  br label %25, !dbg !67

25:                                               ; preds = %18
  %26 = load double, ptr %3, align 8, !dbg !68
  %27 = fadd double %26, 2.450000e+00, !dbg !68
  store double %27, ptr %3, align 8, !dbg !68
  br label %15, !dbg !69, !llvm.loop !70

28:                                               ; preds = %15
  br label %29, !dbg !71

29:                                               ; preds = %28
  %30 = load double, ptr %3, align 8, !dbg !73
  %31 = fadd double %30, 1.432500e+00, !dbg !73
  store double %31, ptr %3, align 8, !dbg !73
  br label %11, !dbg !74, !llvm.loop !75

32:                                               ; preds = %11
  br label %33, !dbg !76

33:                                               ; preds = %32
  %34 = load double, ptr %2, align 8, !dbg !77
  %35 = fadd double %34, 1.235000e-01, !dbg !77
  store double %35, ptr %2, align 8, !dbg !77
  br label %7, !dbg !78, !llvm.loop !79

36:                                               ; preds = %7
  %37 = load double, ptr %5, align 8, !dbg !81
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %37), !dbg !82
  ret i32 0, !dbg !83
}

; Function Attrs: noinline nounwind uwtable
define internal double @noise(double noundef %0, double noundef %1, double noundef %2) #0 !dbg !84 {
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca double, align 8
  %11 = alloca double, align 8
  %12 = alloca double, align 8
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  %17 = alloca i32, align 4
  %18 = alloca i32, align 4
  store double %0, ptr %4, align 8
    #dbg_declare(ptr %4, !87, !DIExpression(), !88)
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %5, !89, !DIExpression(), !90)
  store double %2, ptr %6, align 8
    #dbg_declare(ptr %6, !91, !DIExpression(), !92)
    #dbg_declare(ptr %7, !93, !DIExpression(), !94)
  %19 = load double, ptr %4, align 8, !dbg !95
  %20 = call double @llvm.floor.f64(double %19), !dbg !96
  %21 = fptosi double %20 to i32, !dbg !97
  %22 = and i32 %21, 255, !dbg !98
  store i32 %22, ptr %7, align 4, !dbg !94
    #dbg_declare(ptr %8, !99, !DIExpression(), !100)
  %23 = load double, ptr %5, align 8, !dbg !101
  %24 = call double @llvm.floor.f64(double %23), !dbg !102
  %25 = fptosi double %24 to i32, !dbg !103
  %26 = and i32 %25, 255, !dbg !104
  store i32 %26, ptr %8, align 4, !dbg !100
    #dbg_declare(ptr %9, !105, !DIExpression(), !106)
  %27 = load double, ptr %6, align 8, !dbg !107
  %28 = call double @llvm.floor.f64(double %27), !dbg !108
  %29 = fptosi double %28 to i32, !dbg !109
  %30 = and i32 %29, 255, !dbg !110
  store i32 %30, ptr %9, align 4, !dbg !106
  %31 = load double, ptr %4, align 8, !dbg !111
  %32 = call double @llvm.floor.f64(double %31), !dbg !112
  %33 = load double, ptr %4, align 8, !dbg !113
  %34 = fsub double %33, %32, !dbg !113
  store double %34, ptr %4, align 8, !dbg !113
  %35 = load double, ptr %5, align 8, !dbg !114
  %36 = call double @llvm.floor.f64(double %35), !dbg !115
  %37 = load double, ptr %5, align 8, !dbg !116
  %38 = fsub double %37, %36, !dbg !116
  store double %38, ptr %5, align 8, !dbg !116
  %39 = load double, ptr %6, align 8, !dbg !117
  %40 = call double @llvm.floor.f64(double %39), !dbg !118
  %41 = load double, ptr %6, align 8, !dbg !119
  %42 = fsub double %41, %40, !dbg !119
  store double %42, ptr %6, align 8, !dbg !119
    #dbg_declare(ptr %10, !120, !DIExpression(), !121)
  %43 = load double, ptr %4, align 8, !dbg !122
  %44 = call double @fade(double noundef %43), !dbg !123
  store double %44, ptr %10, align 8, !dbg !121
    #dbg_declare(ptr %11, !124, !DIExpression(), !125)
  %45 = load double, ptr %5, align 8, !dbg !126
  %46 = call double @fade(double noundef %45), !dbg !127
  store double %46, ptr %11, align 8, !dbg !125
    #dbg_declare(ptr %12, !128, !DIExpression(), !129)
  %47 = load double, ptr %6, align 8, !dbg !130
  %48 = call double @fade(double noundef %47), !dbg !131
  store double %48, ptr %12, align 8, !dbg !129
    #dbg_declare(ptr %13, !132, !DIExpression(), !133)
  %49 = load i32, ptr %7, align 4, !dbg !134
  %50 = sext i32 %49 to i64, !dbg !135
  %51 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %50, !dbg !135
  %52 = load i32, ptr %51, align 4, !dbg !135
  %53 = load i32, ptr %8, align 4, !dbg !136
  %54 = add nsw i32 %52, %53, !dbg !137
  store i32 %54, ptr %13, align 4, !dbg !133
    #dbg_declare(ptr %14, !138, !DIExpression(), !139)
  %55 = load i32, ptr %13, align 4, !dbg !140
  %56 = sext i32 %55 to i64, !dbg !141
  %57 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %56, !dbg !141
  %58 = load i32, ptr %57, align 4, !dbg !141
  %59 = load i32, ptr %9, align 4, !dbg !142
  %60 = add nsw i32 %58, %59, !dbg !143
  store i32 %60, ptr %14, align 4, !dbg !139
    #dbg_declare(ptr %15, !144, !DIExpression(), !145)
  %61 = load i32, ptr %13, align 4, !dbg !146
  %62 = add nsw i32 %61, 1, !dbg !147
  %63 = sext i32 %62 to i64, !dbg !148
  %64 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %63, !dbg !148
  %65 = load i32, ptr %64, align 4, !dbg !148
  %66 = load i32, ptr %9, align 4, !dbg !149
  %67 = add nsw i32 %65, %66, !dbg !150
  store i32 %67, ptr %15, align 4, !dbg !145
    #dbg_declare(ptr %16, !151, !DIExpression(), !152)
  %68 = load i32, ptr %7, align 4, !dbg !153
  %69 = add nsw i32 %68, 1, !dbg !154
  %70 = sext i32 %69 to i64, !dbg !155
  %71 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %70, !dbg !155
  %72 = load i32, ptr %71, align 4, !dbg !155
  %73 = load i32, ptr %8, align 4, !dbg !156
  %74 = add nsw i32 %72, %73, !dbg !157
  store i32 %74, ptr %16, align 4, !dbg !152
    #dbg_declare(ptr %17, !158, !DIExpression(), !159)
  %75 = load i32, ptr %16, align 4, !dbg !160
  %76 = sext i32 %75 to i64, !dbg !161
  %77 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %76, !dbg !161
  %78 = load i32, ptr %77, align 4, !dbg !161
  %79 = load i32, ptr %9, align 4, !dbg !162
  %80 = add nsw i32 %78, %79, !dbg !163
  store i32 %80, ptr %17, align 4, !dbg !159
    #dbg_declare(ptr %18, !164, !DIExpression(), !165)
  %81 = load i32, ptr %16, align 4, !dbg !166
  %82 = add nsw i32 %81, 1, !dbg !167
  %83 = sext i32 %82 to i64, !dbg !168
  %84 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %83, !dbg !168
  %85 = load i32, ptr %84, align 4, !dbg !168
  %86 = load i32, ptr %9, align 4, !dbg !169
  %87 = add nsw i32 %85, %86, !dbg !170
  store i32 %87, ptr %18, align 4, !dbg !165
  %88 = load double, ptr %12, align 8, !dbg !171
  %89 = load double, ptr %11, align 8, !dbg !172
  %90 = load double, ptr %10, align 8, !dbg !173
  %91 = load i32, ptr %14, align 4, !dbg !174
  %92 = sext i32 %91 to i64, !dbg !175
  %93 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %92, !dbg !175
  %94 = load i32, ptr %93, align 4, !dbg !175
  %95 = load double, ptr %4, align 8, !dbg !176
  %96 = load double, ptr %5, align 8, !dbg !177
  %97 = load double, ptr %6, align 8, !dbg !178
  %98 = call double @grad(i32 noundef %94, double noundef %95, double noundef %96, double noundef %97), !dbg !179
  %99 = load i32, ptr %17, align 4, !dbg !180
  %100 = sext i32 %99 to i64, !dbg !181
  %101 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %100, !dbg !181
  %102 = load i32, ptr %101, align 4, !dbg !181
  %103 = load double, ptr %4, align 8, !dbg !182
  %104 = fsub double %103, 1.000000e+00, !dbg !183
  %105 = load double, ptr %5, align 8, !dbg !184
  %106 = load double, ptr %6, align 8, !dbg !185
  %107 = call double @grad(i32 noundef %102, double noundef %104, double noundef %105, double noundef %106), !dbg !186
  %108 = call double @lerp(double noundef %90, double noundef %98, double noundef %107), !dbg !187
  %109 = load double, ptr %10, align 8, !dbg !188
  %110 = load i32, ptr %15, align 4, !dbg !189
  %111 = sext i32 %110 to i64, !dbg !190
  %112 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %111, !dbg !190
  %113 = load i32, ptr %112, align 4, !dbg !190
  %114 = load double, ptr %4, align 8, !dbg !191
  %115 = load double, ptr %5, align 8, !dbg !192
  %116 = fsub double %115, 1.000000e+00, !dbg !193
  %117 = load double, ptr %6, align 8, !dbg !194
  %118 = call double @grad(i32 noundef %113, double noundef %114, double noundef %116, double noundef %117), !dbg !195
  %119 = load i32, ptr %18, align 4, !dbg !196
  %120 = sext i32 %119 to i64, !dbg !197
  %121 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %120, !dbg !197
  %122 = load i32, ptr %121, align 4, !dbg !197
  %123 = load double, ptr %4, align 8, !dbg !198
  %124 = fsub double %123, 1.000000e+00, !dbg !199
  %125 = load double, ptr %5, align 8, !dbg !200
  %126 = fsub double %125, 1.000000e+00, !dbg !201
  %127 = load double, ptr %6, align 8, !dbg !202
  %128 = call double @grad(i32 noundef %122, double noundef %124, double noundef %126, double noundef %127), !dbg !203
  %129 = call double @lerp(double noundef %109, double noundef %118, double noundef %128), !dbg !204
  %130 = call double @lerp(double noundef %89, double noundef %108, double noundef %129), !dbg !205
  %131 = load double, ptr %11, align 8, !dbg !206
  %132 = load double, ptr %10, align 8, !dbg !207
  %133 = load i32, ptr %14, align 4, !dbg !208
  %134 = add nsw i32 %133, 1, !dbg !209
  %135 = sext i32 %134 to i64, !dbg !210
  %136 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %135, !dbg !210
  %137 = load i32, ptr %136, align 4, !dbg !210
  %138 = load double, ptr %4, align 8, !dbg !211
  %139 = load double, ptr %5, align 8, !dbg !212
  %140 = load double, ptr %6, align 8, !dbg !213
  %141 = fsub double %140, 1.000000e+00, !dbg !214
  %142 = call double @grad(i32 noundef %137, double noundef %138, double noundef %139, double noundef %141), !dbg !215
  %143 = load i32, ptr %17, align 4, !dbg !216
  %144 = add nsw i32 %143, 1, !dbg !217
  %145 = sext i32 %144 to i64, !dbg !218
  %146 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %145, !dbg !218
  %147 = load i32, ptr %146, align 4, !dbg !218
  %148 = load double, ptr %4, align 8, !dbg !219
  %149 = fsub double %148, 1.000000e+00, !dbg !220
  %150 = load double, ptr %5, align 8, !dbg !221
  %151 = load double, ptr %6, align 8, !dbg !222
  %152 = fsub double %151, 1.000000e+00, !dbg !223
  %153 = call double @grad(i32 noundef %147, double noundef %149, double noundef %150, double noundef %152), !dbg !224
  %154 = call double @lerp(double noundef %132, double noundef %142, double noundef %153), !dbg !225
  %155 = load double, ptr %10, align 8, !dbg !226
  %156 = load i32, ptr %15, align 4, !dbg !227
  %157 = add nsw i32 %156, 1, !dbg !228
  %158 = sext i32 %157 to i64, !dbg !229
  %159 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %158, !dbg !229
  %160 = load i32, ptr %159, align 4, !dbg !229
  %161 = load double, ptr %4, align 8, !dbg !230
  %162 = load double, ptr %5, align 8, !dbg !231
  %163 = fsub double %162, 1.000000e+00, !dbg !232
  %164 = load double, ptr %6, align 8, !dbg !233
  %165 = fsub double %164, 1.000000e+00, !dbg !234
  %166 = call double @grad(i32 noundef %160, double noundef %161, double noundef %163, double noundef %165), !dbg !235
  %167 = load i32, ptr %18, align 4, !dbg !236
  %168 = add nsw i32 %167, 1, !dbg !237
  %169 = sext i32 %168 to i64, !dbg !238
  %170 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %169, !dbg !238
  %171 = load i32, ptr %170, align 4, !dbg !238
  %172 = load double, ptr %4, align 8, !dbg !239
  %173 = fsub double %172, 1.000000e+00, !dbg !240
  %174 = load double, ptr %5, align 8, !dbg !241
  %175 = fsub double %174, 1.000000e+00, !dbg !242
  %176 = load double, ptr %6, align 8, !dbg !243
  %177 = fsub double %176, 1.000000e+00, !dbg !244
  %178 = call double @grad(i32 noundef %171, double noundef %173, double noundef %175, double noundef %177), !dbg !245
  %179 = call double @lerp(double noundef %155, double noundef %166, double noundef %178), !dbg !246
  %180 = call double @lerp(double noundef %131, double noundef %154, double noundef %179), !dbg !247
  %181 = call double @lerp(double noundef %88, double noundef %130, double noundef %180), !dbg !248
  ret double %181, !dbg !249
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @init() #0 !dbg !250 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
    #dbg_declare(ptr %2, !251, !DIExpression(), !252)
  store i32 0, ptr %2, align 4, !dbg !252
  store i32 0, ptr %2, align 4, !dbg !253
  br label %3, !dbg !255

3:                                                ; preds = %18, %0
  %4 = load i32, ptr %2, align 4, !dbg !256
  %5 = icmp slt i32 %4, 256, !dbg !258
  br i1 %5, label %6, label %21, !dbg !259

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !260
  %8 = sext i32 %7 to i64, !dbg !261
  %9 = getelementptr inbounds [256 x i32], ptr @permutation, i64 0, i64 %8, !dbg !261
  %10 = load i32, ptr %9, align 4, !dbg !261
  %11 = load i32, ptr %2, align 4, !dbg !262
  %12 = sext i32 %11 to i64, !dbg !263
  %13 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %12, !dbg !263
  store i32 %10, ptr %13, align 4, !dbg !264
  %14 = load i32, ptr %2, align 4, !dbg !265
  %15 = add nsw i32 256, %14, !dbg !266
  %16 = sext i32 %15 to i64, !dbg !267
  %17 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %16, !dbg !267
  store i32 %10, ptr %17, align 4, !dbg !268
  br label %18, !dbg !267

18:                                               ; preds = %6
  %19 = load i32, ptr %2, align 4, !dbg !269
  %20 = add nsw i32 %19, 1, !dbg !269
  store i32 %20, ptr %2, align 4, !dbg !269
  br label %3, !dbg !270, !llvm.loop !271

21:                                               ; preds = %3
  %22 = load i32, ptr %1, align 4, !dbg !273
  ret i32 %22, !dbg !273
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.floor.f64(double) #2

; Function Attrs: noinline nounwind uwtable
define internal double @fade(double noundef %0) #0 !dbg !274 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !277, !DIExpression(), !278)
  %3 = load double, ptr %2, align 8, !dbg !279
  %4 = load double, ptr %2, align 8, !dbg !280
  %5 = fmul double %3, %4, !dbg !281
  %6 = load double, ptr %2, align 8, !dbg !282
  %7 = fmul double %5, %6, !dbg !283
  %8 = load double, ptr %2, align 8, !dbg !284
  %9 = load double, ptr %2, align 8, !dbg !285
  %10 = call double @llvm.fmuladd.f64(double %9, double 6.000000e+00, double -1.500000e+01), !dbg !286
  %11 = call double @llvm.fmuladd.f64(double %8, double %10, double 1.000000e+01), !dbg !287
  %12 = fmul double %7, %11, !dbg !288
  ret double %12, !dbg !289
}

; Function Attrs: noinline nounwind uwtable
define internal double @lerp(double noundef %0, double noundef %1, double noundef %2) #0 !dbg !290 {
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  store double %0, ptr %4, align 8
    #dbg_declare(ptr %4, !291, !DIExpression(), !292)
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %5, !293, !DIExpression(), !294)
  store double %2, ptr %6, align 8
    #dbg_declare(ptr %6, !295, !DIExpression(), !296)
  %7 = load double, ptr %5, align 8, !dbg !297
  %8 = load double, ptr %4, align 8, !dbg !298
  %9 = load double, ptr %6, align 8, !dbg !299
  %10 = load double, ptr %5, align 8, !dbg !300
  %11 = fsub double %9, %10, !dbg !301
  %12 = call double @llvm.fmuladd.f64(double %8, double %11, double %7), !dbg !302
  ret double %12, !dbg !303
}

; Function Attrs: noinline nounwind uwtable
define internal double @grad(i32 noundef %0, double noundef %1, double noundef %2, double noundef %3) #0 !dbg !304 {
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  %7 = alloca double, align 8
  %8 = alloca double, align 8
  %9 = alloca i32, align 4
  %10 = alloca double, align 8
  %11 = alloca double, align 8
  store i32 %0, ptr %5, align 4
    #dbg_declare(ptr %5, !307, !DIExpression(), !308)
  store double %1, ptr %6, align 8
    #dbg_declare(ptr %6, !309, !DIExpression(), !310)
  store double %2, ptr %7, align 8
    #dbg_declare(ptr %7, !311, !DIExpression(), !312)
  store double %3, ptr %8, align 8
    #dbg_declare(ptr %8, !313, !DIExpression(), !314)
    #dbg_declare(ptr %9, !315, !DIExpression(), !316)
  %12 = load i32, ptr %5, align 4, !dbg !317
  %13 = and i32 %12, 15, !dbg !318
  store i32 %13, ptr %9, align 4, !dbg !316
    #dbg_declare(ptr %10, !319, !DIExpression(), !320)
  %14 = load i32, ptr %9, align 4, !dbg !321
  %15 = icmp slt i32 %14, 8, !dbg !322
  br i1 %15, label %16, label %18, !dbg !321

16:                                               ; preds = %4
  %17 = load double, ptr %6, align 8, !dbg !323
  br label %20, !dbg !321

18:                                               ; preds = %4
  %19 = load double, ptr %7, align 8, !dbg !324
  br label %20, !dbg !321

20:                                               ; preds = %18, %16
  %21 = phi double [ %17, %16 ], [ %19, %18 ], !dbg !321
  store double %21, ptr %10, align 8, !dbg !320
    #dbg_declare(ptr %11, !325, !DIExpression(), !326)
  %22 = load i32, ptr %9, align 4, !dbg !327
  %23 = icmp slt i32 %22, 4, !dbg !328
  br i1 %23, label %24, label %26, !dbg !327

24:                                               ; preds = %20
  %25 = load double, ptr %7, align 8, !dbg !329
  br label %38, !dbg !327

26:                                               ; preds = %20
  %27 = load i32, ptr %9, align 4, !dbg !330
  %28 = icmp eq i32 %27, 12, !dbg !331
  br i1 %28, label %32, label %29, !dbg !332

29:                                               ; preds = %26
  %30 = load i32, ptr %9, align 4, !dbg !333
  %31 = icmp eq i32 %30, 14, !dbg !334
  br i1 %31, label %32, label %34, !dbg !330

32:                                               ; preds = %29, %26
  %33 = load double, ptr %6, align 8, !dbg !335
  br label %36, !dbg !330

34:                                               ; preds = %29
  %35 = load double, ptr %8, align 8, !dbg !336
  br label %36, !dbg !330

36:                                               ; preds = %34, %32
  %37 = phi double [ %33, %32 ], [ %35, %34 ], !dbg !330
  br label %38, !dbg !327

38:                                               ; preds = %36, %24
  %39 = phi double [ %25, %24 ], [ %37, %36 ], !dbg !327
  store double %39, ptr %11, align 8, !dbg !326
  %40 = load i32, ptr %9, align 4, !dbg !337
  %41 = and i32 %40, 1, !dbg !338
  %42 = icmp eq i32 %41, 0, !dbg !339
  br i1 %42, label %43, label %45, !dbg !340

43:                                               ; preds = %38
  %44 = load double, ptr %10, align 8, !dbg !341
  br label %48, !dbg !340

45:                                               ; preds = %38
  %46 = load double, ptr %10, align 8, !dbg !342
  %47 = fneg double %46, !dbg !343
  br label %48, !dbg !340

48:                                               ; preds = %45, %43
  %49 = phi double [ %44, %43 ], [ %47, %45 ], !dbg !340
  %50 = load i32, ptr %9, align 4, !dbg !344
  %51 = and i32 %50, 2, !dbg !345
  %52 = icmp eq i32 %51, 0, !dbg !346
  br i1 %52, label %53, label %55, !dbg !347

53:                                               ; preds = %48
  %54 = load double, ptr %11, align 8, !dbg !348
  br label %58, !dbg !347

55:                                               ; preds = %48
  %56 = load double, ptr %11, align 8, !dbg !349
  %57 = fneg double %56, !dbg !350
  br label %58, !dbg !347

58:                                               ; preds = %55, %53
  %59 = phi double [ %54, %53 ], [ %57, %55 ], !dbg !347
  %60 = fadd double %49, %59, !dbg !351
  ret double %60, !dbg !352
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!21, !22, !23, !24, !25, !26}
!llvm.ident = !{!27}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 79, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/perlin.c", directory: ".", checksumkind: CSK_MD5, checksum: "9dcae626443931a7e39de612d2a4e697")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "permutation", scope: !9, file: !2, line: 9, type: !18, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !12, splitDebugInlining: false, nameTableKind: None)
!10 = !{!11}
!11 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!12 = !{!0, !7, !13}
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression())
!14 = distinct !DIGlobalVariable(name: "p", scope: !9, file: !2, line: 7, type: !15, isLocal: true, isDefinition: true)
!15 = !DICompositeType(tag: DW_TAG_array_type, baseType: !11, size: 16384, elements: !16)
!16 = !{!17}
!17 = !DISubrange(count: 512)
!18 = !DICompositeType(tag: DW_TAG_array_type, baseType: !11, size: 8192, elements: !19)
!19 = !{!20}
!20 = !DISubrange(count: 256)
!21 = !{i32 7, !"Dwarf Version", i32 5}
!22 = !{i32 2, !"Debug Info Version", i32 3}
!23 = !{i32 8, !"PIC Level", i32 2}
!24 = !{i32 7, !"PIE Level", i32 2}
!25 = !{i32 7, !"uwtable", i32 2}
!26 = !{i32 7, !"frame-pointer", i32 2}
!27 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!28 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 64, type: !29, scopeLine: 64, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !30)
!29 = !DISubroutineType(types: !10)
!30 = !{}
!31 = !DILocation(line: 65, column: 3, scope: !28)
!32 = !DILocalVariable(name: "x", scope: !28, file: !2, line: 67, type: !33)
!33 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!34 = !DILocation(line: 67, column: 10, scope: !28)
!35 = !DILocalVariable(name: "y", scope: !28, file: !2, line: 67, type: !33)
!36 = !DILocation(line: 67, column: 13, scope: !28)
!37 = !DILocalVariable(name: "z", scope: !28, file: !2, line: 67, type: !33)
!38 = !DILocation(line: 67, column: 16, scope: !28)
!39 = !DILocalVariable(name: "sum", scope: !28, file: !2, line: 67, type: !33)
!40 = !DILocation(line: 67, column: 19, scope: !28)
!41 = !DILocation(line: 73, column: 10, scope: !42)
!42 = distinct !DILexicalBlock(scope: !28, file: !2, line: 73, column: 3)
!43 = !DILocation(line: 73, column: 8, scope: !42)
!44 = !DILocation(line: 73, column: 23, scope: !45)
!45 = distinct !DILexicalBlock(scope: !42, file: !2, line: 73, column: 3)
!46 = !DILocation(line: 73, column: 25, scope: !45)
!47 = !DILocation(line: 73, column: 3, scope: !42)
!48 = !DILocation(line: 74, column: 12, scope: !49)
!49 = distinct !DILexicalBlock(scope: !45, file: !2, line: 74, column: 5)
!50 = !DILocation(line: 74, column: 10, scope: !49)
!51 = !DILocation(line: 74, column: 25, scope: !52)
!52 = distinct !DILexicalBlock(scope: !49, file: !2, line: 74, column: 5)
!53 = !DILocation(line: 74, column: 27, scope: !52)
!54 = !DILocation(line: 74, column: 5, scope: !49)
!55 = !DILocation(line: 75, column: 14, scope: !56)
!56 = distinct !DILexicalBlock(scope: !52, file: !2, line: 75, column: 7)
!57 = !DILocation(line: 75, column: 12, scope: !56)
!58 = !DILocation(line: 75, column: 26, scope: !59)
!59 = distinct !DILexicalBlock(scope: !56, file: !2, line: 75, column: 7)
!60 = !DILocation(line: 75, column: 28, scope: !59)
!61 = !DILocation(line: 75, column: 7, scope: !56)
!62 = !DILocation(line: 77, column: 22, scope: !59)
!63 = !DILocation(line: 77, column: 25, scope: !59)
!64 = !DILocation(line: 77, column: 28, scope: !59)
!65 = !DILocation(line: 77, column: 16, scope: !59)
!66 = !DILocation(line: 77, column: 13, scope: !59)
!67 = !DILocation(line: 77, column: 9, scope: !59)
!68 = !DILocation(line: 75, column: 41, scope: !59)
!69 = !DILocation(line: 75, column: 7, scope: !59)
!70 = distinct !{!70, !61, !71, !72}
!71 = !DILocation(line: 77, column: 29, scope: !56)
!72 = !{!"llvm.loop.mustprogress"}
!73 = !DILocation(line: 74, column: 40, scope: !52)
!74 = !DILocation(line: 74, column: 5, scope: !52)
!75 = distinct !{!75, !54, !76, !72}
!76 = !DILocation(line: 77, column: 29, scope: !49)
!77 = !DILocation(line: 73, column: 39, scope: !45)
!78 = !DILocation(line: 73, column: 3, scope: !45)
!79 = distinct !{!79, !47, !80, !72}
!80 = !DILocation(line: 77, column: 29, scope: !42)
!81 = !DILocation(line: 79, column: 18, scope: !28)
!82 = !DILocation(line: 79, column: 3, scope: !28)
!83 = !DILocation(line: 80, column: 3, scope: !28)
!84 = distinct !DISubprogram(name: "noise", scope: !2, file: !2, line: 35, type: !85, scopeLine: 35, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !9, retainedNodes: !30)
!85 = !DISubroutineType(types: !86)
!86 = !{!33, !33, !33, !33}
!87 = !DILocalVariable(name: "x", arg: 1, scope: !84, file: !2, line: 35, type: !33)
!88 = !DILocation(line: 35, column: 28, scope: !84)
!89 = !DILocalVariable(name: "y", arg: 2, scope: !84, file: !2, line: 35, type: !33)
!90 = !DILocation(line: 35, column: 38, scope: !84)
!91 = !DILocalVariable(name: "z", arg: 3, scope: !84, file: !2, line: 35, type: !33)
!92 = !DILocation(line: 35, column: 48, scope: !84)
!93 = !DILocalVariable(name: "X", scope: !84, file: !2, line: 36, type: !11)
!94 = !DILocation(line: 36, column: 7, scope: !84)
!95 = !DILocation(line: 36, column: 22, scope: !84)
!96 = !DILocation(line: 36, column: 16, scope: !84)
!97 = !DILocation(line: 36, column: 11, scope: !84)
!98 = !DILocation(line: 36, column: 25, scope: !84)
!99 = !DILocalVariable(name: "Y", scope: !84, file: !2, line: 37, type: !11)
!100 = !DILocation(line: 37, column: 7, scope: !84)
!101 = !DILocation(line: 37, column: 22, scope: !84)
!102 = !DILocation(line: 37, column: 16, scope: !84)
!103 = !DILocation(line: 37, column: 11, scope: !84)
!104 = !DILocation(line: 37, column: 25, scope: !84)
!105 = !DILocalVariable(name: "Z", scope: !84, file: !2, line: 38, type: !11)
!106 = !DILocation(line: 38, column: 7, scope: !84)
!107 = !DILocation(line: 38, column: 22, scope: !84)
!108 = !DILocation(line: 38, column: 16, scope: !84)
!109 = !DILocation(line: 38, column: 11, scope: !84)
!110 = !DILocation(line: 38, column: 25, scope: !84)
!111 = !DILocation(line: 39, column: 14, scope: !84)
!112 = !DILocation(line: 39, column: 8, scope: !84)
!113 = !DILocation(line: 39, column: 5, scope: !84)
!114 = !DILocation(line: 40, column: 14, scope: !84)
!115 = !DILocation(line: 40, column: 8, scope: !84)
!116 = !DILocation(line: 40, column: 5, scope: !84)
!117 = !DILocation(line: 41, column: 14, scope: !84)
!118 = !DILocation(line: 41, column: 8, scope: !84)
!119 = !DILocation(line: 41, column: 5, scope: !84)
!120 = !DILocalVariable(name: "u", scope: !84, file: !2, line: 42, type: !33)
!121 = !DILocation(line: 42, column: 10, scope: !84)
!122 = !DILocation(line: 42, column: 19, scope: !84)
!123 = !DILocation(line: 42, column: 14, scope: !84)
!124 = !DILocalVariable(name: "v", scope: !84, file: !2, line: 43, type: !33)
!125 = !DILocation(line: 43, column: 10, scope: !84)
!126 = !DILocation(line: 43, column: 19, scope: !84)
!127 = !DILocation(line: 43, column: 14, scope: !84)
!128 = !DILocalVariable(name: "w", scope: !84, file: !2, line: 44, type: !33)
!129 = !DILocation(line: 44, column: 9, scope: !84)
!130 = !DILocation(line: 44, column: 18, scope: !84)
!131 = !DILocation(line: 44, column: 13, scope: !84)
!132 = !DILocalVariable(name: "A", scope: !84, file: !2, line: 45, type: !11)
!133 = !DILocation(line: 45, column: 7, scope: !84)
!134 = !DILocation(line: 45, column: 13, scope: !84)
!135 = !DILocation(line: 45, column: 11, scope: !84)
!136 = !DILocation(line: 45, column: 18, scope: !84)
!137 = !DILocation(line: 45, column: 17, scope: !84)
!138 = !DILocalVariable(name: "AA", scope: !84, file: !2, line: 45, type: !11)
!139 = !DILocation(line: 45, column: 21, scope: !84)
!140 = !DILocation(line: 45, column: 28, scope: !84)
!141 = !DILocation(line: 45, column: 26, scope: !84)
!142 = !DILocation(line: 45, column: 31, scope: !84)
!143 = !DILocation(line: 45, column: 30, scope: !84)
!144 = !DILocalVariable(name: "AB", scope: !84, file: !2, line: 45, type: !11)
!145 = !DILocation(line: 45, column: 34, scope: !84)
!146 = !DILocation(line: 45, column: 41, scope: !84)
!147 = !DILocation(line: 45, column: 42, scope: !84)
!148 = !DILocation(line: 45, column: 39, scope: !84)
!149 = !DILocation(line: 45, column: 46, scope: !84)
!150 = !DILocation(line: 45, column: 45, scope: !84)
!151 = !DILocalVariable(name: "B", scope: !84, file: !2, line: 46, type: !11)
!152 = !DILocation(line: 46, column: 7, scope: !84)
!153 = !DILocation(line: 46, column: 13, scope: !84)
!154 = !DILocation(line: 46, column: 14, scope: !84)
!155 = !DILocation(line: 46, column: 11, scope: !84)
!156 = !DILocation(line: 46, column: 18, scope: !84)
!157 = !DILocation(line: 46, column: 17, scope: !84)
!158 = !DILocalVariable(name: "BA", scope: !84, file: !2, line: 46, type: !11)
!159 = !DILocation(line: 46, column: 21, scope: !84)
!160 = !DILocation(line: 46, column: 28, scope: !84)
!161 = !DILocation(line: 46, column: 26, scope: !84)
!162 = !DILocation(line: 46, column: 31, scope: !84)
!163 = !DILocation(line: 46, column: 30, scope: !84)
!164 = !DILocalVariable(name: "BB", scope: !84, file: !2, line: 46, type: !11)
!165 = !DILocation(line: 46, column: 34, scope: !84)
!166 = !DILocation(line: 46, column: 41, scope: !84)
!167 = !DILocation(line: 46, column: 42, scope: !84)
!168 = !DILocation(line: 46, column: 39, scope: !84)
!169 = !DILocation(line: 46, column: 46, scope: !84)
!170 = !DILocation(line: 46, column: 45, scope: !84)
!171 = !DILocation(line: 48, column: 15, scope: !84)
!172 = !DILocation(line: 48, column: 23, scope: !84)
!173 = !DILocation(line: 48, column: 31, scope: !84)
!174 = !DILocation(line: 48, column: 41, scope: !84)
!175 = !DILocation(line: 48, column: 39, scope: !84)
!176 = !DILocation(line: 48, column: 48, scope: !84)
!177 = !DILocation(line: 48, column: 53, scope: !84)
!178 = !DILocation(line: 48, column: 58, scope: !84)
!179 = !DILocation(line: 48, column: 34, scope: !84)
!180 = !DILocation(line: 49, column: 41, scope: !84)
!181 = !DILocation(line: 49, column: 39, scope: !84)
!182 = !DILocation(line: 49, column: 48, scope: !84)
!183 = !DILocation(line: 49, column: 49, scope: !84)
!184 = !DILocation(line: 49, column: 53, scope: !84)
!185 = !DILocation(line: 49, column: 58, scope: !84)
!186 = !DILocation(line: 49, column: 34, scope: !84)
!187 = !DILocation(line: 48, column: 26, scope: !84)
!188 = !DILocation(line: 50, column: 31, scope: !84)
!189 = !DILocation(line: 50, column: 41, scope: !84)
!190 = !DILocation(line: 50, column: 39, scope: !84)
!191 = !DILocation(line: 50, column: 48, scope: !84)
!192 = !DILocation(line: 50, column: 53, scope: !84)
!193 = !DILocation(line: 50, column: 54, scope: !84)
!194 = !DILocation(line: 50, column: 58, scope: !84)
!195 = !DILocation(line: 50, column: 34, scope: !84)
!196 = !DILocation(line: 51, column: 41, scope: !84)
!197 = !DILocation(line: 51, column: 39, scope: !84)
!198 = !DILocation(line: 51, column: 48, scope: !84)
!199 = !DILocation(line: 51, column: 49, scope: !84)
!200 = !DILocation(line: 51, column: 53, scope: !84)
!201 = !DILocation(line: 51, column: 54, scope: !84)
!202 = !DILocation(line: 51, column: 58, scope: !84)
!203 = !DILocation(line: 51, column: 34, scope: !84)
!204 = !DILocation(line: 50, column: 26, scope: !84)
!205 = !DILocation(line: 48, column: 18, scope: !84)
!206 = !DILocation(line: 52, column: 23, scope: !84)
!207 = !DILocation(line: 52, column: 31, scope: !84)
!208 = !DILocation(line: 52, column: 41, scope: !84)
!209 = !DILocation(line: 52, column: 43, scope: !84)
!210 = !DILocation(line: 52, column: 39, scope: !84)
!211 = !DILocation(line: 52, column: 48, scope: !84)
!212 = !DILocation(line: 52, column: 53, scope: !84)
!213 = !DILocation(line: 52, column: 58, scope: !84)
!214 = !DILocation(line: 52, column: 59, scope: !84)
!215 = !DILocation(line: 52, column: 34, scope: !84)
!216 = !DILocation(line: 53, column: 41, scope: !84)
!217 = !DILocation(line: 53, column: 43, scope: !84)
!218 = !DILocation(line: 53, column: 39, scope: !84)
!219 = !DILocation(line: 53, column: 48, scope: !84)
!220 = !DILocation(line: 53, column: 49, scope: !84)
!221 = !DILocation(line: 53, column: 53, scope: !84)
!222 = !DILocation(line: 53, column: 58, scope: !84)
!223 = !DILocation(line: 53, column: 59, scope: !84)
!224 = !DILocation(line: 53, column: 34, scope: !84)
!225 = !DILocation(line: 52, column: 26, scope: !84)
!226 = !DILocation(line: 54, column: 31, scope: !84)
!227 = !DILocation(line: 54, column: 41, scope: !84)
!228 = !DILocation(line: 54, column: 43, scope: !84)
!229 = !DILocation(line: 54, column: 39, scope: !84)
!230 = !DILocation(line: 54, column: 48, scope: !84)
!231 = !DILocation(line: 54, column: 53, scope: !84)
!232 = !DILocation(line: 54, column: 54, scope: !84)
!233 = !DILocation(line: 54, column: 58, scope: !84)
!234 = !DILocation(line: 54, column: 59, scope: !84)
!235 = !DILocation(line: 54, column: 34, scope: !84)
!236 = !DILocation(line: 55, column: 41, scope: !84)
!237 = !DILocation(line: 55, column: 43, scope: !84)
!238 = !DILocation(line: 55, column: 39, scope: !84)
!239 = !DILocation(line: 55, column: 48, scope: !84)
!240 = !DILocation(line: 55, column: 49, scope: !84)
!241 = !DILocation(line: 55, column: 53, scope: !84)
!242 = !DILocation(line: 55, column: 54, scope: !84)
!243 = !DILocation(line: 55, column: 58, scope: !84)
!244 = !DILocation(line: 55, column: 59, scope: !84)
!245 = !DILocation(line: 55, column: 34, scope: !84)
!246 = !DILocation(line: 54, column: 26, scope: !84)
!247 = !DILocation(line: 52, column: 18, scope: !84)
!248 = !DILocation(line: 48, column: 10, scope: !84)
!249 = !DILocation(line: 48, column: 3, scope: !84)
!250 = distinct !DISubprogram(name: "init", scope: !2, file: !2, line: 58, type: !29, scopeLine: 58, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !9, retainedNodes: !30)
!251 = !DILocalVariable(name: "i", scope: !250, file: !2, line: 59, type: !11)
!252 = !DILocation(line: 59, column: 7, scope: !250)
!253 = !DILocation(line: 60, column: 9, scope: !254)
!254 = distinct !DILexicalBlock(scope: !250, file: !2, line: 60, column: 3)
!255 = !DILocation(line: 60, column: 8, scope: !254)
!256 = !DILocation(line: 60, column: 13, scope: !257)
!257 = distinct !DILexicalBlock(scope: !254, file: !2, line: 60, column: 3)
!258 = !DILocation(line: 60, column: 15, scope: !257)
!259 = !DILocation(line: 60, column: 3, scope: !254)
!260 = !DILocation(line: 61, column: 35, scope: !257)
!261 = !DILocation(line: 61, column: 23, scope: !257)
!262 = !DILocation(line: 61, column: 18, scope: !257)
!263 = !DILocation(line: 61, column: 16, scope: !257)
!264 = !DILocation(line: 61, column: 21, scope: !257)
!265 = !DILocation(line: 61, column: 11, scope: !257)
!266 = !DILocation(line: 61, column: 10, scope: !257)
!267 = !DILocation(line: 61, column: 5, scope: !257)
!268 = !DILocation(line: 61, column: 14, scope: !257)
!269 = !DILocation(line: 60, column: 24, scope: !257)
!270 = !DILocation(line: 60, column: 3, scope: !257)
!271 = distinct !{!271, !259, !272, !72}
!272 = !DILocation(line: 61, column: 36, scope: !254)
!273 = !DILocation(line: 62, column: 1, scope: !250)
!274 = distinct !DISubprogram(name: "fade", scope: !2, file: !2, line: 24, type: !275, scopeLine: 24, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !9, retainedNodes: !30)
!275 = !DISubroutineType(types: !276)
!276 = !{!33, !33}
!277 = !DILocalVariable(name: "t", arg: 1, scope: !274, file: !2, line: 24, type: !33)
!278 = !DILocation(line: 24, column: 27, scope: !274)
!279 = !DILocation(line: 24, column: 39, scope: !274)
!280 = !DILocation(line: 24, column: 43, scope: !274)
!281 = !DILocation(line: 24, column: 41, scope: !274)
!282 = !DILocation(line: 24, column: 47, scope: !274)
!283 = !DILocation(line: 24, column: 45, scope: !274)
!284 = !DILocation(line: 24, column: 52, scope: !274)
!285 = !DILocation(line: 24, column: 57, scope: !274)
!286 = !DILocation(line: 24, column: 63, scope: !274)
!287 = !DILocation(line: 24, column: 69, scope: !274)
!288 = !DILocation(line: 24, column: 49, scope: !274)
!289 = !DILocation(line: 24, column: 32, scope: !274)
!290 = distinct !DISubprogram(name: "lerp", scope: !2, file: !2, line: 26, type: !85, scopeLine: 26, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !9, retainedNodes: !30)
!291 = !DILocalVariable(name: "t", arg: 1, scope: !290, file: !2, line: 26, type: !33)
!292 = !DILocation(line: 26, column: 27, scope: !290)
!293 = !DILocalVariable(name: "a", arg: 2, scope: !290, file: !2, line: 26, type: !33)
!294 = !DILocation(line: 26, column: 37, scope: !290)
!295 = !DILocalVariable(name: "b", arg: 3, scope: !290, file: !2, line: 26, type: !33)
!296 = !DILocation(line: 26, column: 47, scope: !290)
!297 = !DILocation(line: 26, column: 59, scope: !290)
!298 = !DILocation(line: 26, column: 63, scope: !290)
!299 = !DILocation(line: 26, column: 68, scope: !290)
!300 = !DILocation(line: 26, column: 72, scope: !290)
!301 = !DILocation(line: 26, column: 70, scope: !290)
!302 = !DILocation(line: 26, column: 61, scope: !290)
!303 = !DILocation(line: 26, column: 52, scope: !290)
!304 = distinct !DISubprogram(name: "grad", scope: !2, file: !2, line: 28, type: !305, scopeLine: 28, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !9, retainedNodes: !30)
!305 = !DISubroutineType(types: !306)
!306 = !{!33, !11, !33, !33, !33}
!307 = !DILocalVariable(name: "hash", arg: 1, scope: !304, file: !2, line: 28, type: !11)
!308 = !DILocation(line: 28, column: 24, scope: !304)
!309 = !DILocalVariable(name: "x", arg: 2, scope: !304, file: !2, line: 28, type: !33)
!310 = !DILocation(line: 28, column: 37, scope: !304)
!311 = !DILocalVariable(name: "y", arg: 3, scope: !304, file: !2, line: 28, type: !33)
!312 = !DILocation(line: 28, column: 47, scope: !304)
!313 = !DILocalVariable(name: "z", arg: 4, scope: !304, file: !2, line: 28, type: !33)
!314 = !DILocation(line: 28, column: 57, scope: !304)
!315 = !DILocalVariable(name: "h", scope: !304, file: !2, line: 29, type: !11)
!316 = !DILocation(line: 29, column: 7, scope: !304)
!317 = !DILocation(line: 29, column: 11, scope: !304)
!318 = !DILocation(line: 29, column: 16, scope: !304)
!319 = !DILocalVariable(name: "u", scope: !304, file: !2, line: 30, type: !33)
!320 = !DILocation(line: 30, column: 10, scope: !304)
!321 = !DILocation(line: 30, column: 14, scope: !304)
!322 = !DILocation(line: 30, column: 15, scope: !304)
!323 = !DILocation(line: 30, column: 20, scope: !304)
!324 = !DILocation(line: 30, column: 24, scope: !304)
!325 = !DILocalVariable(name: "v", scope: !304, file: !2, line: 31, type: !33)
!326 = !DILocation(line: 31, column: 10, scope: !304)
!327 = !DILocation(line: 31, column: 14, scope: !304)
!328 = !DILocation(line: 31, column: 15, scope: !304)
!329 = !DILocation(line: 31, column: 20, scope: !304)
!330 = !DILocation(line: 31, column: 24, scope: !304)
!331 = !DILocation(line: 31, column: 25, scope: !304)
!332 = !DILocation(line: 31, column: 29, scope: !304)
!333 = !DILocation(line: 31, column: 31, scope: !304)
!334 = !DILocation(line: 31, column: 32, scope: !304)
!335 = !DILocation(line: 31, column: 39, scope: !304)
!336 = !DILocation(line: 31, column: 43, scope: !304)
!337 = !DILocation(line: 32, column: 12, scope: !304)
!338 = !DILocation(line: 32, column: 13, scope: !304)
!339 = !DILocation(line: 32, column: 17, scope: !304)
!340 = !DILocation(line: 32, column: 11, scope: !304)
!341 = !DILocation(line: 32, column: 24, scope: !304)
!342 = !DILocation(line: 32, column: 29, scope: !304)
!343 = !DILocation(line: 32, column: 28, scope: !304)
!344 = !DILocation(line: 32, column: 36, scope: !304)
!345 = !DILocation(line: 32, column: 37, scope: !304)
!346 = !DILocation(line: 32, column: 41, scope: !304)
!347 = !DILocation(line: 32, column: 35, scope: !304)
!348 = !DILocation(line: 32, column: 48, scope: !304)
!349 = !DILocation(line: 32, column: 53, scope: !304)
!350 = !DILocation(line: 32, column: 52, scope: !304)
!351 = !DILocation(line: 32, column: 32, scope: !304)
!352 = !DILocation(line: 32, column: 3, scope: !304)
