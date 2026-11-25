; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/matmul_f64_4x4.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/matmul_f64_4x4.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/matmul_f64_4x4.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.A = private unnamed_addr constant [4 x [4 x double]] [[4 x double] [double 4.500000e+00, double 1.300000e+00, double 6.000000e+00, double 4.100000e+00], [4 x double] [double 2.500000e+00, double 7.200000e+00, double 7.700000e+00, double 1.700000e+00], [4 x double] [double 6.700000e+00, double 1.300000e+00, double 9.400000e+00, double 1.300000e+00], [4 x double] [double 1.100000e+00, double 2.200000e+00, double 3.000000e+00, double 2.100000e+00]], align 16
@__const.main.B = private unnamed_addr constant [4 x [4 x double]] [[4 x double] [double 1.000000e+00, double 7.900000e+00, double 5.100000e+00, double 3.400000e+00], [4 x double] [double 6.600000e+00, double 2.800000e+00, double 5.400000e+00, double f0x4022666666666666], [4 x double] [double 5.000000e+00, double 4.100000e+00, double 4.100000e+00, double 9.900000e+00], [4 x double] [double 8.400000e+00, double 3.700000e+00, double 9.500000e+00, double 6.400000e+00]], align 16
@.str = private unnamed_addr constant [6 x i8] c"%8.2f\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [1 x i8] zeroinitializer, align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @wrap_mul4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #0 !dbg !25 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  store ptr %0, ptr %4, align 8, !tbaa !39
    #dbg_declare(ptr %4, !36, !DIExpression(), !42)
  store ptr %1, ptr %5, align 8, !tbaa !39
    #dbg_declare(ptr %5, !37, !DIExpression(), !43)
  store ptr %2, ptr %6, align 8, !tbaa !39
    #dbg_declare(ptr %6, !38, !DIExpression(), !44)
  %7 = load ptr, ptr %4, align 8, !dbg !45, !tbaa !39
  %8 = load ptr, ptr %5, align 8, !dbg !46, !tbaa !39
  %9 = load ptr, ptr %6, align 8, !dbg !47, !tbaa !39
  call void @mul4(ptr noundef %7, ptr noundef %8, ptr noundef %9), !dbg !48
  ret void, !dbg !49
}

; Function Attrs: nounwind uwtable
define internal void @mul4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #1 !dbg !50 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca [16 x double], align 16
  store ptr %0, ptr %4, align 8, !tbaa !39
    #dbg_declare(ptr %4, !52, !DIExpression(), !61)
  store ptr %1, ptr %5, align 8, !tbaa !39
    #dbg_declare(ptr %5, !53, !DIExpression(), !62)
  store ptr %2, ptr %6, align 8, !tbaa !39
    #dbg_declare(ptr %6, !54, !DIExpression(), !63)
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !64
    #dbg_declare(ptr %7, !55, !DIExpression(), !65)
  call void @llvm.lifetime.start.p0(ptr %8) #5, !dbg !66
    #dbg_declare(ptr %8, !57, !DIExpression(), !67)
  %9 = load ptr, ptr %5, align 8, !dbg !68, !tbaa !39
  %10 = getelementptr inbounds [4 x double], ptr %9, i64 0, !dbg !68
  %11 = getelementptr inbounds [4 x double], ptr %10, i64 0, i64 0, !dbg !68
  %12 = load double, ptr %11, align 8, !dbg !68, !tbaa !69
  %13 = load ptr, ptr %6, align 8, !dbg !71, !tbaa !39
  %14 = getelementptr inbounds [4 x double], ptr %13, i64 0, !dbg !71
  %15 = getelementptr inbounds [4 x double], ptr %14, i64 0, i64 0, !dbg !71
  %16 = load double, ptr %15, align 8, !dbg !71, !tbaa !69
  %17 = load ptr, ptr %5, align 8, !dbg !72, !tbaa !39
  %18 = getelementptr inbounds [4 x double], ptr %17, i64 0, !dbg !72
  %19 = getelementptr inbounds [4 x double], ptr %18, i64 0, i64 1, !dbg !72
  %20 = load double, ptr %19, align 8, !dbg !72, !tbaa !69
  %21 = load ptr, ptr %6, align 8, !dbg !73, !tbaa !39
  %22 = getelementptr inbounds [4 x double], ptr %21, i64 1, !dbg !73
  %23 = getelementptr inbounds [4 x double], ptr %22, i64 0, i64 0, !dbg !73
  %24 = load double, ptr %23, align 8, !dbg !73, !tbaa !69
  %25 = fmul double %20, %24, !dbg !74
  %26 = call double @llvm.fmuladd.f64(double %12, double %16, double %25), !dbg !75
  %27 = load ptr, ptr %5, align 8, !dbg !76, !tbaa !39
  %28 = getelementptr inbounds [4 x double], ptr %27, i64 0, !dbg !76
  %29 = getelementptr inbounds [4 x double], ptr %28, i64 0, i64 2, !dbg !76
  %30 = load double, ptr %29, align 8, !dbg !76, !tbaa !69
  %31 = load ptr, ptr %6, align 8, !dbg !77, !tbaa !39
  %32 = getelementptr inbounds [4 x double], ptr %31, i64 2, !dbg !77
  %33 = getelementptr inbounds [4 x double], ptr %32, i64 0, i64 0, !dbg !77
  %34 = load double, ptr %33, align 8, !dbg !77, !tbaa !69
  %35 = call double @llvm.fmuladd.f64(double %30, double %34, double %26), !dbg !78
  %36 = load ptr, ptr %5, align 8, !dbg !79, !tbaa !39
  %37 = getelementptr inbounds [4 x double], ptr %36, i64 0, !dbg !79
  %38 = getelementptr inbounds [4 x double], ptr %37, i64 0, i64 3, !dbg !79
  %39 = load double, ptr %38, align 8, !dbg !79, !tbaa !69
  %40 = load ptr, ptr %6, align 8, !dbg !80, !tbaa !39
  %41 = getelementptr inbounds [4 x double], ptr %40, i64 3, !dbg !80
  %42 = getelementptr inbounds [4 x double], ptr %41, i64 0, i64 0, !dbg !80
  %43 = load double, ptr %42, align 8, !dbg !80, !tbaa !69
  %44 = call double @llvm.fmuladd.f64(double %39, double %43, double %35), !dbg !81
  %45 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 0, !dbg !82
  store double %44, ptr %45, align 16, !dbg !83, !tbaa !69
  %46 = load ptr, ptr %5, align 8, !dbg !84, !tbaa !39
  %47 = getelementptr inbounds [4 x double], ptr %46, i64 0, !dbg !84
  %48 = getelementptr inbounds [4 x double], ptr %47, i64 0, i64 0, !dbg !84
  %49 = load double, ptr %48, align 8, !dbg !84, !tbaa !69
  %50 = load ptr, ptr %6, align 8, !dbg !85, !tbaa !39
  %51 = getelementptr inbounds [4 x double], ptr %50, i64 0, !dbg !85
  %52 = getelementptr inbounds [4 x double], ptr %51, i64 0, i64 1, !dbg !85
  %53 = load double, ptr %52, align 8, !dbg !85, !tbaa !69
  %54 = load ptr, ptr %5, align 8, !dbg !86, !tbaa !39
  %55 = getelementptr inbounds [4 x double], ptr %54, i64 0, !dbg !86
  %56 = getelementptr inbounds [4 x double], ptr %55, i64 0, i64 1, !dbg !86
  %57 = load double, ptr %56, align 8, !dbg !86, !tbaa !69
  %58 = load ptr, ptr %6, align 8, !dbg !87, !tbaa !39
  %59 = getelementptr inbounds [4 x double], ptr %58, i64 1, !dbg !87
  %60 = getelementptr inbounds [4 x double], ptr %59, i64 0, i64 1, !dbg !87
  %61 = load double, ptr %60, align 8, !dbg !87, !tbaa !69
  %62 = fmul double %57, %61, !dbg !88
  %63 = call double @llvm.fmuladd.f64(double %49, double %53, double %62), !dbg !89
  %64 = load ptr, ptr %5, align 8, !dbg !90, !tbaa !39
  %65 = getelementptr inbounds [4 x double], ptr %64, i64 0, !dbg !90
  %66 = getelementptr inbounds [4 x double], ptr %65, i64 0, i64 2, !dbg !90
  %67 = load double, ptr %66, align 8, !dbg !90, !tbaa !69
  %68 = load ptr, ptr %6, align 8, !dbg !91, !tbaa !39
  %69 = getelementptr inbounds [4 x double], ptr %68, i64 2, !dbg !91
  %70 = getelementptr inbounds [4 x double], ptr %69, i64 0, i64 1, !dbg !91
  %71 = load double, ptr %70, align 8, !dbg !91, !tbaa !69
  %72 = call double @llvm.fmuladd.f64(double %67, double %71, double %63), !dbg !92
  %73 = load ptr, ptr %5, align 8, !dbg !93, !tbaa !39
  %74 = getelementptr inbounds [4 x double], ptr %73, i64 0, !dbg !93
  %75 = getelementptr inbounds [4 x double], ptr %74, i64 0, i64 3, !dbg !93
  %76 = load double, ptr %75, align 8, !dbg !93, !tbaa !69
  %77 = load ptr, ptr %6, align 8, !dbg !94, !tbaa !39
  %78 = getelementptr inbounds [4 x double], ptr %77, i64 3, !dbg !94
  %79 = getelementptr inbounds [4 x double], ptr %78, i64 0, i64 1, !dbg !94
  %80 = load double, ptr %79, align 8, !dbg !94, !tbaa !69
  %81 = call double @llvm.fmuladd.f64(double %76, double %80, double %72), !dbg !95
  %82 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 1, !dbg !96
  store double %81, ptr %82, align 8, !dbg !97, !tbaa !69
  %83 = load ptr, ptr %5, align 8, !dbg !98, !tbaa !39
  %84 = getelementptr inbounds [4 x double], ptr %83, i64 0, !dbg !98
  %85 = getelementptr inbounds [4 x double], ptr %84, i64 0, i64 0, !dbg !98
  %86 = load double, ptr %85, align 8, !dbg !98, !tbaa !69
  %87 = load ptr, ptr %6, align 8, !dbg !99, !tbaa !39
  %88 = getelementptr inbounds [4 x double], ptr %87, i64 0, !dbg !99
  %89 = getelementptr inbounds [4 x double], ptr %88, i64 0, i64 2, !dbg !99
  %90 = load double, ptr %89, align 8, !dbg !99, !tbaa !69
  %91 = load ptr, ptr %5, align 8, !dbg !100, !tbaa !39
  %92 = getelementptr inbounds [4 x double], ptr %91, i64 0, !dbg !100
  %93 = getelementptr inbounds [4 x double], ptr %92, i64 0, i64 1, !dbg !100
  %94 = load double, ptr %93, align 8, !dbg !100, !tbaa !69
  %95 = load ptr, ptr %6, align 8, !dbg !101, !tbaa !39
  %96 = getelementptr inbounds [4 x double], ptr %95, i64 1, !dbg !101
  %97 = getelementptr inbounds [4 x double], ptr %96, i64 0, i64 2, !dbg !101
  %98 = load double, ptr %97, align 8, !dbg !101, !tbaa !69
  %99 = fmul double %94, %98, !dbg !102
  %100 = call double @llvm.fmuladd.f64(double %86, double %90, double %99), !dbg !103
  %101 = load ptr, ptr %5, align 8, !dbg !104, !tbaa !39
  %102 = getelementptr inbounds [4 x double], ptr %101, i64 0, !dbg !104
  %103 = getelementptr inbounds [4 x double], ptr %102, i64 0, i64 2, !dbg !104
  %104 = load double, ptr %103, align 8, !dbg !104, !tbaa !69
  %105 = load ptr, ptr %6, align 8, !dbg !105, !tbaa !39
  %106 = getelementptr inbounds [4 x double], ptr %105, i64 2, !dbg !105
  %107 = getelementptr inbounds [4 x double], ptr %106, i64 0, i64 2, !dbg !105
  %108 = load double, ptr %107, align 8, !dbg !105, !tbaa !69
  %109 = call double @llvm.fmuladd.f64(double %104, double %108, double %100), !dbg !106
  %110 = load ptr, ptr %5, align 8, !dbg !107, !tbaa !39
  %111 = getelementptr inbounds [4 x double], ptr %110, i64 0, !dbg !107
  %112 = getelementptr inbounds [4 x double], ptr %111, i64 0, i64 3, !dbg !107
  %113 = load double, ptr %112, align 8, !dbg !107, !tbaa !69
  %114 = load ptr, ptr %6, align 8, !dbg !108, !tbaa !39
  %115 = getelementptr inbounds [4 x double], ptr %114, i64 3, !dbg !108
  %116 = getelementptr inbounds [4 x double], ptr %115, i64 0, i64 2, !dbg !108
  %117 = load double, ptr %116, align 8, !dbg !108, !tbaa !69
  %118 = call double @llvm.fmuladd.f64(double %113, double %117, double %109), !dbg !109
  %119 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 2, !dbg !110
  store double %118, ptr %119, align 16, !dbg !111, !tbaa !69
  %120 = load ptr, ptr %5, align 8, !dbg !112, !tbaa !39
  %121 = getelementptr inbounds [4 x double], ptr %120, i64 0, !dbg !112
  %122 = getelementptr inbounds [4 x double], ptr %121, i64 0, i64 0, !dbg !112
  %123 = load double, ptr %122, align 8, !dbg !112, !tbaa !69
  %124 = load ptr, ptr %6, align 8, !dbg !113, !tbaa !39
  %125 = getelementptr inbounds [4 x double], ptr %124, i64 0, !dbg !113
  %126 = getelementptr inbounds [4 x double], ptr %125, i64 0, i64 3, !dbg !113
  %127 = load double, ptr %126, align 8, !dbg !113, !tbaa !69
  %128 = load ptr, ptr %5, align 8, !dbg !114, !tbaa !39
  %129 = getelementptr inbounds [4 x double], ptr %128, i64 0, !dbg !114
  %130 = getelementptr inbounds [4 x double], ptr %129, i64 0, i64 1, !dbg !114
  %131 = load double, ptr %130, align 8, !dbg !114, !tbaa !69
  %132 = load ptr, ptr %6, align 8, !dbg !115, !tbaa !39
  %133 = getelementptr inbounds [4 x double], ptr %132, i64 1, !dbg !115
  %134 = getelementptr inbounds [4 x double], ptr %133, i64 0, i64 3, !dbg !115
  %135 = load double, ptr %134, align 8, !dbg !115, !tbaa !69
  %136 = fmul double %131, %135, !dbg !116
  %137 = call double @llvm.fmuladd.f64(double %123, double %127, double %136), !dbg !117
  %138 = load ptr, ptr %5, align 8, !dbg !118, !tbaa !39
  %139 = getelementptr inbounds [4 x double], ptr %138, i64 0, !dbg !118
  %140 = getelementptr inbounds [4 x double], ptr %139, i64 0, i64 2, !dbg !118
  %141 = load double, ptr %140, align 8, !dbg !118, !tbaa !69
  %142 = load ptr, ptr %6, align 8, !dbg !119, !tbaa !39
  %143 = getelementptr inbounds [4 x double], ptr %142, i64 2, !dbg !119
  %144 = getelementptr inbounds [4 x double], ptr %143, i64 0, i64 3, !dbg !119
  %145 = load double, ptr %144, align 8, !dbg !119, !tbaa !69
  %146 = call double @llvm.fmuladd.f64(double %141, double %145, double %137), !dbg !120
  %147 = load ptr, ptr %5, align 8, !dbg !121, !tbaa !39
  %148 = getelementptr inbounds [4 x double], ptr %147, i64 0, !dbg !121
  %149 = getelementptr inbounds [4 x double], ptr %148, i64 0, i64 3, !dbg !121
  %150 = load double, ptr %149, align 8, !dbg !121, !tbaa !69
  %151 = load ptr, ptr %6, align 8, !dbg !122, !tbaa !39
  %152 = getelementptr inbounds [4 x double], ptr %151, i64 3, !dbg !122
  %153 = getelementptr inbounds [4 x double], ptr %152, i64 0, i64 3, !dbg !122
  %154 = load double, ptr %153, align 8, !dbg !122, !tbaa !69
  %155 = call double @llvm.fmuladd.f64(double %150, double %154, double %146), !dbg !123
  %156 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 3, !dbg !124
  store double %155, ptr %156, align 8, !dbg !125, !tbaa !69
  %157 = load ptr, ptr %5, align 8, !dbg !126, !tbaa !39
  %158 = getelementptr inbounds [4 x double], ptr %157, i64 1, !dbg !126
  %159 = getelementptr inbounds [4 x double], ptr %158, i64 0, i64 0, !dbg !126
  %160 = load double, ptr %159, align 8, !dbg !126, !tbaa !69
  %161 = load ptr, ptr %6, align 8, !dbg !127, !tbaa !39
  %162 = getelementptr inbounds [4 x double], ptr %161, i64 0, !dbg !127
  %163 = getelementptr inbounds [4 x double], ptr %162, i64 0, i64 0, !dbg !127
  %164 = load double, ptr %163, align 8, !dbg !127, !tbaa !69
  %165 = load ptr, ptr %5, align 8, !dbg !128, !tbaa !39
  %166 = getelementptr inbounds [4 x double], ptr %165, i64 1, !dbg !128
  %167 = getelementptr inbounds [4 x double], ptr %166, i64 0, i64 1, !dbg !128
  %168 = load double, ptr %167, align 8, !dbg !128, !tbaa !69
  %169 = load ptr, ptr %6, align 8, !dbg !129, !tbaa !39
  %170 = getelementptr inbounds [4 x double], ptr %169, i64 1, !dbg !129
  %171 = getelementptr inbounds [4 x double], ptr %170, i64 0, i64 0, !dbg !129
  %172 = load double, ptr %171, align 8, !dbg !129, !tbaa !69
  %173 = fmul double %168, %172, !dbg !130
  %174 = call double @llvm.fmuladd.f64(double %160, double %164, double %173), !dbg !131
  %175 = load ptr, ptr %5, align 8, !dbg !132, !tbaa !39
  %176 = getelementptr inbounds [4 x double], ptr %175, i64 1, !dbg !132
  %177 = getelementptr inbounds [4 x double], ptr %176, i64 0, i64 2, !dbg !132
  %178 = load double, ptr %177, align 8, !dbg !132, !tbaa !69
  %179 = load ptr, ptr %6, align 8, !dbg !133, !tbaa !39
  %180 = getelementptr inbounds [4 x double], ptr %179, i64 2, !dbg !133
  %181 = getelementptr inbounds [4 x double], ptr %180, i64 0, i64 0, !dbg !133
  %182 = load double, ptr %181, align 8, !dbg !133, !tbaa !69
  %183 = call double @llvm.fmuladd.f64(double %178, double %182, double %174), !dbg !134
  %184 = load ptr, ptr %5, align 8, !dbg !135, !tbaa !39
  %185 = getelementptr inbounds [4 x double], ptr %184, i64 1, !dbg !135
  %186 = getelementptr inbounds [4 x double], ptr %185, i64 0, i64 3, !dbg !135
  %187 = load double, ptr %186, align 8, !dbg !135, !tbaa !69
  %188 = load ptr, ptr %6, align 8, !dbg !136, !tbaa !39
  %189 = getelementptr inbounds [4 x double], ptr %188, i64 3, !dbg !136
  %190 = getelementptr inbounds [4 x double], ptr %189, i64 0, i64 0, !dbg !136
  %191 = load double, ptr %190, align 8, !dbg !136, !tbaa !69
  %192 = call double @llvm.fmuladd.f64(double %187, double %191, double %183), !dbg !137
  %193 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 4, !dbg !138
  store double %192, ptr %193, align 16, !dbg !139, !tbaa !69
  %194 = load ptr, ptr %5, align 8, !dbg !140, !tbaa !39
  %195 = getelementptr inbounds [4 x double], ptr %194, i64 1, !dbg !140
  %196 = getelementptr inbounds [4 x double], ptr %195, i64 0, i64 0, !dbg !140
  %197 = load double, ptr %196, align 8, !dbg !140, !tbaa !69
  %198 = load ptr, ptr %6, align 8, !dbg !141, !tbaa !39
  %199 = getelementptr inbounds [4 x double], ptr %198, i64 0, !dbg !141
  %200 = getelementptr inbounds [4 x double], ptr %199, i64 0, i64 1, !dbg !141
  %201 = load double, ptr %200, align 8, !dbg !141, !tbaa !69
  %202 = load ptr, ptr %5, align 8, !dbg !142, !tbaa !39
  %203 = getelementptr inbounds [4 x double], ptr %202, i64 1, !dbg !142
  %204 = getelementptr inbounds [4 x double], ptr %203, i64 0, i64 1, !dbg !142
  %205 = load double, ptr %204, align 8, !dbg !142, !tbaa !69
  %206 = load ptr, ptr %6, align 8, !dbg !143, !tbaa !39
  %207 = getelementptr inbounds [4 x double], ptr %206, i64 1, !dbg !143
  %208 = getelementptr inbounds [4 x double], ptr %207, i64 0, i64 1, !dbg !143
  %209 = load double, ptr %208, align 8, !dbg !143, !tbaa !69
  %210 = fmul double %205, %209, !dbg !144
  %211 = call double @llvm.fmuladd.f64(double %197, double %201, double %210), !dbg !145
  %212 = load ptr, ptr %5, align 8, !dbg !146, !tbaa !39
  %213 = getelementptr inbounds [4 x double], ptr %212, i64 1, !dbg !146
  %214 = getelementptr inbounds [4 x double], ptr %213, i64 0, i64 2, !dbg !146
  %215 = load double, ptr %214, align 8, !dbg !146, !tbaa !69
  %216 = load ptr, ptr %6, align 8, !dbg !147, !tbaa !39
  %217 = getelementptr inbounds [4 x double], ptr %216, i64 2, !dbg !147
  %218 = getelementptr inbounds [4 x double], ptr %217, i64 0, i64 1, !dbg !147
  %219 = load double, ptr %218, align 8, !dbg !147, !tbaa !69
  %220 = call double @llvm.fmuladd.f64(double %215, double %219, double %211), !dbg !148
  %221 = load ptr, ptr %5, align 8, !dbg !149, !tbaa !39
  %222 = getelementptr inbounds [4 x double], ptr %221, i64 1, !dbg !149
  %223 = getelementptr inbounds [4 x double], ptr %222, i64 0, i64 3, !dbg !149
  %224 = load double, ptr %223, align 8, !dbg !149, !tbaa !69
  %225 = load ptr, ptr %6, align 8, !dbg !150, !tbaa !39
  %226 = getelementptr inbounds [4 x double], ptr %225, i64 3, !dbg !150
  %227 = getelementptr inbounds [4 x double], ptr %226, i64 0, i64 1, !dbg !150
  %228 = load double, ptr %227, align 8, !dbg !150, !tbaa !69
  %229 = call double @llvm.fmuladd.f64(double %224, double %228, double %220), !dbg !151
  %230 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 5, !dbg !152
  store double %229, ptr %230, align 8, !dbg !153, !tbaa !69
  %231 = load ptr, ptr %5, align 8, !dbg !154, !tbaa !39
  %232 = getelementptr inbounds [4 x double], ptr %231, i64 1, !dbg !154
  %233 = getelementptr inbounds [4 x double], ptr %232, i64 0, i64 0, !dbg !154
  %234 = load double, ptr %233, align 8, !dbg !154, !tbaa !69
  %235 = load ptr, ptr %6, align 8, !dbg !155, !tbaa !39
  %236 = getelementptr inbounds [4 x double], ptr %235, i64 0, !dbg !155
  %237 = getelementptr inbounds [4 x double], ptr %236, i64 0, i64 2, !dbg !155
  %238 = load double, ptr %237, align 8, !dbg !155, !tbaa !69
  %239 = load ptr, ptr %5, align 8, !dbg !156, !tbaa !39
  %240 = getelementptr inbounds [4 x double], ptr %239, i64 1, !dbg !156
  %241 = getelementptr inbounds [4 x double], ptr %240, i64 0, i64 1, !dbg !156
  %242 = load double, ptr %241, align 8, !dbg !156, !tbaa !69
  %243 = load ptr, ptr %6, align 8, !dbg !157, !tbaa !39
  %244 = getelementptr inbounds [4 x double], ptr %243, i64 1, !dbg !157
  %245 = getelementptr inbounds [4 x double], ptr %244, i64 0, i64 2, !dbg !157
  %246 = load double, ptr %245, align 8, !dbg !157, !tbaa !69
  %247 = fmul double %242, %246, !dbg !158
  %248 = call double @llvm.fmuladd.f64(double %234, double %238, double %247), !dbg !159
  %249 = load ptr, ptr %5, align 8, !dbg !160, !tbaa !39
  %250 = getelementptr inbounds [4 x double], ptr %249, i64 1, !dbg !160
  %251 = getelementptr inbounds [4 x double], ptr %250, i64 0, i64 2, !dbg !160
  %252 = load double, ptr %251, align 8, !dbg !160, !tbaa !69
  %253 = load ptr, ptr %6, align 8, !dbg !161, !tbaa !39
  %254 = getelementptr inbounds [4 x double], ptr %253, i64 2, !dbg !161
  %255 = getelementptr inbounds [4 x double], ptr %254, i64 0, i64 2, !dbg !161
  %256 = load double, ptr %255, align 8, !dbg !161, !tbaa !69
  %257 = call double @llvm.fmuladd.f64(double %252, double %256, double %248), !dbg !162
  %258 = load ptr, ptr %5, align 8, !dbg !163, !tbaa !39
  %259 = getelementptr inbounds [4 x double], ptr %258, i64 1, !dbg !163
  %260 = getelementptr inbounds [4 x double], ptr %259, i64 0, i64 3, !dbg !163
  %261 = load double, ptr %260, align 8, !dbg !163, !tbaa !69
  %262 = load ptr, ptr %6, align 8, !dbg !164, !tbaa !39
  %263 = getelementptr inbounds [4 x double], ptr %262, i64 3, !dbg !164
  %264 = getelementptr inbounds [4 x double], ptr %263, i64 0, i64 2, !dbg !164
  %265 = load double, ptr %264, align 8, !dbg !164, !tbaa !69
  %266 = call double @llvm.fmuladd.f64(double %261, double %265, double %257), !dbg !165
  %267 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 6, !dbg !166
  store double %266, ptr %267, align 16, !dbg !167, !tbaa !69
  %268 = load ptr, ptr %5, align 8, !dbg !168, !tbaa !39
  %269 = getelementptr inbounds [4 x double], ptr %268, i64 1, !dbg !168
  %270 = getelementptr inbounds [4 x double], ptr %269, i64 0, i64 0, !dbg !168
  %271 = load double, ptr %270, align 8, !dbg !168, !tbaa !69
  %272 = load ptr, ptr %6, align 8, !dbg !169, !tbaa !39
  %273 = getelementptr inbounds [4 x double], ptr %272, i64 0, !dbg !169
  %274 = getelementptr inbounds [4 x double], ptr %273, i64 0, i64 3, !dbg !169
  %275 = load double, ptr %274, align 8, !dbg !169, !tbaa !69
  %276 = load ptr, ptr %5, align 8, !dbg !170, !tbaa !39
  %277 = getelementptr inbounds [4 x double], ptr %276, i64 1, !dbg !170
  %278 = getelementptr inbounds [4 x double], ptr %277, i64 0, i64 1, !dbg !170
  %279 = load double, ptr %278, align 8, !dbg !170, !tbaa !69
  %280 = load ptr, ptr %6, align 8, !dbg !171, !tbaa !39
  %281 = getelementptr inbounds [4 x double], ptr %280, i64 1, !dbg !171
  %282 = getelementptr inbounds [4 x double], ptr %281, i64 0, i64 3, !dbg !171
  %283 = load double, ptr %282, align 8, !dbg !171, !tbaa !69
  %284 = fmul double %279, %283, !dbg !172
  %285 = call double @llvm.fmuladd.f64(double %271, double %275, double %284), !dbg !173
  %286 = load ptr, ptr %5, align 8, !dbg !174, !tbaa !39
  %287 = getelementptr inbounds [4 x double], ptr %286, i64 1, !dbg !174
  %288 = getelementptr inbounds [4 x double], ptr %287, i64 0, i64 2, !dbg !174
  %289 = load double, ptr %288, align 8, !dbg !174, !tbaa !69
  %290 = load ptr, ptr %6, align 8, !dbg !175, !tbaa !39
  %291 = getelementptr inbounds [4 x double], ptr %290, i64 2, !dbg !175
  %292 = getelementptr inbounds [4 x double], ptr %291, i64 0, i64 3, !dbg !175
  %293 = load double, ptr %292, align 8, !dbg !175, !tbaa !69
  %294 = call double @llvm.fmuladd.f64(double %289, double %293, double %285), !dbg !176
  %295 = load ptr, ptr %5, align 8, !dbg !177, !tbaa !39
  %296 = getelementptr inbounds [4 x double], ptr %295, i64 1, !dbg !177
  %297 = getelementptr inbounds [4 x double], ptr %296, i64 0, i64 3, !dbg !177
  %298 = load double, ptr %297, align 8, !dbg !177, !tbaa !69
  %299 = load ptr, ptr %6, align 8, !dbg !178, !tbaa !39
  %300 = getelementptr inbounds [4 x double], ptr %299, i64 3, !dbg !178
  %301 = getelementptr inbounds [4 x double], ptr %300, i64 0, i64 3, !dbg !178
  %302 = load double, ptr %301, align 8, !dbg !178, !tbaa !69
  %303 = call double @llvm.fmuladd.f64(double %298, double %302, double %294), !dbg !179
  %304 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 7, !dbg !180
  store double %303, ptr %304, align 8, !dbg !181, !tbaa !69
  %305 = load ptr, ptr %5, align 8, !dbg !182, !tbaa !39
  %306 = getelementptr inbounds [4 x double], ptr %305, i64 2, !dbg !182
  %307 = getelementptr inbounds [4 x double], ptr %306, i64 0, i64 0, !dbg !182
  %308 = load double, ptr %307, align 8, !dbg !182, !tbaa !69
  %309 = load ptr, ptr %6, align 8, !dbg !183, !tbaa !39
  %310 = getelementptr inbounds [4 x double], ptr %309, i64 0, !dbg !183
  %311 = getelementptr inbounds [4 x double], ptr %310, i64 0, i64 0, !dbg !183
  %312 = load double, ptr %311, align 8, !dbg !183, !tbaa !69
  %313 = load ptr, ptr %5, align 8, !dbg !184, !tbaa !39
  %314 = getelementptr inbounds [4 x double], ptr %313, i64 2, !dbg !184
  %315 = getelementptr inbounds [4 x double], ptr %314, i64 0, i64 1, !dbg !184
  %316 = load double, ptr %315, align 8, !dbg !184, !tbaa !69
  %317 = load ptr, ptr %6, align 8, !dbg !185, !tbaa !39
  %318 = getelementptr inbounds [4 x double], ptr %317, i64 1, !dbg !185
  %319 = getelementptr inbounds [4 x double], ptr %318, i64 0, i64 0, !dbg !185
  %320 = load double, ptr %319, align 8, !dbg !185, !tbaa !69
  %321 = fmul double %316, %320, !dbg !186
  %322 = call double @llvm.fmuladd.f64(double %308, double %312, double %321), !dbg !187
  %323 = load ptr, ptr %5, align 8, !dbg !188, !tbaa !39
  %324 = getelementptr inbounds [4 x double], ptr %323, i64 2, !dbg !188
  %325 = getelementptr inbounds [4 x double], ptr %324, i64 0, i64 2, !dbg !188
  %326 = load double, ptr %325, align 8, !dbg !188, !tbaa !69
  %327 = load ptr, ptr %6, align 8, !dbg !189, !tbaa !39
  %328 = getelementptr inbounds [4 x double], ptr %327, i64 2, !dbg !189
  %329 = getelementptr inbounds [4 x double], ptr %328, i64 0, i64 0, !dbg !189
  %330 = load double, ptr %329, align 8, !dbg !189, !tbaa !69
  %331 = call double @llvm.fmuladd.f64(double %326, double %330, double %322), !dbg !190
  %332 = load ptr, ptr %5, align 8, !dbg !191, !tbaa !39
  %333 = getelementptr inbounds [4 x double], ptr %332, i64 2, !dbg !191
  %334 = getelementptr inbounds [4 x double], ptr %333, i64 0, i64 3, !dbg !191
  %335 = load double, ptr %334, align 8, !dbg !191, !tbaa !69
  %336 = load ptr, ptr %6, align 8, !dbg !192, !tbaa !39
  %337 = getelementptr inbounds [4 x double], ptr %336, i64 3, !dbg !192
  %338 = getelementptr inbounds [4 x double], ptr %337, i64 0, i64 0, !dbg !192
  %339 = load double, ptr %338, align 8, !dbg !192, !tbaa !69
  %340 = call double @llvm.fmuladd.f64(double %335, double %339, double %331), !dbg !193
  %341 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 8, !dbg !194
  store double %340, ptr %341, align 16, !dbg !195, !tbaa !69
  %342 = load ptr, ptr %5, align 8, !dbg !196, !tbaa !39
  %343 = getelementptr inbounds [4 x double], ptr %342, i64 2, !dbg !196
  %344 = getelementptr inbounds [4 x double], ptr %343, i64 0, i64 0, !dbg !196
  %345 = load double, ptr %344, align 8, !dbg !196, !tbaa !69
  %346 = load ptr, ptr %6, align 8, !dbg !197, !tbaa !39
  %347 = getelementptr inbounds [4 x double], ptr %346, i64 0, !dbg !197
  %348 = getelementptr inbounds [4 x double], ptr %347, i64 0, i64 1, !dbg !197
  %349 = load double, ptr %348, align 8, !dbg !197, !tbaa !69
  %350 = load ptr, ptr %5, align 8, !dbg !198, !tbaa !39
  %351 = getelementptr inbounds [4 x double], ptr %350, i64 2, !dbg !198
  %352 = getelementptr inbounds [4 x double], ptr %351, i64 0, i64 1, !dbg !198
  %353 = load double, ptr %352, align 8, !dbg !198, !tbaa !69
  %354 = load ptr, ptr %6, align 8, !dbg !199, !tbaa !39
  %355 = getelementptr inbounds [4 x double], ptr %354, i64 1, !dbg !199
  %356 = getelementptr inbounds [4 x double], ptr %355, i64 0, i64 1, !dbg !199
  %357 = load double, ptr %356, align 8, !dbg !199, !tbaa !69
  %358 = fmul double %353, %357, !dbg !200
  %359 = call double @llvm.fmuladd.f64(double %345, double %349, double %358), !dbg !201
  %360 = load ptr, ptr %5, align 8, !dbg !202, !tbaa !39
  %361 = getelementptr inbounds [4 x double], ptr %360, i64 2, !dbg !202
  %362 = getelementptr inbounds [4 x double], ptr %361, i64 0, i64 2, !dbg !202
  %363 = load double, ptr %362, align 8, !dbg !202, !tbaa !69
  %364 = load ptr, ptr %6, align 8, !dbg !203, !tbaa !39
  %365 = getelementptr inbounds [4 x double], ptr %364, i64 2, !dbg !203
  %366 = getelementptr inbounds [4 x double], ptr %365, i64 0, i64 1, !dbg !203
  %367 = load double, ptr %366, align 8, !dbg !203, !tbaa !69
  %368 = call double @llvm.fmuladd.f64(double %363, double %367, double %359), !dbg !204
  %369 = load ptr, ptr %5, align 8, !dbg !205, !tbaa !39
  %370 = getelementptr inbounds [4 x double], ptr %369, i64 2, !dbg !205
  %371 = getelementptr inbounds [4 x double], ptr %370, i64 0, i64 3, !dbg !205
  %372 = load double, ptr %371, align 8, !dbg !205, !tbaa !69
  %373 = load ptr, ptr %6, align 8, !dbg !206, !tbaa !39
  %374 = getelementptr inbounds [4 x double], ptr %373, i64 3, !dbg !206
  %375 = getelementptr inbounds [4 x double], ptr %374, i64 0, i64 1, !dbg !206
  %376 = load double, ptr %375, align 8, !dbg !206, !tbaa !69
  %377 = call double @llvm.fmuladd.f64(double %372, double %376, double %368), !dbg !207
  %378 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 9, !dbg !208
  store double %377, ptr %378, align 8, !dbg !209, !tbaa !69
  %379 = load ptr, ptr %5, align 8, !dbg !210, !tbaa !39
  %380 = getelementptr inbounds [4 x double], ptr %379, i64 2, !dbg !210
  %381 = getelementptr inbounds [4 x double], ptr %380, i64 0, i64 0, !dbg !210
  %382 = load double, ptr %381, align 8, !dbg !210, !tbaa !69
  %383 = load ptr, ptr %6, align 8, !dbg !211, !tbaa !39
  %384 = getelementptr inbounds [4 x double], ptr %383, i64 0, !dbg !211
  %385 = getelementptr inbounds [4 x double], ptr %384, i64 0, i64 2, !dbg !211
  %386 = load double, ptr %385, align 8, !dbg !211, !tbaa !69
  %387 = load ptr, ptr %5, align 8, !dbg !212, !tbaa !39
  %388 = getelementptr inbounds [4 x double], ptr %387, i64 2, !dbg !212
  %389 = getelementptr inbounds [4 x double], ptr %388, i64 0, i64 1, !dbg !212
  %390 = load double, ptr %389, align 8, !dbg !212, !tbaa !69
  %391 = load ptr, ptr %6, align 8, !dbg !213, !tbaa !39
  %392 = getelementptr inbounds [4 x double], ptr %391, i64 1, !dbg !213
  %393 = getelementptr inbounds [4 x double], ptr %392, i64 0, i64 2, !dbg !213
  %394 = load double, ptr %393, align 8, !dbg !213, !tbaa !69
  %395 = fmul double %390, %394, !dbg !214
  %396 = call double @llvm.fmuladd.f64(double %382, double %386, double %395), !dbg !215
  %397 = load ptr, ptr %5, align 8, !dbg !216, !tbaa !39
  %398 = getelementptr inbounds [4 x double], ptr %397, i64 2, !dbg !216
  %399 = getelementptr inbounds [4 x double], ptr %398, i64 0, i64 2, !dbg !216
  %400 = load double, ptr %399, align 8, !dbg !216, !tbaa !69
  %401 = load ptr, ptr %6, align 8, !dbg !217, !tbaa !39
  %402 = getelementptr inbounds [4 x double], ptr %401, i64 2, !dbg !217
  %403 = getelementptr inbounds [4 x double], ptr %402, i64 0, i64 2, !dbg !217
  %404 = load double, ptr %403, align 8, !dbg !217, !tbaa !69
  %405 = call double @llvm.fmuladd.f64(double %400, double %404, double %396), !dbg !218
  %406 = load ptr, ptr %5, align 8, !dbg !219, !tbaa !39
  %407 = getelementptr inbounds [4 x double], ptr %406, i64 2, !dbg !219
  %408 = getelementptr inbounds [4 x double], ptr %407, i64 0, i64 3, !dbg !219
  %409 = load double, ptr %408, align 8, !dbg !219, !tbaa !69
  %410 = load ptr, ptr %6, align 8, !dbg !220, !tbaa !39
  %411 = getelementptr inbounds [4 x double], ptr %410, i64 3, !dbg !220
  %412 = getelementptr inbounds [4 x double], ptr %411, i64 0, i64 2, !dbg !220
  %413 = load double, ptr %412, align 8, !dbg !220, !tbaa !69
  %414 = call double @llvm.fmuladd.f64(double %409, double %413, double %405), !dbg !221
  %415 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 10, !dbg !222
  store double %414, ptr %415, align 16, !dbg !223, !tbaa !69
  %416 = load ptr, ptr %5, align 8, !dbg !224, !tbaa !39
  %417 = getelementptr inbounds [4 x double], ptr %416, i64 2, !dbg !224
  %418 = getelementptr inbounds [4 x double], ptr %417, i64 0, i64 0, !dbg !224
  %419 = load double, ptr %418, align 8, !dbg !224, !tbaa !69
  %420 = load ptr, ptr %6, align 8, !dbg !225, !tbaa !39
  %421 = getelementptr inbounds [4 x double], ptr %420, i64 0, !dbg !225
  %422 = getelementptr inbounds [4 x double], ptr %421, i64 0, i64 3, !dbg !225
  %423 = load double, ptr %422, align 8, !dbg !225, !tbaa !69
  %424 = load ptr, ptr %5, align 8, !dbg !226, !tbaa !39
  %425 = getelementptr inbounds [4 x double], ptr %424, i64 2, !dbg !226
  %426 = getelementptr inbounds [4 x double], ptr %425, i64 0, i64 1, !dbg !226
  %427 = load double, ptr %426, align 8, !dbg !226, !tbaa !69
  %428 = load ptr, ptr %6, align 8, !dbg !227, !tbaa !39
  %429 = getelementptr inbounds [4 x double], ptr %428, i64 1, !dbg !227
  %430 = getelementptr inbounds [4 x double], ptr %429, i64 0, i64 3, !dbg !227
  %431 = load double, ptr %430, align 8, !dbg !227, !tbaa !69
  %432 = fmul double %427, %431, !dbg !228
  %433 = call double @llvm.fmuladd.f64(double %419, double %423, double %432), !dbg !229
  %434 = load ptr, ptr %5, align 8, !dbg !230, !tbaa !39
  %435 = getelementptr inbounds [4 x double], ptr %434, i64 2, !dbg !230
  %436 = getelementptr inbounds [4 x double], ptr %435, i64 0, i64 2, !dbg !230
  %437 = load double, ptr %436, align 8, !dbg !230, !tbaa !69
  %438 = load ptr, ptr %6, align 8, !dbg !231, !tbaa !39
  %439 = getelementptr inbounds [4 x double], ptr %438, i64 2, !dbg !231
  %440 = getelementptr inbounds [4 x double], ptr %439, i64 0, i64 3, !dbg !231
  %441 = load double, ptr %440, align 8, !dbg !231, !tbaa !69
  %442 = call double @llvm.fmuladd.f64(double %437, double %441, double %433), !dbg !232
  %443 = load ptr, ptr %5, align 8, !dbg !233, !tbaa !39
  %444 = getelementptr inbounds [4 x double], ptr %443, i64 2, !dbg !233
  %445 = getelementptr inbounds [4 x double], ptr %444, i64 0, i64 3, !dbg !233
  %446 = load double, ptr %445, align 8, !dbg !233, !tbaa !69
  %447 = load ptr, ptr %6, align 8, !dbg !234, !tbaa !39
  %448 = getelementptr inbounds [4 x double], ptr %447, i64 3, !dbg !234
  %449 = getelementptr inbounds [4 x double], ptr %448, i64 0, i64 3, !dbg !234
  %450 = load double, ptr %449, align 8, !dbg !234, !tbaa !69
  %451 = call double @llvm.fmuladd.f64(double %446, double %450, double %442), !dbg !235
  %452 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 11, !dbg !236
  store double %451, ptr %452, align 8, !dbg !237, !tbaa !69
  %453 = load ptr, ptr %5, align 8, !dbg !238, !tbaa !39
  %454 = getelementptr inbounds [4 x double], ptr %453, i64 3, !dbg !238
  %455 = getelementptr inbounds [4 x double], ptr %454, i64 0, i64 0, !dbg !238
  %456 = load double, ptr %455, align 8, !dbg !238, !tbaa !69
  %457 = load ptr, ptr %6, align 8, !dbg !239, !tbaa !39
  %458 = getelementptr inbounds [4 x double], ptr %457, i64 0, !dbg !239
  %459 = getelementptr inbounds [4 x double], ptr %458, i64 0, i64 0, !dbg !239
  %460 = load double, ptr %459, align 8, !dbg !239, !tbaa !69
  %461 = load ptr, ptr %5, align 8, !dbg !240, !tbaa !39
  %462 = getelementptr inbounds [4 x double], ptr %461, i64 3, !dbg !240
  %463 = getelementptr inbounds [4 x double], ptr %462, i64 0, i64 1, !dbg !240
  %464 = load double, ptr %463, align 8, !dbg !240, !tbaa !69
  %465 = load ptr, ptr %6, align 8, !dbg !241, !tbaa !39
  %466 = getelementptr inbounds [4 x double], ptr %465, i64 1, !dbg !241
  %467 = getelementptr inbounds [4 x double], ptr %466, i64 0, i64 0, !dbg !241
  %468 = load double, ptr %467, align 8, !dbg !241, !tbaa !69
  %469 = fmul double %464, %468, !dbg !242
  %470 = call double @llvm.fmuladd.f64(double %456, double %460, double %469), !dbg !243
  %471 = load ptr, ptr %5, align 8, !dbg !244, !tbaa !39
  %472 = getelementptr inbounds [4 x double], ptr %471, i64 3, !dbg !244
  %473 = getelementptr inbounds [4 x double], ptr %472, i64 0, i64 2, !dbg !244
  %474 = load double, ptr %473, align 8, !dbg !244, !tbaa !69
  %475 = load ptr, ptr %6, align 8, !dbg !245, !tbaa !39
  %476 = getelementptr inbounds [4 x double], ptr %475, i64 2, !dbg !245
  %477 = getelementptr inbounds [4 x double], ptr %476, i64 0, i64 0, !dbg !245
  %478 = load double, ptr %477, align 8, !dbg !245, !tbaa !69
  %479 = call double @llvm.fmuladd.f64(double %474, double %478, double %470), !dbg !246
  %480 = load ptr, ptr %5, align 8, !dbg !247, !tbaa !39
  %481 = getelementptr inbounds [4 x double], ptr %480, i64 3, !dbg !247
  %482 = getelementptr inbounds [4 x double], ptr %481, i64 0, i64 3, !dbg !247
  %483 = load double, ptr %482, align 8, !dbg !247, !tbaa !69
  %484 = load ptr, ptr %6, align 8, !dbg !248, !tbaa !39
  %485 = getelementptr inbounds [4 x double], ptr %484, i64 3, !dbg !248
  %486 = getelementptr inbounds [4 x double], ptr %485, i64 0, i64 0, !dbg !248
  %487 = load double, ptr %486, align 8, !dbg !248, !tbaa !69
  %488 = call double @llvm.fmuladd.f64(double %483, double %487, double %479), !dbg !249
  %489 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 12, !dbg !250
  store double %488, ptr %489, align 16, !dbg !251, !tbaa !69
  %490 = load ptr, ptr %5, align 8, !dbg !252, !tbaa !39
  %491 = getelementptr inbounds [4 x double], ptr %490, i64 3, !dbg !252
  %492 = getelementptr inbounds [4 x double], ptr %491, i64 0, i64 0, !dbg !252
  %493 = load double, ptr %492, align 8, !dbg !252, !tbaa !69
  %494 = load ptr, ptr %6, align 8, !dbg !253, !tbaa !39
  %495 = getelementptr inbounds [4 x double], ptr %494, i64 0, !dbg !253
  %496 = getelementptr inbounds [4 x double], ptr %495, i64 0, i64 1, !dbg !253
  %497 = load double, ptr %496, align 8, !dbg !253, !tbaa !69
  %498 = load ptr, ptr %5, align 8, !dbg !254, !tbaa !39
  %499 = getelementptr inbounds [4 x double], ptr %498, i64 3, !dbg !254
  %500 = getelementptr inbounds [4 x double], ptr %499, i64 0, i64 1, !dbg !254
  %501 = load double, ptr %500, align 8, !dbg !254, !tbaa !69
  %502 = load ptr, ptr %6, align 8, !dbg !255, !tbaa !39
  %503 = getelementptr inbounds [4 x double], ptr %502, i64 1, !dbg !255
  %504 = getelementptr inbounds [4 x double], ptr %503, i64 0, i64 1, !dbg !255
  %505 = load double, ptr %504, align 8, !dbg !255, !tbaa !69
  %506 = fmul double %501, %505, !dbg !256
  %507 = call double @llvm.fmuladd.f64(double %493, double %497, double %506), !dbg !257
  %508 = load ptr, ptr %5, align 8, !dbg !258, !tbaa !39
  %509 = getelementptr inbounds [4 x double], ptr %508, i64 3, !dbg !258
  %510 = getelementptr inbounds [4 x double], ptr %509, i64 0, i64 2, !dbg !258
  %511 = load double, ptr %510, align 8, !dbg !258, !tbaa !69
  %512 = load ptr, ptr %6, align 8, !dbg !259, !tbaa !39
  %513 = getelementptr inbounds [4 x double], ptr %512, i64 2, !dbg !259
  %514 = getelementptr inbounds [4 x double], ptr %513, i64 0, i64 1, !dbg !259
  %515 = load double, ptr %514, align 8, !dbg !259, !tbaa !69
  %516 = call double @llvm.fmuladd.f64(double %511, double %515, double %507), !dbg !260
  %517 = load ptr, ptr %5, align 8, !dbg !261, !tbaa !39
  %518 = getelementptr inbounds [4 x double], ptr %517, i64 3, !dbg !261
  %519 = getelementptr inbounds [4 x double], ptr %518, i64 0, i64 3, !dbg !261
  %520 = load double, ptr %519, align 8, !dbg !261, !tbaa !69
  %521 = load ptr, ptr %6, align 8, !dbg !262, !tbaa !39
  %522 = getelementptr inbounds [4 x double], ptr %521, i64 3, !dbg !262
  %523 = getelementptr inbounds [4 x double], ptr %522, i64 0, i64 1, !dbg !262
  %524 = load double, ptr %523, align 8, !dbg !262, !tbaa !69
  %525 = call double @llvm.fmuladd.f64(double %520, double %524, double %516), !dbg !263
  %526 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 13, !dbg !264
  store double %525, ptr %526, align 8, !dbg !265, !tbaa !69
  %527 = load ptr, ptr %5, align 8, !dbg !266, !tbaa !39
  %528 = getelementptr inbounds [4 x double], ptr %527, i64 3, !dbg !266
  %529 = getelementptr inbounds [4 x double], ptr %528, i64 0, i64 0, !dbg !266
  %530 = load double, ptr %529, align 8, !dbg !266, !tbaa !69
  %531 = load ptr, ptr %6, align 8, !dbg !267, !tbaa !39
  %532 = getelementptr inbounds [4 x double], ptr %531, i64 0, !dbg !267
  %533 = getelementptr inbounds [4 x double], ptr %532, i64 0, i64 2, !dbg !267
  %534 = load double, ptr %533, align 8, !dbg !267, !tbaa !69
  %535 = load ptr, ptr %5, align 8, !dbg !268, !tbaa !39
  %536 = getelementptr inbounds [4 x double], ptr %535, i64 3, !dbg !268
  %537 = getelementptr inbounds [4 x double], ptr %536, i64 0, i64 1, !dbg !268
  %538 = load double, ptr %537, align 8, !dbg !268, !tbaa !69
  %539 = load ptr, ptr %6, align 8, !dbg !269, !tbaa !39
  %540 = getelementptr inbounds [4 x double], ptr %539, i64 1, !dbg !269
  %541 = getelementptr inbounds [4 x double], ptr %540, i64 0, i64 2, !dbg !269
  %542 = load double, ptr %541, align 8, !dbg !269, !tbaa !69
  %543 = fmul double %538, %542, !dbg !270
  %544 = call double @llvm.fmuladd.f64(double %530, double %534, double %543), !dbg !271
  %545 = load ptr, ptr %5, align 8, !dbg !272, !tbaa !39
  %546 = getelementptr inbounds [4 x double], ptr %545, i64 3, !dbg !272
  %547 = getelementptr inbounds [4 x double], ptr %546, i64 0, i64 2, !dbg !272
  %548 = load double, ptr %547, align 8, !dbg !272, !tbaa !69
  %549 = load ptr, ptr %6, align 8, !dbg !273, !tbaa !39
  %550 = getelementptr inbounds [4 x double], ptr %549, i64 2, !dbg !273
  %551 = getelementptr inbounds [4 x double], ptr %550, i64 0, i64 2, !dbg !273
  %552 = load double, ptr %551, align 8, !dbg !273, !tbaa !69
  %553 = call double @llvm.fmuladd.f64(double %548, double %552, double %544), !dbg !274
  %554 = load ptr, ptr %5, align 8, !dbg !275, !tbaa !39
  %555 = getelementptr inbounds [4 x double], ptr %554, i64 3, !dbg !275
  %556 = getelementptr inbounds [4 x double], ptr %555, i64 0, i64 3, !dbg !275
  %557 = load double, ptr %556, align 8, !dbg !275, !tbaa !69
  %558 = load ptr, ptr %6, align 8, !dbg !276, !tbaa !39
  %559 = getelementptr inbounds [4 x double], ptr %558, i64 3, !dbg !276
  %560 = getelementptr inbounds [4 x double], ptr %559, i64 0, i64 2, !dbg !276
  %561 = load double, ptr %560, align 8, !dbg !276, !tbaa !69
  %562 = call double @llvm.fmuladd.f64(double %557, double %561, double %553), !dbg !277
  %563 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 14, !dbg !278
  store double %562, ptr %563, align 16, !dbg !279, !tbaa !69
  %564 = load ptr, ptr %5, align 8, !dbg !280, !tbaa !39
  %565 = getelementptr inbounds [4 x double], ptr %564, i64 3, !dbg !280
  %566 = getelementptr inbounds [4 x double], ptr %565, i64 0, i64 0, !dbg !280
  %567 = load double, ptr %566, align 8, !dbg !280, !tbaa !69
  %568 = load ptr, ptr %6, align 8, !dbg !281, !tbaa !39
  %569 = getelementptr inbounds [4 x double], ptr %568, i64 0, !dbg !281
  %570 = getelementptr inbounds [4 x double], ptr %569, i64 0, i64 3, !dbg !281
  %571 = load double, ptr %570, align 8, !dbg !281, !tbaa !69
  %572 = load ptr, ptr %5, align 8, !dbg !282, !tbaa !39
  %573 = getelementptr inbounds [4 x double], ptr %572, i64 3, !dbg !282
  %574 = getelementptr inbounds [4 x double], ptr %573, i64 0, i64 1, !dbg !282
  %575 = load double, ptr %574, align 8, !dbg !282, !tbaa !69
  %576 = load ptr, ptr %6, align 8, !dbg !283, !tbaa !39
  %577 = getelementptr inbounds [4 x double], ptr %576, i64 1, !dbg !283
  %578 = getelementptr inbounds [4 x double], ptr %577, i64 0, i64 3, !dbg !283
  %579 = load double, ptr %578, align 8, !dbg !283, !tbaa !69
  %580 = fmul double %575, %579, !dbg !284
  %581 = call double @llvm.fmuladd.f64(double %567, double %571, double %580), !dbg !285
  %582 = load ptr, ptr %5, align 8, !dbg !286, !tbaa !39
  %583 = getelementptr inbounds [4 x double], ptr %582, i64 3, !dbg !286
  %584 = getelementptr inbounds [4 x double], ptr %583, i64 0, i64 2, !dbg !286
  %585 = load double, ptr %584, align 8, !dbg !286, !tbaa !69
  %586 = load ptr, ptr %6, align 8, !dbg !287, !tbaa !39
  %587 = getelementptr inbounds [4 x double], ptr %586, i64 2, !dbg !287
  %588 = getelementptr inbounds [4 x double], ptr %587, i64 0, i64 3, !dbg !287
  %589 = load double, ptr %588, align 8, !dbg !287, !tbaa !69
  %590 = call double @llvm.fmuladd.f64(double %585, double %589, double %581), !dbg !288
  %591 = load ptr, ptr %5, align 8, !dbg !289, !tbaa !39
  %592 = getelementptr inbounds [4 x double], ptr %591, i64 3, !dbg !289
  %593 = getelementptr inbounds [4 x double], ptr %592, i64 0, i64 3, !dbg !289
  %594 = load double, ptr %593, align 8, !dbg !289, !tbaa !69
  %595 = load ptr, ptr %6, align 8, !dbg !290, !tbaa !39
  %596 = getelementptr inbounds [4 x double], ptr %595, i64 3, !dbg !290
  %597 = getelementptr inbounds [4 x double], ptr %596, i64 0, i64 3, !dbg !290
  %598 = load double, ptr %597, align 8, !dbg !290, !tbaa !69
  %599 = call double @llvm.fmuladd.f64(double %594, double %598, double %590), !dbg !291
  %600 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 15, !dbg !292
  store double %599, ptr %600, align 8, !dbg !293, !tbaa !69
  store i32 0, ptr %7, align 4, !dbg !294, !tbaa !296
  br label %601, !dbg !297

601:                                              ; preds = %613, %3
  %602 = load i32, ptr %7, align 4, !dbg !298, !tbaa !296
  %603 = icmp ult i32 %602, 16, !dbg !300
  br i1 %603, label %604, label %616, !dbg !301

604:                                              ; preds = %601
  %605 = load i32, ptr %7, align 4, !dbg !302, !tbaa !296
  %606 = zext i32 %605 to i64, !dbg !303
  %607 = getelementptr inbounds nuw [16 x double], ptr %8, i64 0, i64 %606, !dbg !303
  %608 = load double, ptr %607, align 8, !dbg !304, !tbaa !69
  %609 = load ptr, ptr %4, align 8, !dbg !305, !tbaa !39
  %610 = load i32, ptr %7, align 4, !dbg !306, !tbaa !296
  %611 = zext i32 %610 to i64, !dbg !305
  %612 = getelementptr inbounds nuw double, ptr %609, i64 %611, !dbg !305
  store double %608, ptr %612, align 8, !dbg !307, !tbaa !69
  br label %613, !dbg !308

613:                                              ; preds = %604
  %614 = load i32, ptr %7, align 4, !dbg !309, !tbaa !296
  %615 = add i32 %614, 1, !dbg !310
  store i32 %615, ptr %7, align 4, !dbg !311, !tbaa !296
  br label %601, !dbg !312, !llvm.loop !313

616:                                              ; preds = %601
  call void @llvm.lifetime.end.p0(ptr %8) #5, !dbg !317
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !317
  ret void, !dbg !318
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #1 !dbg !319 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca [4 x [4 x double]], align 16
  %4 = alloca [4 x [4 x double]], align 16
  %5 = alloca [4 x [4 x double]], align 16
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !334
    #dbg_declare(ptr %2, !324, !DIExpression(), !335)
  store i32 50000000, ptr %2, align 4, !dbg !336, !tbaa !296
  call void @llvm.lifetime.start.p0(ptr %3) #5, !dbg !337
    #dbg_declare(ptr %3, !326, !DIExpression(), !338)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %3, ptr align 16 @__const.main.A, i64 128, i1 false), !dbg !339
  call void @llvm.lifetime.start.p0(ptr %4) #5, !dbg !340
    #dbg_declare(ptr %4, !329, !DIExpression(), !341)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %4, ptr align 16 @__const.main.B, i64 128, i1 false), !dbg !342
  call void @llvm.lifetime.start.p0(ptr %5) #5, !dbg !343
    #dbg_declare(ptr %5, !330, !DIExpression(), !344)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !345
    #dbg_declare(ptr %6, !332, !DIExpression(), !346)
  call void @llvm.lifetime.start.p0(ptr %7) #5, !dbg !345
    #dbg_declare(ptr %7, !333, !DIExpression(), !347)
  store i32 0, ptr %6, align 4, !dbg !348, !tbaa !296
  br label %8, !dbg !350

8:                                                ; preds = %16, %0
  %9 = load i32, ptr %6, align 4, !dbg !351, !tbaa !296
  %10 = icmp ne i32 %9, 50000000, !dbg !353
  br i1 %10, label %11, label %19, !dbg !354

11:                                               ; preds = %8
  %12 = getelementptr inbounds [4 x [4 x double]], ptr %5, i64 0, i64 0, !dbg !355
  %13 = getelementptr inbounds [4 x double], ptr %12, i64 0, i64 0, !dbg !355
  %14 = getelementptr inbounds [4 x [4 x double]], ptr %3, i64 0, i64 0, !dbg !356
  %15 = getelementptr inbounds [4 x [4 x double]], ptr %4, i64 0, i64 0, !dbg !357
  call void @wrap_mul4(ptr noundef %13, ptr noundef %14, ptr noundef %15), !dbg !358
  br label %16, !dbg !359

16:                                               ; preds = %11
  %17 = load i32, ptr %6, align 4, !dbg !360, !tbaa !296
  %18 = add i32 %17, 1, !dbg !361
  store i32 %18, ptr %6, align 4, !dbg !362, !tbaa !296
  br label %8, !dbg !363, !llvm.loop !364

19:                                               ; preds = %8
  store i32 0, ptr %6, align 4, !dbg !367, !tbaa !296
  br label %20, !dbg !369

20:                                               ; preds = %41, %19
  %21 = load i32, ptr %6, align 4, !dbg !370, !tbaa !296
  %22 = icmp ne i32 %21, 4, !dbg !372
  br i1 %22, label %23, label %44, !dbg !373

23:                                               ; preds = %20
  store i32 0, ptr %7, align 4, !dbg !374, !tbaa !296
  br label %24, !dbg !377

24:                                               ; preds = %36, %23
  %25 = load i32, ptr %7, align 4, !dbg !378, !tbaa !296
  %26 = icmp ne i32 %25, 4, !dbg !380
  br i1 %26, label %27, label %39, !dbg !381

27:                                               ; preds = %24
  %28 = load i32, ptr %6, align 4, !dbg !382, !tbaa !296
  %29 = zext i32 %28 to i64, !dbg !383
  %30 = getelementptr inbounds nuw [4 x [4 x double]], ptr %5, i64 0, i64 %29, !dbg !383
  %31 = load i32, ptr %7, align 4, !dbg !384, !tbaa !296
  %32 = zext i32 %31 to i64, !dbg !383
  %33 = getelementptr inbounds nuw [4 x double], ptr %30, i64 0, i64 %32, !dbg !383
  %34 = load double, ptr %33, align 8, !dbg !383, !tbaa !69
  %35 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %34), !dbg !385
  br label %36, !dbg !386

36:                                               ; preds = %27
  %37 = load i32, ptr %7, align 4, !dbg !387, !tbaa !296
  %38 = add i32 %37, 1, !dbg !388
  store i32 %38, ptr %7, align 4, !dbg !389, !tbaa !296
  br label %24, !dbg !390, !llvm.loop !391

39:                                               ; preds = %24
  %40 = call i32 @puts(ptr noundef @.str.1), !dbg !394
  br label %41, !dbg !395

41:                                               ; preds = %39
  %42 = load i32, ptr %6, align 4, !dbg !396, !tbaa !296
  %43 = add i32 %42, 1, !dbg !397
  store i32 %43, ptr %6, align 4, !dbg !398, !tbaa !296
  br label %20, !dbg !399, !llvm.loop !400

44:                                               ; preds = %20
  call void @llvm.lifetime.end.p0(ptr %7) #5, !dbg !403
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !403
  call void @llvm.lifetime.end.p0(ptr %5) #5, !dbg !403
  call void @llvm.lifetime.end.p0(ptr %4) #5, !dbg !403
  call void @llvm.lifetime.end.p0(ptr %3) #5, !dbg !403
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !403
  ret i32 0, !dbg !404
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

declare !dbg !405 i32 @printf(ptr noundef, ...) #3

declare !dbg !412 i32 @puts(ptr noundef) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #4

attributes #0 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 67, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/matmul_f64_4x4.c", directory: ".", checksumkind: CSK_MD5, checksum: "393eb9ff2d7c90b5cea1f9326469ee24")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 68, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 8, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 1)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "wrap_mul4", scope: !2, file: !2, line: 36, type: !26, scopeLine: 37, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !35, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{null, !28, !30, !30}
!28 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !29, size: 64)
!29 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!30 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !31, size: 64)
!31 = !DICompositeType(tag: DW_TAG_array_type, baseType: !32, size: 256, elements: !33)
!32 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !29)
!33 = !{!34}
!34 = !DISubrange(count: 4)
!35 = !{!36, !37, !38}
!36 = !DILocalVariable(name: "Out", arg: 1, scope: !25, file: !2, line: 36, type: !28)
!37 = !DILocalVariable(name: "A", arg: 2, scope: !25, file: !2, line: 36, type: !30)
!38 = !DILocalVariable(name: "B", arg: 3, scope: !25, file: !2, line: 36, type: !30)
!39 = !{!40, !40, i64 0}
!40 = !{!"p1 double", !41, i64 0}
!41 = !{!"any pointer", !23, i64 0}
!42 = !DILocation(line: 36, column: 24, scope: !25)
!43 = !DILocation(line: 36, column: 42, scope: !25)
!44 = !DILocation(line: 36, column: 64, scope: !25)
!45 = !DILocation(line: 38, column: 8, scope: !25)
!46 = !DILocation(line: 38, column: 13, scope: !25)
!47 = !DILocation(line: 38, column: 16, scope: !25)
!48 = !DILocation(line: 38, column: 3, scope: !25)
!49 = !DILocation(line: 39, column: 1, scope: !25, atomGroup: 1, atomRank: 1)
!50 = distinct !DISubprogram(name: "mul4", scope: !2, file: !2, line: 5, type: !26, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !51, keyInstructions: true)
!51 = !{!52, !53, !54, !55, !57}
!52 = !DILocalVariable(name: "Out", arg: 1, scope: !50, file: !2, line: 5, type: !28)
!53 = !DILocalVariable(name: "A", arg: 2, scope: !50, file: !2, line: 5, type: !30)
!54 = !DILocalVariable(name: "B", arg: 3, scope: !50, file: !2, line: 5, type: !30)
!55 = !DILocalVariable(name: "n", scope: !50, file: !2, line: 6, type: !56)
!56 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!57 = !DILocalVariable(name: "Res", scope: !50, file: !2, line: 10, type: !58)
!58 = !DICompositeType(tag: DW_TAG_array_type, baseType: !29, size: 1024, elements: !59)
!59 = !{!60}
!60 = !DISubrange(count: 16)
!61 = !DILocation(line: 5, column: 26, scope: !50)
!62 = !DILocation(line: 5, column: 44, scope: !50)
!63 = !DILocation(line: 5, column: 66, scope: !50)
!64 = !DILocation(line: 6, column: 3, scope: !50)
!65 = !DILocation(line: 6, column: 12, scope: !50)
!66 = !DILocation(line: 10, column: 3, scope: !50)
!67 = !DILocation(line: 10, column: 10, scope: !50)
!68 = !DILocation(line: 12, column: 13, scope: !50)
!69 = !{!70, !70, i64 0}
!70 = !{!"double", !23, i64 0}
!71 = !DILocation(line: 12, column: 21, scope: !50)
!72 = !DILocation(line: 12, column: 31, scope: !50)
!73 = !DILocation(line: 12, column: 39, scope: !50)
!74 = !DILocation(line: 12, column: 38, scope: !50)
!75 = !DILocation(line: 12, column: 29, scope: !50)
!76 = !DILocation(line: 12, column: 49, scope: !50)
!77 = !DILocation(line: 12, column: 57, scope: !50)
!78 = !DILocation(line: 12, column: 47, scope: !50)
!79 = !DILocation(line: 12, column: 67, scope: !50)
!80 = !DILocation(line: 12, column: 75, scope: !50)
!81 = !DILocation(line: 12, column: 65, scope: !50, atomGroup: 1, atomRank: 2)
!82 = !DILocation(line: 12, column: 3, scope: !50)
!83 = !DILocation(line: 12, column: 11, scope: !50, atomGroup: 1, atomRank: 1)
!84 = !DILocation(line: 13, column: 13, scope: !50)
!85 = !DILocation(line: 13, column: 21, scope: !50)
!86 = !DILocation(line: 13, column: 31, scope: !50)
!87 = !DILocation(line: 13, column: 39, scope: !50)
!88 = !DILocation(line: 13, column: 38, scope: !50)
!89 = !DILocation(line: 13, column: 29, scope: !50)
!90 = !DILocation(line: 13, column: 49, scope: !50)
!91 = !DILocation(line: 13, column: 57, scope: !50)
!92 = !DILocation(line: 13, column: 47, scope: !50)
!93 = !DILocation(line: 13, column: 67, scope: !50)
!94 = !DILocation(line: 13, column: 75, scope: !50)
!95 = !DILocation(line: 13, column: 65, scope: !50, atomGroup: 2, atomRank: 2)
!96 = !DILocation(line: 13, column: 3, scope: !50)
!97 = !DILocation(line: 13, column: 11, scope: !50, atomGroup: 2, atomRank: 1)
!98 = !DILocation(line: 14, column: 13, scope: !50)
!99 = !DILocation(line: 14, column: 21, scope: !50)
!100 = !DILocation(line: 14, column: 31, scope: !50)
!101 = !DILocation(line: 14, column: 39, scope: !50)
!102 = !DILocation(line: 14, column: 38, scope: !50)
!103 = !DILocation(line: 14, column: 29, scope: !50)
!104 = !DILocation(line: 14, column: 49, scope: !50)
!105 = !DILocation(line: 14, column: 57, scope: !50)
!106 = !DILocation(line: 14, column: 47, scope: !50)
!107 = !DILocation(line: 14, column: 67, scope: !50)
!108 = !DILocation(line: 14, column: 75, scope: !50)
!109 = !DILocation(line: 14, column: 65, scope: !50, atomGroup: 3, atomRank: 2)
!110 = !DILocation(line: 14, column: 3, scope: !50)
!111 = !DILocation(line: 14, column: 11, scope: !50, atomGroup: 3, atomRank: 1)
!112 = !DILocation(line: 15, column: 13, scope: !50)
!113 = !DILocation(line: 15, column: 21, scope: !50)
!114 = !DILocation(line: 15, column: 31, scope: !50)
!115 = !DILocation(line: 15, column: 39, scope: !50)
!116 = !DILocation(line: 15, column: 38, scope: !50)
!117 = !DILocation(line: 15, column: 29, scope: !50)
!118 = !DILocation(line: 15, column: 49, scope: !50)
!119 = !DILocation(line: 15, column: 57, scope: !50)
!120 = !DILocation(line: 15, column: 47, scope: !50)
!121 = !DILocation(line: 15, column: 67, scope: !50)
!122 = !DILocation(line: 15, column: 75, scope: !50)
!123 = !DILocation(line: 15, column: 65, scope: !50, atomGroup: 4, atomRank: 2)
!124 = !DILocation(line: 15, column: 3, scope: !50)
!125 = !DILocation(line: 15, column: 11, scope: !50, atomGroup: 4, atomRank: 1)
!126 = !DILocation(line: 16, column: 13, scope: !50)
!127 = !DILocation(line: 16, column: 21, scope: !50)
!128 = !DILocation(line: 16, column: 31, scope: !50)
!129 = !DILocation(line: 16, column: 39, scope: !50)
!130 = !DILocation(line: 16, column: 38, scope: !50)
!131 = !DILocation(line: 16, column: 29, scope: !50)
!132 = !DILocation(line: 16, column: 49, scope: !50)
!133 = !DILocation(line: 16, column: 57, scope: !50)
!134 = !DILocation(line: 16, column: 47, scope: !50)
!135 = !DILocation(line: 16, column: 67, scope: !50)
!136 = !DILocation(line: 16, column: 75, scope: !50)
!137 = !DILocation(line: 16, column: 65, scope: !50, atomGroup: 5, atomRank: 2)
!138 = !DILocation(line: 16, column: 3, scope: !50)
!139 = !DILocation(line: 16, column: 11, scope: !50, atomGroup: 5, atomRank: 1)
!140 = !DILocation(line: 17, column: 13, scope: !50)
!141 = !DILocation(line: 17, column: 21, scope: !50)
!142 = !DILocation(line: 17, column: 31, scope: !50)
!143 = !DILocation(line: 17, column: 39, scope: !50)
!144 = !DILocation(line: 17, column: 38, scope: !50)
!145 = !DILocation(line: 17, column: 29, scope: !50)
!146 = !DILocation(line: 17, column: 49, scope: !50)
!147 = !DILocation(line: 17, column: 57, scope: !50)
!148 = !DILocation(line: 17, column: 47, scope: !50)
!149 = !DILocation(line: 17, column: 67, scope: !50)
!150 = !DILocation(line: 17, column: 75, scope: !50)
!151 = !DILocation(line: 17, column: 65, scope: !50, atomGroup: 6, atomRank: 2)
!152 = !DILocation(line: 17, column: 3, scope: !50)
!153 = !DILocation(line: 17, column: 11, scope: !50, atomGroup: 6, atomRank: 1)
!154 = !DILocation(line: 18, column: 13, scope: !50)
!155 = !DILocation(line: 18, column: 21, scope: !50)
!156 = !DILocation(line: 18, column: 31, scope: !50)
!157 = !DILocation(line: 18, column: 39, scope: !50)
!158 = !DILocation(line: 18, column: 38, scope: !50)
!159 = !DILocation(line: 18, column: 29, scope: !50)
!160 = !DILocation(line: 18, column: 49, scope: !50)
!161 = !DILocation(line: 18, column: 57, scope: !50)
!162 = !DILocation(line: 18, column: 47, scope: !50)
!163 = !DILocation(line: 18, column: 67, scope: !50)
!164 = !DILocation(line: 18, column: 75, scope: !50)
!165 = !DILocation(line: 18, column: 65, scope: !50, atomGroup: 7, atomRank: 2)
!166 = !DILocation(line: 18, column: 3, scope: !50)
!167 = !DILocation(line: 18, column: 11, scope: !50, atomGroup: 7, atomRank: 1)
!168 = !DILocation(line: 19, column: 13, scope: !50)
!169 = !DILocation(line: 19, column: 21, scope: !50)
!170 = !DILocation(line: 19, column: 31, scope: !50)
!171 = !DILocation(line: 19, column: 39, scope: !50)
!172 = !DILocation(line: 19, column: 38, scope: !50)
!173 = !DILocation(line: 19, column: 29, scope: !50)
!174 = !DILocation(line: 19, column: 49, scope: !50)
!175 = !DILocation(line: 19, column: 57, scope: !50)
!176 = !DILocation(line: 19, column: 47, scope: !50)
!177 = !DILocation(line: 19, column: 67, scope: !50)
!178 = !DILocation(line: 19, column: 75, scope: !50)
!179 = !DILocation(line: 19, column: 65, scope: !50, atomGroup: 8, atomRank: 2)
!180 = !DILocation(line: 19, column: 3, scope: !50)
!181 = !DILocation(line: 19, column: 11, scope: !50, atomGroup: 8, atomRank: 1)
!182 = !DILocation(line: 20, column: 13, scope: !50)
!183 = !DILocation(line: 20, column: 21, scope: !50)
!184 = !DILocation(line: 20, column: 31, scope: !50)
!185 = !DILocation(line: 20, column: 39, scope: !50)
!186 = !DILocation(line: 20, column: 38, scope: !50)
!187 = !DILocation(line: 20, column: 29, scope: !50)
!188 = !DILocation(line: 20, column: 49, scope: !50)
!189 = !DILocation(line: 20, column: 57, scope: !50)
!190 = !DILocation(line: 20, column: 47, scope: !50)
!191 = !DILocation(line: 20, column: 67, scope: !50)
!192 = !DILocation(line: 20, column: 75, scope: !50)
!193 = !DILocation(line: 20, column: 65, scope: !50, atomGroup: 9, atomRank: 2)
!194 = !DILocation(line: 20, column: 3, scope: !50)
!195 = !DILocation(line: 20, column: 11, scope: !50, atomGroup: 9, atomRank: 1)
!196 = !DILocation(line: 21, column: 13, scope: !50)
!197 = !DILocation(line: 21, column: 21, scope: !50)
!198 = !DILocation(line: 21, column: 31, scope: !50)
!199 = !DILocation(line: 21, column: 39, scope: !50)
!200 = !DILocation(line: 21, column: 38, scope: !50)
!201 = !DILocation(line: 21, column: 29, scope: !50)
!202 = !DILocation(line: 21, column: 49, scope: !50)
!203 = !DILocation(line: 21, column: 57, scope: !50)
!204 = !DILocation(line: 21, column: 47, scope: !50)
!205 = !DILocation(line: 21, column: 67, scope: !50)
!206 = !DILocation(line: 21, column: 75, scope: !50)
!207 = !DILocation(line: 21, column: 65, scope: !50, atomGroup: 10, atomRank: 2)
!208 = !DILocation(line: 21, column: 3, scope: !50)
!209 = !DILocation(line: 21, column: 11, scope: !50, atomGroup: 10, atomRank: 1)
!210 = !DILocation(line: 22, column: 13, scope: !50)
!211 = !DILocation(line: 22, column: 21, scope: !50)
!212 = !DILocation(line: 22, column: 31, scope: !50)
!213 = !DILocation(line: 22, column: 39, scope: !50)
!214 = !DILocation(line: 22, column: 38, scope: !50)
!215 = !DILocation(line: 22, column: 29, scope: !50)
!216 = !DILocation(line: 22, column: 49, scope: !50)
!217 = !DILocation(line: 22, column: 57, scope: !50)
!218 = !DILocation(line: 22, column: 47, scope: !50)
!219 = !DILocation(line: 22, column: 67, scope: !50)
!220 = !DILocation(line: 22, column: 75, scope: !50)
!221 = !DILocation(line: 22, column: 65, scope: !50, atomGroup: 11, atomRank: 2)
!222 = !DILocation(line: 22, column: 3, scope: !50)
!223 = !DILocation(line: 22, column: 11, scope: !50, atomGroup: 11, atomRank: 1)
!224 = !DILocation(line: 23, column: 13, scope: !50)
!225 = !DILocation(line: 23, column: 21, scope: !50)
!226 = !DILocation(line: 23, column: 31, scope: !50)
!227 = !DILocation(line: 23, column: 39, scope: !50)
!228 = !DILocation(line: 23, column: 38, scope: !50)
!229 = !DILocation(line: 23, column: 29, scope: !50)
!230 = !DILocation(line: 23, column: 49, scope: !50)
!231 = !DILocation(line: 23, column: 57, scope: !50)
!232 = !DILocation(line: 23, column: 47, scope: !50)
!233 = !DILocation(line: 23, column: 67, scope: !50)
!234 = !DILocation(line: 23, column: 75, scope: !50)
!235 = !DILocation(line: 23, column: 65, scope: !50, atomGroup: 12, atomRank: 2)
!236 = !DILocation(line: 23, column: 3, scope: !50)
!237 = !DILocation(line: 23, column: 11, scope: !50, atomGroup: 12, atomRank: 1)
!238 = !DILocation(line: 24, column: 13, scope: !50)
!239 = !DILocation(line: 24, column: 21, scope: !50)
!240 = !DILocation(line: 24, column: 31, scope: !50)
!241 = !DILocation(line: 24, column: 39, scope: !50)
!242 = !DILocation(line: 24, column: 38, scope: !50)
!243 = !DILocation(line: 24, column: 29, scope: !50)
!244 = !DILocation(line: 24, column: 49, scope: !50)
!245 = !DILocation(line: 24, column: 57, scope: !50)
!246 = !DILocation(line: 24, column: 47, scope: !50)
!247 = !DILocation(line: 24, column: 67, scope: !50)
!248 = !DILocation(line: 24, column: 75, scope: !50)
!249 = !DILocation(line: 24, column: 65, scope: !50, atomGroup: 13, atomRank: 2)
!250 = !DILocation(line: 24, column: 3, scope: !50)
!251 = !DILocation(line: 24, column: 11, scope: !50, atomGroup: 13, atomRank: 1)
!252 = !DILocation(line: 25, column: 13, scope: !50)
!253 = !DILocation(line: 25, column: 21, scope: !50)
!254 = !DILocation(line: 25, column: 31, scope: !50)
!255 = !DILocation(line: 25, column: 39, scope: !50)
!256 = !DILocation(line: 25, column: 38, scope: !50)
!257 = !DILocation(line: 25, column: 29, scope: !50)
!258 = !DILocation(line: 25, column: 49, scope: !50)
!259 = !DILocation(line: 25, column: 57, scope: !50)
!260 = !DILocation(line: 25, column: 47, scope: !50)
!261 = !DILocation(line: 25, column: 67, scope: !50)
!262 = !DILocation(line: 25, column: 75, scope: !50)
!263 = !DILocation(line: 25, column: 65, scope: !50, atomGroup: 14, atomRank: 2)
!264 = !DILocation(line: 25, column: 3, scope: !50)
!265 = !DILocation(line: 25, column: 11, scope: !50, atomGroup: 14, atomRank: 1)
!266 = !DILocation(line: 26, column: 13, scope: !50)
!267 = !DILocation(line: 26, column: 21, scope: !50)
!268 = !DILocation(line: 26, column: 31, scope: !50)
!269 = !DILocation(line: 26, column: 39, scope: !50)
!270 = !DILocation(line: 26, column: 38, scope: !50)
!271 = !DILocation(line: 26, column: 29, scope: !50)
!272 = !DILocation(line: 26, column: 49, scope: !50)
!273 = !DILocation(line: 26, column: 57, scope: !50)
!274 = !DILocation(line: 26, column: 47, scope: !50)
!275 = !DILocation(line: 26, column: 67, scope: !50)
!276 = !DILocation(line: 26, column: 75, scope: !50)
!277 = !DILocation(line: 26, column: 65, scope: !50, atomGroup: 15, atomRank: 2)
!278 = !DILocation(line: 26, column: 3, scope: !50)
!279 = !DILocation(line: 26, column: 11, scope: !50, atomGroup: 15, atomRank: 1)
!280 = !DILocation(line: 27, column: 13, scope: !50)
!281 = !DILocation(line: 27, column: 21, scope: !50)
!282 = !DILocation(line: 27, column: 31, scope: !50)
!283 = !DILocation(line: 27, column: 39, scope: !50)
!284 = !DILocation(line: 27, column: 38, scope: !50)
!285 = !DILocation(line: 27, column: 29, scope: !50)
!286 = !DILocation(line: 27, column: 49, scope: !50)
!287 = !DILocation(line: 27, column: 57, scope: !50)
!288 = !DILocation(line: 27, column: 47, scope: !50)
!289 = !DILocation(line: 27, column: 67, scope: !50)
!290 = !DILocation(line: 27, column: 75, scope: !50)
!291 = !DILocation(line: 27, column: 65, scope: !50, atomGroup: 16, atomRank: 2)
!292 = !DILocation(line: 27, column: 3, scope: !50)
!293 = !DILocation(line: 27, column: 11, scope: !50, atomGroup: 16, atomRank: 1)
!294 = !DILocation(line: 29, column: 10, scope: !295, atomGroup: 17, atomRank: 1)
!295 = distinct !DILexicalBlock(scope: !50, file: !2, line: 29, column: 3)
!296 = !{!22, !22, i64 0}
!297 = !DILocation(line: 29, column: 8, scope: !295)
!298 = !DILocation(line: 29, column: 15, scope: !299)
!299 = distinct !DILexicalBlock(scope: !295, file: !2, line: 29, column: 3)
!300 = !DILocation(line: 29, column: 17, scope: !299, atomGroup: 18, atomRank: 1)
!301 = !DILocation(line: 29, column: 3, scope: !295, atomGroup: 19, atomRank: 1)
!302 = !DILocation(line: 30, column: 18, scope: !299)
!303 = !DILocation(line: 30, column: 14, scope: !299)
!304 = !DILocation(line: 30, column: 14, scope: !299, atomGroup: 20, atomRank: 2)
!305 = !DILocation(line: 30, column: 5, scope: !299)
!306 = !DILocation(line: 30, column: 9, scope: !299)
!307 = !DILocation(line: 30, column: 12, scope: !299, atomGroup: 20, atomRank: 1)
!308 = !DILocation(line: 30, column: 5, scope: !299, atomGroup: 22, atomRank: 1)
!309 = !DILocation(line: 29, column: 23, scope: !299)
!310 = !DILocation(line: 29, column: 23, scope: !299, atomGroup: 21, atomRank: 2)
!311 = !DILocation(line: 29, column: 23, scope: !299, atomGroup: 21, atomRank: 1)
!312 = !DILocation(line: 29, column: 3, scope: !299)
!313 = distinct !{!313, !314, !315, !316}
!314 = !DILocation(line: 29, column: 3, scope: !295)
!315 = !DILocation(line: 30, column: 19, scope: !295)
!316 = !{!"llvm.loop.mustprogress"}
!317 = !DILocation(line: 31, column: 1, scope: !50)
!318 = !DILocation(line: 31, column: 1, scope: !50, atomGroup: 23, atomRank: 1)
!319 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 41, type: !320, scopeLine: 41, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !323, keyInstructions: true)
!320 = !DISubroutineType(types: !321)
!321 = !{!322}
!322 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!323 = !{!324, !326, !329, !330, !332, !333}
!324 = !DILocalVariable(name: "Iterations", scope: !319, file: !2, line: 45, type: !325)
!325 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !56)
!326 = !DILocalVariable(name: "A", scope: !319, file: !2, line: 47, type: !327)
!327 = !DICompositeType(tag: DW_TAG_array_type, baseType: !32, size: 1024, elements: !328)
!328 = !{!34, !34}
!329 = !DILocalVariable(name: "B", scope: !319, file: !2, line: 53, type: !327)
!330 = !DILocalVariable(name: "C", scope: !319, file: !2, line: 59, type: !331)
!331 = !DICompositeType(tag: DW_TAG_array_type, baseType: !29, size: 1024, elements: !328)
!332 = !DILocalVariable(name: "n", scope: !319, file: !2, line: 60, type: !56)
!333 = !DILocalVariable(name: "m", scope: !319, file: !2, line: 60, type: !56)
!334 = !DILocation(line: 45, column: 3, scope: !319)
!335 = !DILocation(line: 45, column: 18, scope: !319)
!336 = !DILocation(line: 45, column: 18, scope: !319, atomGroup: 1, atomRank: 1)
!337 = !DILocation(line: 47, column: 3, scope: !319)
!338 = !DILocation(line: 47, column: 16, scope: !319)
!339 = !DILocation(line: 47, column: 16, scope: !319, atomGroup: 2, atomRank: 1)
!340 = !DILocation(line: 53, column: 3, scope: !319)
!341 = !DILocation(line: 53, column: 16, scope: !319)
!342 = !DILocation(line: 53, column: 16, scope: !319, atomGroup: 3, atomRank: 1)
!343 = !DILocation(line: 59, column: 3, scope: !319)
!344 = !DILocation(line: 59, column: 10, scope: !319)
!345 = !DILocation(line: 60, column: 3, scope: !319)
!346 = !DILocation(line: 60, column: 12, scope: !319)
!347 = !DILocation(line: 60, column: 15, scope: !319)
!348 = !DILocation(line: 62, column: 10, scope: !349, atomGroup: 4, atomRank: 1)
!349 = distinct !DILexicalBlock(scope: !319, file: !2, line: 62, column: 3)
!350 = !DILocation(line: 62, column: 8, scope: !349)
!351 = !DILocation(line: 62, column: 15, scope: !352)
!352 = distinct !DILexicalBlock(scope: !349, file: !2, line: 62, column: 3)
!353 = !DILocation(line: 62, column: 17, scope: !352, atomGroup: 5, atomRank: 1)
!354 = !DILocation(line: 62, column: 3, scope: !349, atomGroup: 6, atomRank: 1)
!355 = !DILocation(line: 63, column: 16, scope: !352)
!356 = !DILocation(line: 63, column: 25, scope: !352)
!357 = !DILocation(line: 63, column: 28, scope: !352)
!358 = !DILocation(line: 63, column: 5, scope: !352)
!359 = !DILocation(line: 63, column: 5, scope: !352, atomGroup: 8, atomRank: 1)
!360 = !DILocation(line: 62, column: 32, scope: !352)
!361 = !DILocation(line: 62, column: 32, scope: !352, atomGroup: 7, atomRank: 2)
!362 = !DILocation(line: 62, column: 32, scope: !352, atomGroup: 7, atomRank: 1)
!363 = !DILocation(line: 62, column: 3, scope: !352)
!364 = distinct !{!364, !365, !366, !316}
!365 = !DILocation(line: 62, column: 3, scope: !349)
!366 = !DILocation(line: 63, column: 29, scope: !349)
!367 = !DILocation(line: 65, column: 10, scope: !368, atomGroup: 9, atomRank: 1)
!368 = distinct !DILexicalBlock(scope: !319, file: !2, line: 65, column: 3)
!369 = !DILocation(line: 65, column: 8, scope: !368)
!370 = !DILocation(line: 65, column: 15, scope: !371)
!371 = distinct !DILexicalBlock(scope: !368, file: !2, line: 65, column: 3)
!372 = !DILocation(line: 65, column: 17, scope: !371, atomGroup: 10, atomRank: 1)
!373 = !DILocation(line: 65, column: 3, scope: !368, atomGroup: 11, atomRank: 1)
!374 = !DILocation(line: 66, column: 12, scope: !375, atomGroup: 12, atomRank: 1)
!375 = distinct !DILexicalBlock(scope: !376, file: !2, line: 66, column: 5)
!376 = distinct !DILexicalBlock(scope: !371, file: !2, line: 65, column: 28)
!377 = !DILocation(line: 66, column: 10, scope: !375)
!378 = !DILocation(line: 66, column: 17, scope: !379)
!379 = distinct !DILexicalBlock(scope: !375, file: !2, line: 66, column: 5)
!380 = !DILocation(line: 66, column: 19, scope: !379, atomGroup: 13, atomRank: 1)
!381 = !DILocation(line: 66, column: 5, scope: !375, atomGroup: 14, atomRank: 1)
!382 = !DILocation(line: 67, column: 25, scope: !379)
!383 = !DILocation(line: 67, column: 23, scope: !379)
!384 = !DILocation(line: 67, column: 28, scope: !379)
!385 = !DILocation(line: 67, column: 7, scope: !379)
!386 = !DILocation(line: 67, column: 7, scope: !379, atomGroup: 16, atomRank: 1)
!387 = !DILocation(line: 66, column: 25, scope: !379)
!388 = !DILocation(line: 66, column: 25, scope: !379, atomGroup: 15, atomRank: 2)
!389 = !DILocation(line: 66, column: 25, scope: !379, atomGroup: 15, atomRank: 1)
!390 = !DILocation(line: 66, column: 5, scope: !379)
!391 = distinct !{!391, !392, !393, !316}
!392 = !DILocation(line: 66, column: 5, scope: !375)
!393 = !DILocation(line: 67, column: 30, scope: !375)
!394 = !DILocation(line: 68, column: 5, scope: !376)
!395 = !DILocation(line: 69, column: 3, scope: !376, atomGroup: 18, atomRank: 1)
!396 = !DILocation(line: 65, column: 23, scope: !371)
!397 = !DILocation(line: 65, column: 23, scope: !371, atomGroup: 17, atomRank: 2)
!398 = !DILocation(line: 65, column: 23, scope: !371, atomGroup: 17, atomRank: 1)
!399 = !DILocation(line: 65, column: 3, scope: !371)
!400 = distinct !{!400, !401, !402, !316}
!401 = !DILocation(line: 65, column: 3, scope: !368)
!402 = !DILocation(line: 69, column: 3, scope: !368)
!403 = !DILocation(line: 72, column: 1, scope: !319)
!404 = !DILocation(line: 71, column: 3, scope: !319, atomGroup: 20, atomRank: 1)
!405 = !DISubprogram(name: "printf", scope: !406, file: !406, line: 370, type: !407, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!406 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!407 = !DISubroutineType(types: !408)
!408 = !{!322, !409, null}
!409 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !410)
!410 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !411, size: 64)
!411 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!412 = !DISubprogram(name: "puts", scope: !406, file: !406, line: 718, type: !413, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!413 = !DISubroutineType(types: !414)
!414 = !{!322, !410}
