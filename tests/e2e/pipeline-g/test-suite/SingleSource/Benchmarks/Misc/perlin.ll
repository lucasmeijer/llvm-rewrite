; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/perlin.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/perlin.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/perlin.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%e\0A\00", align 1, !dbg !0
@permutation = internal global [256 x i32] [i32 151, i32 160, i32 137, i32 91, i32 90, i32 15, i32 131, i32 13, i32 201, i32 95, i32 96, i32 53, i32 194, i32 233, i32 7, i32 225, i32 140, i32 36, i32 103, i32 30, i32 69, i32 142, i32 8, i32 99, i32 37, i32 240, i32 21, i32 10, i32 23, i32 190, i32 6, i32 148, i32 247, i32 120, i32 234, i32 75, i32 0, i32 26, i32 197, i32 62, i32 94, i32 252, i32 219, i32 203, i32 117, i32 35, i32 11, i32 32, i32 57, i32 177, i32 33, i32 88, i32 237, i32 149, i32 56, i32 87, i32 174, i32 20, i32 125, i32 136, i32 171, i32 168, i32 68, i32 175, i32 74, i32 165, i32 71, i32 134, i32 139, i32 48, i32 27, i32 166, i32 77, i32 146, i32 158, i32 231, i32 83, i32 111, i32 229, i32 122, i32 60, i32 211, i32 133, i32 230, i32 220, i32 105, i32 92, i32 41, i32 55, i32 46, i32 245, i32 40, i32 244, i32 102, i32 143, i32 54, i32 65, i32 25, i32 63, i32 161, i32 1, i32 216, i32 80, i32 73, i32 209, i32 76, i32 132, i32 187, i32 208, i32 89, i32 18, i32 169, i32 200, i32 196, i32 135, i32 130, i32 116, i32 188, i32 159, i32 86, i32 164, i32 100, i32 109, i32 198, i32 173, i32 186, i32 3, i32 64, i32 52, i32 217, i32 226, i32 250, i32 124, i32 123, i32 5, i32 202, i32 38, i32 147, i32 118, i32 126, i32 255, i32 82, i32 85, i32 212, i32 207, i32 206, i32 59, i32 227, i32 47, i32 16, i32 58, i32 17, i32 182, i32 189, i32 28, i32 42, i32 223, i32 183, i32 170, i32 213, i32 119, i32 248, i32 152, i32 2, i32 44, i32 154, i32 163, i32 70, i32 221, i32 153, i32 101, i32 155, i32 167, i32 43, i32 172, i32 9, i32 129, i32 22, i32 39, i32 253, i32 19, i32 98, i32 108, i32 110, i32 79, i32 113, i32 224, i32 232, i32 178, i32 185, i32 112, i32 104, i32 218, i32 246, i32 97, i32 228, i32 251, i32 34, i32 242, i32 193, i32 238, i32 210, i32 144, i32 12, i32 191, i32 179, i32 162, i32 241, i32 81, i32 51, i32 145, i32 235, i32 249, i32 14, i32 239, i32 107, i32 49, i32 192, i32 214, i32 31, i32 181, i32 199, i32 106, i32 157, i32 184, i32 84, i32 204, i32 176, i32 115, i32 121, i32 50, i32 45, i32 127, i32 4, i32 150, i32 254, i32 138, i32 236, i32 205, i32 93, i32 222, i32 114, i32 67, i32 29, i32 24, i32 72, i32 243, i32 141, i32 128, i32 195, i32 78, i32 66, i32 215, i32 61, i32 156, i32 180], align 16, !dbg !7
@p = internal global [512 x i32] zeroinitializer, align 16, !dbg !13

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !32 {
  %1 = alloca i32, align 4
  %2 = alloca double, align 8
  %3 = alloca double, align 8
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  store i32 0, ptr %1, align 4
  %6 = call i32 @init(), !dbg !40
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !41
    #dbg_declare(ptr %2, !35, !DIExpression(), !42)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !41
    #dbg_declare(ptr %3, !37, !DIExpression(), !43)
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !41
    #dbg_declare(ptr %4, !38, !DIExpression(), !44)
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !41
    #dbg_declare(ptr %5, !39, !DIExpression(), !45)
  store double 0.000000e+00, ptr %5, align 8, !dbg !46, !tbaa !47
  store double f0xC0C62C48F5C28F5C, ptr %2, align 8, !dbg !49, !tbaa !47
  br label %7, !dbg !51

7:                                                ; preds = %33, %0
  %8 = load double, ptr %2, align 8, !dbg !52, !tbaa !47
  %9 = fcmp olt double %8, f0x40D702647AE147AE, !dbg !54
  br i1 %9, label %10, label %36, !dbg !55

10:                                               ; preds = %7
  store double f0xC075A1F9DB22D0E5, ptr %3, align 8, !dbg !56, !tbaa !47
  br label %11, !dbg !58

11:                                               ; preds = %29, %10
  %12 = load double, ptr %3, align 8, !dbg !59, !tbaa !47
  %13 = fcmp olt double %12, 1.241240e+02, !dbg !61
  br i1 %13, label %14, label %32, !dbg !62

14:                                               ; preds = %11
  store double -1.562350e+02, ptr %4, align 8, !dbg !63, !tbaa !47
  br label %15, !dbg !65

15:                                               ; preds = %25, %14
  %16 = load double, ptr %3, align 8, !dbg !66, !tbaa !47
  %17 = fcmp olt double %16, 2.323450e+01, !dbg !68
  br i1 %17, label %18, label %28, !dbg !69

18:                                               ; preds = %15
  %19 = load double, ptr %2, align 8, !dbg !70, !tbaa !47
  %20 = load double, ptr %3, align 8, !dbg !71, !tbaa !47
  %21 = load double, ptr %4, align 8, !dbg !72, !tbaa !47
  %22 = call double @noise(double noundef %19, double noundef %20, double noundef %21), !dbg !73
  %23 = load double, ptr %5, align 8, !dbg !74, !tbaa !47
  %24 = fadd double %23, %22, !dbg !75
  store double %24, ptr %5, align 8, !dbg !76, !tbaa !47
  br label %25, !dbg !77

25:                                               ; preds = %18
  %26 = load double, ptr %3, align 8, !dbg !78, !tbaa !47
  %27 = fadd double %26, 2.450000e+00, !dbg !79
  store double %27, ptr %3, align 8, !dbg !80, !tbaa !47
  br label %15, !dbg !81, !llvm.loop !82

28:                                               ; preds = %15
  br label %29, !dbg !86

29:                                               ; preds = %28
  %30 = load double, ptr %3, align 8, !dbg !87, !tbaa !47
  %31 = fadd double %30, 1.432500e+00, !dbg !88
  store double %31, ptr %3, align 8, !dbg !89, !tbaa !47
  br label %11, !dbg !90, !llvm.loop !91

32:                                               ; preds = %11
  br label %33, !dbg !94

33:                                               ; preds = %32
  %34 = load double, ptr %2, align 8, !dbg !95, !tbaa !47
  %35 = fadd double %34, 1.235000e-01, !dbg !96
  store double %35, ptr %2, align 8, !dbg !97, !tbaa !47
  br label %7, !dbg !98, !llvm.loop !99

36:                                               ; preds = %7
  %37 = load double, ptr %5, align 8, !dbg !102, !tbaa !47
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %37), !dbg !103
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !104
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !104
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !104
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !104
  ret i32 0, !dbg !105
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal double @noise(double noundef %0, double noundef %1, double noundef %2) #0 !dbg !106 {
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
  store double %0, ptr %4, align 8, !tbaa !47
    #dbg_declare(ptr %4, !110, !DIExpression(), !125)
  store double %1, ptr %5, align 8, !tbaa !47
    #dbg_declare(ptr %5, !111, !DIExpression(), !126)
  store double %2, ptr %6, align 8, !tbaa !47
    #dbg_declare(ptr %6, !112, !DIExpression(), !127)
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !128
    #dbg_declare(ptr %7, !113, !DIExpression(), !129)
  %19 = load double, ptr %4, align 8, !dbg !130, !tbaa !47
  %20 = call double @llvm.floor.f64(double %19), !dbg !131
  %21 = fptosi double %20 to i32, !dbg !132
  %22 = and i32 %21, 255, !dbg !133
  store i32 %22, ptr %7, align 4, !dbg !134, !tbaa !135
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !128
    #dbg_declare(ptr %8, !114, !DIExpression(), !136)
  %23 = load double, ptr %5, align 8, !dbg !137, !tbaa !47
  %24 = call double @llvm.floor.f64(double %23), !dbg !138
  %25 = fptosi double %24 to i32, !dbg !139
  %26 = and i32 %25, 255, !dbg !140
  store i32 %26, ptr %8, align 4, !dbg !141, !tbaa !135
  call void @llvm.lifetime.start.p0(ptr %9) #4, !dbg !128
    #dbg_declare(ptr %9, !115, !DIExpression(), !142)
  %27 = load double, ptr %6, align 8, !dbg !143, !tbaa !47
  %28 = call double @llvm.floor.f64(double %27), !dbg !144
  %29 = fptosi double %28 to i32, !dbg !145
  %30 = and i32 %29, 255, !dbg !146
  store i32 %30, ptr %9, align 4, !dbg !147, !tbaa !135
  %31 = load double, ptr %4, align 8, !dbg !148, !tbaa !47
  %32 = call double @llvm.floor.f64(double %31), !dbg !149
  %33 = load double, ptr %4, align 8, !dbg !150, !tbaa !47
  %34 = fsub double %33, %32, !dbg !151
  store double %34, ptr %4, align 8, !dbg !152, !tbaa !47
  %35 = load double, ptr %5, align 8, !dbg !153, !tbaa !47
  %36 = call double @llvm.floor.f64(double %35), !dbg !154
  %37 = load double, ptr %5, align 8, !dbg !155, !tbaa !47
  %38 = fsub double %37, %36, !dbg !156
  store double %38, ptr %5, align 8, !dbg !157, !tbaa !47
  %39 = load double, ptr %6, align 8, !dbg !158, !tbaa !47
  %40 = call double @llvm.floor.f64(double %39), !dbg !159
  %41 = load double, ptr %6, align 8, !dbg !160, !tbaa !47
  %42 = fsub double %41, %40, !dbg !161
  store double %42, ptr %6, align 8, !dbg !162, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %10) #4, !dbg !163
    #dbg_declare(ptr %10, !116, !DIExpression(), !164)
  %43 = load double, ptr %4, align 8, !dbg !165, !tbaa !47
  %44 = call double @fade(double noundef %43), !dbg !166
  store double %44, ptr %10, align 8, !dbg !167, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %11) #4, !dbg !163
    #dbg_declare(ptr %11, !117, !DIExpression(), !168)
  %45 = load double, ptr %5, align 8, !dbg !169, !tbaa !47
  %46 = call double @fade(double noundef %45), !dbg !170
  store double %46, ptr %11, align 8, !dbg !171, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %12) #4, !dbg !163
    #dbg_declare(ptr %12, !118, !DIExpression(), !172)
  %47 = load double, ptr %6, align 8, !dbg !173, !tbaa !47
  %48 = call double @fade(double noundef %47), !dbg !174
  store double %48, ptr %12, align 8, !dbg !175, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %13) #4, !dbg !176
    #dbg_declare(ptr %13, !119, !DIExpression(), !177)
  %49 = load i32, ptr %7, align 4, !dbg !178, !tbaa !135
  %50 = sext i32 %49 to i64, !dbg !179
  %51 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %50, !dbg !179
  %52 = load i32, ptr %51, align 4, !dbg !179, !tbaa !135
  %53 = load i32, ptr %8, align 4, !dbg !180, !tbaa !135
  %54 = add nsw i32 %52, %53, !dbg !181
  store i32 %54, ptr %13, align 4, !dbg !182, !tbaa !135
  call void @llvm.lifetime.start.p0(ptr %14) #4, !dbg !176
    #dbg_declare(ptr %14, !120, !DIExpression(), !183)
  %55 = load i32, ptr %13, align 4, !dbg !184, !tbaa !135
  %56 = sext i32 %55 to i64, !dbg !185
  %57 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %56, !dbg !185
  %58 = load i32, ptr %57, align 4, !dbg !185, !tbaa !135
  %59 = load i32, ptr %9, align 4, !dbg !186, !tbaa !135
  %60 = add nsw i32 %58, %59, !dbg !187
  store i32 %60, ptr %14, align 4, !dbg !188, !tbaa !135
  call void @llvm.lifetime.start.p0(ptr %15) #4, !dbg !176
    #dbg_declare(ptr %15, !121, !DIExpression(), !189)
  %61 = load i32, ptr %13, align 4, !dbg !190, !tbaa !135
  %62 = add nsw i32 %61, 1, !dbg !191
  %63 = sext i32 %62 to i64, !dbg !192
  %64 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %63, !dbg !192
  %65 = load i32, ptr %64, align 4, !dbg !192, !tbaa !135
  %66 = load i32, ptr %9, align 4, !dbg !193, !tbaa !135
  %67 = add nsw i32 %65, %66, !dbg !194
  store i32 %67, ptr %15, align 4, !dbg !195, !tbaa !135
  call void @llvm.lifetime.start.p0(ptr %16) #4, !dbg !176
    #dbg_declare(ptr %16, !122, !DIExpression(), !196)
  %68 = load i32, ptr %7, align 4, !dbg !197, !tbaa !135
  %69 = add nsw i32 %68, 1, !dbg !198
  %70 = sext i32 %69 to i64, !dbg !199
  %71 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %70, !dbg !199
  %72 = load i32, ptr %71, align 4, !dbg !199, !tbaa !135
  %73 = load i32, ptr %8, align 4, !dbg !200, !tbaa !135
  %74 = add nsw i32 %72, %73, !dbg !201
  store i32 %74, ptr %16, align 4, !dbg !202, !tbaa !135
  call void @llvm.lifetime.start.p0(ptr %17) #4, !dbg !176
    #dbg_declare(ptr %17, !123, !DIExpression(), !203)
  %75 = load i32, ptr %16, align 4, !dbg !204, !tbaa !135
  %76 = sext i32 %75 to i64, !dbg !205
  %77 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %76, !dbg !205
  %78 = load i32, ptr %77, align 4, !dbg !205, !tbaa !135
  %79 = load i32, ptr %9, align 4, !dbg !206, !tbaa !135
  %80 = add nsw i32 %78, %79, !dbg !207
  store i32 %80, ptr %17, align 4, !dbg !208, !tbaa !135
  call void @llvm.lifetime.start.p0(ptr %18) #4, !dbg !176
    #dbg_declare(ptr %18, !124, !DIExpression(), !209)
  %81 = load i32, ptr %16, align 4, !dbg !210, !tbaa !135
  %82 = add nsw i32 %81, 1, !dbg !211
  %83 = sext i32 %82 to i64, !dbg !212
  %84 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %83, !dbg !212
  %85 = load i32, ptr %84, align 4, !dbg !212, !tbaa !135
  %86 = load i32, ptr %9, align 4, !dbg !213, !tbaa !135
  %87 = add nsw i32 %85, %86, !dbg !214
  store i32 %87, ptr %18, align 4, !dbg !215, !tbaa !135
  %88 = load double, ptr %12, align 8, !dbg !216, !tbaa !47
  %89 = load double, ptr %11, align 8, !dbg !217, !tbaa !47
  %90 = load double, ptr %10, align 8, !dbg !218, !tbaa !47
  %91 = load i32, ptr %14, align 4, !dbg !219, !tbaa !135
  %92 = sext i32 %91 to i64, !dbg !220
  %93 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %92, !dbg !220
  %94 = load i32, ptr %93, align 4, !dbg !220, !tbaa !135
  %95 = load double, ptr %4, align 8, !dbg !221, !tbaa !47
  %96 = load double, ptr %5, align 8, !dbg !222, !tbaa !47
  %97 = load double, ptr %6, align 8, !dbg !223, !tbaa !47
  %98 = call double @grad(i32 noundef %94, double noundef %95, double noundef %96, double noundef %97), !dbg !224
  %99 = load i32, ptr %17, align 4, !dbg !225, !tbaa !135
  %100 = sext i32 %99 to i64, !dbg !226
  %101 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %100, !dbg !226
  %102 = load i32, ptr %101, align 4, !dbg !226, !tbaa !135
  %103 = load double, ptr %4, align 8, !dbg !227, !tbaa !47
  %104 = fsub double %103, 1.000000e+00, !dbg !228
  %105 = load double, ptr %5, align 8, !dbg !229, !tbaa !47
  %106 = load double, ptr %6, align 8, !dbg !230, !tbaa !47
  %107 = call double @grad(i32 noundef %102, double noundef %104, double noundef %105, double noundef %106), !dbg !231
  %108 = call double @lerp(double noundef %90, double noundef %98, double noundef %107), !dbg !232
  %109 = load double, ptr %10, align 8, !dbg !233, !tbaa !47
  %110 = load i32, ptr %15, align 4, !dbg !234, !tbaa !135
  %111 = sext i32 %110 to i64, !dbg !235
  %112 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %111, !dbg !235
  %113 = load i32, ptr %112, align 4, !dbg !235, !tbaa !135
  %114 = load double, ptr %4, align 8, !dbg !236, !tbaa !47
  %115 = load double, ptr %5, align 8, !dbg !237, !tbaa !47
  %116 = fsub double %115, 1.000000e+00, !dbg !238
  %117 = load double, ptr %6, align 8, !dbg !239, !tbaa !47
  %118 = call double @grad(i32 noundef %113, double noundef %114, double noundef %116, double noundef %117), !dbg !240
  %119 = load i32, ptr %18, align 4, !dbg !241, !tbaa !135
  %120 = sext i32 %119 to i64, !dbg !242
  %121 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %120, !dbg !242
  %122 = load i32, ptr %121, align 4, !dbg !242, !tbaa !135
  %123 = load double, ptr %4, align 8, !dbg !243, !tbaa !47
  %124 = fsub double %123, 1.000000e+00, !dbg !244
  %125 = load double, ptr %5, align 8, !dbg !245, !tbaa !47
  %126 = fsub double %125, 1.000000e+00, !dbg !246
  %127 = load double, ptr %6, align 8, !dbg !247, !tbaa !47
  %128 = call double @grad(i32 noundef %122, double noundef %124, double noundef %126, double noundef %127), !dbg !248
  %129 = call double @lerp(double noundef %109, double noundef %118, double noundef %128), !dbg !249
  %130 = call double @lerp(double noundef %89, double noundef %108, double noundef %129), !dbg !250
  %131 = load double, ptr %11, align 8, !dbg !251, !tbaa !47
  %132 = load double, ptr %10, align 8, !dbg !252, !tbaa !47
  %133 = load i32, ptr %14, align 4, !dbg !253, !tbaa !135
  %134 = add nsw i32 %133, 1, !dbg !254
  %135 = sext i32 %134 to i64, !dbg !255
  %136 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %135, !dbg !255
  %137 = load i32, ptr %136, align 4, !dbg !255, !tbaa !135
  %138 = load double, ptr %4, align 8, !dbg !256, !tbaa !47
  %139 = load double, ptr %5, align 8, !dbg !257, !tbaa !47
  %140 = load double, ptr %6, align 8, !dbg !258, !tbaa !47
  %141 = fsub double %140, 1.000000e+00, !dbg !259
  %142 = call double @grad(i32 noundef %137, double noundef %138, double noundef %139, double noundef %141), !dbg !260
  %143 = load i32, ptr %17, align 4, !dbg !261, !tbaa !135
  %144 = add nsw i32 %143, 1, !dbg !262
  %145 = sext i32 %144 to i64, !dbg !263
  %146 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %145, !dbg !263
  %147 = load i32, ptr %146, align 4, !dbg !263, !tbaa !135
  %148 = load double, ptr %4, align 8, !dbg !264, !tbaa !47
  %149 = fsub double %148, 1.000000e+00, !dbg !265
  %150 = load double, ptr %5, align 8, !dbg !266, !tbaa !47
  %151 = load double, ptr %6, align 8, !dbg !267, !tbaa !47
  %152 = fsub double %151, 1.000000e+00, !dbg !268
  %153 = call double @grad(i32 noundef %147, double noundef %149, double noundef %150, double noundef %152), !dbg !269
  %154 = call double @lerp(double noundef %132, double noundef %142, double noundef %153), !dbg !270
  %155 = load double, ptr %10, align 8, !dbg !271, !tbaa !47
  %156 = load i32, ptr %15, align 4, !dbg !272, !tbaa !135
  %157 = add nsw i32 %156, 1, !dbg !273
  %158 = sext i32 %157 to i64, !dbg !274
  %159 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %158, !dbg !274
  %160 = load i32, ptr %159, align 4, !dbg !274, !tbaa !135
  %161 = load double, ptr %4, align 8, !dbg !275, !tbaa !47
  %162 = load double, ptr %5, align 8, !dbg !276, !tbaa !47
  %163 = fsub double %162, 1.000000e+00, !dbg !277
  %164 = load double, ptr %6, align 8, !dbg !278, !tbaa !47
  %165 = fsub double %164, 1.000000e+00, !dbg !279
  %166 = call double @grad(i32 noundef %160, double noundef %161, double noundef %163, double noundef %165), !dbg !280
  %167 = load i32, ptr %18, align 4, !dbg !281, !tbaa !135
  %168 = add nsw i32 %167, 1, !dbg !282
  %169 = sext i32 %168 to i64, !dbg !283
  %170 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %169, !dbg !283
  %171 = load i32, ptr %170, align 4, !dbg !283, !tbaa !135
  %172 = load double, ptr %4, align 8, !dbg !284, !tbaa !47
  %173 = fsub double %172, 1.000000e+00, !dbg !285
  %174 = load double, ptr %5, align 8, !dbg !286, !tbaa !47
  %175 = fsub double %174, 1.000000e+00, !dbg !287
  %176 = load double, ptr %6, align 8, !dbg !288, !tbaa !47
  %177 = fsub double %176, 1.000000e+00, !dbg !289
  %178 = call double @grad(i32 noundef %171, double noundef %173, double noundef %175, double noundef %177), !dbg !290
  %179 = call double @lerp(double noundef %155, double noundef %166, double noundef %178), !dbg !291
  %180 = call double @lerp(double noundef %131, double noundef %154, double noundef %179), !dbg !292
  %181 = call double @lerp(double noundef %88, double noundef %130, double noundef %180), !dbg !293
  call void @llvm.lifetime.end.p0(ptr %18) #4, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %17) #4, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %16) #4, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %15) #4, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %14) #4, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %13) #4, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %12) #4, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %11) #4, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %10) #4, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %9) #4, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !294
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !294
  ret double %181, !dbg !295
}

declare !dbg !296 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal i32 @init() #0 !dbg !303 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !306
    #dbg_declare(ptr %2, !305, !DIExpression(), !307)
  store i32 0, ptr %2, align 4, !dbg !308, !tbaa !135
  store i32 0, ptr %2, align 4, !dbg !309, !tbaa !135
  br label %3, !dbg !311

3:                                                ; preds = %18, %0
  %4 = load i32, ptr %2, align 4, !dbg !312, !tbaa !135
  %5 = icmp slt i32 %4, 256, !dbg !314
  br i1 %5, label %6, label %21, !dbg !315

6:                                                ; preds = %3
  %7 = load i32, ptr %2, align 4, !dbg !316, !tbaa !135
  %8 = sext i32 %7 to i64, !dbg !317
  %9 = getelementptr inbounds [256 x i32], ptr @permutation, i64 0, i64 %8, !dbg !317
  %10 = load i32, ptr %9, align 4, !dbg !318, !tbaa !135
  %11 = load i32, ptr %2, align 4, !dbg !319, !tbaa !135
  %12 = sext i32 %11 to i64, !dbg !320
  %13 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %12, !dbg !320
  store i32 %10, ptr %13, align 4, !dbg !321, !tbaa !135
  %14 = load i32, ptr %2, align 4, !dbg !322, !tbaa !135
  %15 = add nsw i32 256, %14, !dbg !323
  %16 = sext i32 %15 to i64, !dbg !324
  %17 = getelementptr inbounds [512 x i32], ptr @p, i64 0, i64 %16, !dbg !324
  store i32 %10, ptr %17, align 4, !dbg !325, !tbaa !135
  br label %18, !dbg !326

18:                                               ; preds = %6
  %19 = load i32, ptr %2, align 4, !dbg !327, !tbaa !135
  %20 = add nsw i32 %19, 1, !dbg !328
  store i32 %20, ptr %2, align 4, !dbg !329, !tbaa !135
  br label %3, !dbg !330, !llvm.loop !331

21:                                               ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !334
  %22 = load i32, ptr %1, align 4, !dbg !335
  ret i32 %22, !dbg !336
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.floor.f64(double) #3

; Function Attrs: nounwind uwtable
define internal double @fade(double noundef %0) #0 !dbg !337 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8, !tbaa !47
    #dbg_declare(ptr %2, !341, !DIExpression(), !342)
  %3 = load double, ptr %2, align 8, !dbg !343, !tbaa !47
  %4 = load double, ptr %2, align 8, !dbg !344, !tbaa !47
  %5 = fmul double %3, %4, !dbg !345
  %6 = load double, ptr %2, align 8, !dbg !346, !tbaa !47
  %7 = fmul double %5, %6, !dbg !347
  %8 = load double, ptr %2, align 8, !dbg !348, !tbaa !47
  %9 = load double, ptr %2, align 8, !dbg !349, !tbaa !47
  %10 = call double @llvm.fmuladd.f64(double %9, double 6.000000e+00, double -1.500000e+01), !dbg !350
  %11 = call double @llvm.fmuladd.f64(double %8, double %10, double 1.000000e+01), !dbg !351
  %12 = fmul double %7, %11, !dbg !352
  ret double %12, !dbg !353
}

; Function Attrs: nounwind uwtable
define internal double @lerp(double noundef %0, double noundef %1, double noundef %2) #0 !dbg !354 {
  %4 = alloca double, align 8
  %5 = alloca double, align 8
  %6 = alloca double, align 8
  store double %0, ptr %4, align 8, !tbaa !47
    #dbg_declare(ptr %4, !356, !DIExpression(), !359)
  store double %1, ptr %5, align 8, !tbaa !47
    #dbg_declare(ptr %5, !357, !DIExpression(), !360)
  store double %2, ptr %6, align 8, !tbaa !47
    #dbg_declare(ptr %6, !358, !DIExpression(), !361)
  %7 = load double, ptr %5, align 8, !dbg !362, !tbaa !47
  %8 = load double, ptr %4, align 8, !dbg !363, !tbaa !47
  %9 = load double, ptr %6, align 8, !dbg !364, !tbaa !47
  %10 = load double, ptr %5, align 8, !dbg !365, !tbaa !47
  %11 = fsub double %9, %10, !dbg !366
  %12 = call double @llvm.fmuladd.f64(double %8, double %11, double %7), !dbg !367
  ret double %12, !dbg !368
}

; Function Attrs: nounwind uwtable
define internal double @grad(i32 noundef %0, double noundef %1, double noundef %2, double noundef %3) #0 !dbg !369 {
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  %7 = alloca double, align 8
  %8 = alloca double, align 8
  %9 = alloca i32, align 4
  %10 = alloca double, align 8
  %11 = alloca double, align 8
  store i32 %0, ptr %5, align 4, !tbaa !135
    #dbg_declare(ptr %5, !373, !DIExpression(), !380)
  store double %1, ptr %6, align 8, !tbaa !47
    #dbg_declare(ptr %6, !374, !DIExpression(), !381)
  store double %2, ptr %7, align 8, !tbaa !47
    #dbg_declare(ptr %7, !375, !DIExpression(), !382)
  store double %3, ptr %8, align 8, !tbaa !47
    #dbg_declare(ptr %8, !376, !DIExpression(), !383)
  call void @llvm.lifetime.start.p0(ptr %9) #4, !dbg !384
    #dbg_declare(ptr %9, !377, !DIExpression(), !385)
  %12 = load i32, ptr %5, align 4, !dbg !386, !tbaa !135
  %13 = and i32 %12, 15, !dbg !387
  store i32 %13, ptr %9, align 4, !dbg !388, !tbaa !135
  call void @llvm.lifetime.start.p0(ptr %10) #4, !dbg !389
    #dbg_declare(ptr %10, !378, !DIExpression(), !390)
  %14 = load i32, ptr %9, align 4, !dbg !391, !tbaa !135
  %15 = icmp slt i32 %14, 8, !dbg !392
  br i1 %15, label %16, label %18, !dbg !393

16:                                               ; preds = %4
  %17 = load double, ptr %6, align 8, !dbg !394, !tbaa !47
  br label %20, !dbg !391

18:                                               ; preds = %4
  %19 = load double, ptr %7, align 8, !dbg !395, !tbaa !47
  br label %20, !dbg !391

20:                                               ; preds = %18, %16
  %21 = phi double [ %17, %16 ], [ %19, %18 ], !dbg !396
  store double %21, ptr %10, align 8, !dbg !397, !tbaa !47
  call void @llvm.lifetime.start.p0(ptr %11) #4, !dbg !389
    #dbg_declare(ptr %11, !379, !DIExpression(), !398)
  %22 = load i32, ptr %9, align 4, !dbg !399, !tbaa !135
  %23 = icmp slt i32 %22, 4, !dbg !400
  br i1 %23, label %24, label %26, !dbg !401

24:                                               ; preds = %20
  %25 = load double, ptr %7, align 8, !dbg !402, !tbaa !47
  br label %38, !dbg !399

26:                                               ; preds = %20
  %27 = load i32, ptr %9, align 4, !dbg !403, !tbaa !135
  %28 = icmp eq i32 %27, 12, !dbg !404
  br i1 %28, label %32, label %29, !dbg !405

29:                                               ; preds = %26
  %30 = load i32, ptr %9, align 4, !dbg !406, !tbaa !135
  %31 = icmp eq i32 %30, 14, !dbg !407
  br i1 %31, label %32, label %34, !dbg !408

32:                                               ; preds = %29, %26
  %33 = load double, ptr %6, align 8, !dbg !409, !tbaa !47
  br label %36, !dbg !403

34:                                               ; preds = %29
  %35 = load double, ptr %8, align 8, !dbg !410, !tbaa !47
  br label %36, !dbg !403

36:                                               ; preds = %34, %32
  %37 = phi double [ %33, %32 ], [ %35, %34 ], !dbg !403
  br label %38, !dbg !399

38:                                               ; preds = %36, %24
  %39 = phi double [ %25, %24 ], [ %37, %36 ], !dbg !411
  store double %39, ptr %11, align 8, !dbg !412, !tbaa !47
  %40 = load i32, ptr %9, align 4, !dbg !413, !tbaa !135
  %41 = and i32 %40, 1, !dbg !414
  %42 = icmp eq i32 %41, 0, !dbg !415
  br i1 %42, label %43, label %45, !dbg !416

43:                                               ; preds = %38
  %44 = load double, ptr %10, align 8, !dbg !417, !tbaa !47
  br label %48, !dbg !418

45:                                               ; preds = %38
  %46 = load double, ptr %10, align 8, !dbg !419, !tbaa !47
  %47 = fneg double %46, !dbg !420
  br label %48, !dbg !418

48:                                               ; preds = %45, %43
  %49 = phi double [ %44, %43 ], [ %47, %45 ], !dbg !418
  %50 = load i32, ptr %9, align 4, !dbg !421, !tbaa !135
  %51 = and i32 %50, 2, !dbg !422
  %52 = icmp eq i32 %51, 0, !dbg !423
  br i1 %52, label %53, label %55, !dbg !424

53:                                               ; preds = %48
  %54 = load double, ptr %11, align 8, !dbg !425, !tbaa !47
  br label %58, !dbg !426

55:                                               ; preds = %48
  %56 = load double, ptr %11, align 8, !dbg !427, !tbaa !47
  %57 = fneg double %56, !dbg !428
  br label %58, !dbg !426

58:                                               ; preds = %55, %53
  %59 = phi double [ %54, %53 ], [ %57, %55 ], !dbg !426
  %60 = fadd double %49, %59, !dbg !429
  call void @llvm.lifetime.end.p0(ptr %11) #4, !dbg !430
  call void @llvm.lifetime.end.p0(ptr %10) #4, !dbg !430
  call void @llvm.lifetime.end.p0(ptr %9) #4, !dbg !430
  ret double %60, !dbg !431
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!21, !22, !23, !24, !25}
!llvm.ident = !{!26}
!llvm.errno.tbaa = !{!27}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 79, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/perlin.c", directory: ".", checksumkind: CSK_MD5, checksum: "9dcae626443931a7e39de612d2a4e697")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "permutation", scope: !9, file: !2, line: 9, type: !18, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !12, splitDebugInlining: false, nameTableKind: None)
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
!26 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!27 = !{!28, !29, i64 0}
!28 = !{!"__libc_errno", !29, i64 0}
!29 = !{!"int", !30, i64 0}
!30 = !{!"omnipotent char", !31, i64 0}
!31 = !{!"Simple C/C++ TBAA"}
!32 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 64, type: !33, scopeLine: 64, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !34, keyInstructions: true)
!33 = !DISubroutineType(types: !10)
!34 = !{!35, !37, !38, !39}
!35 = !DILocalVariable(name: "x", scope: !32, file: !2, line: 67, type: !36)
!36 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!37 = !DILocalVariable(name: "y", scope: !32, file: !2, line: 67, type: !36)
!38 = !DILocalVariable(name: "z", scope: !32, file: !2, line: 67, type: !36)
!39 = !DILocalVariable(name: "sum", scope: !32, file: !2, line: 67, type: !36)
!40 = !DILocation(line: 65, column: 3, scope: !32)
!41 = !DILocation(line: 67, column: 3, scope: !32)
!42 = !DILocation(line: 67, column: 10, scope: !32)
!43 = !DILocation(line: 67, column: 13, scope: !32)
!44 = !DILocation(line: 67, column: 16, scope: !32)
!45 = !DILocation(line: 67, column: 19, scope: !32)
!46 = !DILocation(line: 67, column: 19, scope: !32, atomGroup: 1, atomRank: 1)
!47 = !{!48, !48, i64 0}
!48 = !{!"double", !30, i64 0}
!49 = !DILocation(line: 73, column: 10, scope: !50, atomGroup: 2, atomRank: 1)
!50 = distinct !DILexicalBlock(scope: !32, file: !2, line: 73, column: 3)
!51 = !DILocation(line: 73, column: 8, scope: !50)
!52 = !DILocation(line: 73, column: 23, scope: !53)
!53 = distinct !DILexicalBlock(scope: !50, file: !2, line: 73, column: 3)
!54 = !DILocation(line: 73, column: 25, scope: !53, atomGroup: 3, atomRank: 1)
!55 = !DILocation(line: 73, column: 3, scope: !50, atomGroup: 4, atomRank: 1)
!56 = !DILocation(line: 74, column: 12, scope: !57, atomGroup: 5, atomRank: 1)
!57 = distinct !DILexicalBlock(scope: !53, file: !2, line: 74, column: 5)
!58 = !DILocation(line: 74, column: 10, scope: !57)
!59 = !DILocation(line: 74, column: 25, scope: !60)
!60 = distinct !DILexicalBlock(scope: !57, file: !2, line: 74, column: 5)
!61 = !DILocation(line: 74, column: 27, scope: !60, atomGroup: 6, atomRank: 1)
!62 = !DILocation(line: 74, column: 5, scope: !57, atomGroup: 7, atomRank: 1)
!63 = !DILocation(line: 75, column: 14, scope: !64, atomGroup: 8, atomRank: 1)
!64 = distinct !DILexicalBlock(scope: !60, file: !2, line: 75, column: 7)
!65 = !DILocation(line: 75, column: 12, scope: !64)
!66 = !DILocation(line: 75, column: 26, scope: !67)
!67 = distinct !DILexicalBlock(scope: !64, file: !2, line: 75, column: 7)
!68 = !DILocation(line: 75, column: 28, scope: !67, atomGroup: 9, atomRank: 1)
!69 = !DILocation(line: 75, column: 7, scope: !64, atomGroup: 10, atomRank: 1)
!70 = !DILocation(line: 77, column: 22, scope: !67)
!71 = !DILocation(line: 77, column: 25, scope: !67)
!72 = !DILocation(line: 77, column: 28, scope: !67)
!73 = !DILocation(line: 77, column: 16, scope: !67)
!74 = !DILocation(line: 77, column: 13, scope: !67)
!75 = !DILocation(line: 77, column: 13, scope: !67, atomGroup: 11, atomRank: 2)
!76 = !DILocation(line: 77, column: 13, scope: !67, atomGroup: 11, atomRank: 1)
!77 = !DILocation(line: 77, column: 9, scope: !67, atomGroup: 13, atomRank: 1)
!78 = !DILocation(line: 75, column: 41, scope: !67)
!79 = !DILocation(line: 75, column: 41, scope: !67, atomGroup: 12, atomRank: 2)
!80 = !DILocation(line: 75, column: 41, scope: !67, atomGroup: 12, atomRank: 1)
!81 = !DILocation(line: 75, column: 7, scope: !67)
!82 = distinct !{!82, !83, !84, !85}
!83 = !DILocation(line: 75, column: 7, scope: !64)
!84 = !DILocation(line: 77, column: 29, scope: !64)
!85 = !{!"llvm.loop.mustprogress"}
!86 = !DILocation(line: 77, column: 29, scope: !64, atomGroup: 15, atomRank: 1)
!87 = !DILocation(line: 74, column: 40, scope: !60)
!88 = !DILocation(line: 74, column: 40, scope: !60, atomGroup: 14, atomRank: 2)
!89 = !DILocation(line: 74, column: 40, scope: !60, atomGroup: 14, atomRank: 1)
!90 = !DILocation(line: 74, column: 5, scope: !60)
!91 = distinct !{!91, !92, !93, !85}
!92 = !DILocation(line: 74, column: 5, scope: !57)
!93 = !DILocation(line: 77, column: 29, scope: !57)
!94 = !DILocation(line: 77, column: 29, scope: !57, atomGroup: 17, atomRank: 1)
!95 = !DILocation(line: 73, column: 39, scope: !53)
!96 = !DILocation(line: 73, column: 39, scope: !53, atomGroup: 16, atomRank: 2)
!97 = !DILocation(line: 73, column: 39, scope: !53, atomGroup: 16, atomRank: 1)
!98 = !DILocation(line: 73, column: 3, scope: !53)
!99 = distinct !{!99, !100, !101, !85}
!100 = !DILocation(line: 73, column: 3, scope: !50)
!101 = !DILocation(line: 77, column: 29, scope: !50)
!102 = !DILocation(line: 79, column: 18, scope: !32)
!103 = !DILocation(line: 79, column: 3, scope: !32)
!104 = !DILocation(line: 81, column: 1, scope: !32)
!105 = !DILocation(line: 80, column: 3, scope: !32, atomGroup: 19, atomRank: 1)
!106 = distinct !DISubprogram(name: "noise", scope: !2, file: !2, line: 35, type: !107, scopeLine: 35, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !109, keyInstructions: true)
!107 = !DISubroutineType(types: !108)
!108 = !{!36, !36, !36, !36}
!109 = !{!110, !111, !112, !113, !114, !115, !116, !117, !118, !119, !120, !121, !122, !123, !124}
!110 = !DILocalVariable(name: "x", arg: 1, scope: !106, file: !2, line: 35, type: !36)
!111 = !DILocalVariable(name: "y", arg: 2, scope: !106, file: !2, line: 35, type: !36)
!112 = !DILocalVariable(name: "z", arg: 3, scope: !106, file: !2, line: 35, type: !36)
!113 = !DILocalVariable(name: "X", scope: !106, file: !2, line: 36, type: !11)
!114 = !DILocalVariable(name: "Y", scope: !106, file: !2, line: 37, type: !11)
!115 = !DILocalVariable(name: "Z", scope: !106, file: !2, line: 38, type: !11)
!116 = !DILocalVariable(name: "u", scope: !106, file: !2, line: 42, type: !36)
!117 = !DILocalVariable(name: "v", scope: !106, file: !2, line: 43, type: !36)
!118 = !DILocalVariable(name: "w", scope: !106, file: !2, line: 44, type: !36)
!119 = !DILocalVariable(name: "A", scope: !106, file: !2, line: 45, type: !11)
!120 = !DILocalVariable(name: "AA", scope: !106, file: !2, line: 45, type: !11)
!121 = !DILocalVariable(name: "AB", scope: !106, file: !2, line: 45, type: !11)
!122 = !DILocalVariable(name: "B", scope: !106, file: !2, line: 46, type: !11)
!123 = !DILocalVariable(name: "BA", scope: !106, file: !2, line: 46, type: !11)
!124 = !DILocalVariable(name: "BB", scope: !106, file: !2, line: 46, type: !11)
!125 = !DILocation(line: 35, column: 28, scope: !106)
!126 = !DILocation(line: 35, column: 38, scope: !106)
!127 = !DILocation(line: 35, column: 48, scope: !106)
!128 = !DILocation(line: 36, column: 3, scope: !106)
!129 = !DILocation(line: 36, column: 7, scope: !106)
!130 = !DILocation(line: 36, column: 22, scope: !106)
!131 = !DILocation(line: 36, column: 16, scope: !106)
!132 = !DILocation(line: 36, column: 11, scope: !106)
!133 = !DILocation(line: 36, column: 25, scope: !106, atomGroup: 1, atomRank: 2)
!134 = !DILocation(line: 36, column: 7, scope: !106, atomGroup: 1, atomRank: 1)
!135 = !{!29, !29, i64 0}
!136 = !DILocation(line: 37, column: 7, scope: !106)
!137 = !DILocation(line: 37, column: 22, scope: !106)
!138 = !DILocation(line: 37, column: 16, scope: !106)
!139 = !DILocation(line: 37, column: 11, scope: !106)
!140 = !DILocation(line: 37, column: 25, scope: !106, atomGroup: 2, atomRank: 2)
!141 = !DILocation(line: 37, column: 7, scope: !106, atomGroup: 2, atomRank: 1)
!142 = !DILocation(line: 38, column: 7, scope: !106)
!143 = !DILocation(line: 38, column: 22, scope: !106)
!144 = !DILocation(line: 38, column: 16, scope: !106)
!145 = !DILocation(line: 38, column: 11, scope: !106)
!146 = !DILocation(line: 38, column: 25, scope: !106, atomGroup: 3, atomRank: 2)
!147 = !DILocation(line: 38, column: 7, scope: !106, atomGroup: 3, atomRank: 1)
!148 = !DILocation(line: 39, column: 14, scope: !106)
!149 = !DILocation(line: 39, column: 8, scope: !106)
!150 = !DILocation(line: 39, column: 5, scope: !106)
!151 = !DILocation(line: 39, column: 5, scope: !106, atomGroup: 4, atomRank: 2)
!152 = !DILocation(line: 39, column: 5, scope: !106, atomGroup: 4, atomRank: 1)
!153 = !DILocation(line: 40, column: 14, scope: !106)
!154 = !DILocation(line: 40, column: 8, scope: !106)
!155 = !DILocation(line: 40, column: 5, scope: !106)
!156 = !DILocation(line: 40, column: 5, scope: !106, atomGroup: 5, atomRank: 2)
!157 = !DILocation(line: 40, column: 5, scope: !106, atomGroup: 5, atomRank: 1)
!158 = !DILocation(line: 41, column: 14, scope: !106)
!159 = !DILocation(line: 41, column: 8, scope: !106)
!160 = !DILocation(line: 41, column: 5, scope: !106)
!161 = !DILocation(line: 41, column: 5, scope: !106, atomGroup: 6, atomRank: 2)
!162 = !DILocation(line: 41, column: 5, scope: !106, atomGroup: 6, atomRank: 1)
!163 = !DILocation(line: 42, column: 3, scope: !106)
!164 = !DILocation(line: 42, column: 10, scope: !106)
!165 = !DILocation(line: 42, column: 19, scope: !106)
!166 = !DILocation(line: 42, column: 14, scope: !106, atomGroup: 7, atomRank: 2)
!167 = !DILocation(line: 42, column: 10, scope: !106, atomGroup: 7, atomRank: 1)
!168 = !DILocation(line: 43, column: 10, scope: !106)
!169 = !DILocation(line: 43, column: 19, scope: !106)
!170 = !DILocation(line: 43, column: 14, scope: !106, atomGroup: 8, atomRank: 2)
!171 = !DILocation(line: 43, column: 10, scope: !106, atomGroup: 8, atomRank: 1)
!172 = !DILocation(line: 44, column: 9, scope: !106)
!173 = !DILocation(line: 44, column: 18, scope: !106)
!174 = !DILocation(line: 44, column: 13, scope: !106, atomGroup: 9, atomRank: 2)
!175 = !DILocation(line: 44, column: 9, scope: !106, atomGroup: 9, atomRank: 1)
!176 = !DILocation(line: 45, column: 3, scope: !106)
!177 = !DILocation(line: 45, column: 7, scope: !106)
!178 = !DILocation(line: 45, column: 13, scope: !106)
!179 = !DILocation(line: 45, column: 11, scope: !106)
!180 = !DILocation(line: 45, column: 18, scope: !106)
!181 = !DILocation(line: 45, column: 17, scope: !106, atomGroup: 10, atomRank: 2)
!182 = !DILocation(line: 45, column: 7, scope: !106, atomGroup: 10, atomRank: 1)
!183 = !DILocation(line: 45, column: 21, scope: !106)
!184 = !DILocation(line: 45, column: 28, scope: !106)
!185 = !DILocation(line: 45, column: 26, scope: !106)
!186 = !DILocation(line: 45, column: 31, scope: !106)
!187 = !DILocation(line: 45, column: 30, scope: !106, atomGroup: 11, atomRank: 2)
!188 = !DILocation(line: 45, column: 21, scope: !106, atomGroup: 11, atomRank: 1)
!189 = !DILocation(line: 45, column: 34, scope: !106)
!190 = !DILocation(line: 45, column: 41, scope: !106)
!191 = !DILocation(line: 45, column: 42, scope: !106)
!192 = !DILocation(line: 45, column: 39, scope: !106)
!193 = !DILocation(line: 45, column: 46, scope: !106)
!194 = !DILocation(line: 45, column: 45, scope: !106, atomGroup: 12, atomRank: 2)
!195 = !DILocation(line: 45, column: 34, scope: !106, atomGroup: 12, atomRank: 1)
!196 = !DILocation(line: 46, column: 7, scope: !106)
!197 = !DILocation(line: 46, column: 13, scope: !106)
!198 = !DILocation(line: 46, column: 14, scope: !106)
!199 = !DILocation(line: 46, column: 11, scope: !106)
!200 = !DILocation(line: 46, column: 18, scope: !106)
!201 = !DILocation(line: 46, column: 17, scope: !106, atomGroup: 13, atomRank: 2)
!202 = !DILocation(line: 46, column: 7, scope: !106, atomGroup: 13, atomRank: 1)
!203 = !DILocation(line: 46, column: 21, scope: !106)
!204 = !DILocation(line: 46, column: 28, scope: !106)
!205 = !DILocation(line: 46, column: 26, scope: !106)
!206 = !DILocation(line: 46, column: 31, scope: !106)
!207 = !DILocation(line: 46, column: 30, scope: !106, atomGroup: 14, atomRank: 2)
!208 = !DILocation(line: 46, column: 21, scope: !106, atomGroup: 14, atomRank: 1)
!209 = !DILocation(line: 46, column: 34, scope: !106)
!210 = !DILocation(line: 46, column: 41, scope: !106)
!211 = !DILocation(line: 46, column: 42, scope: !106)
!212 = !DILocation(line: 46, column: 39, scope: !106)
!213 = !DILocation(line: 46, column: 46, scope: !106)
!214 = !DILocation(line: 46, column: 45, scope: !106, atomGroup: 15, atomRank: 2)
!215 = !DILocation(line: 46, column: 34, scope: !106, atomGroup: 15, atomRank: 1)
!216 = !DILocation(line: 48, column: 15, scope: !106)
!217 = !DILocation(line: 48, column: 23, scope: !106)
!218 = !DILocation(line: 48, column: 31, scope: !106)
!219 = !DILocation(line: 48, column: 41, scope: !106)
!220 = !DILocation(line: 48, column: 39, scope: !106)
!221 = !DILocation(line: 48, column: 48, scope: !106)
!222 = !DILocation(line: 48, column: 53, scope: !106)
!223 = !DILocation(line: 48, column: 58, scope: !106)
!224 = !DILocation(line: 48, column: 34, scope: !106)
!225 = !DILocation(line: 49, column: 41, scope: !106)
!226 = !DILocation(line: 49, column: 39, scope: !106)
!227 = !DILocation(line: 49, column: 48, scope: !106)
!228 = !DILocation(line: 49, column: 49, scope: !106)
!229 = !DILocation(line: 49, column: 53, scope: !106)
!230 = !DILocation(line: 49, column: 58, scope: !106)
!231 = !DILocation(line: 49, column: 34, scope: !106)
!232 = !DILocation(line: 48, column: 26, scope: !106)
!233 = !DILocation(line: 50, column: 31, scope: !106)
!234 = !DILocation(line: 50, column: 41, scope: !106)
!235 = !DILocation(line: 50, column: 39, scope: !106)
!236 = !DILocation(line: 50, column: 48, scope: !106)
!237 = !DILocation(line: 50, column: 53, scope: !106)
!238 = !DILocation(line: 50, column: 54, scope: !106)
!239 = !DILocation(line: 50, column: 58, scope: !106)
!240 = !DILocation(line: 50, column: 34, scope: !106)
!241 = !DILocation(line: 51, column: 41, scope: !106)
!242 = !DILocation(line: 51, column: 39, scope: !106)
!243 = !DILocation(line: 51, column: 48, scope: !106)
!244 = !DILocation(line: 51, column: 49, scope: !106)
!245 = !DILocation(line: 51, column: 53, scope: !106)
!246 = !DILocation(line: 51, column: 54, scope: !106)
!247 = !DILocation(line: 51, column: 58, scope: !106)
!248 = !DILocation(line: 51, column: 34, scope: !106)
!249 = !DILocation(line: 50, column: 26, scope: !106)
!250 = !DILocation(line: 48, column: 18, scope: !106)
!251 = !DILocation(line: 52, column: 23, scope: !106)
!252 = !DILocation(line: 52, column: 31, scope: !106)
!253 = !DILocation(line: 52, column: 41, scope: !106)
!254 = !DILocation(line: 52, column: 43, scope: !106)
!255 = !DILocation(line: 52, column: 39, scope: !106)
!256 = !DILocation(line: 52, column: 48, scope: !106)
!257 = !DILocation(line: 52, column: 53, scope: !106)
!258 = !DILocation(line: 52, column: 58, scope: !106)
!259 = !DILocation(line: 52, column: 59, scope: !106)
!260 = !DILocation(line: 52, column: 34, scope: !106)
!261 = !DILocation(line: 53, column: 41, scope: !106)
!262 = !DILocation(line: 53, column: 43, scope: !106)
!263 = !DILocation(line: 53, column: 39, scope: !106)
!264 = !DILocation(line: 53, column: 48, scope: !106)
!265 = !DILocation(line: 53, column: 49, scope: !106)
!266 = !DILocation(line: 53, column: 53, scope: !106)
!267 = !DILocation(line: 53, column: 58, scope: !106)
!268 = !DILocation(line: 53, column: 59, scope: !106)
!269 = !DILocation(line: 53, column: 34, scope: !106)
!270 = !DILocation(line: 52, column: 26, scope: !106)
!271 = !DILocation(line: 54, column: 31, scope: !106)
!272 = !DILocation(line: 54, column: 41, scope: !106)
!273 = !DILocation(line: 54, column: 43, scope: !106)
!274 = !DILocation(line: 54, column: 39, scope: !106)
!275 = !DILocation(line: 54, column: 48, scope: !106)
!276 = !DILocation(line: 54, column: 53, scope: !106)
!277 = !DILocation(line: 54, column: 54, scope: !106)
!278 = !DILocation(line: 54, column: 58, scope: !106)
!279 = !DILocation(line: 54, column: 59, scope: !106)
!280 = !DILocation(line: 54, column: 34, scope: !106)
!281 = !DILocation(line: 55, column: 41, scope: !106)
!282 = !DILocation(line: 55, column: 43, scope: !106)
!283 = !DILocation(line: 55, column: 39, scope: !106)
!284 = !DILocation(line: 55, column: 48, scope: !106)
!285 = !DILocation(line: 55, column: 49, scope: !106)
!286 = !DILocation(line: 55, column: 53, scope: !106)
!287 = !DILocation(line: 55, column: 54, scope: !106)
!288 = !DILocation(line: 55, column: 58, scope: !106)
!289 = !DILocation(line: 55, column: 59, scope: !106)
!290 = !DILocation(line: 55, column: 34, scope: !106)
!291 = !DILocation(line: 54, column: 26, scope: !106)
!292 = !DILocation(line: 52, column: 18, scope: !106)
!293 = !DILocation(line: 48, column: 10, scope: !106, atomGroup: 17, atomRank: 2)
!294 = !DILocation(line: 56, column: 1, scope: !106)
!295 = !DILocation(line: 48, column: 3, scope: !106, atomGroup: 17, atomRank: 1)
!296 = !DISubprogram(name: "printf", scope: !297, file: !297, line: 370, type: !298, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!297 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!298 = !DISubroutineType(types: !299)
!299 = !{!11, !300, null}
!300 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !301)
!301 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !302, size: 64)
!302 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!303 = distinct !DISubprogram(name: "init", scope: !2, file: !2, line: 58, type: !33, scopeLine: 58, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !304, keyInstructions: true)
!304 = !{!305}
!305 = !DILocalVariable(name: "i", scope: !303, file: !2, line: 59, type: !11)
!306 = !DILocation(line: 59, column: 3, scope: !303)
!307 = !DILocation(line: 59, column: 7, scope: !303)
!308 = !DILocation(line: 59, column: 7, scope: !303, atomGroup: 1, atomRank: 1)
!309 = !DILocation(line: 60, column: 9, scope: !310, atomGroup: 2, atomRank: 1)
!310 = distinct !DILexicalBlock(scope: !303, file: !2, line: 60, column: 3)
!311 = !DILocation(line: 60, column: 8, scope: !310)
!312 = !DILocation(line: 60, column: 13, scope: !313)
!313 = distinct !DILexicalBlock(scope: !310, file: !2, line: 60, column: 3)
!314 = !DILocation(line: 60, column: 15, scope: !313, atomGroup: 3, atomRank: 1)
!315 = !DILocation(line: 60, column: 3, scope: !310, atomGroup: 4, atomRank: 1)
!316 = !DILocation(line: 61, column: 35, scope: !313)
!317 = !DILocation(line: 61, column: 23, scope: !313)
!318 = !DILocation(line: 61, column: 23, scope: !313, atomGroup: 5, atomRank: 2)
!319 = !DILocation(line: 61, column: 18, scope: !313)
!320 = !DILocation(line: 61, column: 16, scope: !313)
!321 = !DILocation(line: 61, column: 21, scope: !313, atomGroup: 6, atomRank: 1)
!322 = !DILocation(line: 61, column: 11, scope: !313)
!323 = !DILocation(line: 61, column: 10, scope: !313)
!324 = !DILocation(line: 61, column: 5, scope: !313)
!325 = !DILocation(line: 61, column: 14, scope: !313, atomGroup: 5, atomRank: 1)
!326 = !DILocation(line: 61, column: 5, scope: !313, atomGroup: 8, atomRank: 1)
!327 = !DILocation(line: 60, column: 24, scope: !313)
!328 = !DILocation(line: 60, column: 24, scope: !313, atomGroup: 7, atomRank: 2)
!329 = !DILocation(line: 60, column: 24, scope: !313, atomGroup: 7, atomRank: 1)
!330 = !DILocation(line: 60, column: 3, scope: !313)
!331 = distinct !{!331, !332, !333, !85}
!332 = !DILocation(line: 60, column: 3, scope: !310)
!333 = !DILocation(line: 61, column: 36, scope: !310)
!334 = !DILocation(line: 62, column: 1, scope: !303)
!335 = !DILocation(line: 62, column: 1, scope: !303, atomGroup: 9, atomRank: 2)
!336 = !DILocation(line: 62, column: 1, scope: !303, atomGroup: 9, atomRank: 1)
!337 = distinct !DISubprogram(name: "fade", scope: !2, file: !2, line: 24, type: !338, scopeLine: 24, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !340, keyInstructions: true)
!338 = !DISubroutineType(types: !339)
!339 = !{!36, !36}
!340 = !{!341}
!341 = !DILocalVariable(name: "t", arg: 1, scope: !337, file: !2, line: 24, type: !36)
!342 = !DILocation(line: 24, column: 27, scope: !337)
!343 = !DILocation(line: 24, column: 39, scope: !337)
!344 = !DILocation(line: 24, column: 43, scope: !337)
!345 = !DILocation(line: 24, column: 41, scope: !337)
!346 = !DILocation(line: 24, column: 47, scope: !337)
!347 = !DILocation(line: 24, column: 45, scope: !337)
!348 = !DILocation(line: 24, column: 52, scope: !337)
!349 = !DILocation(line: 24, column: 57, scope: !337)
!350 = !DILocation(line: 24, column: 63, scope: !337)
!351 = !DILocation(line: 24, column: 69, scope: !337)
!352 = !DILocation(line: 24, column: 49, scope: !337, atomGroup: 1, atomRank: 2)
!353 = !DILocation(line: 24, column: 32, scope: !337, atomGroup: 1, atomRank: 1)
!354 = distinct !DISubprogram(name: "lerp", scope: !2, file: !2, line: 26, type: !107, scopeLine: 26, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !355, keyInstructions: true)
!355 = !{!356, !357, !358}
!356 = !DILocalVariable(name: "t", arg: 1, scope: !354, file: !2, line: 26, type: !36)
!357 = !DILocalVariable(name: "a", arg: 2, scope: !354, file: !2, line: 26, type: !36)
!358 = !DILocalVariable(name: "b", arg: 3, scope: !354, file: !2, line: 26, type: !36)
!359 = !DILocation(line: 26, column: 27, scope: !354)
!360 = !DILocation(line: 26, column: 37, scope: !354)
!361 = !DILocation(line: 26, column: 47, scope: !354)
!362 = !DILocation(line: 26, column: 59, scope: !354)
!363 = !DILocation(line: 26, column: 63, scope: !354)
!364 = !DILocation(line: 26, column: 68, scope: !354)
!365 = !DILocation(line: 26, column: 72, scope: !354)
!366 = !DILocation(line: 26, column: 70, scope: !354)
!367 = !DILocation(line: 26, column: 61, scope: !354, atomGroup: 1, atomRank: 2)
!368 = !DILocation(line: 26, column: 52, scope: !354, atomGroup: 1, atomRank: 1)
!369 = distinct !DISubprogram(name: "grad", scope: !2, file: !2, line: 28, type: !370, scopeLine: 28, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !372, keyInstructions: true)
!370 = !DISubroutineType(types: !371)
!371 = !{!36, !11, !36, !36, !36}
!372 = !{!373, !374, !375, !376, !377, !378, !379}
!373 = !DILocalVariable(name: "hash", arg: 1, scope: !369, file: !2, line: 28, type: !11)
!374 = !DILocalVariable(name: "x", arg: 2, scope: !369, file: !2, line: 28, type: !36)
!375 = !DILocalVariable(name: "y", arg: 3, scope: !369, file: !2, line: 28, type: !36)
!376 = !DILocalVariable(name: "z", arg: 4, scope: !369, file: !2, line: 28, type: !36)
!377 = !DILocalVariable(name: "h", scope: !369, file: !2, line: 29, type: !11)
!378 = !DILocalVariable(name: "u", scope: !369, file: !2, line: 30, type: !36)
!379 = !DILocalVariable(name: "v", scope: !369, file: !2, line: 31, type: !36)
!380 = !DILocation(line: 28, column: 24, scope: !369)
!381 = !DILocation(line: 28, column: 37, scope: !369)
!382 = !DILocation(line: 28, column: 47, scope: !369)
!383 = !DILocation(line: 28, column: 57, scope: !369)
!384 = !DILocation(line: 29, column: 3, scope: !369)
!385 = !DILocation(line: 29, column: 7, scope: !369)
!386 = !DILocation(line: 29, column: 11, scope: !369)
!387 = !DILocation(line: 29, column: 16, scope: !369, atomGroup: 1, atomRank: 2)
!388 = !DILocation(line: 29, column: 7, scope: !369, atomGroup: 1, atomRank: 1)
!389 = !DILocation(line: 30, column: 3, scope: !369)
!390 = !DILocation(line: 30, column: 10, scope: !369)
!391 = !DILocation(line: 30, column: 14, scope: !369)
!392 = !DILocation(line: 30, column: 15, scope: !369, atomGroup: 3, atomRank: 2)
!393 = !DILocation(line: 30, column: 14, scope: !369, atomGroup: 3, atomRank: 1)
!394 = !DILocation(line: 30, column: 20, scope: !369)
!395 = !DILocation(line: 30, column: 24, scope: !369)
!396 = !DILocation(line: 30, column: 14, scope: !369, atomGroup: 2, atomRank: 2)
!397 = !DILocation(line: 30, column: 10, scope: !369, atomGroup: 2, atomRank: 1)
!398 = !DILocation(line: 31, column: 10, scope: !369)
!399 = !DILocation(line: 31, column: 14, scope: !369)
!400 = !DILocation(line: 31, column: 15, scope: !369, atomGroup: 5, atomRank: 2)
!401 = !DILocation(line: 31, column: 14, scope: !369, atomGroup: 5, atomRank: 1)
!402 = !DILocation(line: 31, column: 20, scope: !369)
!403 = !DILocation(line: 31, column: 24, scope: !369)
!404 = !DILocation(line: 31, column: 25, scope: !369, atomGroup: 6, atomRank: 2)
!405 = !DILocation(line: 31, column: 29, scope: !369, atomGroup: 6, atomRank: 1)
!406 = !DILocation(line: 31, column: 31, scope: !369)
!407 = !DILocation(line: 31, column: 32, scope: !369, atomGroup: 7, atomRank: 2)
!408 = !DILocation(line: 31, column: 24, scope: !369, atomGroup: 7, atomRank: 1)
!409 = !DILocation(line: 31, column: 39, scope: !369)
!410 = !DILocation(line: 31, column: 43, scope: !369)
!411 = !DILocation(line: 31, column: 14, scope: !369, atomGroup: 4, atomRank: 2)
!412 = !DILocation(line: 31, column: 10, scope: !369, atomGroup: 4, atomRank: 1)
!413 = !DILocation(line: 32, column: 12, scope: !369)
!414 = !DILocation(line: 32, column: 13, scope: !369)
!415 = !DILocation(line: 32, column: 17, scope: !369, atomGroup: 9, atomRank: 2)
!416 = !DILocation(line: 32, column: 11, scope: !369, atomGroup: 9, atomRank: 1)
!417 = !DILocation(line: 32, column: 24, scope: !369)
!418 = !DILocation(line: 32, column: 11, scope: !369)
!419 = !DILocation(line: 32, column: 29, scope: !369)
!420 = !DILocation(line: 32, column: 28, scope: !369)
!421 = !DILocation(line: 32, column: 36, scope: !369)
!422 = !DILocation(line: 32, column: 37, scope: !369)
!423 = !DILocation(line: 32, column: 41, scope: !369, atomGroup: 10, atomRank: 2)
!424 = !DILocation(line: 32, column: 35, scope: !369, atomGroup: 10, atomRank: 1)
!425 = !DILocation(line: 32, column: 48, scope: !369)
!426 = !DILocation(line: 32, column: 35, scope: !369)
!427 = !DILocation(line: 32, column: 53, scope: !369)
!428 = !DILocation(line: 32, column: 52, scope: !369)
!429 = !DILocation(line: 32, column: 32, scope: !369, atomGroup: 11, atomRank: 2)
!430 = !DILocation(line: 33, column: 1, scope: !369)
!431 = !DILocation(line: 32, column: 3, scope: !369, atomGroup: 11, atomRank: 1)
