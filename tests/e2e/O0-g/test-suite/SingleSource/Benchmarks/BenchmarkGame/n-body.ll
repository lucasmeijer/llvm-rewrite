; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/n-body.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/n-body.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/n-body.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.planet = type { double, double, double, double, double, double, double }

@bodies = dso_local global [5 x %struct.planet] [%struct.planet { double 0.000000e+00, double 0.000000e+00, double 0.000000e+00, double 0.000000e+00, double 0.000000e+00, double 0.000000e+00, double f0x4043BD3CC9BE45DE }, %struct.planet { double f0x40135DA0343CD92C, double f0xBFF290ABC01FDB7C, double f0xBFBA86F96C25EBF0, double f0x3FE367069B93CCBC, double f0x40067EF2F57D949B, double f0xBF99D2D79A5A0715, double f0x3FA34C95D9AB33D8 }, %struct.planet { double f0x4020AFCDC332CA67, double f0x40107FCB31DE01B0, double f0xBFD9D353E1EB467C, double f0xBFF02C21B8879442, double f0x3FFD35E9BF1F8F13, double f0x3F813C485F1123B4, double f0x3F871D490D07C637 }, %struct.planet { double f0x4029C9EACEA7D9CF, double f0xC02E38E8D626667E, double f0xBFCC9557BE257DA0, double f0x3FF1531CA9911BEF, double f0x3FEBCC7F3E54BBC5, double f0xBF862F6BFAF23E7C, double f0x3F5C3DD29CF41EB3 }, %struct.planet { double f0x402EC267A905572A, double f0xC039EB5833C8A220, double f0x3FC6F1F393ABE540, double f0x3FEF54B61659BC4A, double f0x3FE307C631C4FBA3, double f0xBFA1CB88587665F6, double f0x3F60A8F3531799AC }], align 16, !dbg !0
@.str = private unnamed_addr constant [6 x i8] c"%.9f\0A\00", align 1, !dbg !5

; Function Attrs: noinline nounwind uwtable
define dso_local void @advance(i32 noundef %0, ptr noundef %1, double noundef %2) #0 !dbg !31 {
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca double, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca ptr, align 8
  %10 = alloca ptr, align 8
  %11 = alloca double, align 8
  %12 = alloca double, align 8
  %13 = alloca double, align 8
  %14 = alloca double, align 8
  %15 = alloca double, align 8
  %16 = alloca ptr, align 8
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !37, !DIExpression(), !38)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !39, !DIExpression(), !40)
  store double %2, ptr %6, align 8
    #dbg_declare(ptr %6, !41, !DIExpression(), !42)
    #dbg_declare(ptr %7, !43, !DIExpression(), !44)
    #dbg_declare(ptr %8, !45, !DIExpression(), !46)
  store i32 0, ptr %7, align 4, !dbg !47
  br label %17, !dbg !49

17:                                               ; preds = %142, %3
  %18 = load i32, ptr %7, align 4, !dbg !50
  %19 = load i32, ptr %4, align 4, !dbg !52
  %20 = icmp slt i32 %18, %19, !dbg !53
  br i1 %20, label %21, label %145, !dbg !54

21:                                               ; preds = %17
    #dbg_declare(ptr %9, !55, !DIExpression(), !57)
  %22 = load ptr, ptr %5, align 8, !dbg !58
  %23 = load i32, ptr %7, align 4, !dbg !59
  %24 = sext i32 %23 to i64, !dbg !58
  %25 = getelementptr inbounds %struct.planet, ptr %22, i64 %24, !dbg !58
  store ptr %25, ptr %9, align 8, !dbg !57
  %26 = load i32, ptr %7, align 4, !dbg !60
  %27 = add nsw i32 %26, 1, !dbg !62
  store i32 %27, ptr %8, align 4, !dbg !63
  br label %28, !dbg !64

28:                                               ; preds = %138, %21
  %29 = load i32, ptr %8, align 4, !dbg !65
  %30 = load i32, ptr %4, align 4, !dbg !67
  %31 = icmp slt i32 %29, %30, !dbg !68
  br i1 %31, label %32, label %141, !dbg !69

32:                                               ; preds = %28
    #dbg_declare(ptr %10, !70, !DIExpression(), !72)
  %33 = load ptr, ptr %5, align 8, !dbg !73
  %34 = load i32, ptr %8, align 4, !dbg !74
  %35 = sext i32 %34 to i64, !dbg !73
  %36 = getelementptr inbounds %struct.planet, ptr %33, i64 %35, !dbg !73
  store ptr %36, ptr %10, align 8, !dbg !72
    #dbg_declare(ptr %11, !75, !DIExpression(), !76)
  %37 = load ptr, ptr %9, align 8, !dbg !77
  %38 = getelementptr inbounds nuw %struct.planet, ptr %37, i32 0, i32 0, !dbg !78
  %39 = load double, ptr %38, align 8, !dbg !78
  %40 = load ptr, ptr %10, align 8, !dbg !79
  %41 = getelementptr inbounds nuw %struct.planet, ptr %40, i32 0, i32 0, !dbg !80
  %42 = load double, ptr %41, align 8, !dbg !80
  %43 = fsub double %39, %42, !dbg !81
  store double %43, ptr %11, align 8, !dbg !76
    #dbg_declare(ptr %12, !82, !DIExpression(), !83)
  %44 = load ptr, ptr %9, align 8, !dbg !84
  %45 = getelementptr inbounds nuw %struct.planet, ptr %44, i32 0, i32 1, !dbg !85
  %46 = load double, ptr %45, align 8, !dbg !85
  %47 = load ptr, ptr %10, align 8, !dbg !86
  %48 = getelementptr inbounds nuw %struct.planet, ptr %47, i32 0, i32 1, !dbg !87
  %49 = load double, ptr %48, align 8, !dbg !87
  %50 = fsub double %46, %49, !dbg !88
  store double %50, ptr %12, align 8, !dbg !83
    #dbg_declare(ptr %13, !89, !DIExpression(), !90)
  %51 = load ptr, ptr %9, align 8, !dbg !91
  %52 = getelementptr inbounds nuw %struct.planet, ptr %51, i32 0, i32 2, !dbg !92
  %53 = load double, ptr %52, align 8, !dbg !92
  %54 = load ptr, ptr %10, align 8, !dbg !93
  %55 = getelementptr inbounds nuw %struct.planet, ptr %54, i32 0, i32 2, !dbg !94
  %56 = load double, ptr %55, align 8, !dbg !94
  %57 = fsub double %53, %56, !dbg !95
  store double %57, ptr %13, align 8, !dbg !90
    #dbg_declare(ptr %14, !96, !DIExpression(), !97)
  %58 = load double, ptr %11, align 8, !dbg !98
  %59 = load double, ptr %11, align 8, !dbg !99
  %60 = load double, ptr %12, align 8, !dbg !100
  %61 = load double, ptr %12, align 8, !dbg !101
  %62 = fmul double %60, %61, !dbg !102
  %63 = call double @llvm.fmuladd.f64(double %58, double %59, double %62), !dbg !103
  %64 = load double, ptr %13, align 8, !dbg !104
  %65 = load double, ptr %13, align 8, !dbg !105
  %66 = call double @llvm.fmuladd.f64(double %64, double %65, double %63), !dbg !106
  %67 = call double @sqrt(double noundef %66) #4, !dbg !107
  store double %67, ptr %14, align 8, !dbg !97
    #dbg_declare(ptr %15, !108, !DIExpression(), !109)
  %68 = load double, ptr %6, align 8, !dbg !110
  %69 = load double, ptr %14, align 8, !dbg !111
  %70 = load double, ptr %14, align 8, !dbg !112
  %71 = fmul double %69, %70, !dbg !113
  %72 = load double, ptr %14, align 8, !dbg !114
  %73 = fmul double %71, %72, !dbg !115
  %74 = fdiv double %68, %73, !dbg !116
  store double %74, ptr %15, align 8, !dbg !109
  %75 = load double, ptr %11, align 8, !dbg !117
  %76 = load ptr, ptr %10, align 8, !dbg !118
  %77 = getelementptr inbounds nuw %struct.planet, ptr %76, i32 0, i32 6, !dbg !119
  %78 = load double, ptr %77, align 8, !dbg !119
  %79 = fmul double %75, %78, !dbg !120
  %80 = load double, ptr %15, align 8, !dbg !121
  %81 = load ptr, ptr %9, align 8, !dbg !122
  %82 = getelementptr inbounds nuw %struct.planet, ptr %81, i32 0, i32 3, !dbg !123
  %83 = load double, ptr %82, align 8, !dbg !124
  %84 = fneg double %79, !dbg !124
  %85 = call double @llvm.fmuladd.f64(double %84, double %80, double %83), !dbg !124
  store double %85, ptr %82, align 8, !dbg !124
  %86 = load double, ptr %12, align 8, !dbg !125
  %87 = load ptr, ptr %10, align 8, !dbg !126
  %88 = getelementptr inbounds nuw %struct.planet, ptr %87, i32 0, i32 6, !dbg !127
  %89 = load double, ptr %88, align 8, !dbg !127
  %90 = fmul double %86, %89, !dbg !128
  %91 = load double, ptr %15, align 8, !dbg !129
  %92 = load ptr, ptr %9, align 8, !dbg !130
  %93 = getelementptr inbounds nuw %struct.planet, ptr %92, i32 0, i32 4, !dbg !131
  %94 = load double, ptr %93, align 8, !dbg !132
  %95 = fneg double %90, !dbg !132
  %96 = call double @llvm.fmuladd.f64(double %95, double %91, double %94), !dbg !132
  store double %96, ptr %93, align 8, !dbg !132
  %97 = load double, ptr %13, align 8, !dbg !133
  %98 = load ptr, ptr %10, align 8, !dbg !134
  %99 = getelementptr inbounds nuw %struct.planet, ptr %98, i32 0, i32 6, !dbg !135
  %100 = load double, ptr %99, align 8, !dbg !135
  %101 = fmul double %97, %100, !dbg !136
  %102 = load double, ptr %15, align 8, !dbg !137
  %103 = load ptr, ptr %9, align 8, !dbg !138
  %104 = getelementptr inbounds nuw %struct.planet, ptr %103, i32 0, i32 5, !dbg !139
  %105 = load double, ptr %104, align 8, !dbg !140
  %106 = fneg double %101, !dbg !140
  %107 = call double @llvm.fmuladd.f64(double %106, double %102, double %105), !dbg !140
  store double %107, ptr %104, align 8, !dbg !140
  %108 = load double, ptr %11, align 8, !dbg !141
  %109 = load ptr, ptr %9, align 8, !dbg !142
  %110 = getelementptr inbounds nuw %struct.planet, ptr %109, i32 0, i32 6, !dbg !143
  %111 = load double, ptr %110, align 8, !dbg !143
  %112 = fmul double %108, %111, !dbg !144
  %113 = load double, ptr %15, align 8, !dbg !145
  %114 = load ptr, ptr %10, align 8, !dbg !146
  %115 = getelementptr inbounds nuw %struct.planet, ptr %114, i32 0, i32 3, !dbg !147
  %116 = load double, ptr %115, align 8, !dbg !148
  %117 = call double @llvm.fmuladd.f64(double %112, double %113, double %116), !dbg !148
  store double %117, ptr %115, align 8, !dbg !148
  %118 = load double, ptr %12, align 8, !dbg !149
  %119 = load ptr, ptr %9, align 8, !dbg !150
  %120 = getelementptr inbounds nuw %struct.planet, ptr %119, i32 0, i32 6, !dbg !151
  %121 = load double, ptr %120, align 8, !dbg !151
  %122 = fmul double %118, %121, !dbg !152
  %123 = load double, ptr %15, align 8, !dbg !153
  %124 = load ptr, ptr %10, align 8, !dbg !154
  %125 = getelementptr inbounds nuw %struct.planet, ptr %124, i32 0, i32 4, !dbg !155
  %126 = load double, ptr %125, align 8, !dbg !156
  %127 = call double @llvm.fmuladd.f64(double %122, double %123, double %126), !dbg !156
  store double %127, ptr %125, align 8, !dbg !156
  %128 = load double, ptr %13, align 8, !dbg !157
  %129 = load ptr, ptr %9, align 8, !dbg !158
  %130 = getelementptr inbounds nuw %struct.planet, ptr %129, i32 0, i32 6, !dbg !159
  %131 = load double, ptr %130, align 8, !dbg !159
  %132 = fmul double %128, %131, !dbg !160
  %133 = load double, ptr %15, align 8, !dbg !161
  %134 = load ptr, ptr %10, align 8, !dbg !162
  %135 = getelementptr inbounds nuw %struct.planet, ptr %134, i32 0, i32 5, !dbg !163
  %136 = load double, ptr %135, align 8, !dbg !164
  %137 = call double @llvm.fmuladd.f64(double %132, double %133, double %136), !dbg !164
  store double %137, ptr %135, align 8, !dbg !164
  br label %138, !dbg !165

138:                                              ; preds = %32
  %139 = load i32, ptr %8, align 4, !dbg !166
  %140 = add nsw i32 %139, 1, !dbg !166
  store i32 %140, ptr %8, align 4, !dbg !166
  br label %28, !dbg !167, !llvm.loop !168

141:                                              ; preds = %28
  br label %142, !dbg !171

142:                                              ; preds = %141
  %143 = load i32, ptr %7, align 4, !dbg !172
  %144 = add nsw i32 %143, 1, !dbg !172
  store i32 %144, ptr %7, align 4, !dbg !172
  br label %17, !dbg !173, !llvm.loop !174

145:                                              ; preds = %17
  store i32 0, ptr %7, align 4, !dbg !176
  br label %146, !dbg !178

146:                                              ; preds = %179, %145
  %147 = load i32, ptr %7, align 4, !dbg !179
  %148 = load i32, ptr %4, align 4, !dbg !181
  %149 = icmp slt i32 %147, %148, !dbg !182
  br i1 %149, label %150, label %182, !dbg !183

150:                                              ; preds = %146
    #dbg_declare(ptr %16, !184, !DIExpression(), !186)
  %151 = load ptr, ptr %5, align 8, !dbg !187
  %152 = load i32, ptr %7, align 4, !dbg !188
  %153 = sext i32 %152 to i64, !dbg !187
  %154 = getelementptr inbounds %struct.planet, ptr %151, i64 %153, !dbg !187
  store ptr %154, ptr %16, align 8, !dbg !186
  %155 = load double, ptr %6, align 8, !dbg !189
  %156 = load ptr, ptr %16, align 8, !dbg !190
  %157 = getelementptr inbounds nuw %struct.planet, ptr %156, i32 0, i32 3, !dbg !191
  %158 = load double, ptr %157, align 8, !dbg !191
  %159 = load ptr, ptr %16, align 8, !dbg !192
  %160 = getelementptr inbounds nuw %struct.planet, ptr %159, i32 0, i32 0, !dbg !193
  %161 = load double, ptr %160, align 8, !dbg !194
  %162 = call double @llvm.fmuladd.f64(double %155, double %158, double %161), !dbg !194
  store double %162, ptr %160, align 8, !dbg !194
  %163 = load double, ptr %6, align 8, !dbg !195
  %164 = load ptr, ptr %16, align 8, !dbg !196
  %165 = getelementptr inbounds nuw %struct.planet, ptr %164, i32 0, i32 4, !dbg !197
  %166 = load double, ptr %165, align 8, !dbg !197
  %167 = load ptr, ptr %16, align 8, !dbg !198
  %168 = getelementptr inbounds nuw %struct.planet, ptr %167, i32 0, i32 1, !dbg !199
  %169 = load double, ptr %168, align 8, !dbg !200
  %170 = call double @llvm.fmuladd.f64(double %163, double %166, double %169), !dbg !200
  store double %170, ptr %168, align 8, !dbg !200
  %171 = load double, ptr %6, align 8, !dbg !201
  %172 = load ptr, ptr %16, align 8, !dbg !202
  %173 = getelementptr inbounds nuw %struct.planet, ptr %172, i32 0, i32 5, !dbg !203
  %174 = load double, ptr %173, align 8, !dbg !203
  %175 = load ptr, ptr %16, align 8, !dbg !204
  %176 = getelementptr inbounds nuw %struct.planet, ptr %175, i32 0, i32 2, !dbg !205
  %177 = load double, ptr %176, align 8, !dbg !206
  %178 = call double @llvm.fmuladd.f64(double %171, double %174, double %177), !dbg !206
  store double %178, ptr %176, align 8, !dbg !206
  br label %179, !dbg !207

179:                                              ; preds = %150
  %180 = load i32, ptr %7, align 4, !dbg !208
  %181 = add nsw i32 %180, 1, !dbg !208
  store i32 %181, ptr %7, align 4, !dbg !208
  br label %146, !dbg !209, !llvm.loop !210

182:                                              ; preds = %146
  ret void, !dbg !212
}

; Function Attrs: nounwind
declare double @sqrt(double noundef) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #2

; Function Attrs: noinline nounwind uwtable
define dso_local double @energy(i32 noundef %0, ptr noundef %1) #0 !dbg !213 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca double, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca ptr, align 8
  %10 = alloca double, align 8
  %11 = alloca double, align 8
  %12 = alloca double, align 8
  %13 = alloca double, align 8
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !216, !DIExpression(), !217)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !218, !DIExpression(), !219)
    #dbg_declare(ptr %5, !220, !DIExpression(), !221)
    #dbg_declare(ptr %6, !222, !DIExpression(), !223)
    #dbg_declare(ptr %7, !224, !DIExpression(), !225)
  store double 0.000000e+00, ptr %5, align 8, !dbg !226
  store i32 0, ptr %6, align 4, !dbg !227
  br label %14, !dbg !229

14:                                               ; preds = %107, %2
  %15 = load i32, ptr %6, align 4, !dbg !230
  %16 = load i32, ptr %3, align 4, !dbg !232
  %17 = icmp slt i32 %15, %16, !dbg !233
  br i1 %17, label %18, label %110, !dbg !234

18:                                               ; preds = %14
    #dbg_declare(ptr %8, !235, !DIExpression(), !237)
  %19 = load ptr, ptr %4, align 8, !dbg !238
  %20 = load i32, ptr %6, align 4, !dbg !239
  %21 = sext i32 %20 to i64, !dbg !238
  %22 = getelementptr inbounds %struct.planet, ptr %19, i64 %21, !dbg !238
  store ptr %22, ptr %8, align 8, !dbg !237
  %23 = load ptr, ptr %8, align 8, !dbg !240
  %24 = getelementptr inbounds nuw %struct.planet, ptr %23, i32 0, i32 6, !dbg !241
  %25 = load double, ptr %24, align 8, !dbg !241
  %26 = fmul double 5.000000e-01, %25, !dbg !242
  %27 = load ptr, ptr %8, align 8, !dbg !243
  %28 = getelementptr inbounds nuw %struct.planet, ptr %27, i32 0, i32 3, !dbg !244
  %29 = load double, ptr %28, align 8, !dbg !244
  %30 = load ptr, ptr %8, align 8, !dbg !245
  %31 = getelementptr inbounds nuw %struct.planet, ptr %30, i32 0, i32 3, !dbg !246
  %32 = load double, ptr %31, align 8, !dbg !246
  %33 = load ptr, ptr %8, align 8, !dbg !247
  %34 = getelementptr inbounds nuw %struct.planet, ptr %33, i32 0, i32 4, !dbg !248
  %35 = load double, ptr %34, align 8, !dbg !248
  %36 = load ptr, ptr %8, align 8, !dbg !249
  %37 = getelementptr inbounds nuw %struct.planet, ptr %36, i32 0, i32 4, !dbg !250
  %38 = load double, ptr %37, align 8, !dbg !250
  %39 = fmul double %35, %38, !dbg !251
  %40 = call double @llvm.fmuladd.f64(double %29, double %32, double %39), !dbg !252
  %41 = load ptr, ptr %8, align 8, !dbg !253
  %42 = getelementptr inbounds nuw %struct.planet, ptr %41, i32 0, i32 5, !dbg !254
  %43 = load double, ptr %42, align 8, !dbg !254
  %44 = load ptr, ptr %8, align 8, !dbg !255
  %45 = getelementptr inbounds nuw %struct.planet, ptr %44, i32 0, i32 5, !dbg !256
  %46 = load double, ptr %45, align 8, !dbg !256
  %47 = call double @llvm.fmuladd.f64(double %43, double %46, double %40), !dbg !257
  %48 = load double, ptr %5, align 8, !dbg !258
  %49 = call double @llvm.fmuladd.f64(double %26, double %47, double %48), !dbg !258
  store double %49, ptr %5, align 8, !dbg !258
  %50 = load i32, ptr %6, align 4, !dbg !259
  %51 = add nsw i32 %50, 1, !dbg !261
  store i32 %51, ptr %7, align 4, !dbg !262
  br label %52, !dbg !263

52:                                               ; preds = %103, %18
  %53 = load i32, ptr %7, align 4, !dbg !264
  %54 = load i32, ptr %3, align 4, !dbg !266
  %55 = icmp slt i32 %53, %54, !dbg !267
  br i1 %55, label %56, label %106, !dbg !268

56:                                               ; preds = %52
    #dbg_declare(ptr %9, !269, !DIExpression(), !271)
  %57 = load ptr, ptr %4, align 8, !dbg !272
  %58 = load i32, ptr %7, align 4, !dbg !273
  %59 = sext i32 %58 to i64, !dbg !272
  %60 = getelementptr inbounds %struct.planet, ptr %57, i64 %59, !dbg !272
  store ptr %60, ptr %9, align 8, !dbg !271
    #dbg_declare(ptr %10, !274, !DIExpression(), !275)
  %61 = load ptr, ptr %8, align 8, !dbg !276
  %62 = getelementptr inbounds nuw %struct.planet, ptr %61, i32 0, i32 0, !dbg !277
  %63 = load double, ptr %62, align 8, !dbg !277
  %64 = load ptr, ptr %9, align 8, !dbg !278
  %65 = getelementptr inbounds nuw %struct.planet, ptr %64, i32 0, i32 0, !dbg !279
  %66 = load double, ptr %65, align 8, !dbg !279
  %67 = fsub double %63, %66, !dbg !280
  store double %67, ptr %10, align 8, !dbg !275
    #dbg_declare(ptr %11, !281, !DIExpression(), !282)
  %68 = load ptr, ptr %8, align 8, !dbg !283
  %69 = getelementptr inbounds nuw %struct.planet, ptr %68, i32 0, i32 1, !dbg !284
  %70 = load double, ptr %69, align 8, !dbg !284
  %71 = load ptr, ptr %9, align 8, !dbg !285
  %72 = getelementptr inbounds nuw %struct.planet, ptr %71, i32 0, i32 1, !dbg !286
  %73 = load double, ptr %72, align 8, !dbg !286
  %74 = fsub double %70, %73, !dbg !287
  store double %74, ptr %11, align 8, !dbg !282
    #dbg_declare(ptr %12, !288, !DIExpression(), !289)
  %75 = load ptr, ptr %8, align 8, !dbg !290
  %76 = getelementptr inbounds nuw %struct.planet, ptr %75, i32 0, i32 2, !dbg !291
  %77 = load double, ptr %76, align 8, !dbg !291
  %78 = load ptr, ptr %9, align 8, !dbg !292
  %79 = getelementptr inbounds nuw %struct.planet, ptr %78, i32 0, i32 2, !dbg !293
  %80 = load double, ptr %79, align 8, !dbg !293
  %81 = fsub double %77, %80, !dbg !294
  store double %81, ptr %12, align 8, !dbg !289
    #dbg_declare(ptr %13, !295, !DIExpression(), !296)
  %82 = load double, ptr %10, align 8, !dbg !297
  %83 = load double, ptr %10, align 8, !dbg !298
  %84 = load double, ptr %11, align 8, !dbg !299
  %85 = load double, ptr %11, align 8, !dbg !300
  %86 = fmul double %84, %85, !dbg !301
  %87 = call double @llvm.fmuladd.f64(double %82, double %83, double %86), !dbg !302
  %88 = load double, ptr %12, align 8, !dbg !303
  %89 = load double, ptr %12, align 8, !dbg !304
  %90 = call double @llvm.fmuladd.f64(double %88, double %89, double %87), !dbg !305
  %91 = call double @sqrt(double noundef %90) #4, !dbg !306
  store double %91, ptr %13, align 8, !dbg !296
  %92 = load ptr, ptr %8, align 8, !dbg !307
  %93 = getelementptr inbounds nuw %struct.planet, ptr %92, i32 0, i32 6, !dbg !308
  %94 = load double, ptr %93, align 8, !dbg !308
  %95 = load ptr, ptr %9, align 8, !dbg !309
  %96 = getelementptr inbounds nuw %struct.planet, ptr %95, i32 0, i32 6, !dbg !310
  %97 = load double, ptr %96, align 8, !dbg !310
  %98 = fmul double %94, %97, !dbg !311
  %99 = load double, ptr %13, align 8, !dbg !312
  %100 = fdiv double %98, %99, !dbg !313
  %101 = load double, ptr %5, align 8, !dbg !314
  %102 = fsub double %101, %100, !dbg !314
  store double %102, ptr %5, align 8, !dbg !314
  br label %103, !dbg !315

103:                                              ; preds = %56
  %104 = load i32, ptr %7, align 4, !dbg !316
  %105 = add nsw i32 %104, 1, !dbg !316
  store i32 %105, ptr %7, align 4, !dbg !316
  br label %52, !dbg !317, !llvm.loop !318

106:                                              ; preds = %52
  br label %107, !dbg !320

107:                                              ; preds = %106
  %108 = load i32, ptr %6, align 4, !dbg !321
  %109 = add nsw i32 %108, 1, !dbg !321
  store i32 %109, ptr %6, align 4, !dbg !321
  br label %14, !dbg !322, !llvm.loop !323

110:                                              ; preds = %14
  %111 = load double, ptr %5, align 8, !dbg !325
  ret double %111, !dbg !326
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @offset_momentum(i32 noundef %0, ptr noundef %1) #0 !dbg !327 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  %7 = alloca double, align 8
  %8 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
    #dbg_declare(ptr %3, !330, !DIExpression(), !331)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !332, !DIExpression(), !333)
    #dbg_declare(ptr %5, !334, !DIExpression(), !335)
  store double 0.000000e+00, ptr %5, align 8, !dbg !335
    #dbg_declare(ptr %6, !336, !DIExpression(), !337)
  store double 0.000000e+00, ptr %6, align 8, !dbg !337
    #dbg_declare(ptr %7, !338, !DIExpression(), !339)
  store double 0.000000e+00, ptr %7, align 8, !dbg !339
    #dbg_declare(ptr %8, !340, !DIExpression(), !341)
  store i32 0, ptr %8, align 4, !dbg !342
  br label %9, !dbg !344

9:                                                ; preds = %56, %2
  %10 = load i32, ptr %8, align 4, !dbg !345
  %11 = load i32, ptr %3, align 4, !dbg !347
  %12 = icmp slt i32 %10, %11, !dbg !348
  br i1 %12, label %13, label %59, !dbg !349

13:                                               ; preds = %9
  %14 = load ptr, ptr %4, align 8, !dbg !350
  %15 = load i32, ptr %8, align 4, !dbg !352
  %16 = sext i32 %15 to i64, !dbg !350
  %17 = getelementptr inbounds %struct.planet, ptr %14, i64 %16, !dbg !350
  %18 = getelementptr inbounds nuw %struct.planet, ptr %17, i32 0, i32 3, !dbg !353
  %19 = load double, ptr %18, align 8, !dbg !353
  %20 = load ptr, ptr %4, align 8, !dbg !354
  %21 = load i32, ptr %8, align 4, !dbg !355
  %22 = sext i32 %21 to i64, !dbg !354
  %23 = getelementptr inbounds %struct.planet, ptr %20, i64 %22, !dbg !354
  %24 = getelementptr inbounds nuw %struct.planet, ptr %23, i32 0, i32 6, !dbg !356
  %25 = load double, ptr %24, align 8, !dbg !356
  %26 = load double, ptr %5, align 8, !dbg !357
  %27 = call double @llvm.fmuladd.f64(double %19, double %25, double %26), !dbg !357
  store double %27, ptr %5, align 8, !dbg !357
  %28 = load ptr, ptr %4, align 8, !dbg !358
  %29 = load i32, ptr %8, align 4, !dbg !359
  %30 = sext i32 %29 to i64, !dbg !358
  %31 = getelementptr inbounds %struct.planet, ptr %28, i64 %30, !dbg !358
  %32 = getelementptr inbounds nuw %struct.planet, ptr %31, i32 0, i32 4, !dbg !360
  %33 = load double, ptr %32, align 8, !dbg !360
  %34 = load ptr, ptr %4, align 8, !dbg !361
  %35 = load i32, ptr %8, align 4, !dbg !362
  %36 = sext i32 %35 to i64, !dbg !361
  %37 = getelementptr inbounds %struct.planet, ptr %34, i64 %36, !dbg !361
  %38 = getelementptr inbounds nuw %struct.planet, ptr %37, i32 0, i32 6, !dbg !363
  %39 = load double, ptr %38, align 8, !dbg !363
  %40 = load double, ptr %6, align 8, !dbg !364
  %41 = call double @llvm.fmuladd.f64(double %33, double %39, double %40), !dbg !364
  store double %41, ptr %6, align 8, !dbg !364
  %42 = load ptr, ptr %4, align 8, !dbg !365
  %43 = load i32, ptr %8, align 4, !dbg !366
  %44 = sext i32 %43 to i64, !dbg !365
  %45 = getelementptr inbounds %struct.planet, ptr %42, i64 %44, !dbg !365
  %46 = getelementptr inbounds nuw %struct.planet, ptr %45, i32 0, i32 5, !dbg !367
  %47 = load double, ptr %46, align 8, !dbg !367
  %48 = load ptr, ptr %4, align 8, !dbg !368
  %49 = load i32, ptr %8, align 4, !dbg !369
  %50 = sext i32 %49 to i64, !dbg !368
  %51 = getelementptr inbounds %struct.planet, ptr %48, i64 %50, !dbg !368
  %52 = getelementptr inbounds nuw %struct.planet, ptr %51, i32 0, i32 6, !dbg !370
  %53 = load double, ptr %52, align 8, !dbg !370
  %54 = load double, ptr %7, align 8, !dbg !371
  %55 = call double @llvm.fmuladd.f64(double %47, double %53, double %54), !dbg !371
  store double %55, ptr %7, align 8, !dbg !371
  br label %56, !dbg !372

56:                                               ; preds = %13
  %57 = load i32, ptr %8, align 4, !dbg !373
  %58 = add nsw i32 %57, 1, !dbg !373
  store i32 %58, ptr %8, align 4, !dbg !373
  br label %9, !dbg !374, !llvm.loop !375

59:                                               ; preds = %9
  %60 = load double, ptr %5, align 8, !dbg !377
  %61 = fneg double %60, !dbg !378
  %62 = fdiv double %61, f0x4043BD3CC9BE45DE, !dbg !379
  %63 = load ptr, ptr %4, align 8, !dbg !380
  %64 = getelementptr inbounds %struct.planet, ptr %63, i64 0, !dbg !380
  %65 = getelementptr inbounds nuw %struct.planet, ptr %64, i32 0, i32 3, !dbg !381
  store double %62, ptr %65, align 8, !dbg !382
  %66 = load double, ptr %6, align 8, !dbg !383
  %67 = fneg double %66, !dbg !384
  %68 = fdiv double %67, f0x4043BD3CC9BE45DE, !dbg !385
  %69 = load ptr, ptr %4, align 8, !dbg !386
  %70 = getelementptr inbounds %struct.planet, ptr %69, i64 0, !dbg !386
  %71 = getelementptr inbounds nuw %struct.planet, ptr %70, i32 0, i32 4, !dbg !387
  store double %68, ptr %71, align 8, !dbg !388
  %72 = load double, ptr %7, align 8, !dbg !389
  %73 = fneg double %72, !dbg !390
  %74 = fdiv double %73, f0x4043BD3CC9BE45DE, !dbg !391
  %75 = load ptr, ptr %4, align 8, !dbg !392
  %76 = getelementptr inbounds %struct.planet, ptr %75, i64 0, !dbg !392
  %77 = getelementptr inbounds nuw %struct.planet, ptr %76, i32 0, i32 5, !dbg !393
  store double %74, ptr %77, align 8, !dbg !394
  ret void, !dbg !395
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !396 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !401, !DIExpression(), !402)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !403, !DIExpression(), !404)
    #dbg_declare(ptr %6, !405, !DIExpression(), !406)
  store i32 5000000, ptr %6, align 4, !dbg !406
    #dbg_declare(ptr %7, !407, !DIExpression(), !408)
  call void @offset_momentum(i32 noundef 5, ptr noundef @bodies), !dbg !409
  %8 = call double @energy(i32 noundef 5, ptr noundef @bodies), !dbg !410
  %9 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %8), !dbg !411
  store i32 1, ptr %7, align 4, !dbg !412
  br label %10, !dbg !414

10:                                               ; preds = %15, %2
  %11 = load i32, ptr %7, align 4, !dbg !415
  %12 = load i32, ptr %6, align 4, !dbg !417
  %13 = icmp sle i32 %11, %12, !dbg !418
  br i1 %13, label %14, label %18, !dbg !419

14:                                               ; preds = %10
  call void @advance(i32 noundef 5, ptr noundef @bodies, double noundef 1.000000e-02), !dbg !420
  br label %15, !dbg !420

15:                                               ; preds = %14
  %16 = load i32, ptr %7, align 4, !dbg !421
  %17 = add nsw i32 %16, 1, !dbg !421
  store i32 %17, ptr %7, align 4, !dbg !421
  br label %10, !dbg !422, !llvm.loop !423

18:                                               ; preds = %10
  %19 = call double @energy(i32 noundef 5, ptr noundef @bodies), !dbg !425
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %19), !dbg !426
  ret i32 0, !dbg !427
}

declare i32 @printf(ptr noundef, ...) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!24, !25, !26, !27, !28, !29}
!llvm.ident = !{!30}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "bodies", scope: !2, file: !3, line: 88, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/BenchmarkGame/n-body.c", directory: ".", checksumkind: CSK_MD5, checksum: "6aa85ab4e24871c0729366fd616dde31")
!4 = !{!0, !5}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 136, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 48, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 6)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !12, size: 2240, elements: !22)
!12 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "planet", file: !3, line: 17, size: 448, elements: !13)
!13 = !{!14, !16, !17, !18, !19, !20, !21}
!14 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !12, file: !3, line: 18, baseType: !15, size: 64)
!15 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!16 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !12, file: !3, line: 18, baseType: !15, size: 64, offset: 64)
!17 = !DIDerivedType(tag: DW_TAG_member, name: "z", scope: !12, file: !3, line: 18, baseType: !15, size: 64, offset: 128)
!18 = !DIDerivedType(tag: DW_TAG_member, name: "vx", scope: !12, file: !3, line: 19, baseType: !15, size: 64, offset: 192)
!19 = !DIDerivedType(tag: DW_TAG_member, name: "vy", scope: !12, file: !3, line: 19, baseType: !15, size: 64, offset: 256)
!20 = !DIDerivedType(tag: DW_TAG_member, name: "vz", scope: !12, file: !3, line: 19, baseType: !15, size: 64, offset: 320)
!21 = !DIDerivedType(tag: DW_TAG_member, name: "mass", scope: !12, file: !3, line: 20, baseType: !15, size: 64, offset: 384)
!22 = !{!23}
!23 = !DISubrange(count: 5)
!24 = !{i32 7, !"Dwarf Version", i32 5}
!25 = !{i32 2, !"Debug Info Version", i32 3}
!26 = !{i32 8, !"PIC Level", i32 2}
!27 = !{i32 7, !"PIE Level", i32 2}
!28 = !{i32 7, !"uwtable", i32 2}
!29 = !{i32 7, !"frame-pointer", i32 2}
!30 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!31 = distinct !DISubprogram(name: "advance", scope: !3, file: !3, line: 23, type: !32, scopeLine: 24, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !36)
!32 = !DISubroutineType(types: !33)
!33 = !{null, !34, !35, !15}
!34 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !12, size: 64)
!36 = !{}
!37 = !DILocalVariable(name: "nbodies", arg: 1, scope: !31, file: !3, line: 23, type: !34)
!38 = !DILocation(line: 23, column: 18, scope: !31)
!39 = !DILocalVariable(name: "bodies", arg: 2, scope: !31, file: !3, line: 23, type: !35)
!40 = !DILocation(line: 23, column: 43, scope: !31)
!41 = !DILocalVariable(name: "dt", arg: 3, scope: !31, file: !3, line: 23, type: !15)
!42 = !DILocation(line: 23, column: 58, scope: !31)
!43 = !DILocalVariable(name: "i", scope: !31, file: !3, line: 25, type: !34)
!44 = !DILocation(line: 25, column: 7, scope: !31)
!45 = !DILocalVariable(name: "j", scope: !31, file: !3, line: 25, type: !34)
!46 = !DILocation(line: 25, column: 10, scope: !31)
!47 = !DILocation(line: 27, column: 10, scope: !48)
!48 = distinct !DILexicalBlock(scope: !31, file: !3, line: 27, column: 3)
!49 = !DILocation(line: 27, column: 8, scope: !48)
!50 = !DILocation(line: 27, column: 15, scope: !51)
!51 = distinct !DILexicalBlock(scope: !48, file: !3, line: 27, column: 3)
!52 = !DILocation(line: 27, column: 19, scope: !51)
!53 = !DILocation(line: 27, column: 17, scope: !51)
!54 = !DILocation(line: 27, column: 3, scope: !48)
!55 = !DILocalVariable(name: "b", scope: !56, file: !3, line: 28, type: !35)
!56 = distinct !DILexicalBlock(scope: !51, file: !3, line: 27, column: 33)
!57 = !DILocation(line: 28, column: 21, scope: !56)
!58 = !DILocation(line: 28, column: 27, scope: !56)
!59 = !DILocation(line: 28, column: 34, scope: !56)
!60 = !DILocation(line: 29, column: 14, scope: !61)
!61 = distinct !DILexicalBlock(scope: !56, file: !3, line: 29, column: 5)
!62 = !DILocation(line: 29, column: 16, scope: !61)
!63 = !DILocation(line: 29, column: 12, scope: !61)
!64 = !DILocation(line: 29, column: 10, scope: !61)
!65 = !DILocation(line: 29, column: 21, scope: !66)
!66 = distinct !DILexicalBlock(scope: !61, file: !3, line: 29, column: 5)
!67 = !DILocation(line: 29, column: 25, scope: !66)
!68 = !DILocation(line: 29, column: 23, scope: !66)
!69 = !DILocation(line: 29, column: 5, scope: !61)
!70 = !DILocalVariable(name: "b2", scope: !71, file: !3, line: 30, type: !35)
!71 = distinct !DILexicalBlock(scope: !66, file: !3, line: 29, column: 39)
!72 = !DILocation(line: 30, column: 23, scope: !71)
!73 = !DILocation(line: 30, column: 30, scope: !71)
!74 = !DILocation(line: 30, column: 37, scope: !71)
!75 = !DILocalVariable(name: "dx", scope: !71, file: !3, line: 31, type: !15)
!76 = !DILocation(line: 31, column: 14, scope: !71)
!77 = !DILocation(line: 31, column: 19, scope: !71)
!78 = !DILocation(line: 31, column: 22, scope: !71)
!79 = !DILocation(line: 31, column: 26, scope: !71)
!80 = !DILocation(line: 31, column: 30, scope: !71)
!81 = !DILocation(line: 31, column: 24, scope: !71)
!82 = !DILocalVariable(name: "dy", scope: !71, file: !3, line: 32, type: !15)
!83 = !DILocation(line: 32, column: 14, scope: !71)
!84 = !DILocation(line: 32, column: 19, scope: !71)
!85 = !DILocation(line: 32, column: 22, scope: !71)
!86 = !DILocation(line: 32, column: 26, scope: !71)
!87 = !DILocation(line: 32, column: 30, scope: !71)
!88 = !DILocation(line: 32, column: 24, scope: !71)
!89 = !DILocalVariable(name: "dz", scope: !71, file: !3, line: 33, type: !15)
!90 = !DILocation(line: 33, column: 14, scope: !71)
!91 = !DILocation(line: 33, column: 19, scope: !71)
!92 = !DILocation(line: 33, column: 22, scope: !71)
!93 = !DILocation(line: 33, column: 26, scope: !71)
!94 = !DILocation(line: 33, column: 30, scope: !71)
!95 = !DILocation(line: 33, column: 24, scope: !71)
!96 = !DILocalVariable(name: "distance", scope: !71, file: !3, line: 34, type: !15)
!97 = !DILocation(line: 34, column: 14, scope: !71)
!98 = !DILocation(line: 34, column: 30, scope: !71)
!99 = !DILocation(line: 34, column: 35, scope: !71)
!100 = !DILocation(line: 34, column: 40, scope: !71)
!101 = !DILocation(line: 34, column: 45, scope: !71)
!102 = !DILocation(line: 34, column: 43, scope: !71)
!103 = !DILocation(line: 34, column: 38, scope: !71)
!104 = !DILocation(line: 34, column: 50, scope: !71)
!105 = !DILocation(line: 34, column: 55, scope: !71)
!106 = !DILocation(line: 34, column: 48, scope: !71)
!107 = !DILocation(line: 34, column: 25, scope: !71)
!108 = !DILocalVariable(name: "mag", scope: !71, file: !3, line: 35, type: !15)
!109 = !DILocation(line: 35, column: 14, scope: !71)
!110 = !DILocation(line: 35, column: 20, scope: !71)
!111 = !DILocation(line: 35, column: 26, scope: !71)
!112 = !DILocation(line: 35, column: 37, scope: !71)
!113 = !DILocation(line: 35, column: 35, scope: !71)
!114 = !DILocation(line: 35, column: 48, scope: !71)
!115 = !DILocation(line: 35, column: 46, scope: !71)
!116 = !DILocation(line: 35, column: 23, scope: !71)
!117 = !DILocation(line: 36, column: 16, scope: !71)
!118 = !DILocation(line: 36, column: 21, scope: !71)
!119 = !DILocation(line: 36, column: 25, scope: !71)
!120 = !DILocation(line: 36, column: 19, scope: !71)
!121 = !DILocation(line: 36, column: 32, scope: !71)
!122 = !DILocation(line: 36, column: 7, scope: !71)
!123 = !DILocation(line: 36, column: 10, scope: !71)
!124 = !DILocation(line: 36, column: 13, scope: !71)
!125 = !DILocation(line: 37, column: 16, scope: !71)
!126 = !DILocation(line: 37, column: 21, scope: !71)
!127 = !DILocation(line: 37, column: 25, scope: !71)
!128 = !DILocation(line: 37, column: 19, scope: !71)
!129 = !DILocation(line: 37, column: 32, scope: !71)
!130 = !DILocation(line: 37, column: 7, scope: !71)
!131 = !DILocation(line: 37, column: 10, scope: !71)
!132 = !DILocation(line: 37, column: 13, scope: !71)
!133 = !DILocation(line: 38, column: 16, scope: !71)
!134 = !DILocation(line: 38, column: 21, scope: !71)
!135 = !DILocation(line: 38, column: 25, scope: !71)
!136 = !DILocation(line: 38, column: 19, scope: !71)
!137 = !DILocation(line: 38, column: 32, scope: !71)
!138 = !DILocation(line: 38, column: 7, scope: !71)
!139 = !DILocation(line: 38, column: 10, scope: !71)
!140 = !DILocation(line: 38, column: 13, scope: !71)
!141 = !DILocation(line: 39, column: 17, scope: !71)
!142 = !DILocation(line: 39, column: 22, scope: !71)
!143 = !DILocation(line: 39, column: 25, scope: !71)
!144 = !DILocation(line: 39, column: 20, scope: !71)
!145 = !DILocation(line: 39, column: 32, scope: !71)
!146 = !DILocation(line: 39, column: 7, scope: !71)
!147 = !DILocation(line: 39, column: 11, scope: !71)
!148 = !DILocation(line: 39, column: 14, scope: !71)
!149 = !DILocation(line: 40, column: 17, scope: !71)
!150 = !DILocation(line: 40, column: 22, scope: !71)
!151 = !DILocation(line: 40, column: 25, scope: !71)
!152 = !DILocation(line: 40, column: 20, scope: !71)
!153 = !DILocation(line: 40, column: 32, scope: !71)
!154 = !DILocation(line: 40, column: 7, scope: !71)
!155 = !DILocation(line: 40, column: 11, scope: !71)
!156 = !DILocation(line: 40, column: 14, scope: !71)
!157 = !DILocation(line: 41, column: 17, scope: !71)
!158 = !DILocation(line: 41, column: 22, scope: !71)
!159 = !DILocation(line: 41, column: 25, scope: !71)
!160 = !DILocation(line: 41, column: 20, scope: !71)
!161 = !DILocation(line: 41, column: 32, scope: !71)
!162 = !DILocation(line: 41, column: 7, scope: !71)
!163 = !DILocation(line: 41, column: 11, scope: !71)
!164 = !DILocation(line: 41, column: 14, scope: !71)
!165 = !DILocation(line: 42, column: 5, scope: !71)
!166 = !DILocation(line: 29, column: 35, scope: !66)
!167 = !DILocation(line: 29, column: 5, scope: !66)
!168 = distinct !{!168, !69, !169, !170}
!169 = !DILocation(line: 42, column: 5, scope: !61)
!170 = !{!"llvm.loop.mustprogress"}
!171 = !DILocation(line: 43, column: 3, scope: !56)
!172 = !DILocation(line: 27, column: 29, scope: !51)
!173 = !DILocation(line: 27, column: 3, scope: !51)
!174 = distinct !{!174, !54, !175, !170}
!175 = !DILocation(line: 43, column: 3, scope: !48)
!176 = !DILocation(line: 44, column: 10, scope: !177)
!177 = distinct !DILexicalBlock(scope: !31, file: !3, line: 44, column: 3)
!178 = !DILocation(line: 44, column: 8, scope: !177)
!179 = !DILocation(line: 44, column: 15, scope: !180)
!180 = distinct !DILexicalBlock(scope: !177, file: !3, line: 44, column: 3)
!181 = !DILocation(line: 44, column: 19, scope: !180)
!182 = !DILocation(line: 44, column: 17, scope: !180)
!183 = !DILocation(line: 44, column: 3, scope: !177)
!184 = !DILocalVariable(name: "b", scope: !185, file: !3, line: 45, type: !35)
!185 = distinct !DILexicalBlock(scope: !180, file: !3, line: 44, column: 33)
!186 = !DILocation(line: 45, column: 21, scope: !185)
!187 = !DILocation(line: 45, column: 27, scope: !185)
!188 = !DILocation(line: 45, column: 34, scope: !185)
!189 = !DILocation(line: 46, column: 13, scope: !185)
!190 = !DILocation(line: 46, column: 18, scope: !185)
!191 = !DILocation(line: 46, column: 21, scope: !185)
!192 = !DILocation(line: 46, column: 5, scope: !185)
!193 = !DILocation(line: 46, column: 8, scope: !185)
!194 = !DILocation(line: 46, column: 10, scope: !185)
!195 = !DILocation(line: 47, column: 13, scope: !185)
!196 = !DILocation(line: 47, column: 18, scope: !185)
!197 = !DILocation(line: 47, column: 21, scope: !185)
!198 = !DILocation(line: 47, column: 5, scope: !185)
!199 = !DILocation(line: 47, column: 8, scope: !185)
!200 = !DILocation(line: 47, column: 10, scope: !185)
!201 = !DILocation(line: 48, column: 13, scope: !185)
!202 = !DILocation(line: 48, column: 18, scope: !185)
!203 = !DILocation(line: 48, column: 21, scope: !185)
!204 = !DILocation(line: 48, column: 5, scope: !185)
!205 = !DILocation(line: 48, column: 8, scope: !185)
!206 = !DILocation(line: 48, column: 10, scope: !185)
!207 = !DILocation(line: 49, column: 3, scope: !185)
!208 = !DILocation(line: 44, column: 29, scope: !180)
!209 = !DILocation(line: 44, column: 3, scope: !180)
!210 = distinct !{!210, !183, !211, !170}
!211 = !DILocation(line: 49, column: 3, scope: !177)
!212 = !DILocation(line: 50, column: 1, scope: !31)
!213 = distinct !DISubprogram(name: "energy", scope: !3, file: !3, line: 52, type: !214, scopeLine: 53, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !36)
!214 = !DISubroutineType(types: !215)
!215 = !{!15, !34, !35}
!216 = !DILocalVariable(name: "nbodies", arg: 1, scope: !213, file: !3, line: 52, type: !34)
!217 = !DILocation(line: 52, column: 19, scope: !213)
!218 = !DILocalVariable(name: "bodies", arg: 2, scope: !213, file: !3, line: 52, type: !35)
!219 = !DILocation(line: 52, column: 44, scope: !213)
!220 = !DILocalVariable(name: "e", scope: !213, file: !3, line: 54, type: !15)
!221 = !DILocation(line: 54, column: 10, scope: !213)
!222 = !DILocalVariable(name: "i", scope: !213, file: !3, line: 55, type: !34)
!223 = !DILocation(line: 55, column: 7, scope: !213)
!224 = !DILocalVariable(name: "j", scope: !213, file: !3, line: 55, type: !34)
!225 = !DILocation(line: 55, column: 10, scope: !213)
!226 = !DILocation(line: 57, column: 5, scope: !213)
!227 = !DILocation(line: 58, column: 10, scope: !228)
!228 = distinct !DILexicalBlock(scope: !213, file: !3, line: 58, column: 3)
!229 = !DILocation(line: 58, column: 8, scope: !228)
!230 = !DILocation(line: 58, column: 15, scope: !231)
!231 = distinct !DILexicalBlock(scope: !228, file: !3, line: 58, column: 3)
!232 = !DILocation(line: 58, column: 19, scope: !231)
!233 = !DILocation(line: 58, column: 17, scope: !231)
!234 = !DILocation(line: 58, column: 3, scope: !228)
!235 = !DILocalVariable(name: "b", scope: !236, file: !3, line: 59, type: !35)
!236 = distinct !DILexicalBlock(scope: !231, file: !3, line: 58, column: 33)
!237 = !DILocation(line: 59, column: 21, scope: !236)
!238 = !DILocation(line: 59, column: 27, scope: !236)
!239 = !DILocation(line: 59, column: 34, scope: !236)
!240 = !DILocation(line: 60, column: 16, scope: !236)
!241 = !DILocation(line: 60, column: 19, scope: !236)
!242 = !DILocation(line: 60, column: 14, scope: !236)
!243 = !DILocation(line: 60, column: 27, scope: !236)
!244 = !DILocation(line: 60, column: 30, scope: !236)
!245 = !DILocation(line: 60, column: 35, scope: !236)
!246 = !DILocation(line: 60, column: 38, scope: !236)
!247 = !DILocation(line: 60, column: 43, scope: !236)
!248 = !DILocation(line: 60, column: 46, scope: !236)
!249 = !DILocation(line: 60, column: 51, scope: !236)
!250 = !DILocation(line: 60, column: 54, scope: !236)
!251 = !DILocation(line: 60, column: 49, scope: !236)
!252 = !DILocation(line: 60, column: 41, scope: !236)
!253 = !DILocation(line: 60, column: 59, scope: !236)
!254 = !DILocation(line: 60, column: 62, scope: !236)
!255 = !DILocation(line: 60, column: 67, scope: !236)
!256 = !DILocation(line: 60, column: 70, scope: !236)
!257 = !DILocation(line: 60, column: 57, scope: !236)
!258 = !DILocation(line: 60, column: 7, scope: !236)
!259 = !DILocation(line: 61, column: 14, scope: !260)
!260 = distinct !DILexicalBlock(scope: !236, file: !3, line: 61, column: 5)
!261 = !DILocation(line: 61, column: 16, scope: !260)
!262 = !DILocation(line: 61, column: 12, scope: !260)
!263 = !DILocation(line: 61, column: 10, scope: !260)
!264 = !DILocation(line: 61, column: 21, scope: !265)
!265 = distinct !DILexicalBlock(scope: !260, file: !3, line: 61, column: 5)
!266 = !DILocation(line: 61, column: 25, scope: !265)
!267 = !DILocation(line: 61, column: 23, scope: !265)
!268 = !DILocation(line: 61, column: 5, scope: !260)
!269 = !DILocalVariable(name: "b2", scope: !270, file: !3, line: 62, type: !35)
!270 = distinct !DILexicalBlock(scope: !265, file: !3, line: 61, column: 39)
!271 = !DILocation(line: 62, column: 23, scope: !270)
!272 = !DILocation(line: 62, column: 30, scope: !270)
!273 = !DILocation(line: 62, column: 37, scope: !270)
!274 = !DILocalVariable(name: "dx", scope: !270, file: !3, line: 63, type: !15)
!275 = !DILocation(line: 63, column: 14, scope: !270)
!276 = !DILocation(line: 63, column: 19, scope: !270)
!277 = !DILocation(line: 63, column: 22, scope: !270)
!278 = !DILocation(line: 63, column: 26, scope: !270)
!279 = !DILocation(line: 63, column: 30, scope: !270)
!280 = !DILocation(line: 63, column: 24, scope: !270)
!281 = !DILocalVariable(name: "dy", scope: !270, file: !3, line: 64, type: !15)
!282 = !DILocation(line: 64, column: 14, scope: !270)
!283 = !DILocation(line: 64, column: 19, scope: !270)
!284 = !DILocation(line: 64, column: 22, scope: !270)
!285 = !DILocation(line: 64, column: 26, scope: !270)
!286 = !DILocation(line: 64, column: 30, scope: !270)
!287 = !DILocation(line: 64, column: 24, scope: !270)
!288 = !DILocalVariable(name: "dz", scope: !270, file: !3, line: 65, type: !15)
!289 = !DILocation(line: 65, column: 14, scope: !270)
!290 = !DILocation(line: 65, column: 19, scope: !270)
!291 = !DILocation(line: 65, column: 22, scope: !270)
!292 = !DILocation(line: 65, column: 26, scope: !270)
!293 = !DILocation(line: 65, column: 30, scope: !270)
!294 = !DILocation(line: 65, column: 24, scope: !270)
!295 = !DILocalVariable(name: "distance", scope: !270, file: !3, line: 66, type: !15)
!296 = !DILocation(line: 66, column: 14, scope: !270)
!297 = !DILocation(line: 66, column: 30, scope: !270)
!298 = !DILocation(line: 66, column: 35, scope: !270)
!299 = !DILocation(line: 66, column: 40, scope: !270)
!300 = !DILocation(line: 66, column: 45, scope: !270)
!301 = !DILocation(line: 66, column: 43, scope: !270)
!302 = !DILocation(line: 66, column: 38, scope: !270)
!303 = !DILocation(line: 66, column: 50, scope: !270)
!304 = !DILocation(line: 66, column: 55, scope: !270)
!305 = !DILocation(line: 66, column: 48, scope: !270)
!306 = !DILocation(line: 66, column: 25, scope: !270)
!307 = !DILocation(line: 67, column: 13, scope: !270)
!308 = !DILocation(line: 67, column: 16, scope: !270)
!309 = !DILocation(line: 67, column: 23, scope: !270)
!310 = !DILocation(line: 67, column: 27, scope: !270)
!311 = !DILocation(line: 67, column: 21, scope: !270)
!312 = !DILocation(line: 67, column: 35, scope: !270)
!313 = !DILocation(line: 67, column: 33, scope: !270)
!314 = !DILocation(line: 67, column: 9, scope: !270)
!315 = !DILocation(line: 68, column: 5, scope: !270)
!316 = !DILocation(line: 61, column: 35, scope: !265)
!317 = !DILocation(line: 61, column: 5, scope: !265)
!318 = distinct !{!318, !268, !319, !170}
!319 = !DILocation(line: 68, column: 5, scope: !260)
!320 = !DILocation(line: 69, column: 3, scope: !236)
!321 = !DILocation(line: 58, column: 29, scope: !231)
!322 = !DILocation(line: 58, column: 3, scope: !231)
!323 = distinct !{!323, !234, !324, !170}
!324 = !DILocation(line: 69, column: 3, scope: !228)
!325 = !DILocation(line: 70, column: 10, scope: !213)
!326 = !DILocation(line: 70, column: 3, scope: !213)
!327 = distinct !DISubprogram(name: "offset_momentum", scope: !3, file: !3, line: 73, type: !328, scopeLine: 74, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !36)
!328 = !DISubroutineType(types: !329)
!329 = !{null, !34, !35}
!330 = !DILocalVariable(name: "nbodies", arg: 1, scope: !327, file: !3, line: 73, type: !34)
!331 = !DILocation(line: 73, column: 26, scope: !327)
!332 = !DILocalVariable(name: "bodies", arg: 2, scope: !327, file: !3, line: 73, type: !35)
!333 = !DILocation(line: 73, column: 51, scope: !327)
!334 = !DILocalVariable(name: "px", scope: !327, file: !3, line: 75, type: !15)
!335 = !DILocation(line: 75, column: 10, scope: !327)
!336 = !DILocalVariable(name: "py", scope: !327, file: !3, line: 75, type: !15)
!337 = !DILocation(line: 75, column: 20, scope: !327)
!338 = !DILocalVariable(name: "pz", scope: !327, file: !3, line: 75, type: !15)
!339 = !DILocation(line: 75, column: 30, scope: !327)
!340 = !DILocalVariable(name: "i", scope: !327, file: !3, line: 76, type: !34)
!341 = !DILocation(line: 76, column: 7, scope: !327)
!342 = !DILocation(line: 77, column: 10, scope: !343)
!343 = distinct !DILexicalBlock(scope: !327, file: !3, line: 77, column: 3)
!344 = !DILocation(line: 77, column: 8, scope: !343)
!345 = !DILocation(line: 77, column: 15, scope: !346)
!346 = distinct !DILexicalBlock(scope: !343, file: !3, line: 77, column: 3)
!347 = !DILocation(line: 77, column: 19, scope: !346)
!348 = !DILocation(line: 77, column: 17, scope: !346)
!349 = !DILocation(line: 77, column: 3, scope: !343)
!350 = !DILocation(line: 78, column: 11, scope: !351)
!351 = distinct !DILexicalBlock(scope: !346, file: !3, line: 77, column: 33)
!352 = !DILocation(line: 78, column: 18, scope: !351)
!353 = !DILocation(line: 78, column: 21, scope: !351)
!354 = !DILocation(line: 78, column: 26, scope: !351)
!355 = !DILocation(line: 78, column: 33, scope: !351)
!356 = !DILocation(line: 78, column: 36, scope: !351)
!357 = !DILocation(line: 78, column: 8, scope: !351)
!358 = !DILocation(line: 79, column: 11, scope: !351)
!359 = !DILocation(line: 79, column: 18, scope: !351)
!360 = !DILocation(line: 79, column: 21, scope: !351)
!361 = !DILocation(line: 79, column: 26, scope: !351)
!362 = !DILocation(line: 79, column: 33, scope: !351)
!363 = !DILocation(line: 79, column: 36, scope: !351)
!364 = !DILocation(line: 79, column: 8, scope: !351)
!365 = !DILocation(line: 80, column: 11, scope: !351)
!366 = !DILocation(line: 80, column: 18, scope: !351)
!367 = !DILocation(line: 80, column: 21, scope: !351)
!368 = !DILocation(line: 80, column: 26, scope: !351)
!369 = !DILocation(line: 80, column: 33, scope: !351)
!370 = !DILocation(line: 80, column: 36, scope: !351)
!371 = !DILocation(line: 80, column: 8, scope: !351)
!372 = !DILocation(line: 81, column: 3, scope: !351)
!373 = !DILocation(line: 77, column: 29, scope: !346)
!374 = !DILocation(line: 77, column: 3, scope: !346)
!375 = distinct !{!375, !349, !376, !170}
!376 = !DILocation(line: 81, column: 3, scope: !343)
!377 = !DILocation(line: 82, column: 20, scope: !327)
!378 = !DILocation(line: 82, column: 18, scope: !327)
!379 = !DILocation(line: 82, column: 23, scope: !327)
!380 = !DILocation(line: 82, column: 3, scope: !327)
!381 = !DILocation(line: 82, column: 13, scope: !327)
!382 = !DILocation(line: 82, column: 16, scope: !327)
!383 = !DILocation(line: 83, column: 20, scope: !327)
!384 = !DILocation(line: 83, column: 18, scope: !327)
!385 = !DILocation(line: 83, column: 23, scope: !327)
!386 = !DILocation(line: 83, column: 3, scope: !327)
!387 = !DILocation(line: 83, column: 13, scope: !327)
!388 = !DILocation(line: 83, column: 16, scope: !327)
!389 = !DILocation(line: 84, column: 20, scope: !327)
!390 = !DILocation(line: 84, column: 18, scope: !327)
!391 = !DILocation(line: 84, column: 23, scope: !327)
!392 = !DILocation(line: 84, column: 3, scope: !327)
!393 = !DILocation(line: 84, column: 13, scope: !327)
!394 = !DILocation(line: 84, column: 16, scope: !327)
!395 = !DILocation(line: 85, column: 1, scope: !327)
!396 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 130, type: !397, scopeLine: 131, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !36)
!397 = !DISubroutineType(types: !398)
!398 = !{!34, !34, !399}
!399 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !400, size: 64)
!400 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!401 = !DILocalVariable(name: "argc", arg: 1, scope: !396, file: !3, line: 130, type: !34)
!402 = !DILocation(line: 130, column: 14, scope: !396)
!403 = !DILocalVariable(name: "argv", arg: 2, scope: !396, file: !3, line: 130, type: !399)
!404 = !DILocation(line: 130, column: 28, scope: !396)
!405 = !DILocalVariable(name: "n", scope: !396, file: !3, line: 132, type: !34)
!406 = !DILocation(line: 132, column: 7, scope: !396)
!407 = !DILocalVariable(name: "i", scope: !396, file: !3, line: 133, type: !34)
!408 = !DILocation(line: 133, column: 7, scope: !396)
!409 = !DILocation(line: 135, column: 3, scope: !396)
!410 = !DILocation(line: 136, column: 21, scope: !396)
!411 = !DILocation(line: 136, column: 3, scope: !396)
!412 = !DILocation(line: 137, column: 10, scope: !413)
!413 = distinct !DILexicalBlock(scope: !396, file: !3, line: 137, column: 3)
!414 = !DILocation(line: 137, column: 8, scope: !413)
!415 = !DILocation(line: 137, column: 15, scope: !416)
!416 = distinct !DILexicalBlock(scope: !413, file: !3, line: 137, column: 3)
!417 = !DILocation(line: 137, column: 20, scope: !416)
!418 = !DILocation(line: 137, column: 17, scope: !416)
!419 = !DILocation(line: 137, column: 3, scope: !413)
!420 = !DILocation(line: 138, column: 5, scope: !416)
!421 = !DILocation(line: 137, column: 24, scope: !416)
!422 = !DILocation(line: 137, column: 3, scope: !416)
!423 = distinct !{!423, !419, !424, !170}
!424 = !DILocation(line: 138, column: 34, scope: !413)
!425 = !DILocation(line: 139, column: 21, scope: !396)
!426 = !DILocation(line: 139, column: 3, scope: !396)
!427 = !DILocation(line: 140, column: 3, scope: !396)
