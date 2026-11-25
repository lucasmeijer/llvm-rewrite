; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/matmul_f64_4x4.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/matmul_f64_4x4.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/matmul_f64_4x4.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@__const.main.A = private unnamed_addr constant [4 x [4 x double]] [[4 x double] [double 4.500000e+00, double 1.300000e+00, double 6.000000e+00, double 4.100000e+00], [4 x double] [double 2.500000e+00, double 7.200000e+00, double 7.700000e+00, double 1.700000e+00], [4 x double] [double 6.700000e+00, double 1.300000e+00, double 9.400000e+00, double 1.300000e+00], [4 x double] [double 1.100000e+00, double 2.200000e+00, double 3.000000e+00, double 2.100000e+00]], align 16
@__const.main.B = private unnamed_addr constant [4 x [4 x double]] [[4 x double] [double 1.000000e+00, double 7.900000e+00, double 5.100000e+00, double 3.400000e+00], [4 x double] [double 6.600000e+00, double 2.800000e+00, double 5.400000e+00, double f0x4022666666666666], [4 x double] [double 5.000000e+00, double 4.100000e+00, double 4.100000e+00, double 9.900000e+00], [4 x double] [double 8.400000e+00, double 3.700000e+00, double 9.500000e+00, double 6.400000e+00]], align 16
@.str = private unnamed_addr constant [6 x i8] c"%8.2f\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [1 x i8] zeroinitializer, align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @wrap_mul4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #0 !dbg !21 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !32, !DIExpression(), !33)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !34, !DIExpression(), !35)
  store ptr %2, ptr %6, align 8
    #dbg_declare(ptr %6, !36, !DIExpression(), !37)
  %7 = load ptr, ptr %4, align 8, !dbg !38
  %8 = load ptr, ptr %5, align 8, !dbg !39
  %9 = load ptr, ptr %6, align 8, !dbg !40
  call void @mul4(ptr noundef %7, ptr noundef %8, ptr noundef %9), !dbg !41
  ret void, !dbg !42
}

; Function Attrs: noinline nounwind uwtable
define internal void @mul4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #0 !dbg !43 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca [16 x double], align 16
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !44, !DIExpression(), !45)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !46, !DIExpression(), !47)
  store ptr %2, ptr %6, align 8
    #dbg_declare(ptr %6, !48, !DIExpression(), !49)
    #dbg_declare(ptr %7, !50, !DIExpression(), !52)
    #dbg_declare(ptr %8, !53, !DIExpression(), !57)
  %9 = load ptr, ptr %5, align 8, !dbg !58
  %10 = getelementptr inbounds [4 x double], ptr %9, i64 0, !dbg !58
  %11 = getelementptr inbounds [4 x double], ptr %10, i64 0, i64 0, !dbg !58
  %12 = load double, ptr %11, align 8, !dbg !58
  %13 = load ptr, ptr %6, align 8, !dbg !59
  %14 = getelementptr inbounds [4 x double], ptr %13, i64 0, !dbg !59
  %15 = getelementptr inbounds [4 x double], ptr %14, i64 0, i64 0, !dbg !59
  %16 = load double, ptr %15, align 8, !dbg !59
  %17 = load ptr, ptr %5, align 8, !dbg !60
  %18 = getelementptr inbounds [4 x double], ptr %17, i64 0, !dbg !60
  %19 = getelementptr inbounds [4 x double], ptr %18, i64 0, i64 1, !dbg !60
  %20 = load double, ptr %19, align 8, !dbg !60
  %21 = load ptr, ptr %6, align 8, !dbg !61
  %22 = getelementptr inbounds [4 x double], ptr %21, i64 1, !dbg !61
  %23 = getelementptr inbounds [4 x double], ptr %22, i64 0, i64 0, !dbg !61
  %24 = load double, ptr %23, align 8, !dbg !61
  %25 = fmul double %20, %24, !dbg !62
  %26 = call double @llvm.fmuladd.f64(double %12, double %16, double %25), !dbg !63
  %27 = load ptr, ptr %5, align 8, !dbg !64
  %28 = getelementptr inbounds [4 x double], ptr %27, i64 0, !dbg !64
  %29 = getelementptr inbounds [4 x double], ptr %28, i64 0, i64 2, !dbg !64
  %30 = load double, ptr %29, align 8, !dbg !64
  %31 = load ptr, ptr %6, align 8, !dbg !65
  %32 = getelementptr inbounds [4 x double], ptr %31, i64 2, !dbg !65
  %33 = getelementptr inbounds [4 x double], ptr %32, i64 0, i64 0, !dbg !65
  %34 = load double, ptr %33, align 8, !dbg !65
  %35 = call double @llvm.fmuladd.f64(double %30, double %34, double %26), !dbg !66
  %36 = load ptr, ptr %5, align 8, !dbg !67
  %37 = getelementptr inbounds [4 x double], ptr %36, i64 0, !dbg !67
  %38 = getelementptr inbounds [4 x double], ptr %37, i64 0, i64 3, !dbg !67
  %39 = load double, ptr %38, align 8, !dbg !67
  %40 = load ptr, ptr %6, align 8, !dbg !68
  %41 = getelementptr inbounds [4 x double], ptr %40, i64 3, !dbg !68
  %42 = getelementptr inbounds [4 x double], ptr %41, i64 0, i64 0, !dbg !68
  %43 = load double, ptr %42, align 8, !dbg !68
  %44 = call double @llvm.fmuladd.f64(double %39, double %43, double %35), !dbg !69
  %45 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 0, !dbg !70
  store double %44, ptr %45, align 16, !dbg !71
  %46 = load ptr, ptr %5, align 8, !dbg !72
  %47 = getelementptr inbounds [4 x double], ptr %46, i64 0, !dbg !72
  %48 = getelementptr inbounds [4 x double], ptr %47, i64 0, i64 0, !dbg !72
  %49 = load double, ptr %48, align 8, !dbg !72
  %50 = load ptr, ptr %6, align 8, !dbg !73
  %51 = getelementptr inbounds [4 x double], ptr %50, i64 0, !dbg !73
  %52 = getelementptr inbounds [4 x double], ptr %51, i64 0, i64 1, !dbg !73
  %53 = load double, ptr %52, align 8, !dbg !73
  %54 = load ptr, ptr %5, align 8, !dbg !74
  %55 = getelementptr inbounds [4 x double], ptr %54, i64 0, !dbg !74
  %56 = getelementptr inbounds [4 x double], ptr %55, i64 0, i64 1, !dbg !74
  %57 = load double, ptr %56, align 8, !dbg !74
  %58 = load ptr, ptr %6, align 8, !dbg !75
  %59 = getelementptr inbounds [4 x double], ptr %58, i64 1, !dbg !75
  %60 = getelementptr inbounds [4 x double], ptr %59, i64 0, i64 1, !dbg !75
  %61 = load double, ptr %60, align 8, !dbg !75
  %62 = fmul double %57, %61, !dbg !76
  %63 = call double @llvm.fmuladd.f64(double %49, double %53, double %62), !dbg !77
  %64 = load ptr, ptr %5, align 8, !dbg !78
  %65 = getelementptr inbounds [4 x double], ptr %64, i64 0, !dbg !78
  %66 = getelementptr inbounds [4 x double], ptr %65, i64 0, i64 2, !dbg !78
  %67 = load double, ptr %66, align 8, !dbg !78
  %68 = load ptr, ptr %6, align 8, !dbg !79
  %69 = getelementptr inbounds [4 x double], ptr %68, i64 2, !dbg !79
  %70 = getelementptr inbounds [4 x double], ptr %69, i64 0, i64 1, !dbg !79
  %71 = load double, ptr %70, align 8, !dbg !79
  %72 = call double @llvm.fmuladd.f64(double %67, double %71, double %63), !dbg !80
  %73 = load ptr, ptr %5, align 8, !dbg !81
  %74 = getelementptr inbounds [4 x double], ptr %73, i64 0, !dbg !81
  %75 = getelementptr inbounds [4 x double], ptr %74, i64 0, i64 3, !dbg !81
  %76 = load double, ptr %75, align 8, !dbg !81
  %77 = load ptr, ptr %6, align 8, !dbg !82
  %78 = getelementptr inbounds [4 x double], ptr %77, i64 3, !dbg !82
  %79 = getelementptr inbounds [4 x double], ptr %78, i64 0, i64 1, !dbg !82
  %80 = load double, ptr %79, align 8, !dbg !82
  %81 = call double @llvm.fmuladd.f64(double %76, double %80, double %72), !dbg !83
  %82 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 1, !dbg !84
  store double %81, ptr %82, align 8, !dbg !85
  %83 = load ptr, ptr %5, align 8, !dbg !86
  %84 = getelementptr inbounds [4 x double], ptr %83, i64 0, !dbg !86
  %85 = getelementptr inbounds [4 x double], ptr %84, i64 0, i64 0, !dbg !86
  %86 = load double, ptr %85, align 8, !dbg !86
  %87 = load ptr, ptr %6, align 8, !dbg !87
  %88 = getelementptr inbounds [4 x double], ptr %87, i64 0, !dbg !87
  %89 = getelementptr inbounds [4 x double], ptr %88, i64 0, i64 2, !dbg !87
  %90 = load double, ptr %89, align 8, !dbg !87
  %91 = load ptr, ptr %5, align 8, !dbg !88
  %92 = getelementptr inbounds [4 x double], ptr %91, i64 0, !dbg !88
  %93 = getelementptr inbounds [4 x double], ptr %92, i64 0, i64 1, !dbg !88
  %94 = load double, ptr %93, align 8, !dbg !88
  %95 = load ptr, ptr %6, align 8, !dbg !89
  %96 = getelementptr inbounds [4 x double], ptr %95, i64 1, !dbg !89
  %97 = getelementptr inbounds [4 x double], ptr %96, i64 0, i64 2, !dbg !89
  %98 = load double, ptr %97, align 8, !dbg !89
  %99 = fmul double %94, %98, !dbg !90
  %100 = call double @llvm.fmuladd.f64(double %86, double %90, double %99), !dbg !91
  %101 = load ptr, ptr %5, align 8, !dbg !92
  %102 = getelementptr inbounds [4 x double], ptr %101, i64 0, !dbg !92
  %103 = getelementptr inbounds [4 x double], ptr %102, i64 0, i64 2, !dbg !92
  %104 = load double, ptr %103, align 8, !dbg !92
  %105 = load ptr, ptr %6, align 8, !dbg !93
  %106 = getelementptr inbounds [4 x double], ptr %105, i64 2, !dbg !93
  %107 = getelementptr inbounds [4 x double], ptr %106, i64 0, i64 2, !dbg !93
  %108 = load double, ptr %107, align 8, !dbg !93
  %109 = call double @llvm.fmuladd.f64(double %104, double %108, double %100), !dbg !94
  %110 = load ptr, ptr %5, align 8, !dbg !95
  %111 = getelementptr inbounds [4 x double], ptr %110, i64 0, !dbg !95
  %112 = getelementptr inbounds [4 x double], ptr %111, i64 0, i64 3, !dbg !95
  %113 = load double, ptr %112, align 8, !dbg !95
  %114 = load ptr, ptr %6, align 8, !dbg !96
  %115 = getelementptr inbounds [4 x double], ptr %114, i64 3, !dbg !96
  %116 = getelementptr inbounds [4 x double], ptr %115, i64 0, i64 2, !dbg !96
  %117 = load double, ptr %116, align 8, !dbg !96
  %118 = call double @llvm.fmuladd.f64(double %113, double %117, double %109), !dbg !97
  %119 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 2, !dbg !98
  store double %118, ptr %119, align 16, !dbg !99
  %120 = load ptr, ptr %5, align 8, !dbg !100
  %121 = getelementptr inbounds [4 x double], ptr %120, i64 0, !dbg !100
  %122 = getelementptr inbounds [4 x double], ptr %121, i64 0, i64 0, !dbg !100
  %123 = load double, ptr %122, align 8, !dbg !100
  %124 = load ptr, ptr %6, align 8, !dbg !101
  %125 = getelementptr inbounds [4 x double], ptr %124, i64 0, !dbg !101
  %126 = getelementptr inbounds [4 x double], ptr %125, i64 0, i64 3, !dbg !101
  %127 = load double, ptr %126, align 8, !dbg !101
  %128 = load ptr, ptr %5, align 8, !dbg !102
  %129 = getelementptr inbounds [4 x double], ptr %128, i64 0, !dbg !102
  %130 = getelementptr inbounds [4 x double], ptr %129, i64 0, i64 1, !dbg !102
  %131 = load double, ptr %130, align 8, !dbg !102
  %132 = load ptr, ptr %6, align 8, !dbg !103
  %133 = getelementptr inbounds [4 x double], ptr %132, i64 1, !dbg !103
  %134 = getelementptr inbounds [4 x double], ptr %133, i64 0, i64 3, !dbg !103
  %135 = load double, ptr %134, align 8, !dbg !103
  %136 = fmul double %131, %135, !dbg !104
  %137 = call double @llvm.fmuladd.f64(double %123, double %127, double %136), !dbg !105
  %138 = load ptr, ptr %5, align 8, !dbg !106
  %139 = getelementptr inbounds [4 x double], ptr %138, i64 0, !dbg !106
  %140 = getelementptr inbounds [4 x double], ptr %139, i64 0, i64 2, !dbg !106
  %141 = load double, ptr %140, align 8, !dbg !106
  %142 = load ptr, ptr %6, align 8, !dbg !107
  %143 = getelementptr inbounds [4 x double], ptr %142, i64 2, !dbg !107
  %144 = getelementptr inbounds [4 x double], ptr %143, i64 0, i64 3, !dbg !107
  %145 = load double, ptr %144, align 8, !dbg !107
  %146 = call double @llvm.fmuladd.f64(double %141, double %145, double %137), !dbg !108
  %147 = load ptr, ptr %5, align 8, !dbg !109
  %148 = getelementptr inbounds [4 x double], ptr %147, i64 0, !dbg !109
  %149 = getelementptr inbounds [4 x double], ptr %148, i64 0, i64 3, !dbg !109
  %150 = load double, ptr %149, align 8, !dbg !109
  %151 = load ptr, ptr %6, align 8, !dbg !110
  %152 = getelementptr inbounds [4 x double], ptr %151, i64 3, !dbg !110
  %153 = getelementptr inbounds [4 x double], ptr %152, i64 0, i64 3, !dbg !110
  %154 = load double, ptr %153, align 8, !dbg !110
  %155 = call double @llvm.fmuladd.f64(double %150, double %154, double %146), !dbg !111
  %156 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 3, !dbg !112
  store double %155, ptr %156, align 8, !dbg !113
  %157 = load ptr, ptr %5, align 8, !dbg !114
  %158 = getelementptr inbounds [4 x double], ptr %157, i64 1, !dbg !114
  %159 = getelementptr inbounds [4 x double], ptr %158, i64 0, i64 0, !dbg !114
  %160 = load double, ptr %159, align 8, !dbg !114
  %161 = load ptr, ptr %6, align 8, !dbg !115
  %162 = getelementptr inbounds [4 x double], ptr %161, i64 0, !dbg !115
  %163 = getelementptr inbounds [4 x double], ptr %162, i64 0, i64 0, !dbg !115
  %164 = load double, ptr %163, align 8, !dbg !115
  %165 = load ptr, ptr %5, align 8, !dbg !116
  %166 = getelementptr inbounds [4 x double], ptr %165, i64 1, !dbg !116
  %167 = getelementptr inbounds [4 x double], ptr %166, i64 0, i64 1, !dbg !116
  %168 = load double, ptr %167, align 8, !dbg !116
  %169 = load ptr, ptr %6, align 8, !dbg !117
  %170 = getelementptr inbounds [4 x double], ptr %169, i64 1, !dbg !117
  %171 = getelementptr inbounds [4 x double], ptr %170, i64 0, i64 0, !dbg !117
  %172 = load double, ptr %171, align 8, !dbg !117
  %173 = fmul double %168, %172, !dbg !118
  %174 = call double @llvm.fmuladd.f64(double %160, double %164, double %173), !dbg !119
  %175 = load ptr, ptr %5, align 8, !dbg !120
  %176 = getelementptr inbounds [4 x double], ptr %175, i64 1, !dbg !120
  %177 = getelementptr inbounds [4 x double], ptr %176, i64 0, i64 2, !dbg !120
  %178 = load double, ptr %177, align 8, !dbg !120
  %179 = load ptr, ptr %6, align 8, !dbg !121
  %180 = getelementptr inbounds [4 x double], ptr %179, i64 2, !dbg !121
  %181 = getelementptr inbounds [4 x double], ptr %180, i64 0, i64 0, !dbg !121
  %182 = load double, ptr %181, align 8, !dbg !121
  %183 = call double @llvm.fmuladd.f64(double %178, double %182, double %174), !dbg !122
  %184 = load ptr, ptr %5, align 8, !dbg !123
  %185 = getelementptr inbounds [4 x double], ptr %184, i64 1, !dbg !123
  %186 = getelementptr inbounds [4 x double], ptr %185, i64 0, i64 3, !dbg !123
  %187 = load double, ptr %186, align 8, !dbg !123
  %188 = load ptr, ptr %6, align 8, !dbg !124
  %189 = getelementptr inbounds [4 x double], ptr %188, i64 3, !dbg !124
  %190 = getelementptr inbounds [4 x double], ptr %189, i64 0, i64 0, !dbg !124
  %191 = load double, ptr %190, align 8, !dbg !124
  %192 = call double @llvm.fmuladd.f64(double %187, double %191, double %183), !dbg !125
  %193 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 4, !dbg !126
  store double %192, ptr %193, align 16, !dbg !127
  %194 = load ptr, ptr %5, align 8, !dbg !128
  %195 = getelementptr inbounds [4 x double], ptr %194, i64 1, !dbg !128
  %196 = getelementptr inbounds [4 x double], ptr %195, i64 0, i64 0, !dbg !128
  %197 = load double, ptr %196, align 8, !dbg !128
  %198 = load ptr, ptr %6, align 8, !dbg !129
  %199 = getelementptr inbounds [4 x double], ptr %198, i64 0, !dbg !129
  %200 = getelementptr inbounds [4 x double], ptr %199, i64 0, i64 1, !dbg !129
  %201 = load double, ptr %200, align 8, !dbg !129
  %202 = load ptr, ptr %5, align 8, !dbg !130
  %203 = getelementptr inbounds [4 x double], ptr %202, i64 1, !dbg !130
  %204 = getelementptr inbounds [4 x double], ptr %203, i64 0, i64 1, !dbg !130
  %205 = load double, ptr %204, align 8, !dbg !130
  %206 = load ptr, ptr %6, align 8, !dbg !131
  %207 = getelementptr inbounds [4 x double], ptr %206, i64 1, !dbg !131
  %208 = getelementptr inbounds [4 x double], ptr %207, i64 0, i64 1, !dbg !131
  %209 = load double, ptr %208, align 8, !dbg !131
  %210 = fmul double %205, %209, !dbg !132
  %211 = call double @llvm.fmuladd.f64(double %197, double %201, double %210), !dbg !133
  %212 = load ptr, ptr %5, align 8, !dbg !134
  %213 = getelementptr inbounds [4 x double], ptr %212, i64 1, !dbg !134
  %214 = getelementptr inbounds [4 x double], ptr %213, i64 0, i64 2, !dbg !134
  %215 = load double, ptr %214, align 8, !dbg !134
  %216 = load ptr, ptr %6, align 8, !dbg !135
  %217 = getelementptr inbounds [4 x double], ptr %216, i64 2, !dbg !135
  %218 = getelementptr inbounds [4 x double], ptr %217, i64 0, i64 1, !dbg !135
  %219 = load double, ptr %218, align 8, !dbg !135
  %220 = call double @llvm.fmuladd.f64(double %215, double %219, double %211), !dbg !136
  %221 = load ptr, ptr %5, align 8, !dbg !137
  %222 = getelementptr inbounds [4 x double], ptr %221, i64 1, !dbg !137
  %223 = getelementptr inbounds [4 x double], ptr %222, i64 0, i64 3, !dbg !137
  %224 = load double, ptr %223, align 8, !dbg !137
  %225 = load ptr, ptr %6, align 8, !dbg !138
  %226 = getelementptr inbounds [4 x double], ptr %225, i64 3, !dbg !138
  %227 = getelementptr inbounds [4 x double], ptr %226, i64 0, i64 1, !dbg !138
  %228 = load double, ptr %227, align 8, !dbg !138
  %229 = call double @llvm.fmuladd.f64(double %224, double %228, double %220), !dbg !139
  %230 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 5, !dbg !140
  store double %229, ptr %230, align 8, !dbg !141
  %231 = load ptr, ptr %5, align 8, !dbg !142
  %232 = getelementptr inbounds [4 x double], ptr %231, i64 1, !dbg !142
  %233 = getelementptr inbounds [4 x double], ptr %232, i64 0, i64 0, !dbg !142
  %234 = load double, ptr %233, align 8, !dbg !142
  %235 = load ptr, ptr %6, align 8, !dbg !143
  %236 = getelementptr inbounds [4 x double], ptr %235, i64 0, !dbg !143
  %237 = getelementptr inbounds [4 x double], ptr %236, i64 0, i64 2, !dbg !143
  %238 = load double, ptr %237, align 8, !dbg !143
  %239 = load ptr, ptr %5, align 8, !dbg !144
  %240 = getelementptr inbounds [4 x double], ptr %239, i64 1, !dbg !144
  %241 = getelementptr inbounds [4 x double], ptr %240, i64 0, i64 1, !dbg !144
  %242 = load double, ptr %241, align 8, !dbg !144
  %243 = load ptr, ptr %6, align 8, !dbg !145
  %244 = getelementptr inbounds [4 x double], ptr %243, i64 1, !dbg !145
  %245 = getelementptr inbounds [4 x double], ptr %244, i64 0, i64 2, !dbg !145
  %246 = load double, ptr %245, align 8, !dbg !145
  %247 = fmul double %242, %246, !dbg !146
  %248 = call double @llvm.fmuladd.f64(double %234, double %238, double %247), !dbg !147
  %249 = load ptr, ptr %5, align 8, !dbg !148
  %250 = getelementptr inbounds [4 x double], ptr %249, i64 1, !dbg !148
  %251 = getelementptr inbounds [4 x double], ptr %250, i64 0, i64 2, !dbg !148
  %252 = load double, ptr %251, align 8, !dbg !148
  %253 = load ptr, ptr %6, align 8, !dbg !149
  %254 = getelementptr inbounds [4 x double], ptr %253, i64 2, !dbg !149
  %255 = getelementptr inbounds [4 x double], ptr %254, i64 0, i64 2, !dbg !149
  %256 = load double, ptr %255, align 8, !dbg !149
  %257 = call double @llvm.fmuladd.f64(double %252, double %256, double %248), !dbg !150
  %258 = load ptr, ptr %5, align 8, !dbg !151
  %259 = getelementptr inbounds [4 x double], ptr %258, i64 1, !dbg !151
  %260 = getelementptr inbounds [4 x double], ptr %259, i64 0, i64 3, !dbg !151
  %261 = load double, ptr %260, align 8, !dbg !151
  %262 = load ptr, ptr %6, align 8, !dbg !152
  %263 = getelementptr inbounds [4 x double], ptr %262, i64 3, !dbg !152
  %264 = getelementptr inbounds [4 x double], ptr %263, i64 0, i64 2, !dbg !152
  %265 = load double, ptr %264, align 8, !dbg !152
  %266 = call double @llvm.fmuladd.f64(double %261, double %265, double %257), !dbg !153
  %267 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 6, !dbg !154
  store double %266, ptr %267, align 16, !dbg !155
  %268 = load ptr, ptr %5, align 8, !dbg !156
  %269 = getelementptr inbounds [4 x double], ptr %268, i64 1, !dbg !156
  %270 = getelementptr inbounds [4 x double], ptr %269, i64 0, i64 0, !dbg !156
  %271 = load double, ptr %270, align 8, !dbg !156
  %272 = load ptr, ptr %6, align 8, !dbg !157
  %273 = getelementptr inbounds [4 x double], ptr %272, i64 0, !dbg !157
  %274 = getelementptr inbounds [4 x double], ptr %273, i64 0, i64 3, !dbg !157
  %275 = load double, ptr %274, align 8, !dbg !157
  %276 = load ptr, ptr %5, align 8, !dbg !158
  %277 = getelementptr inbounds [4 x double], ptr %276, i64 1, !dbg !158
  %278 = getelementptr inbounds [4 x double], ptr %277, i64 0, i64 1, !dbg !158
  %279 = load double, ptr %278, align 8, !dbg !158
  %280 = load ptr, ptr %6, align 8, !dbg !159
  %281 = getelementptr inbounds [4 x double], ptr %280, i64 1, !dbg !159
  %282 = getelementptr inbounds [4 x double], ptr %281, i64 0, i64 3, !dbg !159
  %283 = load double, ptr %282, align 8, !dbg !159
  %284 = fmul double %279, %283, !dbg !160
  %285 = call double @llvm.fmuladd.f64(double %271, double %275, double %284), !dbg !161
  %286 = load ptr, ptr %5, align 8, !dbg !162
  %287 = getelementptr inbounds [4 x double], ptr %286, i64 1, !dbg !162
  %288 = getelementptr inbounds [4 x double], ptr %287, i64 0, i64 2, !dbg !162
  %289 = load double, ptr %288, align 8, !dbg !162
  %290 = load ptr, ptr %6, align 8, !dbg !163
  %291 = getelementptr inbounds [4 x double], ptr %290, i64 2, !dbg !163
  %292 = getelementptr inbounds [4 x double], ptr %291, i64 0, i64 3, !dbg !163
  %293 = load double, ptr %292, align 8, !dbg !163
  %294 = call double @llvm.fmuladd.f64(double %289, double %293, double %285), !dbg !164
  %295 = load ptr, ptr %5, align 8, !dbg !165
  %296 = getelementptr inbounds [4 x double], ptr %295, i64 1, !dbg !165
  %297 = getelementptr inbounds [4 x double], ptr %296, i64 0, i64 3, !dbg !165
  %298 = load double, ptr %297, align 8, !dbg !165
  %299 = load ptr, ptr %6, align 8, !dbg !166
  %300 = getelementptr inbounds [4 x double], ptr %299, i64 3, !dbg !166
  %301 = getelementptr inbounds [4 x double], ptr %300, i64 0, i64 3, !dbg !166
  %302 = load double, ptr %301, align 8, !dbg !166
  %303 = call double @llvm.fmuladd.f64(double %298, double %302, double %294), !dbg !167
  %304 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 7, !dbg !168
  store double %303, ptr %304, align 8, !dbg !169
  %305 = load ptr, ptr %5, align 8, !dbg !170
  %306 = getelementptr inbounds [4 x double], ptr %305, i64 2, !dbg !170
  %307 = getelementptr inbounds [4 x double], ptr %306, i64 0, i64 0, !dbg !170
  %308 = load double, ptr %307, align 8, !dbg !170
  %309 = load ptr, ptr %6, align 8, !dbg !171
  %310 = getelementptr inbounds [4 x double], ptr %309, i64 0, !dbg !171
  %311 = getelementptr inbounds [4 x double], ptr %310, i64 0, i64 0, !dbg !171
  %312 = load double, ptr %311, align 8, !dbg !171
  %313 = load ptr, ptr %5, align 8, !dbg !172
  %314 = getelementptr inbounds [4 x double], ptr %313, i64 2, !dbg !172
  %315 = getelementptr inbounds [4 x double], ptr %314, i64 0, i64 1, !dbg !172
  %316 = load double, ptr %315, align 8, !dbg !172
  %317 = load ptr, ptr %6, align 8, !dbg !173
  %318 = getelementptr inbounds [4 x double], ptr %317, i64 1, !dbg !173
  %319 = getelementptr inbounds [4 x double], ptr %318, i64 0, i64 0, !dbg !173
  %320 = load double, ptr %319, align 8, !dbg !173
  %321 = fmul double %316, %320, !dbg !174
  %322 = call double @llvm.fmuladd.f64(double %308, double %312, double %321), !dbg !175
  %323 = load ptr, ptr %5, align 8, !dbg !176
  %324 = getelementptr inbounds [4 x double], ptr %323, i64 2, !dbg !176
  %325 = getelementptr inbounds [4 x double], ptr %324, i64 0, i64 2, !dbg !176
  %326 = load double, ptr %325, align 8, !dbg !176
  %327 = load ptr, ptr %6, align 8, !dbg !177
  %328 = getelementptr inbounds [4 x double], ptr %327, i64 2, !dbg !177
  %329 = getelementptr inbounds [4 x double], ptr %328, i64 0, i64 0, !dbg !177
  %330 = load double, ptr %329, align 8, !dbg !177
  %331 = call double @llvm.fmuladd.f64(double %326, double %330, double %322), !dbg !178
  %332 = load ptr, ptr %5, align 8, !dbg !179
  %333 = getelementptr inbounds [4 x double], ptr %332, i64 2, !dbg !179
  %334 = getelementptr inbounds [4 x double], ptr %333, i64 0, i64 3, !dbg !179
  %335 = load double, ptr %334, align 8, !dbg !179
  %336 = load ptr, ptr %6, align 8, !dbg !180
  %337 = getelementptr inbounds [4 x double], ptr %336, i64 3, !dbg !180
  %338 = getelementptr inbounds [4 x double], ptr %337, i64 0, i64 0, !dbg !180
  %339 = load double, ptr %338, align 8, !dbg !180
  %340 = call double @llvm.fmuladd.f64(double %335, double %339, double %331), !dbg !181
  %341 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 8, !dbg !182
  store double %340, ptr %341, align 16, !dbg !183
  %342 = load ptr, ptr %5, align 8, !dbg !184
  %343 = getelementptr inbounds [4 x double], ptr %342, i64 2, !dbg !184
  %344 = getelementptr inbounds [4 x double], ptr %343, i64 0, i64 0, !dbg !184
  %345 = load double, ptr %344, align 8, !dbg !184
  %346 = load ptr, ptr %6, align 8, !dbg !185
  %347 = getelementptr inbounds [4 x double], ptr %346, i64 0, !dbg !185
  %348 = getelementptr inbounds [4 x double], ptr %347, i64 0, i64 1, !dbg !185
  %349 = load double, ptr %348, align 8, !dbg !185
  %350 = load ptr, ptr %5, align 8, !dbg !186
  %351 = getelementptr inbounds [4 x double], ptr %350, i64 2, !dbg !186
  %352 = getelementptr inbounds [4 x double], ptr %351, i64 0, i64 1, !dbg !186
  %353 = load double, ptr %352, align 8, !dbg !186
  %354 = load ptr, ptr %6, align 8, !dbg !187
  %355 = getelementptr inbounds [4 x double], ptr %354, i64 1, !dbg !187
  %356 = getelementptr inbounds [4 x double], ptr %355, i64 0, i64 1, !dbg !187
  %357 = load double, ptr %356, align 8, !dbg !187
  %358 = fmul double %353, %357, !dbg !188
  %359 = call double @llvm.fmuladd.f64(double %345, double %349, double %358), !dbg !189
  %360 = load ptr, ptr %5, align 8, !dbg !190
  %361 = getelementptr inbounds [4 x double], ptr %360, i64 2, !dbg !190
  %362 = getelementptr inbounds [4 x double], ptr %361, i64 0, i64 2, !dbg !190
  %363 = load double, ptr %362, align 8, !dbg !190
  %364 = load ptr, ptr %6, align 8, !dbg !191
  %365 = getelementptr inbounds [4 x double], ptr %364, i64 2, !dbg !191
  %366 = getelementptr inbounds [4 x double], ptr %365, i64 0, i64 1, !dbg !191
  %367 = load double, ptr %366, align 8, !dbg !191
  %368 = call double @llvm.fmuladd.f64(double %363, double %367, double %359), !dbg !192
  %369 = load ptr, ptr %5, align 8, !dbg !193
  %370 = getelementptr inbounds [4 x double], ptr %369, i64 2, !dbg !193
  %371 = getelementptr inbounds [4 x double], ptr %370, i64 0, i64 3, !dbg !193
  %372 = load double, ptr %371, align 8, !dbg !193
  %373 = load ptr, ptr %6, align 8, !dbg !194
  %374 = getelementptr inbounds [4 x double], ptr %373, i64 3, !dbg !194
  %375 = getelementptr inbounds [4 x double], ptr %374, i64 0, i64 1, !dbg !194
  %376 = load double, ptr %375, align 8, !dbg !194
  %377 = call double @llvm.fmuladd.f64(double %372, double %376, double %368), !dbg !195
  %378 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 9, !dbg !196
  store double %377, ptr %378, align 8, !dbg !197
  %379 = load ptr, ptr %5, align 8, !dbg !198
  %380 = getelementptr inbounds [4 x double], ptr %379, i64 2, !dbg !198
  %381 = getelementptr inbounds [4 x double], ptr %380, i64 0, i64 0, !dbg !198
  %382 = load double, ptr %381, align 8, !dbg !198
  %383 = load ptr, ptr %6, align 8, !dbg !199
  %384 = getelementptr inbounds [4 x double], ptr %383, i64 0, !dbg !199
  %385 = getelementptr inbounds [4 x double], ptr %384, i64 0, i64 2, !dbg !199
  %386 = load double, ptr %385, align 8, !dbg !199
  %387 = load ptr, ptr %5, align 8, !dbg !200
  %388 = getelementptr inbounds [4 x double], ptr %387, i64 2, !dbg !200
  %389 = getelementptr inbounds [4 x double], ptr %388, i64 0, i64 1, !dbg !200
  %390 = load double, ptr %389, align 8, !dbg !200
  %391 = load ptr, ptr %6, align 8, !dbg !201
  %392 = getelementptr inbounds [4 x double], ptr %391, i64 1, !dbg !201
  %393 = getelementptr inbounds [4 x double], ptr %392, i64 0, i64 2, !dbg !201
  %394 = load double, ptr %393, align 8, !dbg !201
  %395 = fmul double %390, %394, !dbg !202
  %396 = call double @llvm.fmuladd.f64(double %382, double %386, double %395), !dbg !203
  %397 = load ptr, ptr %5, align 8, !dbg !204
  %398 = getelementptr inbounds [4 x double], ptr %397, i64 2, !dbg !204
  %399 = getelementptr inbounds [4 x double], ptr %398, i64 0, i64 2, !dbg !204
  %400 = load double, ptr %399, align 8, !dbg !204
  %401 = load ptr, ptr %6, align 8, !dbg !205
  %402 = getelementptr inbounds [4 x double], ptr %401, i64 2, !dbg !205
  %403 = getelementptr inbounds [4 x double], ptr %402, i64 0, i64 2, !dbg !205
  %404 = load double, ptr %403, align 8, !dbg !205
  %405 = call double @llvm.fmuladd.f64(double %400, double %404, double %396), !dbg !206
  %406 = load ptr, ptr %5, align 8, !dbg !207
  %407 = getelementptr inbounds [4 x double], ptr %406, i64 2, !dbg !207
  %408 = getelementptr inbounds [4 x double], ptr %407, i64 0, i64 3, !dbg !207
  %409 = load double, ptr %408, align 8, !dbg !207
  %410 = load ptr, ptr %6, align 8, !dbg !208
  %411 = getelementptr inbounds [4 x double], ptr %410, i64 3, !dbg !208
  %412 = getelementptr inbounds [4 x double], ptr %411, i64 0, i64 2, !dbg !208
  %413 = load double, ptr %412, align 8, !dbg !208
  %414 = call double @llvm.fmuladd.f64(double %409, double %413, double %405), !dbg !209
  %415 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 10, !dbg !210
  store double %414, ptr %415, align 16, !dbg !211
  %416 = load ptr, ptr %5, align 8, !dbg !212
  %417 = getelementptr inbounds [4 x double], ptr %416, i64 2, !dbg !212
  %418 = getelementptr inbounds [4 x double], ptr %417, i64 0, i64 0, !dbg !212
  %419 = load double, ptr %418, align 8, !dbg !212
  %420 = load ptr, ptr %6, align 8, !dbg !213
  %421 = getelementptr inbounds [4 x double], ptr %420, i64 0, !dbg !213
  %422 = getelementptr inbounds [4 x double], ptr %421, i64 0, i64 3, !dbg !213
  %423 = load double, ptr %422, align 8, !dbg !213
  %424 = load ptr, ptr %5, align 8, !dbg !214
  %425 = getelementptr inbounds [4 x double], ptr %424, i64 2, !dbg !214
  %426 = getelementptr inbounds [4 x double], ptr %425, i64 0, i64 1, !dbg !214
  %427 = load double, ptr %426, align 8, !dbg !214
  %428 = load ptr, ptr %6, align 8, !dbg !215
  %429 = getelementptr inbounds [4 x double], ptr %428, i64 1, !dbg !215
  %430 = getelementptr inbounds [4 x double], ptr %429, i64 0, i64 3, !dbg !215
  %431 = load double, ptr %430, align 8, !dbg !215
  %432 = fmul double %427, %431, !dbg !216
  %433 = call double @llvm.fmuladd.f64(double %419, double %423, double %432), !dbg !217
  %434 = load ptr, ptr %5, align 8, !dbg !218
  %435 = getelementptr inbounds [4 x double], ptr %434, i64 2, !dbg !218
  %436 = getelementptr inbounds [4 x double], ptr %435, i64 0, i64 2, !dbg !218
  %437 = load double, ptr %436, align 8, !dbg !218
  %438 = load ptr, ptr %6, align 8, !dbg !219
  %439 = getelementptr inbounds [4 x double], ptr %438, i64 2, !dbg !219
  %440 = getelementptr inbounds [4 x double], ptr %439, i64 0, i64 3, !dbg !219
  %441 = load double, ptr %440, align 8, !dbg !219
  %442 = call double @llvm.fmuladd.f64(double %437, double %441, double %433), !dbg !220
  %443 = load ptr, ptr %5, align 8, !dbg !221
  %444 = getelementptr inbounds [4 x double], ptr %443, i64 2, !dbg !221
  %445 = getelementptr inbounds [4 x double], ptr %444, i64 0, i64 3, !dbg !221
  %446 = load double, ptr %445, align 8, !dbg !221
  %447 = load ptr, ptr %6, align 8, !dbg !222
  %448 = getelementptr inbounds [4 x double], ptr %447, i64 3, !dbg !222
  %449 = getelementptr inbounds [4 x double], ptr %448, i64 0, i64 3, !dbg !222
  %450 = load double, ptr %449, align 8, !dbg !222
  %451 = call double @llvm.fmuladd.f64(double %446, double %450, double %442), !dbg !223
  %452 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 11, !dbg !224
  store double %451, ptr %452, align 8, !dbg !225
  %453 = load ptr, ptr %5, align 8, !dbg !226
  %454 = getelementptr inbounds [4 x double], ptr %453, i64 3, !dbg !226
  %455 = getelementptr inbounds [4 x double], ptr %454, i64 0, i64 0, !dbg !226
  %456 = load double, ptr %455, align 8, !dbg !226
  %457 = load ptr, ptr %6, align 8, !dbg !227
  %458 = getelementptr inbounds [4 x double], ptr %457, i64 0, !dbg !227
  %459 = getelementptr inbounds [4 x double], ptr %458, i64 0, i64 0, !dbg !227
  %460 = load double, ptr %459, align 8, !dbg !227
  %461 = load ptr, ptr %5, align 8, !dbg !228
  %462 = getelementptr inbounds [4 x double], ptr %461, i64 3, !dbg !228
  %463 = getelementptr inbounds [4 x double], ptr %462, i64 0, i64 1, !dbg !228
  %464 = load double, ptr %463, align 8, !dbg !228
  %465 = load ptr, ptr %6, align 8, !dbg !229
  %466 = getelementptr inbounds [4 x double], ptr %465, i64 1, !dbg !229
  %467 = getelementptr inbounds [4 x double], ptr %466, i64 0, i64 0, !dbg !229
  %468 = load double, ptr %467, align 8, !dbg !229
  %469 = fmul double %464, %468, !dbg !230
  %470 = call double @llvm.fmuladd.f64(double %456, double %460, double %469), !dbg !231
  %471 = load ptr, ptr %5, align 8, !dbg !232
  %472 = getelementptr inbounds [4 x double], ptr %471, i64 3, !dbg !232
  %473 = getelementptr inbounds [4 x double], ptr %472, i64 0, i64 2, !dbg !232
  %474 = load double, ptr %473, align 8, !dbg !232
  %475 = load ptr, ptr %6, align 8, !dbg !233
  %476 = getelementptr inbounds [4 x double], ptr %475, i64 2, !dbg !233
  %477 = getelementptr inbounds [4 x double], ptr %476, i64 0, i64 0, !dbg !233
  %478 = load double, ptr %477, align 8, !dbg !233
  %479 = call double @llvm.fmuladd.f64(double %474, double %478, double %470), !dbg !234
  %480 = load ptr, ptr %5, align 8, !dbg !235
  %481 = getelementptr inbounds [4 x double], ptr %480, i64 3, !dbg !235
  %482 = getelementptr inbounds [4 x double], ptr %481, i64 0, i64 3, !dbg !235
  %483 = load double, ptr %482, align 8, !dbg !235
  %484 = load ptr, ptr %6, align 8, !dbg !236
  %485 = getelementptr inbounds [4 x double], ptr %484, i64 3, !dbg !236
  %486 = getelementptr inbounds [4 x double], ptr %485, i64 0, i64 0, !dbg !236
  %487 = load double, ptr %486, align 8, !dbg !236
  %488 = call double @llvm.fmuladd.f64(double %483, double %487, double %479), !dbg !237
  %489 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 12, !dbg !238
  store double %488, ptr %489, align 16, !dbg !239
  %490 = load ptr, ptr %5, align 8, !dbg !240
  %491 = getelementptr inbounds [4 x double], ptr %490, i64 3, !dbg !240
  %492 = getelementptr inbounds [4 x double], ptr %491, i64 0, i64 0, !dbg !240
  %493 = load double, ptr %492, align 8, !dbg !240
  %494 = load ptr, ptr %6, align 8, !dbg !241
  %495 = getelementptr inbounds [4 x double], ptr %494, i64 0, !dbg !241
  %496 = getelementptr inbounds [4 x double], ptr %495, i64 0, i64 1, !dbg !241
  %497 = load double, ptr %496, align 8, !dbg !241
  %498 = load ptr, ptr %5, align 8, !dbg !242
  %499 = getelementptr inbounds [4 x double], ptr %498, i64 3, !dbg !242
  %500 = getelementptr inbounds [4 x double], ptr %499, i64 0, i64 1, !dbg !242
  %501 = load double, ptr %500, align 8, !dbg !242
  %502 = load ptr, ptr %6, align 8, !dbg !243
  %503 = getelementptr inbounds [4 x double], ptr %502, i64 1, !dbg !243
  %504 = getelementptr inbounds [4 x double], ptr %503, i64 0, i64 1, !dbg !243
  %505 = load double, ptr %504, align 8, !dbg !243
  %506 = fmul double %501, %505, !dbg !244
  %507 = call double @llvm.fmuladd.f64(double %493, double %497, double %506), !dbg !245
  %508 = load ptr, ptr %5, align 8, !dbg !246
  %509 = getelementptr inbounds [4 x double], ptr %508, i64 3, !dbg !246
  %510 = getelementptr inbounds [4 x double], ptr %509, i64 0, i64 2, !dbg !246
  %511 = load double, ptr %510, align 8, !dbg !246
  %512 = load ptr, ptr %6, align 8, !dbg !247
  %513 = getelementptr inbounds [4 x double], ptr %512, i64 2, !dbg !247
  %514 = getelementptr inbounds [4 x double], ptr %513, i64 0, i64 1, !dbg !247
  %515 = load double, ptr %514, align 8, !dbg !247
  %516 = call double @llvm.fmuladd.f64(double %511, double %515, double %507), !dbg !248
  %517 = load ptr, ptr %5, align 8, !dbg !249
  %518 = getelementptr inbounds [4 x double], ptr %517, i64 3, !dbg !249
  %519 = getelementptr inbounds [4 x double], ptr %518, i64 0, i64 3, !dbg !249
  %520 = load double, ptr %519, align 8, !dbg !249
  %521 = load ptr, ptr %6, align 8, !dbg !250
  %522 = getelementptr inbounds [4 x double], ptr %521, i64 3, !dbg !250
  %523 = getelementptr inbounds [4 x double], ptr %522, i64 0, i64 1, !dbg !250
  %524 = load double, ptr %523, align 8, !dbg !250
  %525 = call double @llvm.fmuladd.f64(double %520, double %524, double %516), !dbg !251
  %526 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 13, !dbg !252
  store double %525, ptr %526, align 8, !dbg !253
  %527 = load ptr, ptr %5, align 8, !dbg !254
  %528 = getelementptr inbounds [4 x double], ptr %527, i64 3, !dbg !254
  %529 = getelementptr inbounds [4 x double], ptr %528, i64 0, i64 0, !dbg !254
  %530 = load double, ptr %529, align 8, !dbg !254
  %531 = load ptr, ptr %6, align 8, !dbg !255
  %532 = getelementptr inbounds [4 x double], ptr %531, i64 0, !dbg !255
  %533 = getelementptr inbounds [4 x double], ptr %532, i64 0, i64 2, !dbg !255
  %534 = load double, ptr %533, align 8, !dbg !255
  %535 = load ptr, ptr %5, align 8, !dbg !256
  %536 = getelementptr inbounds [4 x double], ptr %535, i64 3, !dbg !256
  %537 = getelementptr inbounds [4 x double], ptr %536, i64 0, i64 1, !dbg !256
  %538 = load double, ptr %537, align 8, !dbg !256
  %539 = load ptr, ptr %6, align 8, !dbg !257
  %540 = getelementptr inbounds [4 x double], ptr %539, i64 1, !dbg !257
  %541 = getelementptr inbounds [4 x double], ptr %540, i64 0, i64 2, !dbg !257
  %542 = load double, ptr %541, align 8, !dbg !257
  %543 = fmul double %538, %542, !dbg !258
  %544 = call double @llvm.fmuladd.f64(double %530, double %534, double %543), !dbg !259
  %545 = load ptr, ptr %5, align 8, !dbg !260
  %546 = getelementptr inbounds [4 x double], ptr %545, i64 3, !dbg !260
  %547 = getelementptr inbounds [4 x double], ptr %546, i64 0, i64 2, !dbg !260
  %548 = load double, ptr %547, align 8, !dbg !260
  %549 = load ptr, ptr %6, align 8, !dbg !261
  %550 = getelementptr inbounds [4 x double], ptr %549, i64 2, !dbg !261
  %551 = getelementptr inbounds [4 x double], ptr %550, i64 0, i64 2, !dbg !261
  %552 = load double, ptr %551, align 8, !dbg !261
  %553 = call double @llvm.fmuladd.f64(double %548, double %552, double %544), !dbg !262
  %554 = load ptr, ptr %5, align 8, !dbg !263
  %555 = getelementptr inbounds [4 x double], ptr %554, i64 3, !dbg !263
  %556 = getelementptr inbounds [4 x double], ptr %555, i64 0, i64 3, !dbg !263
  %557 = load double, ptr %556, align 8, !dbg !263
  %558 = load ptr, ptr %6, align 8, !dbg !264
  %559 = getelementptr inbounds [4 x double], ptr %558, i64 3, !dbg !264
  %560 = getelementptr inbounds [4 x double], ptr %559, i64 0, i64 2, !dbg !264
  %561 = load double, ptr %560, align 8, !dbg !264
  %562 = call double @llvm.fmuladd.f64(double %557, double %561, double %553), !dbg !265
  %563 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 14, !dbg !266
  store double %562, ptr %563, align 16, !dbg !267
  %564 = load ptr, ptr %5, align 8, !dbg !268
  %565 = getelementptr inbounds [4 x double], ptr %564, i64 3, !dbg !268
  %566 = getelementptr inbounds [4 x double], ptr %565, i64 0, i64 0, !dbg !268
  %567 = load double, ptr %566, align 8, !dbg !268
  %568 = load ptr, ptr %6, align 8, !dbg !269
  %569 = getelementptr inbounds [4 x double], ptr %568, i64 0, !dbg !269
  %570 = getelementptr inbounds [4 x double], ptr %569, i64 0, i64 3, !dbg !269
  %571 = load double, ptr %570, align 8, !dbg !269
  %572 = load ptr, ptr %5, align 8, !dbg !270
  %573 = getelementptr inbounds [4 x double], ptr %572, i64 3, !dbg !270
  %574 = getelementptr inbounds [4 x double], ptr %573, i64 0, i64 1, !dbg !270
  %575 = load double, ptr %574, align 8, !dbg !270
  %576 = load ptr, ptr %6, align 8, !dbg !271
  %577 = getelementptr inbounds [4 x double], ptr %576, i64 1, !dbg !271
  %578 = getelementptr inbounds [4 x double], ptr %577, i64 0, i64 3, !dbg !271
  %579 = load double, ptr %578, align 8, !dbg !271
  %580 = fmul double %575, %579, !dbg !272
  %581 = call double @llvm.fmuladd.f64(double %567, double %571, double %580), !dbg !273
  %582 = load ptr, ptr %5, align 8, !dbg !274
  %583 = getelementptr inbounds [4 x double], ptr %582, i64 3, !dbg !274
  %584 = getelementptr inbounds [4 x double], ptr %583, i64 0, i64 2, !dbg !274
  %585 = load double, ptr %584, align 8, !dbg !274
  %586 = load ptr, ptr %6, align 8, !dbg !275
  %587 = getelementptr inbounds [4 x double], ptr %586, i64 2, !dbg !275
  %588 = getelementptr inbounds [4 x double], ptr %587, i64 0, i64 3, !dbg !275
  %589 = load double, ptr %588, align 8, !dbg !275
  %590 = call double @llvm.fmuladd.f64(double %585, double %589, double %581), !dbg !276
  %591 = load ptr, ptr %5, align 8, !dbg !277
  %592 = getelementptr inbounds [4 x double], ptr %591, i64 3, !dbg !277
  %593 = getelementptr inbounds [4 x double], ptr %592, i64 0, i64 3, !dbg !277
  %594 = load double, ptr %593, align 8, !dbg !277
  %595 = load ptr, ptr %6, align 8, !dbg !278
  %596 = getelementptr inbounds [4 x double], ptr %595, i64 3, !dbg !278
  %597 = getelementptr inbounds [4 x double], ptr %596, i64 0, i64 3, !dbg !278
  %598 = load double, ptr %597, align 8, !dbg !278
  %599 = call double @llvm.fmuladd.f64(double %594, double %598, double %590), !dbg !279
  %600 = getelementptr inbounds [16 x double], ptr %8, i64 0, i64 15, !dbg !280
  store double %599, ptr %600, align 8, !dbg !281
  store i32 0, ptr %7, align 4, !dbg !282
  br label %601, !dbg !284

601:                                              ; preds = %613, %3
  %602 = load i32, ptr %7, align 4, !dbg !285
  %603 = icmp ult i32 %602, 16, !dbg !287
  br i1 %603, label %604, label %616, !dbg !288

604:                                              ; preds = %601
  %605 = load i32, ptr %7, align 4, !dbg !289
  %606 = zext i32 %605 to i64, !dbg !290
  %607 = getelementptr inbounds nuw [16 x double], ptr %8, i64 0, i64 %606, !dbg !290
  %608 = load double, ptr %607, align 8, !dbg !290
  %609 = load ptr, ptr %4, align 8, !dbg !291
  %610 = load i32, ptr %7, align 4, !dbg !292
  %611 = zext i32 %610 to i64, !dbg !291
  %612 = getelementptr inbounds nuw double, ptr %609, i64 %611, !dbg !291
  store double %608, ptr %612, align 8, !dbg !293
  br label %613, !dbg !291

613:                                              ; preds = %604
  %614 = load i32, ptr %7, align 4, !dbg !294
  %615 = add i32 %614, 1, !dbg !294
  store i32 %615, ptr %7, align 4, !dbg !294
  br label %601, !dbg !295, !llvm.loop !296

616:                                              ; preds = %601
  ret void, !dbg !299
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !300 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca [4 x [4 x double]], align 16
  %4 = alloca [4 x [4 x double]], align 16
  %5 = alloca [4 x [4 x double]], align 16
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !304, !DIExpression(), !306)
  store i32 50000000, ptr %2, align 4, !dbg !306
    #dbg_declare(ptr %3, !307, !DIExpression(), !310)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %3, ptr align 16 @__const.main.A, i64 128, i1 false), !dbg !310
    #dbg_declare(ptr %4, !311, !DIExpression(), !312)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %4, ptr align 16 @__const.main.B, i64 128, i1 false), !dbg !312
    #dbg_declare(ptr %5, !313, !DIExpression(), !315)
    #dbg_declare(ptr %6, !316, !DIExpression(), !317)
    #dbg_declare(ptr %7, !318, !DIExpression(), !319)
  store i32 0, ptr %6, align 4, !dbg !320
  br label %8, !dbg !322

8:                                                ; preds = %16, %0
  %9 = load i32, ptr %6, align 4, !dbg !323
  %10 = icmp ne i32 %9, 50000000, !dbg !325
  br i1 %10, label %11, label %19, !dbg !326

11:                                               ; preds = %8
  %12 = getelementptr inbounds [4 x [4 x double]], ptr %5, i64 0, i64 0, !dbg !327
  %13 = getelementptr inbounds [4 x double], ptr %12, i64 0, i64 0, !dbg !327
  %14 = getelementptr inbounds [4 x [4 x double]], ptr %3, i64 0, i64 0, !dbg !328
  %15 = getelementptr inbounds [4 x [4 x double]], ptr %4, i64 0, i64 0, !dbg !329
  call void @wrap_mul4(ptr noundef %13, ptr noundef %14, ptr noundef %15), !dbg !330
  br label %16, !dbg !330

16:                                               ; preds = %11
  %17 = load i32, ptr %6, align 4, !dbg !331
  %18 = add i32 %17, 1, !dbg !331
  store i32 %18, ptr %6, align 4, !dbg !331
  br label %8, !dbg !332, !llvm.loop !333

19:                                               ; preds = %8
  store i32 0, ptr %6, align 4, !dbg !335
  br label %20, !dbg !337

20:                                               ; preds = %41, %19
  %21 = load i32, ptr %6, align 4, !dbg !338
  %22 = icmp ne i32 %21, 4, !dbg !340
  br i1 %22, label %23, label %44, !dbg !341

23:                                               ; preds = %20
  store i32 0, ptr %7, align 4, !dbg !342
  br label %24, !dbg !345

24:                                               ; preds = %36, %23
  %25 = load i32, ptr %7, align 4, !dbg !346
  %26 = icmp ne i32 %25, 4, !dbg !348
  br i1 %26, label %27, label %39, !dbg !349

27:                                               ; preds = %24
  %28 = load i32, ptr %6, align 4, !dbg !350
  %29 = zext i32 %28 to i64, !dbg !351
  %30 = getelementptr inbounds nuw [4 x [4 x double]], ptr %5, i64 0, i64 %29, !dbg !351
  %31 = load i32, ptr %7, align 4, !dbg !352
  %32 = zext i32 %31 to i64, !dbg !351
  %33 = getelementptr inbounds nuw [4 x double], ptr %30, i64 0, i64 %32, !dbg !351
  %34 = load double, ptr %33, align 8, !dbg !351
  %35 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %34), !dbg !353
  br label %36, !dbg !353

36:                                               ; preds = %27
  %37 = load i32, ptr %7, align 4, !dbg !354
  %38 = add i32 %37, 1, !dbg !354
  store i32 %38, ptr %7, align 4, !dbg !354
  br label %24, !dbg !355, !llvm.loop !356

39:                                               ; preds = %24
  %40 = call i32 @puts(ptr noundef @.str.1), !dbg !358
  br label %41, !dbg !359

41:                                               ; preds = %39
  %42 = load i32, ptr %6, align 4, !dbg !360
  %43 = add i32 %42, 1, !dbg !360
  store i32 %43, ptr %6, align 4, !dbg !360
  br label %20, !dbg !361, !llvm.loop !362

44:                                               ; preds = %20
  ret i32 0, !dbg !364
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

declare i32 @puts(ptr noundef) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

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
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "wrap_mul4", scope: !2, file: !2, line: 36, type: !22, scopeLine: 37, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !31)
!22 = !DISubroutineType(types: !23)
!23 = !{null, !24, !26, !26}
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!26 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !27, size: 64)
!27 = !DICompositeType(tag: DW_TAG_array_type, baseType: !28, size: 256, elements: !29)
!28 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !25)
!29 = !{!30}
!30 = !DISubrange(count: 4)
!31 = !{}
!32 = !DILocalVariable(name: "Out", arg: 1, scope: !21, file: !2, line: 36, type: !24)
!33 = !DILocation(line: 36, column: 24, scope: !21)
!34 = !DILocalVariable(name: "A", arg: 2, scope: !21, file: !2, line: 36, type: !26)
!35 = !DILocation(line: 36, column: 42, scope: !21)
!36 = !DILocalVariable(name: "B", arg: 3, scope: !21, file: !2, line: 36, type: !26)
!37 = !DILocation(line: 36, column: 64, scope: !21)
!38 = !DILocation(line: 38, column: 8, scope: !21)
!39 = !DILocation(line: 38, column: 13, scope: !21)
!40 = !DILocation(line: 38, column: 16, scope: !21)
!41 = !DILocation(line: 38, column: 3, scope: !21)
!42 = !DILocation(line: 39, column: 1, scope: !21)
!43 = distinct !DISubprogram(name: "mul4", scope: !2, file: !2, line: 5, type: !22, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12, retainedNodes: !31)
!44 = !DILocalVariable(name: "Out", arg: 1, scope: !43, file: !2, line: 5, type: !24)
!45 = !DILocation(line: 5, column: 26, scope: !43)
!46 = !DILocalVariable(name: "A", arg: 2, scope: !43, file: !2, line: 5, type: !26)
!47 = !DILocation(line: 5, column: 44, scope: !43)
!48 = !DILocalVariable(name: "B", arg: 3, scope: !43, file: !2, line: 5, type: !26)
!49 = !DILocation(line: 5, column: 66, scope: !43)
!50 = !DILocalVariable(name: "n", scope: !43, file: !2, line: 6, type: !51)
!51 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!52 = !DILocation(line: 6, column: 12, scope: !43)
!53 = !DILocalVariable(name: "Res", scope: !43, file: !2, line: 10, type: !54)
!54 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 1024, elements: !55)
!55 = !{!56}
!56 = !DISubrange(count: 16)
!57 = !DILocation(line: 10, column: 10, scope: !43)
!58 = !DILocation(line: 12, column: 13, scope: !43)
!59 = !DILocation(line: 12, column: 21, scope: !43)
!60 = !DILocation(line: 12, column: 31, scope: !43)
!61 = !DILocation(line: 12, column: 39, scope: !43)
!62 = !DILocation(line: 12, column: 38, scope: !43)
!63 = !DILocation(line: 12, column: 29, scope: !43)
!64 = !DILocation(line: 12, column: 49, scope: !43)
!65 = !DILocation(line: 12, column: 57, scope: !43)
!66 = !DILocation(line: 12, column: 47, scope: !43)
!67 = !DILocation(line: 12, column: 67, scope: !43)
!68 = !DILocation(line: 12, column: 75, scope: !43)
!69 = !DILocation(line: 12, column: 65, scope: !43)
!70 = !DILocation(line: 12, column: 3, scope: !43)
!71 = !DILocation(line: 12, column: 11, scope: !43)
!72 = !DILocation(line: 13, column: 13, scope: !43)
!73 = !DILocation(line: 13, column: 21, scope: !43)
!74 = !DILocation(line: 13, column: 31, scope: !43)
!75 = !DILocation(line: 13, column: 39, scope: !43)
!76 = !DILocation(line: 13, column: 38, scope: !43)
!77 = !DILocation(line: 13, column: 29, scope: !43)
!78 = !DILocation(line: 13, column: 49, scope: !43)
!79 = !DILocation(line: 13, column: 57, scope: !43)
!80 = !DILocation(line: 13, column: 47, scope: !43)
!81 = !DILocation(line: 13, column: 67, scope: !43)
!82 = !DILocation(line: 13, column: 75, scope: !43)
!83 = !DILocation(line: 13, column: 65, scope: !43)
!84 = !DILocation(line: 13, column: 3, scope: !43)
!85 = !DILocation(line: 13, column: 11, scope: !43)
!86 = !DILocation(line: 14, column: 13, scope: !43)
!87 = !DILocation(line: 14, column: 21, scope: !43)
!88 = !DILocation(line: 14, column: 31, scope: !43)
!89 = !DILocation(line: 14, column: 39, scope: !43)
!90 = !DILocation(line: 14, column: 38, scope: !43)
!91 = !DILocation(line: 14, column: 29, scope: !43)
!92 = !DILocation(line: 14, column: 49, scope: !43)
!93 = !DILocation(line: 14, column: 57, scope: !43)
!94 = !DILocation(line: 14, column: 47, scope: !43)
!95 = !DILocation(line: 14, column: 67, scope: !43)
!96 = !DILocation(line: 14, column: 75, scope: !43)
!97 = !DILocation(line: 14, column: 65, scope: !43)
!98 = !DILocation(line: 14, column: 3, scope: !43)
!99 = !DILocation(line: 14, column: 11, scope: !43)
!100 = !DILocation(line: 15, column: 13, scope: !43)
!101 = !DILocation(line: 15, column: 21, scope: !43)
!102 = !DILocation(line: 15, column: 31, scope: !43)
!103 = !DILocation(line: 15, column: 39, scope: !43)
!104 = !DILocation(line: 15, column: 38, scope: !43)
!105 = !DILocation(line: 15, column: 29, scope: !43)
!106 = !DILocation(line: 15, column: 49, scope: !43)
!107 = !DILocation(line: 15, column: 57, scope: !43)
!108 = !DILocation(line: 15, column: 47, scope: !43)
!109 = !DILocation(line: 15, column: 67, scope: !43)
!110 = !DILocation(line: 15, column: 75, scope: !43)
!111 = !DILocation(line: 15, column: 65, scope: !43)
!112 = !DILocation(line: 15, column: 3, scope: !43)
!113 = !DILocation(line: 15, column: 11, scope: !43)
!114 = !DILocation(line: 16, column: 13, scope: !43)
!115 = !DILocation(line: 16, column: 21, scope: !43)
!116 = !DILocation(line: 16, column: 31, scope: !43)
!117 = !DILocation(line: 16, column: 39, scope: !43)
!118 = !DILocation(line: 16, column: 38, scope: !43)
!119 = !DILocation(line: 16, column: 29, scope: !43)
!120 = !DILocation(line: 16, column: 49, scope: !43)
!121 = !DILocation(line: 16, column: 57, scope: !43)
!122 = !DILocation(line: 16, column: 47, scope: !43)
!123 = !DILocation(line: 16, column: 67, scope: !43)
!124 = !DILocation(line: 16, column: 75, scope: !43)
!125 = !DILocation(line: 16, column: 65, scope: !43)
!126 = !DILocation(line: 16, column: 3, scope: !43)
!127 = !DILocation(line: 16, column: 11, scope: !43)
!128 = !DILocation(line: 17, column: 13, scope: !43)
!129 = !DILocation(line: 17, column: 21, scope: !43)
!130 = !DILocation(line: 17, column: 31, scope: !43)
!131 = !DILocation(line: 17, column: 39, scope: !43)
!132 = !DILocation(line: 17, column: 38, scope: !43)
!133 = !DILocation(line: 17, column: 29, scope: !43)
!134 = !DILocation(line: 17, column: 49, scope: !43)
!135 = !DILocation(line: 17, column: 57, scope: !43)
!136 = !DILocation(line: 17, column: 47, scope: !43)
!137 = !DILocation(line: 17, column: 67, scope: !43)
!138 = !DILocation(line: 17, column: 75, scope: !43)
!139 = !DILocation(line: 17, column: 65, scope: !43)
!140 = !DILocation(line: 17, column: 3, scope: !43)
!141 = !DILocation(line: 17, column: 11, scope: !43)
!142 = !DILocation(line: 18, column: 13, scope: !43)
!143 = !DILocation(line: 18, column: 21, scope: !43)
!144 = !DILocation(line: 18, column: 31, scope: !43)
!145 = !DILocation(line: 18, column: 39, scope: !43)
!146 = !DILocation(line: 18, column: 38, scope: !43)
!147 = !DILocation(line: 18, column: 29, scope: !43)
!148 = !DILocation(line: 18, column: 49, scope: !43)
!149 = !DILocation(line: 18, column: 57, scope: !43)
!150 = !DILocation(line: 18, column: 47, scope: !43)
!151 = !DILocation(line: 18, column: 67, scope: !43)
!152 = !DILocation(line: 18, column: 75, scope: !43)
!153 = !DILocation(line: 18, column: 65, scope: !43)
!154 = !DILocation(line: 18, column: 3, scope: !43)
!155 = !DILocation(line: 18, column: 11, scope: !43)
!156 = !DILocation(line: 19, column: 13, scope: !43)
!157 = !DILocation(line: 19, column: 21, scope: !43)
!158 = !DILocation(line: 19, column: 31, scope: !43)
!159 = !DILocation(line: 19, column: 39, scope: !43)
!160 = !DILocation(line: 19, column: 38, scope: !43)
!161 = !DILocation(line: 19, column: 29, scope: !43)
!162 = !DILocation(line: 19, column: 49, scope: !43)
!163 = !DILocation(line: 19, column: 57, scope: !43)
!164 = !DILocation(line: 19, column: 47, scope: !43)
!165 = !DILocation(line: 19, column: 67, scope: !43)
!166 = !DILocation(line: 19, column: 75, scope: !43)
!167 = !DILocation(line: 19, column: 65, scope: !43)
!168 = !DILocation(line: 19, column: 3, scope: !43)
!169 = !DILocation(line: 19, column: 11, scope: !43)
!170 = !DILocation(line: 20, column: 13, scope: !43)
!171 = !DILocation(line: 20, column: 21, scope: !43)
!172 = !DILocation(line: 20, column: 31, scope: !43)
!173 = !DILocation(line: 20, column: 39, scope: !43)
!174 = !DILocation(line: 20, column: 38, scope: !43)
!175 = !DILocation(line: 20, column: 29, scope: !43)
!176 = !DILocation(line: 20, column: 49, scope: !43)
!177 = !DILocation(line: 20, column: 57, scope: !43)
!178 = !DILocation(line: 20, column: 47, scope: !43)
!179 = !DILocation(line: 20, column: 67, scope: !43)
!180 = !DILocation(line: 20, column: 75, scope: !43)
!181 = !DILocation(line: 20, column: 65, scope: !43)
!182 = !DILocation(line: 20, column: 3, scope: !43)
!183 = !DILocation(line: 20, column: 11, scope: !43)
!184 = !DILocation(line: 21, column: 13, scope: !43)
!185 = !DILocation(line: 21, column: 21, scope: !43)
!186 = !DILocation(line: 21, column: 31, scope: !43)
!187 = !DILocation(line: 21, column: 39, scope: !43)
!188 = !DILocation(line: 21, column: 38, scope: !43)
!189 = !DILocation(line: 21, column: 29, scope: !43)
!190 = !DILocation(line: 21, column: 49, scope: !43)
!191 = !DILocation(line: 21, column: 57, scope: !43)
!192 = !DILocation(line: 21, column: 47, scope: !43)
!193 = !DILocation(line: 21, column: 67, scope: !43)
!194 = !DILocation(line: 21, column: 75, scope: !43)
!195 = !DILocation(line: 21, column: 65, scope: !43)
!196 = !DILocation(line: 21, column: 3, scope: !43)
!197 = !DILocation(line: 21, column: 11, scope: !43)
!198 = !DILocation(line: 22, column: 13, scope: !43)
!199 = !DILocation(line: 22, column: 21, scope: !43)
!200 = !DILocation(line: 22, column: 31, scope: !43)
!201 = !DILocation(line: 22, column: 39, scope: !43)
!202 = !DILocation(line: 22, column: 38, scope: !43)
!203 = !DILocation(line: 22, column: 29, scope: !43)
!204 = !DILocation(line: 22, column: 49, scope: !43)
!205 = !DILocation(line: 22, column: 57, scope: !43)
!206 = !DILocation(line: 22, column: 47, scope: !43)
!207 = !DILocation(line: 22, column: 67, scope: !43)
!208 = !DILocation(line: 22, column: 75, scope: !43)
!209 = !DILocation(line: 22, column: 65, scope: !43)
!210 = !DILocation(line: 22, column: 3, scope: !43)
!211 = !DILocation(line: 22, column: 11, scope: !43)
!212 = !DILocation(line: 23, column: 13, scope: !43)
!213 = !DILocation(line: 23, column: 21, scope: !43)
!214 = !DILocation(line: 23, column: 31, scope: !43)
!215 = !DILocation(line: 23, column: 39, scope: !43)
!216 = !DILocation(line: 23, column: 38, scope: !43)
!217 = !DILocation(line: 23, column: 29, scope: !43)
!218 = !DILocation(line: 23, column: 49, scope: !43)
!219 = !DILocation(line: 23, column: 57, scope: !43)
!220 = !DILocation(line: 23, column: 47, scope: !43)
!221 = !DILocation(line: 23, column: 67, scope: !43)
!222 = !DILocation(line: 23, column: 75, scope: !43)
!223 = !DILocation(line: 23, column: 65, scope: !43)
!224 = !DILocation(line: 23, column: 3, scope: !43)
!225 = !DILocation(line: 23, column: 11, scope: !43)
!226 = !DILocation(line: 24, column: 13, scope: !43)
!227 = !DILocation(line: 24, column: 21, scope: !43)
!228 = !DILocation(line: 24, column: 31, scope: !43)
!229 = !DILocation(line: 24, column: 39, scope: !43)
!230 = !DILocation(line: 24, column: 38, scope: !43)
!231 = !DILocation(line: 24, column: 29, scope: !43)
!232 = !DILocation(line: 24, column: 49, scope: !43)
!233 = !DILocation(line: 24, column: 57, scope: !43)
!234 = !DILocation(line: 24, column: 47, scope: !43)
!235 = !DILocation(line: 24, column: 67, scope: !43)
!236 = !DILocation(line: 24, column: 75, scope: !43)
!237 = !DILocation(line: 24, column: 65, scope: !43)
!238 = !DILocation(line: 24, column: 3, scope: !43)
!239 = !DILocation(line: 24, column: 11, scope: !43)
!240 = !DILocation(line: 25, column: 13, scope: !43)
!241 = !DILocation(line: 25, column: 21, scope: !43)
!242 = !DILocation(line: 25, column: 31, scope: !43)
!243 = !DILocation(line: 25, column: 39, scope: !43)
!244 = !DILocation(line: 25, column: 38, scope: !43)
!245 = !DILocation(line: 25, column: 29, scope: !43)
!246 = !DILocation(line: 25, column: 49, scope: !43)
!247 = !DILocation(line: 25, column: 57, scope: !43)
!248 = !DILocation(line: 25, column: 47, scope: !43)
!249 = !DILocation(line: 25, column: 67, scope: !43)
!250 = !DILocation(line: 25, column: 75, scope: !43)
!251 = !DILocation(line: 25, column: 65, scope: !43)
!252 = !DILocation(line: 25, column: 3, scope: !43)
!253 = !DILocation(line: 25, column: 11, scope: !43)
!254 = !DILocation(line: 26, column: 13, scope: !43)
!255 = !DILocation(line: 26, column: 21, scope: !43)
!256 = !DILocation(line: 26, column: 31, scope: !43)
!257 = !DILocation(line: 26, column: 39, scope: !43)
!258 = !DILocation(line: 26, column: 38, scope: !43)
!259 = !DILocation(line: 26, column: 29, scope: !43)
!260 = !DILocation(line: 26, column: 49, scope: !43)
!261 = !DILocation(line: 26, column: 57, scope: !43)
!262 = !DILocation(line: 26, column: 47, scope: !43)
!263 = !DILocation(line: 26, column: 67, scope: !43)
!264 = !DILocation(line: 26, column: 75, scope: !43)
!265 = !DILocation(line: 26, column: 65, scope: !43)
!266 = !DILocation(line: 26, column: 3, scope: !43)
!267 = !DILocation(line: 26, column: 11, scope: !43)
!268 = !DILocation(line: 27, column: 13, scope: !43)
!269 = !DILocation(line: 27, column: 21, scope: !43)
!270 = !DILocation(line: 27, column: 31, scope: !43)
!271 = !DILocation(line: 27, column: 39, scope: !43)
!272 = !DILocation(line: 27, column: 38, scope: !43)
!273 = !DILocation(line: 27, column: 29, scope: !43)
!274 = !DILocation(line: 27, column: 49, scope: !43)
!275 = !DILocation(line: 27, column: 57, scope: !43)
!276 = !DILocation(line: 27, column: 47, scope: !43)
!277 = !DILocation(line: 27, column: 67, scope: !43)
!278 = !DILocation(line: 27, column: 75, scope: !43)
!279 = !DILocation(line: 27, column: 65, scope: !43)
!280 = !DILocation(line: 27, column: 3, scope: !43)
!281 = !DILocation(line: 27, column: 11, scope: !43)
!282 = !DILocation(line: 29, column: 10, scope: !283)
!283 = distinct !DILexicalBlock(scope: !43, file: !2, line: 29, column: 3)
!284 = !DILocation(line: 29, column: 8, scope: !283)
!285 = !DILocation(line: 29, column: 15, scope: !286)
!286 = distinct !DILexicalBlock(scope: !283, file: !2, line: 29, column: 3)
!287 = !DILocation(line: 29, column: 17, scope: !286)
!288 = !DILocation(line: 29, column: 3, scope: !283)
!289 = !DILocation(line: 30, column: 18, scope: !286)
!290 = !DILocation(line: 30, column: 14, scope: !286)
!291 = !DILocation(line: 30, column: 5, scope: !286)
!292 = !DILocation(line: 30, column: 9, scope: !286)
!293 = !DILocation(line: 30, column: 12, scope: !286)
!294 = !DILocation(line: 29, column: 23, scope: !286)
!295 = !DILocation(line: 29, column: 3, scope: !286)
!296 = distinct !{!296, !288, !297, !298}
!297 = !DILocation(line: 30, column: 19, scope: !283)
!298 = !{!"llvm.loop.mustprogress"}
!299 = !DILocation(line: 31, column: 1, scope: !43)
!300 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 41, type: !301, scopeLine: 41, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !31)
!301 = !DISubroutineType(types: !302)
!302 = !{!303}
!303 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!304 = !DILocalVariable(name: "Iterations", scope: !300, file: !2, line: 45, type: !305)
!305 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !51)
!306 = !DILocation(line: 45, column: 18, scope: !300)
!307 = !DILocalVariable(name: "A", scope: !300, file: !2, line: 47, type: !308)
!308 = !DICompositeType(tag: DW_TAG_array_type, baseType: !28, size: 1024, elements: !309)
!309 = !{!30, !30}
!310 = !DILocation(line: 47, column: 16, scope: !300)
!311 = !DILocalVariable(name: "B", scope: !300, file: !2, line: 53, type: !308)
!312 = !DILocation(line: 53, column: 16, scope: !300)
!313 = !DILocalVariable(name: "C", scope: !300, file: !2, line: 59, type: !314)
!314 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 1024, elements: !309)
!315 = !DILocation(line: 59, column: 10, scope: !300)
!316 = !DILocalVariable(name: "n", scope: !300, file: !2, line: 60, type: !51)
!317 = !DILocation(line: 60, column: 12, scope: !300)
!318 = !DILocalVariable(name: "m", scope: !300, file: !2, line: 60, type: !51)
!319 = !DILocation(line: 60, column: 15, scope: !300)
!320 = !DILocation(line: 62, column: 10, scope: !321)
!321 = distinct !DILexicalBlock(scope: !300, file: !2, line: 62, column: 3)
!322 = !DILocation(line: 62, column: 8, scope: !321)
!323 = !DILocation(line: 62, column: 15, scope: !324)
!324 = distinct !DILexicalBlock(scope: !321, file: !2, line: 62, column: 3)
!325 = !DILocation(line: 62, column: 17, scope: !324)
!326 = !DILocation(line: 62, column: 3, scope: !321)
!327 = !DILocation(line: 63, column: 16, scope: !324)
!328 = !DILocation(line: 63, column: 25, scope: !324)
!329 = !DILocation(line: 63, column: 28, scope: !324)
!330 = !DILocation(line: 63, column: 5, scope: !324)
!331 = !DILocation(line: 62, column: 32, scope: !324)
!332 = !DILocation(line: 62, column: 3, scope: !324)
!333 = distinct !{!333, !326, !334, !298}
!334 = !DILocation(line: 63, column: 29, scope: !321)
!335 = !DILocation(line: 65, column: 10, scope: !336)
!336 = distinct !DILexicalBlock(scope: !300, file: !2, line: 65, column: 3)
!337 = !DILocation(line: 65, column: 8, scope: !336)
!338 = !DILocation(line: 65, column: 15, scope: !339)
!339 = distinct !DILexicalBlock(scope: !336, file: !2, line: 65, column: 3)
!340 = !DILocation(line: 65, column: 17, scope: !339)
!341 = !DILocation(line: 65, column: 3, scope: !336)
!342 = !DILocation(line: 66, column: 12, scope: !343)
!343 = distinct !DILexicalBlock(scope: !344, file: !2, line: 66, column: 5)
!344 = distinct !DILexicalBlock(scope: !339, file: !2, line: 65, column: 28)
!345 = !DILocation(line: 66, column: 10, scope: !343)
!346 = !DILocation(line: 66, column: 17, scope: !347)
!347 = distinct !DILexicalBlock(scope: !343, file: !2, line: 66, column: 5)
!348 = !DILocation(line: 66, column: 19, scope: !347)
!349 = !DILocation(line: 66, column: 5, scope: !343)
!350 = !DILocation(line: 67, column: 25, scope: !347)
!351 = !DILocation(line: 67, column: 23, scope: !347)
!352 = !DILocation(line: 67, column: 28, scope: !347)
!353 = !DILocation(line: 67, column: 7, scope: !347)
!354 = !DILocation(line: 66, column: 25, scope: !347)
!355 = !DILocation(line: 66, column: 5, scope: !347)
!356 = distinct !{!356, !349, !357, !298}
!357 = !DILocation(line: 67, column: 30, scope: !343)
!358 = !DILocation(line: 68, column: 5, scope: !344)
!359 = !DILocation(line: 69, column: 3, scope: !344)
!360 = !DILocation(line: 65, column: 23, scope: !339)
!361 = !DILocation(line: 65, column: 3, scope: !339)
!362 = distinct !{!362, !341, !363, !298}
!363 = !DILocation(line: 69, column: 3, scope: !336)
!364 = !DILocation(line: 71, column: 3, scope: !300)
