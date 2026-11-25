; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/CoyoteBench/almabench.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/CoyoteBench/almabench.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/CoyoteBench/almabench.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@a = internal constant [8 x [3 x double]] [[3 x double] [double f0x3FD8C637FD3B6253, double 0.000000e+00, double 0.000000e+00], [3 x double] [double f0x3FE725849423E3E0, double 0.000000e+00, double 0.000000e+00], [3 x double] [double f0x3FF000011136AEF5, double 0.000000e+00, double 0.000000e+00], [3 x double] [double f0x3FF860FD96F0D223, double 3.000000e-10, double 0.000000e+00], [3 x double] [double f0x4014CF7737365089, double 1.913200e-06, double -3.900000e-09], [3 x double] [double f0x40231C1D0EBB7C0F, double -2.138960e-05, double 4.440000e-08], [3 x double] [double f0x403337EC14C35EFA, double -3.716000e-07, double f0x3E7A47A3038502A4], [3 x double] [double f0x403E1C425059FB17, double -1.663500e-06, double 6.860000e-08]], align 16, !dbg !0
@dlm = internal constant [8 x [3 x double]] [[3 x double] [double f0x406F88076B035926, double f0x41F40BBCADEE3CB4, double -1.927890e+00], [3 x double] [double f0x4066BF5A874FEAFA, double f0x41DF6432F5157881, double 5.938100e-01], [3 x double] [double f0x40591DDA6DBF7622, double f0x41D34FC2F3B56502, double -2.044110e+00], [3 x double] [double f0x407636ED90F7B482, double f0x41C4890A4B784DFD, double 9.426400e-01], [3 x double] [double f0x40412CFE90EA1D96, double f0x419A0C7E6F1EA0BA, double f0xC03E9A915379FA98], [3 x double] [double f0x404909E9B1DFE17D, double f0x4184FA9E14756430, double f0x4052E76ED677707A], [3 x double] [double f0x4073A0E14D09C902, double f0x416D6BA57E0EFDCA, double -1.750830e+00], [3 x double] [double f0x4073059422411D82, double f0x415E0127CD46B26C, double 2.110300e-01]], align 16, !dbg !44
@e = internal constant [8 x [3 x double]] [[3 x double] [double f0x3FCA52242A37D430, double f0x3F2ABF4B9459E7F4, double -2.834900e-06], [3 x double] [double f0x3F7BBCDE77820827, double f0xBF3F4DAC25FB4BC2, double 9.812700e-06], [3 x double] [double f0x3F911C1175CC9F7B, double f0xBF3B8C8FA536F731, double -1.267340e-05], [3 x double] [double f0x3FB7E91AD74BF5B0, double f0x3F4DA66143B5E407, double -8.064100e-06], [3 x double] [double f0x3FA8D4B857E48742, double f0x3F5ABE2B9A18B7B5, double -4.713660e-05], [3 x double] [double f0x3FAC70CE5FA41E66, double f0xBF6C6594A86FD58E, double -6.436390e-05], [3 x double] [double f0x3FA7BF479022D287, double f0xBF31E2FE6AE927D8, double 7.891300e-06], [3 x double] [double f0x3F835D88E0FE76D8, double 6.032630e-05, double 0.000000e+00]], align 16, !dbg !50
@pi = internal constant [8 x [3 x double]] [[3 x double] [double f0x40535D310DE9F882, double f0x40B6571DAB9F559B, double -4.830160e+00], [3 x double] [double f0x40607209DADFB507, double f0x4065EF9096BB98C8, double f0xC07F27B59DDC1E79], [3 x double] [double f0x4059BBFD82CD2461, double f0x40C6AE2D2BD3C361, double f0x404AA34C6E6D9BE5], [3 x double] [double f0x407500F6B7DFD5BE, double f0x40CF363AC3222920, double -6.232800e+01], [3 x double] [double f0x402CA993F265B897, double f0x40BE4EC06AD2DCB1, double f0x40703F599ED7C6FC], [3 x double] [double f0x405743A9C7642D26, double f0x40D3EADFA415F45E, double f0x4067C84DFCE3150E], [3 x double] [double f0x4065A02B58283528, double f0x40A91F1FF04577D9, double f0xC0410BE37DE939EB], [3 x double] [double f0x40480F65305B6785, double f0x40906AE060FE4799, double f0x403B65ACEEE0F3CB]], align 16, !dbg !52
@dinc = internal constant [8 x [3 x double]] [[3 x double] [double f0x401C051B1D92B7FE, double f0xC06AC83387160957, double 2.897700e-01], [3 x double] [double f0x400B28447E34386C, double f0xC03ED828A1DFB939, double f0xC0275B52007DD441], [3 x double] [double 0.000000e+00, double f0x407D5F90F51AC9B0, double -3.350530e+00], [3 x double] [double f0x3FFD987ACB2252BB, double f0xC072551355475A32, double -8.118300e+00], [3 x double] [double f0x3FF4DA2E7A10E830, double f0xC051E3C504816F00, double f0x4027E7EBAF102364], [3 x double] [double f0x4003E939471E778F, double f0x4056F686594AF4F1, double f0xC031A989374BC6A8], [3 x double] [double f0x3FE8BE07677D67B5, double f0xC04E5D15DF6555C5, double 1.257590e+00], [3 x double] [double f0x3FFC51B9CE9853F4, double f0x40203F251C193B3A, double 8.135000e-02]], align 16, !dbg !54
@omega = internal constant [8 x [3 x double]] [[3 x double] [double f0x40482A5AB400A313, double f0xC0B1A3379F01B867, double f0xC03FCC8605681ECD], [3 x double] [double f0x40532B83CFF8FC2B, double f0xC0C38C3DA31A4BDC, double f0xC049A9BEF49CF56F], [3 x double] [double f0x4065DBF10E4FF9E8, double f0xC0C0F3A29A804966, double f0x402EAF0ED3D859C9], [3 x double] [double f0x4048C76F992A88EB, double f0xC0C4BE7350092CCF, double f0xC06CD25F84CAD57C], [3 x double] [double f0x40591DB8D838BBB3, double f0x40B8DA091DBCA969, double f0x4074685935FC3B4F], [3 x double] [double f0x405C6A9797E1B38F, double f0xC0C20C1986983516, double f0xC0508F320D9945B7], [3 x double] [double f0x405280619982C872, double f0x40A4DA4CF80DC337, double f0x40623E1187E7C06E], [3 x double] [double f0x40607916FEBF632D, double f0xC06BBE2EDBB59DDC, double -7.872800e-01]], align 16, !dbg !56
@kp = internal constant [8 x [9 x double]] [[9 x double] [double 6.961300e+04, double 7.564500e+04, double 8.830600e+04, double 5.989900e+04, double 1.574600e+04, double 7.108700e+04, double 1.421730e+05, double 3.086000e+03, double 0.000000e+00], [9 x double] [double 2.186300e+04, double 3.279400e+04, double 2.693400e+04, double 1.093100e+04, double 2.625000e+04, double 4.372500e+04, double 5.386700e+04, double 2.893900e+04, double 0.000000e+00], [9 x double] [double 1.600200e+04, double 2.186300e+04, double 3.200400e+04, double 1.093100e+04, double 1.452900e+04, double 1.636800e+04, double 1.531800e+04, double 3.279400e+04, double 0.000000e+00], [9 x double] [double 6.345000e+03, double 7.818000e+03, double 1.563600e+04, double 7.077000e+03, double 8.184000e+03, double 1.416300e+04, double 1.107000e+03, double 4.872000e+03, double 0.000000e+00], [9 x double] [double 1.760000e+03, double 1.454000e+03, double 1.167000e+03, double 8.800000e+02, double 2.870000e+02, double 2.640000e+03, double 1.900000e+01, double 2.047000e+03, double 1.454000e+03], [9 x double] [double 5.740000e+02, double 0.000000e+00, double 8.800000e+02, double 2.870000e+02, double 1.900000e+01, double 1.760000e+03, double 1.167000e+03, double 3.060000e+02, double 5.740000e+02], [9 x double] [double 2.040000e+02, double 0.000000e+00, double 1.770000e+02, double 1.265000e+03, double 4.000000e+00, double 3.850000e+02, double 2.000000e+02, double 2.080000e+02, double 2.040000e+02], [9 x double] [double 0.000000e+00, double 1.020000e+02, double 1.060000e+02, double 4.000000e+00, double 9.800000e+01, double 1.367000e+03, double 4.870000e+02, double 2.040000e+02, double 0.000000e+00]], align 16, !dbg !58
@kq = internal constant [8 x [10 x double]] [[10 x double] [double 3.086000e+03, double 1.574600e+04, double 6.961300e+04, double 5.989900e+04, double 7.564500e+04, double 8.830600e+04, double 1.266100e+04, double 2.658000e+03, double 0.000000e+00, double 0.000000e+00], [10 x double] [double 2.186300e+04, double 3.279400e+04, double 1.093100e+04, double 7.300000e+01, double 4.387000e+03, double 2.693400e+04, double 1.473000e+03, double 2.157000e+03, double 0.000000e+00, double 0.000000e+00], [10 x double] [double 1.000000e+01, double 1.600200e+04, double 2.186300e+04, double 1.093100e+04, double 1.473000e+03, double 3.200400e+04, double 4.387000e+03, double 7.300000e+01, double 0.000000e+00, double 0.000000e+00], [10 x double] [double 1.000000e+01, double 6.345000e+03, double 7.818000e+03, double 1.107000e+03, double 1.563600e+04, double 7.077000e+03, double 8.184000e+03, double 5.320000e+02, double 1.000000e+01, double 0.000000e+00], [10 x double] [double 1.900000e+01, double 1.760000e+03, double 1.454000e+03, double 2.870000e+02, double 1.167000e+03, double 8.800000e+02, double 5.740000e+02, double 2.640000e+03, double 1.900000e+01, double 1.454000e+03], [10 x double] [double 1.900000e+01, double 5.740000e+02, double 2.870000e+02, double 3.060000e+02, double 1.760000e+03, double 1.200000e+01, double 3.100000e+01, double 3.800000e+01, double 1.900000e+01, double 5.740000e+02], [10 x double] [double 4.000000e+00, double 2.040000e+02, double 1.770000e+02, double 8.000000e+00, double 3.100000e+01, double 2.000000e+02, double 1.265000e+03, double 1.020000e+02, double 4.000000e+00, double 2.040000e+02], [10 x double] [double 4.000000e+00, double 1.020000e+02, double 1.060000e+02, double 8.000000e+00, double 9.800000e+01, double 1.367000e+03, double 4.870000e+02, double 2.040000e+02, double 4.000000e+00, double 1.020000e+02]], align 16, !dbg !63
@ca = internal constant [8 x [9 x double]] [[9 x double] [double 4.000000e+00, double -1.300000e+01, double 1.100000e+01, double -9.000000e+00, double -9.000000e+00, double -3.000000e+00, double -1.000000e+00, double 4.000000e+00, double 0.000000e+00], [9 x double] [double -1.560000e+02, double 5.900000e+01, double -4.200000e+01, double 6.000000e+00, double 1.900000e+01, double -2.000000e+01, double -1.000000e+01, double -1.200000e+01, double 0.000000e+00], [9 x double] [double 6.400000e+01, double -1.520000e+02, double 6.200000e+01, double -8.000000e+00, double 3.200000e+01, double -4.100000e+01, double 1.900000e+01, double -1.100000e+01, double 0.000000e+00], [9 x double] [double 1.240000e+02, double 6.210000e+02, double -1.450000e+02, double 2.080000e+02, double 5.400000e+01, double -5.700000e+01, double 3.000000e+01, double 1.500000e+01, double 0.000000e+00], [9 x double] [double -2.343700e+04, double -2.634000e+03, double 6.601000e+03, double 6.259000e+03, double -1.507000e+03, double -1.821000e+03, double 2.620000e+03, double -2.115000e+03, double -1.489000e+03], [9 x double] [double 6.291100e+04, double -1.199190e+05, double 7.933600e+04, double 1.781400e+04, double -2.424100e+04, double 1.206800e+04, double 8.306000e+03, double -4.893000e+03, double 8.902000e+03], [9 x double] [double 3.890610e+05, double -2.621250e+05, double -4.408800e+04, double 8.387000e+03, double -2.297600e+04, double -2.093000e+03, double -6.150000e+02, double -9.720000e+03, double 6.633000e+03], [9 x double] [double -4.122350e+05, double -1.570460e+05, double -3.143000e+04, double 3.781700e+04, double -9.740000e+03, double -1.300000e+01, double -7.449000e+03, double 9.644000e+03, double 0.000000e+00]], align 16, !dbg !67
@sa = internal constant [8 x [9 x double]] [[9 x double] [double -2.900000e+01, double -1.000000e+00, double 9.000000e+00, double 6.000000e+00, double -6.000000e+00, double 5.000000e+00, double 4.000000e+00, double 0.000000e+00, double 0.000000e+00], [9 x double] [double -4.800000e+01, double -1.250000e+02, double -2.600000e+01, double -3.700000e+01, double 1.800000e+01, double -1.300000e+01, double -2.000000e+01, double -2.000000e+00, double 0.000000e+00], [9 x double] [double -1.500000e+02, double -4.600000e+01, double 6.800000e+01, double 5.400000e+01, double 1.400000e+01, double 2.400000e+01, double -2.800000e+01, double 2.200000e+01, double 0.000000e+00], [9 x double] [double -6.210000e+02, double 5.320000e+02, double -6.940000e+02, double -2.000000e+01, double 1.920000e+02, double -9.400000e+01, double 7.100000e+01, double -7.300000e+01, double 0.000000e+00], [9 x double] [double -1.461400e+04, double -1.982800e+04, double -5.869000e+03, double 1.881000e+03, double -4.372000e+03, double -2.255000e+03, double 7.820000e+02, double 9.300000e+02, double 9.130000e+02], [9 x double] [double 1.397370e+05, double 0.000000e+00, double 2.466700e+04, double 5.112300e+04, double -5.102000e+03, double 7.429000e+03, double -4.095000e+03, double -1.976000e+03, double -9.566000e+03], [9 x double] [double -1.380810e+05, double 0.000000e+00, double 3.720500e+04, double -4.903900e+04, double -4.190100e+04, double -3.387200e+04, double -2.703700e+04, double -1.247400e+04, double 1.879700e+04], [9 x double] [double 0.000000e+00, double 2.849200e+04, double 1.332360e+05, double 6.965400e+04, double 5.232200e+04, double -4.957700e+04, double -2.643000e+04, double -3.593000e+03, double 0.000000e+00]], align 16, !dbg !69
@cl = internal constant [8 x [10 x double]] [[10 x double] [double 2.100000e+01, double -9.500000e+01, double -1.570000e+02, double 4.100000e+01, double -5.000000e+00, double 4.200000e+01, double 2.300000e+01, double 3.000000e+01, double 0.000000e+00, double 0.000000e+00], [10 x double] [double -1.600000e+02, double -3.130000e+02, double -2.350000e+02, double 6.000000e+01, double -7.400000e+01, double -7.600000e+01, double -2.700000e+01, double 3.400000e+01, double 0.000000e+00, double 0.000000e+00], [10 x double] [double -3.250000e+02, double -3.220000e+02, double -7.900000e+01, double 2.320000e+02, double -5.200000e+01, double 9.700000e+01, double 5.500000e+01, double -4.100000e+01, double 0.000000e+00, double 0.000000e+00], [10 x double] [double 2.268000e+03, double -9.790000e+02, double 8.020000e+02, double 6.020000e+02, double -6.680000e+02, double -3.300000e+01, double 3.450000e+02, double 2.010000e+02, double -5.500000e+01, double 0.000000e+00], [10 x double] [double 7.610000e+03, double -4.997000e+03, double -7.689000e+03, double -5.841000e+03, double -2.617000e+03, double 1.115000e+03, double -7.480000e+02, double -6.070000e+02, double 6.074000e+03, double 3.540000e+02], [10 x double] [double -1.854900e+04, double 3.012500e+04, double 2.001200e+04, double -7.300000e+02, double 8.240000e+02, double 2.300000e+01, double 1.289000e+03, double -3.520000e+02, double -1.476700e+04, double -2.062000e+03], [10 x double] [double -1.352450e+05, double -1.459400e+04, double 4.197000e+03, double -4.030000e+03, double -5.630000e+03, double -2.898000e+03, double 2.540000e+03, double -3.060000e+02, double 2.939000e+03, double 1.986000e+03], [10 x double] [double 8.994800e+04, double 2.103000e+03, double 8.963000e+03, double 2.695000e+03, double 3.682000e+03, double 1.648000e+03, double 8.660000e+02, double -1.540000e+02, double -1.963000e+03, double -2.830000e+02]], align 16, !dbg !71
@sl = internal constant [8 x [10 x double]] [[10 x double] [double -3.420000e+02, double 1.360000e+02, double -2.300000e+01, double 6.200000e+01, double 6.600000e+01, double -5.200000e+01, double -3.300000e+01, double 1.700000e+01, double 0.000000e+00, double 0.000000e+00], [10 x double] [double 5.240000e+02, double -1.490000e+02, double -3.500000e+01, double 1.170000e+02, double 1.510000e+02, double 1.220000e+02, double -7.100000e+01, double -6.200000e+01, double 0.000000e+00, double 0.000000e+00], [10 x double] [double -1.050000e+02, double -1.370000e+02, double 2.580000e+02, double 3.500000e+01, double -1.160000e+02, double -8.800000e+01, double -1.120000e+02, double -8.000000e+01, double 0.000000e+00, double 0.000000e+00], [10 x double] [double 8.540000e+02, double -2.050000e+02, double -9.360000e+02, double -2.400000e+02, double 1.400000e+02, double -3.410000e+02, double -9.700000e+01, double -2.320000e+02, double 5.360000e+02, double 0.000000e+00], [10 x double] [double -5.698000e+04, double 8.016000e+03, double 1.012000e+03, double 1.448000e+03, double -3.024000e+03, double -3.710000e+03, double 3.180000e+02, double 5.030000e+02, double 3.767000e+03, double 5.770000e+02], [10 x double] [double 1.386060e+05, double -1.347800e+04, double -4.964000e+03, double 1.441000e+03, double -1.319000e+03, double -1.482000e+03, double 4.270000e+02, double 1.236000e+03, double -9.167000e+03, double -1.918000e+03], [10 x double] [double 7.123400e+04, double -4.111600e+04, double 5.334000e+03, double -4.935000e+03, double -1.848000e+03, double 6.600000e+01, double 4.340000e+02, double -1.748000e+03, double 3.780000e+03, double -7.010000e+02], [10 x double] [double -4.764500e+04, double 1.164700e+04, double 2.166000e+03, double 3.194000e+03, double 6.790000e+02, double 0.000000e+00, double -2.440000e+02, double -4.190000e+02, double -2.531000e+03, double 4.800000e+01]], align 16, !dbg !73
@amas = internal constant [8 x double] [double 6.023600e+06, double f0x4118EF2E00000000, double f0x4114131200000000, double 3.098710e+06, double f0x40905D6B851EB852, double 3.498500e+03, double 2.286900e+04, double 1.931400e+04], align 16, !dbg !75
@.str = private unnamed_addr constant [4 x i8] c"-ga\00", align 1, !dbg !27
@.str.1 = private unnamed_addr constant [10 x i8] c"%f %f %f\0A\00", align 1, !dbg !39
@stdout = external global ptr, align 8

; Function Attrs: noinline nounwind uwtable
define dso_local double @anpm(double noundef %0) #0 !dbg !86 {
  %2 = alloca double, align 8
  %3 = alloca double, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !90, !DIExpression(), !91)
    #dbg_declare(ptr %3, !92, !DIExpression(), !93)
  %4 = load double, ptr %2, align 8, !dbg !94
  %5 = call double @fmod(double noundef %4, double noundef f0x401921FB54442D18) #5, !dbg !95
  store double %5, ptr %3, align 8, !dbg !93
  %6 = load double, ptr %3, align 8, !dbg !96
  %7 = call double @llvm.fabs.f64(double %6), !dbg !98
  %8 = fcmp oge double %7, f0x400921FB54442D18, !dbg !99
  br i1 %8, label %9, label %16, !dbg !99

9:                                                ; preds = %1
  %10 = load double, ptr %3, align 8, !dbg !100
  %11 = load double, ptr %2, align 8, !dbg !101
  %12 = fcmp olt double %11, 0.000000e+00, !dbg !102
  %13 = zext i1 %12 to i64, !dbg !103
  %14 = select i1 %12, double f0xC01921FB54442D18, double f0x401921FB54442D18, !dbg !103
  %15 = fsub double %10, %14, !dbg !104
  store double %15, ptr %3, align 8, !dbg !105
  br label %16, !dbg !106

16:                                               ; preds = %9, %1
  %17 = load double, ptr %3, align 8, !dbg !107
  ret double %17, !dbg !108
}

; Function Attrs: nounwind
declare double @fmod(double noundef, double noundef) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #2

; Function Attrs: noinline nounwind uwtable
define dso_local void @planetpv(ptr noundef %0, i32 noundef %1, ptr noundef %2) #0 !dbg !109 {
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca double, align 8
  %11 = alloca double, align 8
  %12 = alloca double, align 8
  %13 = alloca double, align 8
  %14 = alloca double, align 8
  %15 = alloca double, align 8
  %16 = alloca double, align 8
  %17 = alloca double, align 8
  %18 = alloca double, align 8
  %19 = alloca double, align 8
  %20 = alloca double, align 8
  %21 = alloca double, align 8
  %22 = alloca double, align 8
  %23 = alloca double, align 8
  %24 = alloca double, align 8
  %25 = alloca double, align 8
  %26 = alloca double, align 8
  %27 = alloca double, align 8
  %28 = alloca double, align 8
  %29 = alloca double, align 8
  %30 = alloca double, align 8
  %31 = alloca double, align 8
  %32 = alloca double, align 8
  %33 = alloca double, align 8
  %34 = alloca double, align 8
  %35 = alloca double, align 8
  %36 = alloca double, align 8
  %37 = alloca double, align 8
  %38 = alloca double, align 8
  %39 = alloca double, align 8
  %40 = alloca double, align 8
  %41 = alloca double, align 8
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !116, !DIExpression(), !117)
  store i32 %1, ptr %5, align 4
    #dbg_declare(ptr %5, !118, !DIExpression(), !119)
  store ptr %2, ptr %6, align 8
    #dbg_declare(ptr %6, !120, !DIExpression(), !121)
    #dbg_declare(ptr %7, !122, !DIExpression(), !123)
    #dbg_declare(ptr %8, !124, !DIExpression(), !125)
    #dbg_declare(ptr %9, !126, !DIExpression(), !127)
    #dbg_declare(ptr %10, !128, !DIExpression(), !129)
    #dbg_declare(ptr %11, !130, !DIExpression(), !131)
    #dbg_declare(ptr %12, !132, !DIExpression(), !133)
    #dbg_declare(ptr %13, !134, !DIExpression(), !135)
    #dbg_declare(ptr %14, !136, !DIExpression(), !137)
    #dbg_declare(ptr %15, !138, !DIExpression(), !139)
    #dbg_declare(ptr %16, !140, !DIExpression(), !141)
    #dbg_declare(ptr %17, !142, !DIExpression(), !143)
    #dbg_declare(ptr %18, !144, !DIExpression(), !145)
    #dbg_declare(ptr %19, !146, !DIExpression(), !147)
    #dbg_declare(ptr %20, !148, !DIExpression(), !149)
    #dbg_declare(ptr %21, !150, !DIExpression(), !151)
    #dbg_declare(ptr %22, !152, !DIExpression(), !153)
    #dbg_declare(ptr %23, !154, !DIExpression(), !155)
    #dbg_declare(ptr %24, !156, !DIExpression(), !157)
    #dbg_declare(ptr %25, !158, !DIExpression(), !159)
    #dbg_declare(ptr %26, !160, !DIExpression(), !161)
    #dbg_declare(ptr %27, !162, !DIExpression(), !163)
    #dbg_declare(ptr %28, !164, !DIExpression(), !165)
    #dbg_declare(ptr %29, !166, !DIExpression(), !167)
    #dbg_declare(ptr %30, !168, !DIExpression(), !169)
    #dbg_declare(ptr %31, !170, !DIExpression(), !171)
    #dbg_declare(ptr %32, !172, !DIExpression(), !173)
    #dbg_declare(ptr %33, !174, !DIExpression(), !175)
    #dbg_declare(ptr %34, !176, !DIExpression(), !177)
    #dbg_declare(ptr %35, !178, !DIExpression(), !179)
    #dbg_declare(ptr %36, !180, !DIExpression(), !181)
    #dbg_declare(ptr %37, !182, !DIExpression(), !183)
    #dbg_declare(ptr %38, !184, !DIExpression(), !185)
    #dbg_declare(ptr %39, !186, !DIExpression(), !187)
    #dbg_declare(ptr %40, !188, !DIExpression(), !189)
    #dbg_declare(ptr %41, !190, !DIExpression(), !191)
  %42 = load ptr, ptr %4, align 8, !dbg !192
  %43 = getelementptr inbounds double, ptr %42, i64 0, !dbg !192
  %44 = load double, ptr %43, align 8, !dbg !192
  %45 = fsub double %44, f0x4142B42C80000000, !dbg !193
  %46 = load ptr, ptr %4, align 8, !dbg !194
  %47 = getelementptr inbounds double, ptr %46, i64 1, !dbg !194
  %48 = load double, ptr %47, align 8, !dbg !194
  %49 = fadd double %45, %48, !dbg !195
  %50 = fdiv double %49, 3.652500e+05, !dbg !196
  store double %50, ptr %10, align 8, !dbg !197
  %51 = load i32, ptr %5, align 4, !dbg !198
  %52 = sext i32 %51 to i64, !dbg !199
  %53 = getelementptr inbounds [8 x [3 x double]], ptr @a, i64 0, i64 %52, !dbg !199
  %54 = getelementptr inbounds [3 x double], ptr %53, i64 0, i64 0, !dbg !199
  %55 = load double, ptr %54, align 8, !dbg !199
  %56 = load i32, ptr %5, align 4, !dbg !200
  %57 = sext i32 %56 to i64, !dbg !201
  %58 = getelementptr inbounds [8 x [3 x double]], ptr @a, i64 0, i64 %57, !dbg !201
  %59 = getelementptr inbounds [3 x double], ptr %58, i64 0, i64 1, !dbg !201
  %60 = load double, ptr %59, align 8, !dbg !201
  %61 = load i32, ptr %5, align 4, !dbg !202
  %62 = sext i32 %61 to i64, !dbg !203
  %63 = getelementptr inbounds [8 x [3 x double]], ptr @a, i64 0, i64 %62, !dbg !203
  %64 = getelementptr inbounds [3 x double], ptr %63, i64 0, i64 2, !dbg !203
  %65 = load double, ptr %64, align 8, !dbg !203
  %66 = load double, ptr %10, align 8, !dbg !204
  %67 = call double @llvm.fmuladd.f64(double %65, double %66, double %60), !dbg !205
  %68 = load double, ptr %10, align 8, !dbg !206
  %69 = call double @llvm.fmuladd.f64(double %67, double %68, double %55), !dbg !207
  store double %69, ptr %11, align 8, !dbg !208
  %70 = load i32, ptr %5, align 4, !dbg !209
  %71 = sext i32 %70 to i64, !dbg !210
  %72 = getelementptr inbounds [8 x [3 x double]], ptr @dlm, i64 0, i64 %71, !dbg !210
  %73 = getelementptr inbounds [3 x double], ptr %72, i64 0, i64 0, !dbg !210
  %74 = load double, ptr %73, align 8, !dbg !210
  %75 = load i32, ptr %5, align 4, !dbg !211
  %76 = sext i32 %75 to i64, !dbg !212
  %77 = getelementptr inbounds [8 x [3 x double]], ptr @dlm, i64 0, i64 %76, !dbg !212
  %78 = getelementptr inbounds [3 x double], ptr %77, i64 0, i64 1, !dbg !212
  %79 = load double, ptr %78, align 8, !dbg !212
  %80 = load i32, ptr %5, align 4, !dbg !213
  %81 = sext i32 %80 to i64, !dbg !214
  %82 = getelementptr inbounds [8 x [3 x double]], ptr @dlm, i64 0, i64 %81, !dbg !214
  %83 = getelementptr inbounds [3 x double], ptr %82, i64 0, i64 2, !dbg !214
  %84 = load double, ptr %83, align 8, !dbg !214
  %85 = load double, ptr %10, align 8, !dbg !215
  %86 = call double @llvm.fmuladd.f64(double %84, double %85, double %79), !dbg !216
  %87 = load double, ptr %10, align 8, !dbg !217
  %88 = fmul double %86, %87, !dbg !218
  %89 = call double @llvm.fmuladd.f64(double 3.600000e+03, double %74, double %88), !dbg !219
  %90 = fmul double %89, f0x3ED455A5B2FF8F9D, !dbg !220
  store double %90, ptr %12, align 8, !dbg !221
  %91 = load i32, ptr %5, align 4, !dbg !222
  %92 = sext i32 %91 to i64, !dbg !223
  %93 = getelementptr inbounds [8 x [3 x double]], ptr @e, i64 0, i64 %92, !dbg !223
  %94 = getelementptr inbounds [3 x double], ptr %93, i64 0, i64 0, !dbg !223
  %95 = load double, ptr %94, align 8, !dbg !223
  %96 = load i32, ptr %5, align 4, !dbg !224
  %97 = sext i32 %96 to i64, !dbg !225
  %98 = getelementptr inbounds [8 x [3 x double]], ptr @e, i64 0, i64 %97, !dbg !225
  %99 = getelementptr inbounds [3 x double], ptr %98, i64 0, i64 1, !dbg !225
  %100 = load double, ptr %99, align 8, !dbg !225
  %101 = load i32, ptr %5, align 4, !dbg !226
  %102 = sext i32 %101 to i64, !dbg !227
  %103 = getelementptr inbounds [8 x [3 x double]], ptr @e, i64 0, i64 %102, !dbg !227
  %104 = getelementptr inbounds [3 x double], ptr %103, i64 0, i64 2, !dbg !227
  %105 = load double, ptr %104, align 8, !dbg !227
  %106 = load double, ptr %10, align 8, !dbg !228
  %107 = call double @llvm.fmuladd.f64(double %105, double %106, double %100), !dbg !229
  %108 = load double, ptr %10, align 8, !dbg !230
  %109 = call double @llvm.fmuladd.f64(double %107, double %108, double %95), !dbg !231
  store double %109, ptr %13, align 8, !dbg !232
  %110 = load i32, ptr %5, align 4, !dbg !233
  %111 = sext i32 %110 to i64, !dbg !234
  %112 = getelementptr inbounds [8 x [3 x double]], ptr @pi, i64 0, i64 %111, !dbg !234
  %113 = getelementptr inbounds [3 x double], ptr %112, i64 0, i64 0, !dbg !234
  %114 = load double, ptr %113, align 8, !dbg !234
  %115 = load i32, ptr %5, align 4, !dbg !235
  %116 = sext i32 %115 to i64, !dbg !236
  %117 = getelementptr inbounds [8 x [3 x double]], ptr @pi, i64 0, i64 %116, !dbg !236
  %118 = getelementptr inbounds [3 x double], ptr %117, i64 0, i64 1, !dbg !236
  %119 = load double, ptr %118, align 8, !dbg !236
  %120 = load i32, ptr %5, align 4, !dbg !237
  %121 = sext i32 %120 to i64, !dbg !238
  %122 = getelementptr inbounds [8 x [3 x double]], ptr @pi, i64 0, i64 %121, !dbg !238
  %123 = getelementptr inbounds [3 x double], ptr %122, i64 0, i64 2, !dbg !238
  %124 = load double, ptr %123, align 8, !dbg !238
  %125 = load double, ptr %10, align 8, !dbg !239
  %126 = call double @llvm.fmuladd.f64(double %124, double %125, double %119), !dbg !240
  %127 = load double, ptr %10, align 8, !dbg !241
  %128 = fmul double %126, %127, !dbg !242
  %129 = call double @llvm.fmuladd.f64(double 3.600000e+03, double %114, double %128), !dbg !243
  %130 = fmul double %129, f0x3ED455A5B2FF8F9D, !dbg !244
  %131 = call double @anpm(double noundef %130), !dbg !245
  store double %131, ptr %14, align 8, !dbg !246
  %132 = load i32, ptr %5, align 4, !dbg !247
  %133 = sext i32 %132 to i64, !dbg !248
  %134 = getelementptr inbounds [8 x [3 x double]], ptr @dinc, i64 0, i64 %133, !dbg !248
  %135 = getelementptr inbounds [3 x double], ptr %134, i64 0, i64 0, !dbg !248
  %136 = load double, ptr %135, align 8, !dbg !248
  %137 = load i32, ptr %5, align 4, !dbg !249
  %138 = sext i32 %137 to i64, !dbg !250
  %139 = getelementptr inbounds [8 x [3 x double]], ptr @dinc, i64 0, i64 %138, !dbg !250
  %140 = getelementptr inbounds [3 x double], ptr %139, i64 0, i64 1, !dbg !250
  %141 = load double, ptr %140, align 8, !dbg !250
  %142 = load i32, ptr %5, align 4, !dbg !251
  %143 = sext i32 %142 to i64, !dbg !252
  %144 = getelementptr inbounds [8 x [3 x double]], ptr @dinc, i64 0, i64 %143, !dbg !252
  %145 = getelementptr inbounds [3 x double], ptr %144, i64 0, i64 2, !dbg !252
  %146 = load double, ptr %145, align 8, !dbg !252
  %147 = load double, ptr %10, align 8, !dbg !253
  %148 = call double @llvm.fmuladd.f64(double %146, double %147, double %141), !dbg !254
  %149 = load double, ptr %10, align 8, !dbg !255
  %150 = fmul double %148, %149, !dbg !256
  %151 = call double @llvm.fmuladd.f64(double 3.600000e+03, double %136, double %150), !dbg !257
  %152 = fmul double %151, f0x3ED455A5B2FF8F9D, !dbg !258
  store double %152, ptr %15, align 8, !dbg !259
  %153 = load i32, ptr %5, align 4, !dbg !260
  %154 = sext i32 %153 to i64, !dbg !261
  %155 = getelementptr inbounds [8 x [3 x double]], ptr @omega, i64 0, i64 %154, !dbg !261
  %156 = getelementptr inbounds [3 x double], ptr %155, i64 0, i64 0, !dbg !261
  %157 = load double, ptr %156, align 8, !dbg !261
  %158 = load i32, ptr %5, align 4, !dbg !262
  %159 = sext i32 %158 to i64, !dbg !263
  %160 = getelementptr inbounds [8 x [3 x double]], ptr @omega, i64 0, i64 %159, !dbg !263
  %161 = getelementptr inbounds [3 x double], ptr %160, i64 0, i64 1, !dbg !263
  %162 = load double, ptr %161, align 8, !dbg !263
  %163 = load i32, ptr %5, align 4, !dbg !264
  %164 = sext i32 %163 to i64, !dbg !265
  %165 = getelementptr inbounds [8 x [3 x double]], ptr @omega, i64 0, i64 %164, !dbg !265
  %166 = getelementptr inbounds [3 x double], ptr %165, i64 0, i64 2, !dbg !265
  %167 = load double, ptr %166, align 8, !dbg !265
  %168 = load double, ptr %10, align 8, !dbg !266
  %169 = call double @llvm.fmuladd.f64(double %167, double %168, double %162), !dbg !267
  %170 = load double, ptr %10, align 8, !dbg !268
  %171 = fmul double %169, %170, !dbg !269
  %172 = call double @llvm.fmuladd.f64(double 3.600000e+03, double %157, double %171), !dbg !270
  %173 = fmul double %172, f0x3ED455A5B2FF8F9D, !dbg !271
  %174 = call double @anpm(double noundef %173), !dbg !272
  store double %174, ptr %16, align 8, !dbg !273
  %175 = load double, ptr %10, align 8, !dbg !274
  %176 = fmul double f0x3FD702A41F2E9970, %175, !dbg !275
  store double %176, ptr %17, align 8, !dbg !276
  store i32 0, ptr %9, align 4, !dbg !277
  br label %177, !dbg !279

177:                                              ; preds = %243, %3
  %178 = load i32, ptr %9, align 4, !dbg !280
  %179 = icmp slt i32 %178, 8, !dbg !282
  br i1 %179, label %180, label %246, !dbg !283

180:                                              ; preds = %177
  %181 = load i32, ptr %5, align 4, !dbg !284
  %182 = sext i32 %181 to i64, !dbg !286
  %183 = getelementptr inbounds [8 x [9 x double]], ptr @kp, i64 0, i64 %182, !dbg !286
  %184 = load i32, ptr %9, align 4, !dbg !287
  %185 = sext i32 %184 to i64, !dbg !286
  %186 = getelementptr inbounds [9 x double], ptr %183, i64 0, i64 %185, !dbg !286
  %187 = load double, ptr %186, align 8, !dbg !286
  %188 = load double, ptr %17, align 8, !dbg !288
  %189 = fmul double %187, %188, !dbg !289
  store double %189, ptr %18, align 8, !dbg !290
  %190 = load i32, ptr %5, align 4, !dbg !291
  %191 = sext i32 %190 to i64, !dbg !292
  %192 = getelementptr inbounds [8 x [10 x double]], ptr @kq, i64 0, i64 %191, !dbg !292
  %193 = load i32, ptr %9, align 4, !dbg !293
  %194 = sext i32 %193 to i64, !dbg !292
  %195 = getelementptr inbounds [10 x double], ptr %192, i64 0, i64 %194, !dbg !292
  %196 = load double, ptr %195, align 8, !dbg !292
  %197 = load double, ptr %17, align 8, !dbg !294
  %198 = fmul double %196, %197, !dbg !295
  store double %198, ptr %19, align 8, !dbg !296
  %199 = load double, ptr %11, align 8, !dbg !297
  %200 = load i32, ptr %5, align 4, !dbg !298
  %201 = sext i32 %200 to i64, !dbg !299
  %202 = getelementptr inbounds [8 x [9 x double]], ptr @ca, i64 0, i64 %201, !dbg !299
  %203 = load i32, ptr %9, align 4, !dbg !300
  %204 = sext i32 %203 to i64, !dbg !299
  %205 = getelementptr inbounds [9 x double], ptr %202, i64 0, i64 %204, !dbg !299
  %206 = load double, ptr %205, align 8, !dbg !299
  %207 = load double, ptr %18, align 8, !dbg !301
  %208 = call double @cos(double noundef %207) #5, !dbg !302
  %209 = load i32, ptr %5, align 4, !dbg !303
  %210 = sext i32 %209 to i64, !dbg !304
  %211 = getelementptr inbounds [8 x [9 x double]], ptr @sa, i64 0, i64 %210, !dbg !304
  %212 = load i32, ptr %9, align 4, !dbg !305
  %213 = sext i32 %212 to i64, !dbg !304
  %214 = getelementptr inbounds [9 x double], ptr %211, i64 0, i64 %213, !dbg !304
  %215 = load double, ptr %214, align 8, !dbg !304
  %216 = load double, ptr %18, align 8, !dbg !306
  %217 = call double @sin(double noundef %216) #5, !dbg !307
  %218 = fmul double %215, %217, !dbg !308
  %219 = call double @llvm.fmuladd.f64(double %206, double %208, double %218), !dbg !309
  %220 = call double @llvm.fmuladd.f64(double %219, double f0x3E7AD7F29ABCAF48, double %199), !dbg !310
  store double %220, ptr %11, align 8, !dbg !311
  %221 = load double, ptr %12, align 8, !dbg !312
  %222 = load i32, ptr %5, align 4, !dbg !313
  %223 = sext i32 %222 to i64, !dbg !314
  %224 = getelementptr inbounds [8 x [10 x double]], ptr @cl, i64 0, i64 %223, !dbg !314
  %225 = load i32, ptr %9, align 4, !dbg !315
  %226 = sext i32 %225 to i64, !dbg !314
  %227 = getelementptr inbounds [10 x double], ptr %224, i64 0, i64 %226, !dbg !314
  %228 = load double, ptr %227, align 8, !dbg !314
  %229 = load double, ptr %19, align 8, !dbg !316
  %230 = call double @cos(double noundef %229) #5, !dbg !317
  %231 = load i32, ptr %5, align 4, !dbg !318
  %232 = sext i32 %231 to i64, !dbg !319
  %233 = getelementptr inbounds [8 x [10 x double]], ptr @sl, i64 0, i64 %232, !dbg !319
  %234 = load i32, ptr %9, align 4, !dbg !320
  %235 = sext i32 %234 to i64, !dbg !319
  %236 = getelementptr inbounds [10 x double], ptr %233, i64 0, i64 %235, !dbg !319
  %237 = load double, ptr %236, align 8, !dbg !319
  %238 = load double, ptr %19, align 8, !dbg !321
  %239 = call double @sin(double noundef %238) #5, !dbg !322
  %240 = fmul double %237, %239, !dbg !323
  %241 = call double @llvm.fmuladd.f64(double %228, double %230, double %240), !dbg !324
  %242 = call double @llvm.fmuladd.f64(double %241, double f0x3E7AD7F29ABCAF48, double %221), !dbg !325
  store double %242, ptr %12, align 8, !dbg !326
  br label %243, !dbg !327

243:                                              ; preds = %180
  %244 = load i32, ptr %9, align 4, !dbg !328
  %245 = add nsw i32 %244, 1, !dbg !328
  store i32 %245, ptr %9, align 4, !dbg !328
  br label %177, !dbg !329, !llvm.loop !330

246:                                              ; preds = %177
  %247 = load i32, ptr %5, align 4, !dbg !333
  %248 = sext i32 %247 to i64, !dbg !334
  %249 = getelementptr inbounds [8 x [9 x double]], ptr @kp, i64 0, i64 %248, !dbg !334
  %250 = getelementptr inbounds [9 x double], ptr %249, i64 0, i64 8, !dbg !334
  %251 = load double, ptr %250, align 8, !dbg !334
  %252 = load double, ptr %17, align 8, !dbg !335
  %253 = fmul double %251, %252, !dbg !336
  store double %253, ptr %18, align 8, !dbg !337
  %254 = load double, ptr %11, align 8, !dbg !338
  %255 = load double, ptr %10, align 8, !dbg !339
  %256 = load i32, ptr %5, align 4, !dbg !340
  %257 = sext i32 %256 to i64, !dbg !341
  %258 = getelementptr inbounds [8 x [9 x double]], ptr @ca, i64 0, i64 %257, !dbg !341
  %259 = getelementptr inbounds [9 x double], ptr %258, i64 0, i64 8, !dbg !341
  %260 = load double, ptr %259, align 8, !dbg !341
  %261 = load double, ptr %18, align 8, !dbg !342
  %262 = call double @cos(double noundef %261) #5, !dbg !343
  %263 = load i32, ptr %5, align 4, !dbg !344
  %264 = sext i32 %263 to i64, !dbg !345
  %265 = getelementptr inbounds [8 x [9 x double]], ptr @sa, i64 0, i64 %264, !dbg !345
  %266 = getelementptr inbounds [9 x double], ptr %265, i64 0, i64 8, !dbg !345
  %267 = load double, ptr %266, align 8, !dbg !345
  %268 = load double, ptr %18, align 8, !dbg !346
  %269 = call double @sin(double noundef %268) #5, !dbg !347
  %270 = fmul double %267, %269, !dbg !348
  %271 = call double @llvm.fmuladd.f64(double %260, double %262, double %270), !dbg !349
  %272 = fmul double %255, %271, !dbg !350
  %273 = call double @llvm.fmuladd.f64(double %272, double f0x3E7AD7F29ABCAF48, double %254), !dbg !351
  store double %273, ptr %11, align 8, !dbg !352
  store i32 8, ptr %9, align 4, !dbg !353
  br label %274, !dbg !355

274:                                              ; preds = %311, %246
  %275 = load i32, ptr %9, align 4, !dbg !356
  %276 = icmp sle i32 %275, 9, !dbg !358
  br i1 %276, label %277, label %314, !dbg !359

277:                                              ; preds = %274
  %278 = load i32, ptr %5, align 4, !dbg !360
  %279 = sext i32 %278 to i64, !dbg !362
  %280 = getelementptr inbounds [8 x [10 x double]], ptr @kq, i64 0, i64 %279, !dbg !362
  %281 = load i32, ptr %9, align 4, !dbg !363
  %282 = sext i32 %281 to i64, !dbg !362
  %283 = getelementptr inbounds [10 x double], ptr %280, i64 0, i64 %282, !dbg !362
  %284 = load double, ptr %283, align 8, !dbg !362
  %285 = load double, ptr %17, align 8, !dbg !364
  %286 = fmul double %284, %285, !dbg !365
  store double %286, ptr %19, align 8, !dbg !366
  %287 = load double, ptr %12, align 8, !dbg !367
  %288 = load double, ptr %10, align 8, !dbg !368
  %289 = load i32, ptr %5, align 4, !dbg !369
  %290 = sext i32 %289 to i64, !dbg !370
  %291 = getelementptr inbounds [8 x [10 x double]], ptr @cl, i64 0, i64 %290, !dbg !370
  %292 = load i32, ptr %9, align 4, !dbg !371
  %293 = sext i32 %292 to i64, !dbg !370
  %294 = getelementptr inbounds [10 x double], ptr %291, i64 0, i64 %293, !dbg !370
  %295 = load double, ptr %294, align 8, !dbg !370
  %296 = load double, ptr %19, align 8, !dbg !372
  %297 = call double @cos(double noundef %296) #5, !dbg !373
  %298 = load i32, ptr %5, align 4, !dbg !374
  %299 = sext i32 %298 to i64, !dbg !375
  %300 = getelementptr inbounds [8 x [10 x double]], ptr @sl, i64 0, i64 %299, !dbg !375
  %301 = load i32, ptr %9, align 4, !dbg !376
  %302 = sext i32 %301 to i64, !dbg !375
  %303 = getelementptr inbounds [10 x double], ptr %300, i64 0, i64 %302, !dbg !375
  %304 = load double, ptr %303, align 8, !dbg !375
  %305 = load double, ptr %19, align 8, !dbg !377
  %306 = call double @sin(double noundef %305) #5, !dbg !378
  %307 = fmul double %304, %306, !dbg !379
  %308 = call double @llvm.fmuladd.f64(double %295, double %297, double %307), !dbg !380
  %309 = fmul double %288, %308, !dbg !381
  %310 = call double @llvm.fmuladd.f64(double %309, double f0x3E7AD7F29ABCAF48, double %287), !dbg !382
  store double %310, ptr %12, align 8, !dbg !383
  br label %311, !dbg !384

311:                                              ; preds = %277
  %312 = load i32, ptr %9, align 4, !dbg !385
  %313 = add nsw i32 %312, 1, !dbg !385
  store i32 %313, ptr %9, align 4, !dbg !385
  br label %274, !dbg !386, !llvm.loop !387

314:                                              ; preds = %274
  %315 = load double, ptr %12, align 8, !dbg !389
  %316 = call double @fmod(double noundef %315, double noundef f0x401921FB54442D18) #5, !dbg !390
  store double %316, ptr %12, align 8, !dbg !391
  %317 = load double, ptr %12, align 8, !dbg !392
  %318 = load double, ptr %14, align 8, !dbg !393
  %319 = fsub double %317, %318, !dbg !394
  store double %319, ptr %20, align 8, !dbg !395
  %320 = load double, ptr %20, align 8, !dbg !396
  %321 = load double, ptr %13, align 8, !dbg !397
  %322 = load double, ptr %20, align 8, !dbg !398
  %323 = call double @sin(double noundef %322) #5, !dbg !399
  %324 = call double @llvm.fmuladd.f64(double %321, double %323, double %320), !dbg !400
  store double %324, ptr %21, align 8, !dbg !401
  store i32 0, ptr %9, align 4, !dbg !402
  br label %325, !dbg !403

325:                                              ; preds = %314, %351
  %326 = load double, ptr %20, align 8, !dbg !404
  %327 = load double, ptr %21, align 8, !dbg !406
  %328 = fsub double %326, %327, !dbg !407
  %329 = load double, ptr %13, align 8, !dbg !408
  %330 = load double, ptr %21, align 8, !dbg !409
  %331 = call double @sin(double noundef %330) #5, !dbg !410
  %332 = call double @llvm.fmuladd.f64(double %329, double %331, double %328), !dbg !411
  %333 = load double, ptr %13, align 8, !dbg !412
  %334 = load double, ptr %21, align 8, !dbg !413
  %335 = call double @cos(double noundef %334) #5, !dbg !414
  %336 = fneg double %333, !dbg !415
  %337 = call double @llvm.fmuladd.f64(double %336, double %335, double 1.000000e+00), !dbg !415
  %338 = fdiv double %332, %337, !dbg !416
  store double %338, ptr %22, align 8, !dbg !417
  %339 = load double, ptr %21, align 8, !dbg !418
  %340 = load double, ptr %22, align 8, !dbg !419
  %341 = fadd double %339, %340, !dbg !420
  store double %341, ptr %21, align 8, !dbg !421
  %342 = load i32, ptr %9, align 4, !dbg !422
  %343 = add nsw i32 %342, 1, !dbg !423
  store i32 %343, ptr %9, align 4, !dbg !424
  %344 = load i32, ptr %9, align 4, !dbg !425
  %345 = icmp sge i32 %344, 10, !dbg !427
  br i1 %345, label %350, label %346, !dbg !428

346:                                              ; preds = %325
  %347 = load double, ptr %22, align 8, !dbg !429
  %348 = call double @llvm.fabs.f64(double %347), !dbg !430
  %349 = fcmp olt double %348, f0x3D719799812DEA11, !dbg !431
  br i1 %349, label %350, label %351, !dbg !428

350:                                              ; preds = %346, %325
  br label %352, !dbg !432

351:                                              ; preds = %346
  br label %325, !dbg !403, !llvm.loop !433

352:                                              ; preds = %350
  %353 = load double, ptr %21, align 8, !dbg !435
  %354 = fdiv double %353, 2.000000e+00, !dbg !436
  store double %354, ptr %23, align 8, !dbg !437
  %355 = load double, ptr %13, align 8, !dbg !438
  %356 = fadd double 1.000000e+00, %355, !dbg !439
  %357 = load double, ptr %13, align 8, !dbg !440
  %358 = fsub double 1.000000e+00, %357, !dbg !441
  %359 = fdiv double %356, %358, !dbg !442
  %360 = call double @sqrt(double noundef %359) #5, !dbg !443
  %361 = load double, ptr %23, align 8, !dbg !444
  %362 = call double @sin(double noundef %361) #5, !dbg !445
  %363 = fmul double %360, %362, !dbg !446
  %364 = load double, ptr %23, align 8, !dbg !447
  %365 = call double @cos(double noundef %364) #5, !dbg !448
  %366 = call double @atan2(double noundef %363, double noundef %365) #5, !dbg !449
  %367 = fmul double 2.000000e+00, %366, !dbg !450
  store double %367, ptr %24, align 8, !dbg !451
  %368 = load double, ptr %11, align 8, !dbg !452
  %369 = load double, ptr %13, align 8, !dbg !453
  %370 = load double, ptr %21, align 8, !dbg !454
  %371 = call double @cos(double noundef %370) #5, !dbg !455
  %372 = fneg double %369, !dbg !456
  %373 = call double @llvm.fmuladd.f64(double %372, double %371, double 1.000000e+00), !dbg !456
  %374 = fmul double %368, %373, !dbg !457
  store double %374, ptr %25, align 8, !dbg !458
  %375 = load i32, ptr %5, align 4, !dbg !459
  %376 = sext i32 %375 to i64, !dbg !460
  %377 = getelementptr inbounds [8 x double], ptr @amas, i64 0, i64 %376, !dbg !460
  %378 = load double, ptr %377, align 8, !dbg !460
  %379 = fdiv double 1.000000e+00, %378, !dbg !461
  %380 = fadd double 1.000000e+00, %379, !dbg !462
  %381 = load double, ptr %11, align 8, !dbg !463
  %382 = load double, ptr %11, align 8, !dbg !464
  %383 = fmul double %381, %382, !dbg !465
  %384 = load double, ptr %11, align 8, !dbg !466
  %385 = fmul double %383, %384, !dbg !467
  %386 = fdiv double %380, %385, !dbg !468
  %387 = call double @sqrt(double noundef %386) #5, !dbg !469
  %388 = fmul double f0x3F919D6D51A6B69A, %387, !dbg !470
  store double %388, ptr %26, align 8, !dbg !471
  %389 = load double, ptr %15, align 8, !dbg !472
  %390 = fdiv double %389, 2.000000e+00, !dbg !473
  %391 = call double @sin(double noundef %390) #5, !dbg !474
  store double %391, ptr %27, align 8, !dbg !475
  %392 = load double, ptr %27, align 8, !dbg !476
  %393 = load double, ptr %16, align 8, !dbg !477
  %394 = call double @cos(double noundef %393) #5, !dbg !478
  %395 = fmul double %392, %394, !dbg !479
  store double %395, ptr %28, align 8, !dbg !480
  %396 = load double, ptr %27, align 8, !dbg !481
  %397 = load double, ptr %16, align 8, !dbg !482
  %398 = call double @sin(double noundef %397) #5, !dbg !483
  %399 = fmul double %396, %398, !dbg !484
  store double %399, ptr %29, align 8, !dbg !485
  %400 = load double, ptr %24, align 8, !dbg !486
  %401 = load double, ptr %14, align 8, !dbg !487
  %402 = fadd double %400, %401, !dbg !488
  store double %402, ptr %30, align 8, !dbg !489
  %403 = load double, ptr %30, align 8, !dbg !490
  %404 = call double @sin(double noundef %403) #5, !dbg !491
  store double %404, ptr %31, align 8, !dbg !492
  %405 = load double, ptr %30, align 8, !dbg !493
  %406 = call double @cos(double noundef %405) #5, !dbg !494
  store double %406, ptr %32, align 8, !dbg !495
  %407 = load double, ptr %29, align 8, !dbg !496
  %408 = load double, ptr %32, align 8, !dbg !497
  %409 = load double, ptr %28, align 8, !dbg !498
  %410 = load double, ptr %31, align 8, !dbg !499
  %411 = fmul double %409, %410, !dbg !500
  %412 = fneg double %411, !dbg !501
  %413 = call double @llvm.fmuladd.f64(double %407, double %408, double %412), !dbg !501
  %414 = fmul double 2.000000e+00, %413, !dbg !502
  store double %414, ptr %33, align 8, !dbg !503
  %415 = load double, ptr %11, align 8, !dbg !504
  %416 = load double, ptr %13, align 8, !dbg !505
  %417 = load double, ptr %13, align 8, !dbg !506
  %418 = fneg double %416, !dbg !507
  %419 = call double @llvm.fmuladd.f64(double %418, double %417, double 1.000000e+00), !dbg !507
  %420 = call double @sqrt(double noundef %419) #5, !dbg !508
  %421 = fdiv double %415, %420, !dbg !509
  store double %421, ptr %34, align 8, !dbg !510
  %422 = load double, ptr %15, align 8, !dbg !511
  %423 = fdiv double %422, 2.000000e+00, !dbg !512
  %424 = call double @cos(double noundef %423) #5, !dbg !513
  store double %424, ptr %35, align 8, !dbg !514
  %425 = load double, ptr %13, align 8, !dbg !515
  %426 = load double, ptr %14, align 8, !dbg !516
  %427 = call double @sin(double noundef %426) #5, !dbg !517
  %428 = load double, ptr %31, align 8, !dbg !518
  %429 = call double @llvm.fmuladd.f64(double %425, double %427, double %428), !dbg !519
  %430 = load double, ptr %34, align 8, !dbg !520
  %431 = fmul double %429, %430, !dbg !521
  store double %431, ptr %36, align 8, !dbg !522
  %432 = load double, ptr %13, align 8, !dbg !523
  %433 = load double, ptr %14, align 8, !dbg !524
  %434 = call double @cos(double noundef %433) #5, !dbg !525
  %435 = load double, ptr %32, align 8, !dbg !526
  %436 = call double @llvm.fmuladd.f64(double %432, double %434, double %435), !dbg !527
  %437 = load double, ptr %34, align 8, !dbg !528
  %438 = fmul double %436, %437, !dbg !529
  store double %438, ptr %37, align 8, !dbg !530
  %439 = load double, ptr %29, align 8, !dbg !531
  %440 = fmul double 2.000000e+00, %439, !dbg !532
  %441 = load double, ptr %28, align 8, !dbg !533
  %442 = fmul double %440, %441, !dbg !534
  store double %442, ptr %38, align 8, !dbg !535
  %443 = load double, ptr %25, align 8, !dbg !536
  %444 = load double, ptr %32, align 8, !dbg !537
  %445 = load double, ptr %33, align 8, !dbg !538
  %446 = load double, ptr %29, align 8, !dbg !539
  %447 = fneg double %445, !dbg !540
  %448 = call double @llvm.fmuladd.f64(double %447, double %446, double %444), !dbg !540
  %449 = fmul double %443, %448, !dbg !541
  store double %449, ptr %39, align 8, !dbg !542
  %450 = load double, ptr %25, align 8, !dbg !543
  %451 = load double, ptr %31, align 8, !dbg !544
  %452 = load double, ptr %33, align 8, !dbg !545
  %453 = load double, ptr %28, align 8, !dbg !546
  %454 = call double @llvm.fmuladd.f64(double %452, double %453, double %451), !dbg !547
  %455 = fmul double %450, %454, !dbg !548
  store double %455, ptr %40, align 8, !dbg !549
  %456 = load double, ptr %25, align 8, !dbg !550
  %457 = load double, ptr %33, align 8, !dbg !551
  %458 = fneg double %457, !dbg !552
  %459 = load double, ptr %35, align 8, !dbg !553
  %460 = fmul double %458, %459, !dbg !554
  %461 = fmul double %456, %460, !dbg !555
  store double %461, ptr %41, align 8, !dbg !556
  %462 = load double, ptr %39, align 8, !dbg !557
  %463 = load ptr, ptr %6, align 8, !dbg !558
  %464 = getelementptr inbounds [3 x double], ptr %463, i64 0, !dbg !558
  %465 = getelementptr inbounds [3 x double], ptr %464, i64 0, i64 0, !dbg !558
  store double %462, ptr %465, align 8, !dbg !559
  %466 = load double, ptr %40, align 8, !dbg !560
  %467 = load double, ptr %41, align 8, !dbg !561
  %468 = fmul double %467, f0x3FD9752E50F4B399, !dbg !562
  %469 = fneg double %468, !dbg !563
  %470 = call double @llvm.fmuladd.f64(double %466, double f0x3FED5C0357681EF3, double %469), !dbg !563
  %471 = load ptr, ptr %6, align 8, !dbg !564
  %472 = getelementptr inbounds [3 x double], ptr %471, i64 0, !dbg !564
  %473 = getelementptr inbounds [3 x double], ptr %472, i64 0, i64 1, !dbg !564
  store double %470, ptr %473, align 8, !dbg !565
  %474 = load double, ptr %40, align 8, !dbg !566
  %475 = load double, ptr %41, align 8, !dbg !567
  %476 = fmul double %475, f0x3FED5C0357681EF3, !dbg !568
  %477 = call double @llvm.fmuladd.f64(double %474, double f0x3FD9752E50F4B399, double %476), !dbg !569
  %478 = load ptr, ptr %6, align 8, !dbg !570
  %479 = getelementptr inbounds [3 x double], ptr %478, i64 0, !dbg !570
  %480 = getelementptr inbounds [3 x double], ptr %479, i64 0, i64 2, !dbg !570
  store double %477, ptr %480, align 8, !dbg !571
  %481 = load double, ptr %26, align 8, !dbg !572
  %482 = load double, ptr %29, align 8, !dbg !573
  %483 = fmul double 2.000000e+00, %482, !dbg !574
  %484 = load double, ptr %29, align 8, !dbg !575
  %485 = call double @llvm.fmuladd.f64(double %483, double %484, double -1.000000e+00), !dbg !576
  %486 = load double, ptr %36, align 8, !dbg !577
  %487 = load double, ptr %38, align 8, !dbg !578
  %488 = load double, ptr %37, align 8, !dbg !579
  %489 = fmul double %487, %488, !dbg !580
  %490 = call double @llvm.fmuladd.f64(double %485, double %486, double %489), !dbg !581
  %491 = fmul double %481, %490, !dbg !582
  store double %491, ptr %39, align 8, !dbg !583
  %492 = load double, ptr %26, align 8, !dbg !584
  %493 = load double, ptr %28, align 8, !dbg !585
  %494 = fmul double 2.000000e+00, %493, !dbg !586
  %495 = load double, ptr %28, align 8, !dbg !587
  %496 = fneg double %494, !dbg !588
  %497 = call double @llvm.fmuladd.f64(double %496, double %495, double 1.000000e+00), !dbg !588
  %498 = load double, ptr %37, align 8, !dbg !589
  %499 = load double, ptr %38, align 8, !dbg !590
  %500 = load double, ptr %36, align 8, !dbg !591
  %501 = fmul double %499, %500, !dbg !592
  %502 = fneg double %501, !dbg !593
  %503 = call double @llvm.fmuladd.f64(double %497, double %498, double %502), !dbg !593
  %504 = fmul double %492, %503, !dbg !594
  store double %504, ptr %40, align 8, !dbg !595
  %505 = load double, ptr %26, align 8, !dbg !596
  %506 = load double, ptr %35, align 8, !dbg !597
  %507 = fmul double 2.000000e+00, %506, !dbg !598
  %508 = load double, ptr %29, align 8, !dbg !599
  %509 = load double, ptr %36, align 8, !dbg !600
  %510 = load double, ptr %28, align 8, !dbg !601
  %511 = load double, ptr %37, align 8, !dbg !602
  %512 = fmul double %510, %511, !dbg !603
  %513 = call double @llvm.fmuladd.f64(double %508, double %509, double %512), !dbg !604
  %514 = fmul double %507, %513, !dbg !605
  %515 = fmul double %505, %514, !dbg !606
  store double %515, ptr %41, align 8, !dbg !607
  %516 = load double, ptr %39, align 8, !dbg !608
  %517 = load ptr, ptr %6, align 8, !dbg !609
  %518 = getelementptr inbounds [3 x double], ptr %517, i64 1, !dbg !609
  %519 = getelementptr inbounds [3 x double], ptr %518, i64 0, i64 0, !dbg !609
  store double %516, ptr %519, align 8, !dbg !610
  %520 = load double, ptr %40, align 8, !dbg !611
  %521 = load double, ptr %41, align 8, !dbg !612
  %522 = fmul double %521, f0x3FD9752E50F4B399, !dbg !613
  %523 = fneg double %522, !dbg !614
  %524 = call double @llvm.fmuladd.f64(double %520, double f0x3FED5C0357681EF3, double %523), !dbg !614
  %525 = load ptr, ptr %6, align 8, !dbg !615
  %526 = getelementptr inbounds [3 x double], ptr %525, i64 1, !dbg !615
  %527 = getelementptr inbounds [3 x double], ptr %526, i64 0, i64 1, !dbg !615
  store double %524, ptr %527, align 8, !dbg !616
  %528 = load double, ptr %40, align 8, !dbg !617
  %529 = load double, ptr %41, align 8, !dbg !618
  %530 = fmul double %529, f0x3FED5C0357681EF3, !dbg !619
  %531 = call double @llvm.fmuladd.f64(double %528, double f0x3FD9752E50F4B399, double %530), !dbg !620
  %532 = load ptr, ptr %6, align 8, !dbg !621
  %533 = getelementptr inbounds [3 x double], ptr %532, i64 1, !dbg !621
  %534 = getelementptr inbounds [3 x double], ptr %533, i64 0, i64 2, !dbg !621
  store double %531, ptr %534, align 8, !dbg !622
  ret void, !dbg !623
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #2

; Function Attrs: nounwind
declare double @cos(double noundef) #1

; Function Attrs: nounwind
declare double @sin(double noundef) #1

; Function Attrs: nounwind
declare double @atan2(double noundef, double noundef) #1

; Function Attrs: nounwind
declare double @sqrt(double noundef) #1

; Function Attrs: noinline nounwind uwtable
define dso_local void @radecdist(ptr noundef %0, ptr noundef %1) #0 !dbg !624 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !627, !DIExpression(), !628)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !629, !DIExpression(), !630)
  %5 = load ptr, ptr %3, align 8, !dbg !631
  %6 = getelementptr inbounds [3 x double], ptr %5, i64 0, !dbg !631
  %7 = getelementptr inbounds [3 x double], ptr %6, i64 0, i64 0, !dbg !631
  %8 = load double, ptr %7, align 8, !dbg !631
  %9 = load ptr, ptr %3, align 8, !dbg !632
  %10 = getelementptr inbounds [3 x double], ptr %9, i64 0, !dbg !632
  %11 = getelementptr inbounds [3 x double], ptr %10, i64 0, i64 0, !dbg !632
  %12 = load double, ptr %11, align 8, !dbg !632
  %13 = load ptr, ptr %3, align 8, !dbg !633
  %14 = getelementptr inbounds [3 x double], ptr %13, i64 0, !dbg !633
  %15 = getelementptr inbounds [3 x double], ptr %14, i64 0, i64 1, !dbg !633
  %16 = load double, ptr %15, align 8, !dbg !633
  %17 = load ptr, ptr %3, align 8, !dbg !634
  %18 = getelementptr inbounds [3 x double], ptr %17, i64 0, !dbg !634
  %19 = getelementptr inbounds [3 x double], ptr %18, i64 0, i64 1, !dbg !634
  %20 = load double, ptr %19, align 8, !dbg !634
  %21 = fmul double %16, %20, !dbg !635
  %22 = call double @llvm.fmuladd.f64(double %8, double %12, double %21), !dbg !636
  %23 = load ptr, ptr %3, align 8, !dbg !637
  %24 = getelementptr inbounds [3 x double], ptr %23, i64 0, !dbg !637
  %25 = getelementptr inbounds [3 x double], ptr %24, i64 0, i64 2, !dbg !637
  %26 = load double, ptr %25, align 8, !dbg !637
  %27 = load ptr, ptr %3, align 8, !dbg !638
  %28 = getelementptr inbounds [3 x double], ptr %27, i64 0, !dbg !638
  %29 = getelementptr inbounds [3 x double], ptr %28, i64 0, i64 2, !dbg !638
  %30 = load double, ptr %29, align 8, !dbg !638
  %31 = call double @llvm.fmuladd.f64(double %26, double %30, double %22), !dbg !639
  %32 = call double @sqrt(double noundef %31) #5, !dbg !640
  %33 = load ptr, ptr %4, align 8, !dbg !641
  %34 = getelementptr inbounds double, ptr %33, i64 2, !dbg !641
  store double %32, ptr %34, align 8, !dbg !642
  %35 = load ptr, ptr %3, align 8, !dbg !643
  %36 = getelementptr inbounds [3 x double], ptr %35, i64 0, !dbg !643
  %37 = getelementptr inbounds [3 x double], ptr %36, i64 0, i64 1, !dbg !643
  %38 = load double, ptr %37, align 8, !dbg !643
  %39 = load ptr, ptr %3, align 8, !dbg !644
  %40 = getelementptr inbounds [3 x double], ptr %39, i64 0, !dbg !644
  %41 = getelementptr inbounds [3 x double], ptr %40, i64 0, i64 0, !dbg !644
  %42 = load double, ptr %41, align 8, !dbg !644
  %43 = call double @atan2(double noundef %38, double noundef %42) #5, !dbg !645
  %44 = fmul double %43, f0x400E8EC8A4AEACC4, !dbg !646
  %45 = load ptr, ptr %4, align 8, !dbg !647
  %46 = getelementptr inbounds double, ptr %45, i64 0, !dbg !647
  store double %44, ptr %46, align 8, !dbg !648
  %47 = load ptr, ptr %4, align 8, !dbg !649
  %48 = getelementptr inbounds double, ptr %47, i64 0, !dbg !649
  %49 = load double, ptr %48, align 8, !dbg !649
  %50 = fcmp olt double %49, 0.000000e+00, !dbg !651
  br i1 %50, label %51, label %56, !dbg !651

51:                                               ; preds = %2
  %52 = load ptr, ptr %4, align 8, !dbg !652
  %53 = getelementptr inbounds double, ptr %52, i64 0, !dbg !652
  %54 = load double, ptr %53, align 8, !dbg !653
  %55 = fadd double %54, 2.400000e+01, !dbg !653
  store double %55, ptr %53, align 8, !dbg !653
  br label %56, !dbg !652

56:                                               ; preds = %51, %2
  %57 = load ptr, ptr %3, align 8, !dbg !654
  %58 = getelementptr inbounds [3 x double], ptr %57, i64 0, !dbg !654
  %59 = getelementptr inbounds [3 x double], ptr %58, i64 0, i64 2, !dbg !654
  %60 = load double, ptr %59, align 8, !dbg !654
  %61 = load ptr, ptr %4, align 8, !dbg !655
  %62 = getelementptr inbounds double, ptr %61, i64 2, !dbg !655
  %63 = load double, ptr %62, align 8, !dbg !655
  %64 = fdiv double %60, %63, !dbg !656
  %65 = call double @asin(double noundef %64) #5, !dbg !657
  %66 = fmul double %65, f0x404CA5DC1A63C1F8, !dbg !658
  %67 = load ptr, ptr %4, align 8, !dbg !659
  %68 = getelementptr inbounds double, ptr %67, i64 1, !dbg !659
  store double %66, ptr %68, align 8, !dbg !660
  ret void, !dbg !661
}

; Function Attrs: nounwind
declare double @asin(double noundef) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !662 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca [2 x double], align 16
  %10 = alloca [2 x [3 x double]], align 16
  %11 = alloca [8 x [3 x double]], align 16
  %12 = alloca i8, align 1
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !667, !DIExpression(), !668)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !669, !DIExpression(), !670)
    #dbg_declare(ptr %6, !671, !DIExpression(), !672)
    #dbg_declare(ptr %7, !673, !DIExpression(), !674)
    #dbg_declare(ptr %8, !675, !DIExpression(), !676)
    #dbg_declare(ptr %9, !677, !DIExpression(), !681)
    #dbg_declare(ptr %10, !682, !DIExpression(), !685)
    #dbg_declare(ptr %11, !686, !DIExpression(), !688)
    #dbg_declare(ptr %12, !689, !DIExpression(), !691)
  store i8 0, ptr %12, align 1, !dbg !691
  %13 = load i32, ptr %4, align 4, !dbg !692
  %14 = icmp sgt i32 %13, 1, !dbg !694
  br i1 %14, label %15, label %32, !dbg !694

15:                                               ; preds = %2
  store i32 1, ptr %6, align 4, !dbg !695
  br label %16, !dbg !698

16:                                               ; preds = %28, %15
  %17 = load i32, ptr %6, align 4, !dbg !699
  %18 = load i32, ptr %4, align 4, !dbg !701
  %19 = icmp slt i32 %17, %18, !dbg !702
  br i1 %19, label %20, label %31, !dbg !703

20:                                               ; preds = %16
  %21 = load ptr, ptr %5, align 8, !dbg !704
  %22 = getelementptr inbounds ptr, ptr %21, i64 1, !dbg !704
  %23 = load ptr, ptr %22, align 8, !dbg !704
  %24 = call i32 @strcmp(ptr noundef %23, ptr noundef @.str) #6, !dbg !707
  %25 = icmp ne i32 %24, 0, !dbg !707
  br i1 %25, label %27, label %26, !dbg !708

26:                                               ; preds = %20
  store i8 1, ptr %12, align 1, !dbg !709
  br label %31, !dbg !711

27:                                               ; preds = %20
  br label %28, !dbg !712

28:                                               ; preds = %27
  %29 = load i32, ptr %6, align 4, !dbg !713
  %30 = add nsw i32 %29, 1, !dbg !713
  store i32 %30, ptr %6, align 4, !dbg !713
  br label %16, !dbg !714, !llvm.loop !715

31:                                               ; preds = %26, %16
  br label %32, !dbg !717

32:                                               ; preds = %31, %2
  store i32 0, ptr %6, align 4, !dbg !718
  br label %33, !dbg !720

33:                                               ; preds = %66, %32
  %34 = load i32, ptr %6, align 4, !dbg !721
  %35 = icmp slt i32 %34, 20, !dbg !723
  br i1 %35, label %36, label %69, !dbg !724

36:                                               ; preds = %33
  %37 = getelementptr inbounds [2 x double], ptr %9, i64 0, i64 0, !dbg !725
  store double f0x4142B42C80000000, ptr %37, align 16, !dbg !727
  %38 = getelementptr inbounds [2 x double], ptr %9, i64 0, i64 1, !dbg !728
  store double 0.000000e+00, ptr %38, align 8, !dbg !729
  store i32 0, ptr %7, align 4, !dbg !730
  br label %39, !dbg !732

39:                                               ; preds = %62, %36
  %40 = load i32, ptr %7, align 4, !dbg !733
  %41 = icmp slt i32 %40, 36525, !dbg !735
  br i1 %41, label %42, label %65, !dbg !736

42:                                               ; preds = %39
  %43 = getelementptr inbounds [2 x double], ptr %9, i64 0, i64 0, !dbg !737
  %44 = load double, ptr %43, align 16, !dbg !739
  %45 = fadd double %44, 1.000000e+00, !dbg !739
  store double %45, ptr %43, align 16, !dbg !739
  store i32 0, ptr %8, align 4, !dbg !740
  br label %46, !dbg !742

46:                                               ; preds = %58, %42
  %47 = load i32, ptr %8, align 4, !dbg !743
  %48 = icmp slt i32 %47, 8, !dbg !745
  br i1 %48, label %49, label %61, !dbg !746

49:                                               ; preds = %46
  %50 = getelementptr inbounds [2 x double], ptr %9, i64 0, i64 0, !dbg !747
  %51 = load i32, ptr %8, align 4, !dbg !749
  %52 = getelementptr inbounds [2 x [3 x double]], ptr %10, i64 0, i64 0, !dbg !750
  call void @planetpv(ptr noundef %50, i32 noundef %51, ptr noundef %52), !dbg !751
  %53 = getelementptr inbounds [2 x [3 x double]], ptr %10, i64 0, i64 0, !dbg !752
  %54 = load i32, ptr %8, align 4, !dbg !753
  %55 = sext i32 %54 to i64, !dbg !754
  %56 = getelementptr inbounds [8 x [3 x double]], ptr %11, i64 0, i64 %55, !dbg !754
  %57 = getelementptr inbounds [3 x double], ptr %56, i64 0, i64 0, !dbg !754
  call void @radecdist(ptr noundef %53, ptr noundef %57), !dbg !755
  br label %58, !dbg !756

58:                                               ; preds = %49
  %59 = load i32, ptr %8, align 4, !dbg !757
  %60 = add nsw i32 %59, 1, !dbg !757
  store i32 %60, ptr %8, align 4, !dbg !757
  br label %46, !dbg !758, !llvm.loop !759

61:                                               ; preds = %46
  br label %62, !dbg !761

62:                                               ; preds = %61
  %63 = load i32, ptr %7, align 4, !dbg !762
  %64 = add nsw i32 %63, 1, !dbg !762
  store i32 %64, ptr %7, align 4, !dbg !762
  br label %39, !dbg !763, !llvm.loop !764

65:                                               ; preds = %39
  br label %66, !dbg !766

66:                                               ; preds = %65
  %67 = load i32, ptr %6, align 4, !dbg !767
  %68 = add nsw i32 %67, 1, !dbg !767
  store i32 %68, ptr %6, align 4, !dbg !767
  br label %33, !dbg !768, !llvm.loop !769

69:                                               ; preds = %33
  store i32 0, ptr %8, align 4, !dbg !771
  br label %70, !dbg !773

70:                                               ; preds = %90, %69
  %71 = load i32, ptr %8, align 4, !dbg !774
  %72 = icmp slt i32 %71, 8, !dbg !776
  br i1 %72, label %73, label %93, !dbg !777

73:                                               ; preds = %70
  %74 = load i32, ptr %8, align 4, !dbg !778
  %75 = sext i32 %74 to i64, !dbg !779
  %76 = getelementptr inbounds [8 x [3 x double]], ptr %11, i64 0, i64 %75, !dbg !779
  %77 = getelementptr inbounds [3 x double], ptr %76, i64 0, i64 0, !dbg !779
  %78 = load double, ptr %77, align 8, !dbg !779
  %79 = load i32, ptr %8, align 4, !dbg !780
  %80 = sext i32 %79 to i64, !dbg !781
  %81 = getelementptr inbounds [8 x [3 x double]], ptr %11, i64 0, i64 %80, !dbg !781
  %82 = getelementptr inbounds [3 x double], ptr %81, i64 0, i64 1, !dbg !781
  %83 = load double, ptr %82, align 8, !dbg !781
  %84 = load i32, ptr %8, align 4, !dbg !782
  %85 = sext i32 %84 to i64, !dbg !783
  %86 = getelementptr inbounds [8 x [3 x double]], ptr %11, i64 0, i64 %85, !dbg !783
  %87 = getelementptr inbounds [3 x double], ptr %86, i64 0, i64 2, !dbg !783
  %88 = load double, ptr %87, align 8, !dbg !783
  %89 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %78, double noundef %83, double noundef %88), !dbg !784
  br label %90, !dbg !784

90:                                               ; preds = %73
  %91 = load i32, ptr %8, align 4, !dbg !785
  %92 = add nsw i32 %91, 1, !dbg !785
  store i32 %92, ptr %8, align 4, !dbg !785
  br label %70, !dbg !786, !llvm.loop !787

93:                                               ; preds = %70
  %94 = load ptr, ptr @stdout, align 8, !dbg !789
  %95 = call i32 @fflush(ptr noundef %94), !dbg !790
  ret i32 0, !dbg !791
}

; Function Attrs: nounwind willreturn memory(read)
declare i32 @strcmp(ptr noundef, ptr noundef) #3

declare i32 @printf(ptr noundef, ...) #4

declare i32 @fflush(ptr noundef) #4

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nounwind willreturn memory(read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!79, !80, !81, !82, !83, !84}
!llvm.ident = !{!85}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 82, type: !46, isLocal: true, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/CoyoteBench/almabench.c", directory: ".", checksumkind: CSK_MD5, checksum: "8c96124de8fa74d25c5c5a3bc27b7eb5")
!4 = !{!5, !9, !11, !13, !15, !17, !19, !21, !23, !25, !27, !33, !37, !39, !0, !44, !50, !52, !54, !56, !58, !63, !67, !69, !71, !73, !75}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression(DW_OP_constu, 4618760256179416344, DW_OP_stack_value))
!6 = distinct !DIGlobalVariable(name: "TWOPI", scope: !2, file: !3, line: 42, type: !7, isLocal: true, isDefinition: true)
!7 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
!8 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression(DW_OP_constu, 4614256656552045848, DW_OP_stack_value))
!10 = distinct !DIGlobalVariable(name: "PI", scope: !2, file: !3, line: 38, type: !7, isLocal: true, isDefinition: true)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression(DW_OP_constu, 4702519064147263488, DW_OP_stack_value))
!12 = distinct !DIGlobalVariable(name: "J2000", scope: !2, file: !3, line: 39, type: !7, isLocal: true, isDefinition: true)
!13 = !DIGlobalVariableExpression(var: !14, expr: !DIExpression(DW_OP_constu, 4690018559684771840, DW_OP_stack_value))
!14 = distinct !DIGlobalVariable(name: "JMILLENIA", scope: !2, file: !3, line: 41, type: !7, isLocal: true, isDefinition: true)
!15 = !DIGlobalVariableExpression(var: !16, expr: !DIExpression(DW_OP_constu, 4527337695575248797, DW_OP_stack_value))
!16 = distinct !DIGlobalVariable(name: "A2R", scope: !2, file: !3, line: 43, type: !7, isLocal: true, isDefinition: true)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression(DW_OP_constu, 4580615388859381402, DW_OP_stack_value))
!18 = distinct !DIGlobalVariable(name: "GAUSSK", scope: !2, file: !3, line: 46, type: !7, isLocal: true, isDefinition: true)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression(DW_OP_constu, 4606439163290984179, DW_OP_stack_value))
!20 = distinct !DIGlobalVariable(name: "coseps", scope: !2, file: !3, line: 71, type: !7, isLocal: true, isDefinition: true)
!21 = !DIGlobalVariableExpression(var: !22, expr: !DIExpression(DW_OP_constu, 4600837336122831769, DW_OP_stack_value))
!22 = distinct !DIGlobalVariable(name: "sineps", scope: !2, file: !3, line: 70, type: !7, isLocal: true, isDefinition: true)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression(DW_OP_constu, 4615783660508851396, DW_OP_stack_value))
!24 = distinct !DIGlobalVariable(name: "R2H", scope: !2, file: !3, line: 44, type: !7, isLocal: true, isDefinition: true)
!25 = !DIGlobalVariableExpression(var: !26, expr: !DIExpression(DW_OP_constu, 4633260481411531256, DW_OP_stack_value))
!26 = distinct !DIGlobalVariable(name: "R2D", scope: !2, file: !3, line: 45, type: !7, isLocal: true, isDefinition: true)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(scope: null, file: !3, line: 351, type: !29, isLocal: true, isDefinition: true)
!29 = !DICompositeType(tag: DW_TAG_array_type, baseType: !30, size: 32, elements: !31)
!30 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!31 = !{!32}
!32 = !DISubrange(count: 4)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression(DW_OP_constu, 20, DW_OP_stack_value))
!34 = distinct !DIGlobalVariable(name: "TEST_LOOPS", scope: !2, file: !3, line: 59, type: !35, isLocal: true, isDefinition: true)
!35 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !36)
!36 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!37 = !DIGlobalVariableExpression(var: !38, expr: !DIExpression(DW_OP_constu, 36525, DW_OP_stack_value))
!38 = distinct !DIGlobalVariable(name: "TEST_LENGTH", scope: !2, file: !3, line: 66, type: !35, isLocal: true, isDefinition: true)
!39 = !DIGlobalVariableExpression(var: !40, expr: !DIExpression())
!40 = distinct !DIGlobalVariable(scope: null, file: !3, line: 380, type: !41, isLocal: true, isDefinition: true)
!41 = !DICompositeType(tag: DW_TAG_array_type, baseType: !30, size: 80, elements: !42)
!42 = !{!43}
!43 = !DISubrange(count: 10)
!44 = !DIGlobalVariableExpression(var: !45, expr: !DIExpression())
!45 = distinct !DIGlobalVariable(name: "dlm", scope: !2, file: !3, line: 92, type: !46, isLocal: true, isDefinition: true)
!46 = !DICompositeType(tag: DW_TAG_array_type, baseType: !7, size: 1536, elements: !47)
!47 = !{!48, !49}
!48 = !DISubrange(count: 8)
!49 = !DISubrange(count: 3)
!50 = !DIGlobalVariableExpression(var: !51, expr: !DIExpression())
!51 = distinct !DIGlobalVariable(name: "e", scope: !2, file: !3, line: 102, type: !46, isLocal: true, isDefinition: true)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(name: "pi", scope: !2, file: !3, line: 112, type: !46, isLocal: true, isDefinition: true)
!54 = !DIGlobalVariableExpression(var: !55, expr: !DIExpression())
!55 = distinct !DIGlobalVariable(name: "dinc", scope: !2, file: !3, line: 122, type: !46, isLocal: true, isDefinition: true)
!56 = !DIGlobalVariableExpression(var: !57, expr: !DIExpression())
!57 = distinct !DIGlobalVariable(name: "omega", scope: !2, file: !3, line: 132, type: !46, isLocal: true, isDefinition: true)
!58 = !DIGlobalVariableExpression(var: !59, expr: !DIExpression())
!59 = distinct !DIGlobalVariable(name: "kp", scope: !2, file: !3, line: 144, type: !60, isLocal: true, isDefinition: true)
!60 = !DICompositeType(tag: DW_TAG_array_type, baseType: !7, size: 4608, elements: !61)
!61 = !{!48, !62}
!62 = !DISubrange(count: 9)
!63 = !DIGlobalVariableExpression(var: !64, expr: !DIExpression())
!64 = distinct !DIGlobalVariable(name: "kq", scope: !2, file: !3, line: 176, type: !65, isLocal: true, isDefinition: true)
!65 = !DICompositeType(tag: DW_TAG_array_type, baseType: !7, size: 5120, elements: !66)
!66 = !{!48, !43}
!67 = !DIGlobalVariableExpression(var: !68, expr: !DIExpression())
!68 = distinct !DIGlobalVariable(name: "ca", scope: !2, file: !3, line: 154, type: !60, isLocal: true, isDefinition: true)
!69 = !DIGlobalVariableExpression(var: !70, expr: !DIExpression())
!70 = distinct !DIGlobalVariable(name: "sa", scope: !2, file: !3, line: 164, type: !60, isLocal: true, isDefinition: true)
!71 = !DIGlobalVariableExpression(var: !72, expr: !DIExpression())
!72 = distinct !DIGlobalVariable(name: "cl", scope: !2, file: !3, line: 186, type: !65, isLocal: true, isDefinition: true)
!73 = !DIGlobalVariableExpression(var: !74, expr: !DIExpression())
!74 = distinct !DIGlobalVariable(name: "sl", scope: !2, file: !3, line: 196, type: !65, isLocal: true, isDefinition: true)
!75 = !DIGlobalVariableExpression(var: !76, expr: !DIExpression())
!76 = distinct !DIGlobalVariable(name: "amas", scope: !2, file: !3, line: 73, type: !77, isLocal: true, isDefinition: true)
!77 = !DICompositeType(tag: DW_TAG_array_type, baseType: !7, size: 512, elements: !78)
!78 = !{!48}
!79 = !{i32 7, !"Dwarf Version", i32 5}
!80 = !{i32 2, !"Debug Info Version", i32 3}
!81 = !{i32 8, !"PIC Level", i32 2}
!82 = !{i32 7, !"PIE Level", i32 2}
!83 = !{i32 7, !"uwtable", i32 2}
!84 = !{i32 7, !"frame-pointer", i32 2}
!85 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!86 = distinct !DISubprogram(name: "anpm", scope: !3, file: !3, line: 208, type: !87, scopeLine: 209, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !89)
!87 = !DISubroutineType(types: !88)
!88 = !{!8, !8}
!89 = !{}
!90 = !DILocalVariable(name: "a", arg: 1, scope: !86, file: !3, line: 208, type: !8)
!91 = !DILocation(line: 208, column: 21, scope: !86)
!92 = !DILocalVariable(name: "w", scope: !86, file: !3, line: 210, type: !8)
!93 = !DILocation(line: 210, column: 12, scope: !86)
!94 = !DILocation(line: 210, column: 21, scope: !86)
!95 = !DILocation(line: 210, column: 16, scope: !86)
!96 = !DILocation(line: 212, column: 14, scope: !97)
!97 = distinct !DILexicalBlock(scope: !86, file: !3, line: 212, column: 9)
!98 = !DILocation(line: 212, column: 9, scope: !97)
!99 = !DILocation(line: 212, column: 17, scope: !97)
!100 = !DILocation(line: 213, column: 13, scope: !97)
!101 = !DILocation(line: 213, column: 19, scope: !97)
!102 = !DILocation(line: 213, column: 21, scope: !97)
!103 = !DILocation(line: 213, column: 18, scope: !97)
!104 = !DILocation(line: 213, column: 15, scope: !97)
!105 = !DILocation(line: 213, column: 11, scope: !97)
!106 = !DILocation(line: 213, column: 9, scope: !97)
!107 = !DILocation(line: 215, column: 12, scope: !86)
!108 = !DILocation(line: 215, column: 5, scope: !86)
!109 = distinct !DISubprogram(name: "planetpv", scope: !3, file: !3, line: 221, type: !110, scopeLine: 222, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !89)
!110 = !DISubroutineType(types: !111)
!111 = !{null, !112, !36, !113}
!112 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!113 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !114, size: 64)
!114 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 192, elements: !115)
!115 = !{!49}
!116 = !DILocalVariable(name: "epoch", arg: 1, scope: !109, file: !3, line: 221, type: !112)
!117 = !DILocation(line: 221, column: 23, scope: !109)
!118 = !DILocalVariable(name: "np", arg: 2, scope: !109, file: !3, line: 221, type: !36)
!119 = !DILocation(line: 221, column: 37, scope: !109)
!120 = !DILocalVariable(name: "pv", arg: 3, scope: !109, file: !3, line: 221, type: !113)
!121 = !DILocation(line: 221, column: 48, scope: !109)
!122 = !DILocalVariable(name: "i", scope: !109, file: !3, line: 224, type: !36)
!123 = !DILocation(line: 224, column: 9, scope: !109)
!124 = !DILocalVariable(name: "j", scope: !109, file: !3, line: 224, type: !36)
!125 = !DILocation(line: 224, column: 12, scope: !109)
!126 = !DILocalVariable(name: "k", scope: !109, file: !3, line: 224, type: !36)
!127 = !DILocation(line: 224, column: 15, scope: !109)
!128 = !DILocalVariable(name: "t", scope: !109, file: !3, line: 225, type: !8)
!129 = !DILocation(line: 225, column: 12, scope: !109)
!130 = !DILocalVariable(name: "da", scope: !109, file: !3, line: 225, type: !8)
!131 = !DILocation(line: 225, column: 15, scope: !109)
!132 = !DILocalVariable(name: "dl", scope: !109, file: !3, line: 225, type: !8)
!133 = !DILocation(line: 225, column: 19, scope: !109)
!134 = !DILocalVariable(name: "de", scope: !109, file: !3, line: 225, type: !8)
!135 = !DILocation(line: 225, column: 23, scope: !109)
!136 = !DILocalVariable(name: "dp", scope: !109, file: !3, line: 225, type: !8)
!137 = !DILocation(line: 225, column: 27, scope: !109)
!138 = !DILocalVariable(name: "di", scope: !109, file: !3, line: 225, type: !8)
!139 = !DILocation(line: 225, column: 31, scope: !109)
!140 = !DILocalVariable(name: "doh", scope: !109, file: !3, line: 225, type: !8)
!141 = !DILocation(line: 225, column: 35, scope: !109)
!142 = !DILocalVariable(name: "dmu", scope: !109, file: !3, line: 225, type: !8)
!143 = !DILocation(line: 225, column: 40, scope: !109)
!144 = !DILocalVariable(name: "arga", scope: !109, file: !3, line: 225, type: !8)
!145 = !DILocation(line: 225, column: 45, scope: !109)
!146 = !DILocalVariable(name: "argl", scope: !109, file: !3, line: 225, type: !8)
!147 = !DILocation(line: 225, column: 51, scope: !109)
!148 = !DILocalVariable(name: "am", scope: !109, file: !3, line: 225, type: !8)
!149 = !DILocation(line: 225, column: 57, scope: !109)
!150 = !DILocalVariable(name: "ae", scope: !109, file: !3, line: 226, type: !8)
!151 = !DILocation(line: 226, column: 12, scope: !109)
!152 = !DILocalVariable(name: "dae", scope: !109, file: !3, line: 226, type: !8)
!153 = !DILocation(line: 226, column: 16, scope: !109)
!154 = !DILocalVariable(name: "ae2", scope: !109, file: !3, line: 226, type: !8)
!155 = !DILocation(line: 226, column: 21, scope: !109)
!156 = !DILocalVariable(name: "at", scope: !109, file: !3, line: 226, type: !8)
!157 = !DILocation(line: 226, column: 26, scope: !109)
!158 = !DILocalVariable(name: "r", scope: !109, file: !3, line: 226, type: !8)
!159 = !DILocation(line: 226, column: 30, scope: !109)
!160 = !DILocalVariable(name: "v", scope: !109, file: !3, line: 226, type: !8)
!161 = !DILocation(line: 226, column: 33, scope: !109)
!162 = !DILocalVariable(name: "si2", scope: !109, file: !3, line: 226, type: !8)
!163 = !DILocation(line: 226, column: 36, scope: !109)
!164 = !DILocalVariable(name: "xq", scope: !109, file: !3, line: 226, type: !8)
!165 = !DILocation(line: 226, column: 41, scope: !109)
!166 = !DILocalVariable(name: "xp", scope: !109, file: !3, line: 226, type: !8)
!167 = !DILocation(line: 226, column: 45, scope: !109)
!168 = !DILocalVariable(name: "tl", scope: !109, file: !3, line: 226, type: !8)
!169 = !DILocation(line: 226, column: 49, scope: !109)
!170 = !DILocalVariable(name: "xsw", scope: !109, file: !3, line: 226, type: !8)
!171 = !DILocation(line: 226, column: 53, scope: !109)
!172 = !DILocalVariable(name: "xcw", scope: !109, file: !3, line: 227, type: !8)
!173 = !DILocation(line: 227, column: 12, scope: !109)
!174 = !DILocalVariable(name: "xm2", scope: !109, file: !3, line: 227, type: !8)
!175 = !DILocation(line: 227, column: 17, scope: !109)
!176 = !DILocalVariable(name: "xf", scope: !109, file: !3, line: 227, type: !8)
!177 = !DILocation(line: 227, column: 22, scope: !109)
!178 = !DILocalVariable(name: "ci2", scope: !109, file: !3, line: 227, type: !8)
!179 = !DILocation(line: 227, column: 26, scope: !109)
!180 = !DILocalVariable(name: "xms", scope: !109, file: !3, line: 227, type: !8)
!181 = !DILocation(line: 227, column: 31, scope: !109)
!182 = !DILocalVariable(name: "xmc", scope: !109, file: !3, line: 227, type: !8)
!183 = !DILocation(line: 227, column: 36, scope: !109)
!184 = !DILocalVariable(name: "xpxq2", scope: !109, file: !3, line: 227, type: !8)
!185 = !DILocation(line: 227, column: 41, scope: !109)
!186 = !DILocalVariable(name: "x", scope: !109, file: !3, line: 227, type: !8)
!187 = !DILocation(line: 227, column: 48, scope: !109)
!188 = !DILocalVariable(name: "y", scope: !109, file: !3, line: 227, type: !8)
!189 = !DILocation(line: 227, column: 51, scope: !109)
!190 = !DILocalVariable(name: "z", scope: !109, file: !3, line: 227, type: !8)
!191 = !DILocation(line: 227, column: 54, scope: !109)
!192 = !DILocation(line: 230, column: 11, scope: !109)
!193 = !DILocation(line: 230, column: 20, scope: !109)
!194 = !DILocation(line: 230, column: 31, scope: !109)
!195 = !DILocation(line: 230, column: 29, scope: !109)
!196 = !DILocation(line: 230, column: 41, scope: !109)
!197 = !DILocation(line: 230, column: 7, scope: !109)
!198 = !DILocation(line: 233, column: 13, scope: !109)
!199 = !DILocation(line: 233, column: 11, scope: !109)
!200 = !DILocation(line: 233, column: 25, scope: !109)
!201 = !DILocation(line: 233, column: 23, scope: !109)
!202 = !DILocation(line: 233, column: 36, scope: !109)
!203 = !DILocation(line: 233, column: 34, scope: !109)
!204 = !DILocation(line: 233, column: 45, scope: !109)
!205 = !DILocation(line: 233, column: 32, scope: !109)
!206 = !DILocation(line: 233, column: 51, scope: !109)
!207 = !DILocation(line: 233, column: 20, scope: !109)
!208 = !DILocation(line: 233, column: 9, scope: !109)
!209 = !DILocation(line: 234, column: 25, scope: !109)
!210 = !DILocation(line: 234, column: 21, scope: !109)
!211 = !DILocation(line: 234, column: 39, scope: !109)
!212 = !DILocation(line: 234, column: 35, scope: !109)
!213 = !DILocation(line: 234, column: 52, scope: !109)
!214 = !DILocation(line: 234, column: 48, scope: !109)
!215 = !DILocation(line: 234, column: 61, scope: !109)
!216 = !DILocation(line: 234, column: 46, scope: !109)
!217 = !DILocation(line: 234, column: 67, scope: !109)
!218 = !DILocation(line: 234, column: 65, scope: !109)
!219 = !DILocation(line: 234, column: 32, scope: !109)
!220 = !DILocation(line: 234, column: 71, scope: !109)
!221 = !DILocation(line: 234, column: 9, scope: !109)
!222 = !DILocation(line: 235, column: 13, scope: !109)
!223 = !DILocation(line: 235, column: 11, scope: !109)
!224 = !DILocation(line: 235, column: 25, scope: !109)
!225 = !DILocation(line: 235, column: 23, scope: !109)
!226 = !DILocation(line: 235, column: 36, scope: !109)
!227 = !DILocation(line: 235, column: 34, scope: !109)
!228 = !DILocation(line: 235, column: 45, scope: !109)
!229 = !DILocation(line: 235, column: 32, scope: !109)
!230 = !DILocation(line: 235, column: 51, scope: !109)
!231 = !DILocation(line: 235, column: 20, scope: !109)
!232 = !DILocation(line: 235, column: 9, scope: !109)
!233 = !DILocation(line: 236, column: 29, scope: !109)
!234 = !DILocation(line: 236, column: 26, scope: !109)
!235 = !DILocation(line: 236, column: 42, scope: !109)
!236 = !DILocation(line: 236, column: 39, scope: !109)
!237 = !DILocation(line: 236, column: 54, scope: !109)
!238 = !DILocation(line: 236, column: 51, scope: !109)
!239 = !DILocation(line: 236, column: 63, scope: !109)
!240 = !DILocation(line: 236, column: 49, scope: !109)
!241 = !DILocation(line: 236, column: 69, scope: !109)
!242 = !DILocation(line: 236, column: 67, scope: !109)
!243 = !DILocation(line: 236, column: 36, scope: !109)
!244 = !DILocation(line: 236, column: 73, scope: !109)
!245 = !DILocation(line: 236, column: 11, scope: !109)
!246 = !DILocation(line: 236, column: 9, scope: !109)
!247 = !DILocation(line: 237, column: 26, scope: !109)
!248 = !DILocation(line: 237, column: 21, scope: !109)
!249 = !DILocation(line: 237, column: 41, scope: !109)
!250 = !DILocation(line: 237, column: 36, scope: !109)
!251 = !DILocation(line: 237, column: 55, scope: !109)
!252 = !DILocation(line: 237, column: 50, scope: !109)
!253 = !DILocation(line: 237, column: 64, scope: !109)
!254 = !DILocation(line: 237, column: 48, scope: !109)
!255 = !DILocation(line: 237, column: 70, scope: !109)
!256 = !DILocation(line: 237, column: 68, scope: !109)
!257 = !DILocation(line: 237, column: 33, scope: !109)
!258 = !DILocation(line: 237, column: 74, scope: !109)
!259 = !DILocation(line: 237, column: 9, scope: !109)
!260 = !DILocation(line: 238, column: 32, scope: !109)
!261 = !DILocation(line: 238, column: 26, scope: !109)
!262 = !DILocation(line: 238, column: 48, scope: !109)
!263 = !DILocation(line: 238, column: 42, scope: !109)
!264 = !DILocation(line: 238, column: 63, scope: !109)
!265 = !DILocation(line: 238, column: 57, scope: !109)
!266 = !DILocation(line: 238, column: 72, scope: !109)
!267 = !DILocation(line: 238, column: 55, scope: !109)
!268 = !DILocation(line: 238, column: 78, scope: !109)
!269 = !DILocation(line: 238, column: 76, scope: !109)
!270 = !DILocation(line: 238, column: 39, scope: !109)
!271 = !DILocation(line: 238, column: 82, scope: !109)
!272 = !DILocation(line: 238, column: 11, scope: !109)
!273 = !DILocation(line: 238, column: 9, scope: !109)
!274 = !DILocation(line: 241, column: 24, scope: !109)
!275 = !DILocation(line: 241, column: 22, scope: !109)
!276 = !DILocation(line: 241, column: 9, scope: !109)
!277 = !DILocation(line: 243, column: 12, scope: !278)
!278 = distinct !DILexicalBlock(scope: !109, file: !3, line: 243, column: 5)
!279 = !DILocation(line: 243, column: 10, scope: !278)
!280 = !DILocation(line: 243, column: 17, scope: !281)
!281 = distinct !DILexicalBlock(scope: !278, file: !3, line: 243, column: 5)
!282 = !DILocation(line: 243, column: 19, scope: !281)
!283 = !DILocation(line: 243, column: 5, scope: !278)
!284 = !DILocation(line: 245, column: 19, scope: !285)
!285 = distinct !DILexicalBlock(scope: !281, file: !3, line: 244, column: 5)
!286 = !DILocation(line: 245, column: 16, scope: !285)
!287 = !DILocation(line: 245, column: 23, scope: !285)
!288 = !DILocation(line: 245, column: 28, scope: !285)
!289 = !DILocation(line: 245, column: 26, scope: !285)
!290 = !DILocation(line: 245, column: 14, scope: !285)
!291 = !DILocation(line: 246, column: 19, scope: !285)
!292 = !DILocation(line: 246, column: 16, scope: !285)
!293 = !DILocation(line: 246, column: 23, scope: !285)
!294 = !DILocation(line: 246, column: 28, scope: !285)
!295 = !DILocation(line: 246, column: 26, scope: !285)
!296 = !DILocation(line: 246, column: 14, scope: !285)
!297 = !DILocation(line: 247, column: 16, scope: !285)
!298 = !DILocation(line: 247, column: 25, scope: !285)
!299 = !DILocation(line: 247, column: 22, scope: !285)
!300 = !DILocation(line: 247, column: 29, scope: !285)
!301 = !DILocation(line: 247, column: 38, scope: !285)
!302 = !DILocation(line: 247, column: 34, scope: !285)
!303 = !DILocation(line: 247, column: 49, scope: !285)
!304 = !DILocation(line: 247, column: 46, scope: !285)
!305 = !DILocation(line: 247, column: 53, scope: !285)
!306 = !DILocation(line: 247, column: 62, scope: !285)
!307 = !DILocation(line: 247, column: 58, scope: !285)
!308 = !DILocation(line: 247, column: 56, scope: !285)
!309 = !DILocation(line: 247, column: 44, scope: !285)
!310 = !DILocation(line: 247, column: 19, scope: !285)
!311 = !DILocation(line: 247, column: 14, scope: !285)
!312 = !DILocation(line: 248, column: 16, scope: !285)
!313 = !DILocation(line: 248, column: 25, scope: !285)
!314 = !DILocation(line: 248, column: 22, scope: !285)
!315 = !DILocation(line: 248, column: 29, scope: !285)
!316 = !DILocation(line: 248, column: 38, scope: !285)
!317 = !DILocation(line: 248, column: 34, scope: !285)
!318 = !DILocation(line: 248, column: 49, scope: !285)
!319 = !DILocation(line: 248, column: 46, scope: !285)
!320 = !DILocation(line: 248, column: 53, scope: !285)
!321 = !DILocation(line: 248, column: 62, scope: !285)
!322 = !DILocation(line: 248, column: 58, scope: !285)
!323 = !DILocation(line: 248, column: 56, scope: !285)
!324 = !DILocation(line: 248, column: 44, scope: !285)
!325 = !DILocation(line: 248, column: 19, scope: !285)
!326 = !DILocation(line: 248, column: 14, scope: !285)
!327 = !DILocation(line: 249, column: 5, scope: !285)
!328 = !DILocation(line: 243, column: 24, scope: !281)
!329 = !DILocation(line: 243, column: 5, scope: !281)
!330 = distinct !{!330, !283, !331, !332}
!331 = !DILocation(line: 249, column: 5, scope: !278)
!332 = !{!"llvm.loop.mustprogress"}
!333 = !DILocation(line: 251, column: 15, scope: !109)
!334 = !DILocation(line: 251, column: 12, scope: !109)
!335 = !DILocation(line: 251, column: 24, scope: !109)
!336 = !DILocation(line: 251, column: 22, scope: !109)
!337 = !DILocation(line: 251, column: 10, scope: !109)
!338 = !DILocation(line: 252, column: 12, scope: !109)
!339 = !DILocation(line: 252, column: 17, scope: !109)
!340 = !DILocation(line: 252, column: 25, scope: !109)
!341 = !DILocation(line: 252, column: 22, scope: !109)
!342 = !DILocation(line: 252, column: 38, scope: !109)
!343 = !DILocation(line: 252, column: 34, scope: !109)
!344 = !DILocation(line: 252, column: 49, scope: !109)
!345 = !DILocation(line: 252, column: 46, scope: !109)
!346 = !DILocation(line: 252, column: 62, scope: !109)
!347 = !DILocation(line: 252, column: 58, scope: !109)
!348 = !DILocation(line: 252, column: 56, scope: !109)
!349 = !DILocation(line: 252, column: 44, scope: !109)
!350 = !DILocation(line: 252, column: 19, scope: !109)
!351 = !DILocation(line: 252, column: 15, scope: !109)
!352 = !DILocation(line: 252, column: 10, scope: !109)
!353 = !DILocation(line: 254, column: 12, scope: !354)
!354 = distinct !DILexicalBlock(scope: !109, file: !3, line: 254, column: 5)
!355 = !DILocation(line: 254, column: 10, scope: !354)
!356 = !DILocation(line: 254, column: 17, scope: !357)
!357 = distinct !DILexicalBlock(scope: !354, file: !3, line: 254, column: 5)
!358 = !DILocation(line: 254, column: 19, scope: !357)
!359 = !DILocation(line: 254, column: 5, scope: !354)
!360 = !DILocation(line: 256, column: 19, scope: !361)
!361 = distinct !DILexicalBlock(scope: !357, file: !3, line: 255, column: 5)
!362 = !DILocation(line: 256, column: 16, scope: !361)
!363 = !DILocation(line: 256, column: 23, scope: !361)
!364 = !DILocation(line: 256, column: 28, scope: !361)
!365 = !DILocation(line: 256, column: 26, scope: !361)
!366 = !DILocation(line: 256, column: 14, scope: !361)
!367 = !DILocation(line: 257, column: 16, scope: !361)
!368 = !DILocation(line: 257, column: 21, scope: !361)
!369 = !DILocation(line: 257, column: 30, scope: !361)
!370 = !DILocation(line: 257, column: 27, scope: !361)
!371 = !DILocation(line: 257, column: 34, scope: !361)
!372 = !DILocation(line: 257, column: 43, scope: !361)
!373 = !DILocation(line: 257, column: 39, scope: !361)
!374 = !DILocation(line: 257, column: 54, scope: !361)
!375 = !DILocation(line: 257, column: 51, scope: !361)
!376 = !DILocation(line: 257, column: 58, scope: !361)
!377 = !DILocation(line: 257, column: 67, scope: !361)
!378 = !DILocation(line: 257, column: 63, scope: !361)
!379 = !DILocation(line: 257, column: 61, scope: !361)
!380 = !DILocation(line: 257, column: 49, scope: !361)
!381 = !DILocation(line: 257, column: 23, scope: !361)
!382 = !DILocation(line: 257, column: 19, scope: !361)
!383 = !DILocation(line: 257, column: 14, scope: !361)
!384 = !DILocation(line: 258, column: 5, scope: !361)
!385 = !DILocation(line: 254, column: 25, scope: !357)
!386 = !DILocation(line: 254, column: 5, scope: !357)
!387 = distinct !{!387, !359, !388, !332}
!388 = !DILocation(line: 258, column: 5, scope: !354)
!389 = !DILocation(line: 260, column: 15, scope: !109)
!390 = !DILocation(line: 260, column: 10, scope: !109)
!391 = !DILocation(line: 260, column: 8, scope: !109)
!392 = !DILocation(line: 263, column: 10, scope: !109)
!393 = !DILocation(line: 263, column: 15, scope: !109)
!394 = !DILocation(line: 263, column: 13, scope: !109)
!395 = !DILocation(line: 263, column: 8, scope: !109)
!396 = !DILocation(line: 264, column: 10, scope: !109)
!397 = !DILocation(line: 264, column: 15, scope: !109)
!398 = !DILocation(line: 264, column: 24, scope: !109)
!399 = !DILocation(line: 264, column: 20, scope: !109)
!400 = !DILocation(line: 264, column: 13, scope: !109)
!401 = !DILocation(line: 264, column: 8, scope: !109)
!402 = !DILocation(line: 265, column: 8, scope: !109)
!403 = !DILocation(line: 267, column: 5, scope: !109)
!404 = !DILocation(line: 269, column: 16, scope: !405)
!405 = distinct !DILexicalBlock(scope: !109, file: !3, line: 268, column: 5)
!406 = !DILocation(line: 269, column: 21, scope: !405)
!407 = !DILocation(line: 269, column: 19, scope: !405)
!408 = !DILocation(line: 269, column: 26, scope: !405)
!409 = !DILocation(line: 269, column: 35, scope: !405)
!410 = !DILocation(line: 269, column: 31, scope: !405)
!411 = !DILocation(line: 269, column: 24, scope: !405)
!412 = !DILocation(line: 269, column: 49, scope: !405)
!413 = !DILocation(line: 269, column: 58, scope: !405)
!414 = !DILocation(line: 269, column: 54, scope: !405)
!415 = !DILocation(line: 269, column: 47, scope: !405)
!416 = !DILocation(line: 269, column: 40, scope: !405)
!417 = !DILocation(line: 269, column: 13, scope: !405)
!418 = !DILocation(line: 270, column: 15, scope: !405)
!419 = !DILocation(line: 270, column: 20, scope: !405)
!420 = !DILocation(line: 270, column: 18, scope: !405)
!421 = !DILocation(line: 270, column: 13, scope: !405)
!422 = !DILocation(line: 271, column: 15, scope: !405)
!423 = !DILocation(line: 271, column: 17, scope: !405)
!424 = !DILocation(line: 271, column: 13, scope: !405)
!425 = !DILocation(line: 273, column: 14, scope: !426)
!426 = distinct !DILexicalBlock(scope: !405, file: !3, line: 273, column: 13)
!427 = !DILocation(line: 273, column: 16, scope: !426)
!428 = !DILocation(line: 273, column: 23, scope: !426)
!429 = !DILocation(line: 273, column: 32, scope: !426)
!430 = !DILocation(line: 273, column: 27, scope: !426)
!431 = !DILocation(line: 273, column: 37, scope: !426)
!432 = !DILocation(line: 274, column: 13, scope: !426)
!433 = distinct !{!433, !403, !434}
!434 = !DILocation(line: 275, column: 5, scope: !109)
!435 = !DILocation(line: 278, column: 11, scope: !109)
!436 = !DILocation(line: 278, column: 14, scope: !109)
!437 = !DILocation(line: 278, column: 9, scope: !109)
!438 = !DILocation(line: 279, column: 35, scope: !109)
!439 = !DILocation(line: 279, column: 33, scope: !109)
!440 = !DILocation(line: 279, column: 46, scope: !109)
!441 = !DILocation(line: 279, column: 44, scope: !109)
!442 = !DILocation(line: 279, column: 38, scope: !109)
!443 = !DILocation(line: 279, column: 23, scope: !109)
!444 = !DILocation(line: 279, column: 57, scope: !109)
!445 = !DILocation(line: 279, column: 53, scope: !109)
!446 = !DILocation(line: 279, column: 51, scope: !109)
!447 = !DILocation(line: 279, column: 67, scope: !109)
!448 = !DILocation(line: 279, column: 63, scope: !109)
!449 = !DILocation(line: 279, column: 17, scope: !109)
!450 = !DILocation(line: 279, column: 15, scope: !109)
!451 = !DILocation(line: 279, column: 9, scope: !109)
!452 = !DILocation(line: 282, column: 9, scope: !109)
!453 = !DILocation(line: 282, column: 21, scope: !109)
!454 = !DILocation(line: 282, column: 30, scope: !109)
!455 = !DILocation(line: 282, column: 26, scope: !109)
!456 = !DILocation(line: 282, column: 19, scope: !109)
!457 = !DILocation(line: 282, column: 12, scope: !109)
!458 = !DILocation(line: 282, column: 7, scope: !109)
!459 = !DILocation(line: 283, column: 41, scope: !109)
!460 = !DILocation(line: 283, column: 36, scope: !109)
!461 = !DILocation(line: 283, column: 34, scope: !109)
!462 = !DILocation(line: 283, column: 28, scope: !109)
!463 = !DILocation(line: 283, column: 50, scope: !109)
!464 = !DILocation(line: 283, column: 55, scope: !109)
!465 = !DILocation(line: 283, column: 53, scope: !109)
!466 = !DILocation(line: 283, column: 60, scope: !109)
!467 = !DILocation(line: 283, column: 58, scope: !109)
!468 = !DILocation(line: 283, column: 47, scope: !109)
!469 = !DILocation(line: 283, column: 18, scope: !109)
!470 = !DILocation(line: 283, column: 16, scope: !109)
!471 = !DILocation(line: 283, column: 7, scope: !109)
!472 = !DILocation(line: 285, column: 17, scope: !109)
!473 = !DILocation(line: 285, column: 20, scope: !109)
!474 = !DILocation(line: 285, column: 13, scope: !109)
!475 = !DILocation(line: 285, column: 11, scope: !109)
!476 = !DILocation(line: 286, column: 13, scope: !109)
!477 = !DILocation(line: 286, column: 23, scope: !109)
!478 = !DILocation(line: 286, column: 19, scope: !109)
!479 = !DILocation(line: 286, column: 17, scope: !109)
!480 = !DILocation(line: 286, column: 11, scope: !109)
!481 = !DILocation(line: 287, column: 13, scope: !109)
!482 = !DILocation(line: 287, column: 23, scope: !109)
!483 = !DILocation(line: 287, column: 19, scope: !109)
!484 = !DILocation(line: 287, column: 17, scope: !109)
!485 = !DILocation(line: 287, column: 11, scope: !109)
!486 = !DILocation(line: 288, column: 13, scope: !109)
!487 = !DILocation(line: 288, column: 18, scope: !109)
!488 = !DILocation(line: 288, column: 16, scope: !109)
!489 = !DILocation(line: 288, column: 11, scope: !109)
!490 = !DILocation(line: 289, column: 17, scope: !109)
!491 = !DILocation(line: 289, column: 13, scope: !109)
!492 = !DILocation(line: 289, column: 11, scope: !109)
!493 = !DILocation(line: 290, column: 17, scope: !109)
!494 = !DILocation(line: 290, column: 13, scope: !109)
!495 = !DILocation(line: 290, column: 11, scope: !109)
!496 = !DILocation(line: 291, column: 20, scope: !109)
!497 = !DILocation(line: 291, column: 25, scope: !109)
!498 = !DILocation(line: 291, column: 31, scope: !109)
!499 = !DILocation(line: 291, column: 36, scope: !109)
!500 = !DILocation(line: 291, column: 34, scope: !109)
!501 = !DILocation(line: 291, column: 29, scope: !109)
!502 = !DILocation(line: 291, column: 17, scope: !109)
!503 = !DILocation(line: 291, column: 11, scope: !109)
!504 = !DILocation(line: 292, column: 13, scope: !109)
!505 = !DILocation(line: 292, column: 29, scope: !109)
!506 = !DILocation(line: 292, column: 32, scope: !109)
!507 = !DILocation(line: 292, column: 27, scope: !109)
!508 = !DILocation(line: 292, column: 18, scope: !109)
!509 = !DILocation(line: 292, column: 16, scope: !109)
!510 = !DILocation(line: 292, column: 11, scope: !109)
!511 = !DILocation(line: 293, column: 17, scope: !109)
!512 = !DILocation(line: 293, column: 20, scope: !109)
!513 = !DILocation(line: 293, column: 13, scope: !109)
!514 = !DILocation(line: 293, column: 11, scope: !109)
!515 = !DILocation(line: 294, column: 14, scope: !109)
!516 = !DILocation(line: 294, column: 23, scope: !109)
!517 = !DILocation(line: 294, column: 19, scope: !109)
!518 = !DILocation(line: 294, column: 29, scope: !109)
!519 = !DILocation(line: 294, column: 27, scope: !109)
!520 = !DILocation(line: 294, column: 36, scope: !109)
!521 = !DILocation(line: 294, column: 34, scope: !109)
!522 = !DILocation(line: 294, column: 11, scope: !109)
!523 = !DILocation(line: 295, column: 14, scope: !109)
!524 = !DILocation(line: 295, column: 23, scope: !109)
!525 = !DILocation(line: 295, column: 19, scope: !109)
!526 = !DILocation(line: 295, column: 29, scope: !109)
!527 = !DILocation(line: 295, column: 27, scope: !109)
!528 = !DILocation(line: 295, column: 36, scope: !109)
!529 = !DILocation(line: 295, column: 34, scope: !109)
!530 = !DILocation(line: 295, column: 11, scope: !109)
!531 = !DILocation(line: 296, column: 19, scope: !109)
!532 = !DILocation(line: 296, column: 17, scope: !109)
!533 = !DILocation(line: 296, column: 24, scope: !109)
!534 = !DILocation(line: 296, column: 22, scope: !109)
!535 = !DILocation(line: 296, column: 11, scope: !109)
!536 = !DILocation(line: 299, column: 9, scope: !109)
!537 = !DILocation(line: 299, column: 14, scope: !109)
!538 = !DILocation(line: 299, column: 20, scope: !109)
!539 = !DILocation(line: 299, column: 26, scope: !109)
!540 = !DILocation(line: 299, column: 18, scope: !109)
!541 = !DILocation(line: 299, column: 11, scope: !109)
!542 = !DILocation(line: 299, column: 7, scope: !109)
!543 = !DILocation(line: 300, column: 9, scope: !109)
!544 = !DILocation(line: 300, column: 14, scope: !109)
!545 = !DILocation(line: 300, column: 20, scope: !109)
!546 = !DILocation(line: 300, column: 26, scope: !109)
!547 = !DILocation(line: 300, column: 18, scope: !109)
!548 = !DILocation(line: 300, column: 11, scope: !109)
!549 = !DILocation(line: 300, column: 7, scope: !109)
!550 = !DILocation(line: 301, column: 9, scope: !109)
!551 = !DILocation(line: 301, column: 15, scope: !109)
!552 = !DILocation(line: 301, column: 14, scope: !109)
!553 = !DILocation(line: 301, column: 21, scope: !109)
!554 = !DILocation(line: 301, column: 19, scope: !109)
!555 = !DILocation(line: 301, column: 11, scope: !109)
!556 = !DILocation(line: 301, column: 7, scope: !109)
!557 = !DILocation(line: 304, column: 16, scope: !109)
!558 = !DILocation(line: 304, column: 5, scope: !109)
!559 = !DILocation(line: 304, column: 14, scope: !109)
!560 = !DILocation(line: 305, column: 16, scope: !109)
!561 = !DILocation(line: 305, column: 29, scope: !109)
!562 = !DILocation(line: 305, column: 31, scope: !109)
!563 = !DILocation(line: 305, column: 27, scope: !109)
!564 = !DILocation(line: 305, column: 5, scope: !109)
!565 = !DILocation(line: 305, column: 14, scope: !109)
!566 = !DILocation(line: 306, column: 16, scope: !109)
!567 = !DILocation(line: 306, column: 29, scope: !109)
!568 = !DILocation(line: 306, column: 31, scope: !109)
!569 = !DILocation(line: 306, column: 27, scope: !109)
!570 = !DILocation(line: 306, column: 5, scope: !109)
!571 = !DILocation(line: 306, column: 14, scope: !109)
!572 = !DILocation(line: 309, column: 9, scope: !109)
!573 = !DILocation(line: 309, column: 28, scope: !109)
!574 = !DILocation(line: 309, column: 26, scope: !109)
!575 = !DILocation(line: 309, column: 33, scope: !109)
!576 = !DILocation(line: 309, column: 20, scope: !109)
!577 = !DILocation(line: 309, column: 39, scope: !109)
!578 = !DILocation(line: 309, column: 45, scope: !109)
!579 = !DILocation(line: 309, column: 53, scope: !109)
!580 = !DILocation(line: 309, column: 51, scope: !109)
!581 = !DILocation(line: 309, column: 43, scope: !109)
!582 = !DILocation(line: 309, column: 11, scope: !109)
!583 = !DILocation(line: 309, column: 7, scope: !109)
!584 = !DILocation(line: 310, column: 9, scope: !109)
!585 = !DILocation(line: 310, column: 28, scope: !109)
!586 = !DILocation(line: 310, column: 26, scope: !109)
!587 = !DILocation(line: 310, column: 33, scope: !109)
!588 = !DILocation(line: 310, column: 20, scope: !109)
!589 = !DILocation(line: 310, column: 40, scope: !109)
!590 = !DILocation(line: 310, column: 46, scope: !109)
!591 = !DILocation(line: 310, column: 54, scope: !109)
!592 = !DILocation(line: 310, column: 52, scope: !109)
!593 = !DILocation(line: 310, column: 44, scope: !109)
!594 = !DILocation(line: 310, column: 11, scope: !109)
!595 = !DILocation(line: 310, column: 7, scope: !109)
!596 = !DILocation(line: 311, column: 9, scope: !109)
!597 = !DILocation(line: 311, column: 20, scope: !109)
!598 = !DILocation(line: 311, column: 18, scope: !109)
!599 = !DILocation(line: 311, column: 27, scope: !109)
!600 = !DILocation(line: 311, column: 32, scope: !109)
!601 = !DILocation(line: 311, column: 38, scope: !109)
!602 = !DILocation(line: 311, column: 43, scope: !109)
!603 = !DILocation(line: 311, column: 41, scope: !109)
!604 = !DILocation(line: 311, column: 36, scope: !109)
!605 = !DILocation(line: 311, column: 24, scope: !109)
!606 = !DILocation(line: 311, column: 11, scope: !109)
!607 = !DILocation(line: 311, column: 7, scope: !109)
!608 = !DILocation(line: 314, column: 16, scope: !109)
!609 = !DILocation(line: 314, column: 5, scope: !109)
!610 = !DILocation(line: 314, column: 14, scope: !109)
!611 = !DILocation(line: 315, column: 16, scope: !109)
!612 = !DILocation(line: 315, column: 29, scope: !109)
!613 = !DILocation(line: 315, column: 31, scope: !109)
!614 = !DILocation(line: 315, column: 27, scope: !109)
!615 = !DILocation(line: 315, column: 5, scope: !109)
!616 = !DILocation(line: 315, column: 14, scope: !109)
!617 = !DILocation(line: 316, column: 16, scope: !109)
!618 = !DILocation(line: 316, column: 29, scope: !109)
!619 = !DILocation(line: 316, column: 31, scope: !109)
!620 = !DILocation(line: 316, column: 27, scope: !109)
!621 = !DILocation(line: 316, column: 5, scope: !109)
!622 = !DILocation(line: 316, column: 14, scope: !109)
!623 = !DILocation(line: 317, column: 1, scope: !109)
!624 = distinct !DISubprogram(name: "radecdist", scope: !3, file: !3, line: 322, type: !625, scopeLine: 323, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !89)
!625 = !DISubroutineType(types: !626)
!626 = !{null, !113, !112}
!627 = !DILocalVariable(name: "state", arg: 1, scope: !624, file: !3, line: 322, type: !113)
!628 = !DILocation(line: 322, column: 23, scope: !624)
!629 = !DILocalVariable(name: "rdd", arg: 2, scope: !624, file: !3, line: 322, type: !112)
!630 = !DILocation(line: 322, column: 43, scope: !624)
!631 = !DILocation(line: 325, column: 19, scope: !624)
!632 = !DILocation(line: 325, column: 33, scope: !624)
!633 = !DILocation(line: 325, column: 47, scope: !624)
!634 = !DILocation(line: 325, column: 61, scope: !624)
!635 = !DILocation(line: 325, column: 59, scope: !624)
!636 = !DILocation(line: 325, column: 45, scope: !624)
!637 = !DILocation(line: 325, column: 75, scope: !624)
!638 = !DILocation(line: 325, column: 89, scope: !624)
!639 = !DILocation(line: 325, column: 73, scope: !624)
!640 = !DILocation(line: 325, column: 14, scope: !624)
!641 = !DILocation(line: 325, column: 5, scope: !624)
!642 = !DILocation(line: 325, column: 12, scope: !624)
!643 = !DILocation(line: 328, column: 20, scope: !624)
!644 = !DILocation(line: 328, column: 33, scope: !624)
!645 = !DILocation(line: 328, column: 14, scope: !624)
!646 = !DILocation(line: 328, column: 46, scope: !624)
!647 = !DILocation(line: 328, column: 5, scope: !624)
!648 = !DILocation(line: 328, column: 12, scope: !624)
!649 = !DILocation(line: 329, column: 9, scope: !650)
!650 = distinct !DILexicalBlock(scope: !624, file: !3, line: 329, column: 9)
!651 = !DILocation(line: 329, column: 16, scope: !650)
!652 = !DILocation(line: 329, column: 23, scope: !650)
!653 = !DILocation(line: 329, column: 30, scope: !650)
!654 = !DILocation(line: 332, column: 19, scope: !624)
!655 = !DILocation(line: 332, column: 33, scope: !624)
!656 = !DILocation(line: 332, column: 31, scope: !624)
!657 = !DILocation(line: 332, column: 14, scope: !624)
!658 = !DILocation(line: 332, column: 41, scope: !624)
!659 = !DILocation(line: 332, column: 5, scope: !624)
!660 = !DILocation(line: 332, column: 12, scope: !624)
!661 = !DILocation(line: 333, column: 1, scope: !624)
!662 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 338, type: !663, scopeLine: 339, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !89)
!663 = !DISubroutineType(types: !664)
!664 = !{!36, !36, !665}
!665 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !666, size: 64)
!666 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !30, size: 64)
!667 = !DILocalVariable(name: "argc", arg: 1, scope: !662, file: !3, line: 338, type: !36)
!668 = !DILocation(line: 338, column: 14, scope: !662)
!669 = !DILocalVariable(name: "argv", arg: 2, scope: !662, file: !3, line: 338, type: !665)
!670 = !DILocation(line: 338, column: 28, scope: !662)
!671 = !DILocalVariable(name: "i", scope: !662, file: !3, line: 340, type: !36)
!672 = !DILocation(line: 340, column: 9, scope: !662)
!673 = !DILocalVariable(name: "n", scope: !662, file: !3, line: 340, type: !36)
!674 = !DILocation(line: 340, column: 12, scope: !662)
!675 = !DILocalVariable(name: "p", scope: !662, file: !3, line: 340, type: !36)
!676 = !DILocation(line: 340, column: 15, scope: !662)
!677 = !DILocalVariable(name: "jd", scope: !662, file: !3, line: 341, type: !678)
!678 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 128, elements: !679)
!679 = !{!680}
!680 = !DISubrange(count: 2)
!681 = !DILocation(line: 341, column: 12, scope: !662)
!682 = !DILocalVariable(name: "pv", scope: !662, file: !3, line: 342, type: !683)
!683 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 384, elements: !684)
!684 = !{!680, !49}
!685 = !DILocation(line: 342, column: 12, scope: !662)
!686 = !DILocalVariable(name: "position", scope: !662, file: !3, line: 343, type: !687)
!687 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 1536, elements: !47)
!688 = !DILocation(line: 343, column: 12, scope: !662)
!689 = !DILocalVariable(name: "ga_testing", scope: !662, file: !3, line: 344, type: !690)
!690 = !DIBasicType(name: "_Bool", size: 8, encoding: DW_ATE_boolean)
!691 = !DILocation(line: 344, column: 12, scope: !662)
!692 = !DILocation(line: 347, column: 9, scope: !693)
!693 = distinct !DILexicalBlock(scope: !662, file: !3, line: 347, column: 9)
!694 = !DILocation(line: 347, column: 14, scope: !693)
!695 = !DILocation(line: 349, column: 16, scope: !696)
!696 = distinct !DILexicalBlock(scope: !697, file: !3, line: 349, column: 9)
!697 = distinct !DILexicalBlock(scope: !693, file: !3, line: 348, column: 5)
!698 = !DILocation(line: 349, column: 14, scope: !696)
!699 = !DILocation(line: 349, column: 21, scope: !700)
!700 = distinct !DILexicalBlock(scope: !696, file: !3, line: 349, column: 9)
!701 = !DILocation(line: 349, column: 25, scope: !700)
!702 = !DILocation(line: 349, column: 23, scope: !700)
!703 = !DILocation(line: 349, column: 9, scope: !696)
!704 = !DILocation(line: 351, column: 25, scope: !705)
!705 = distinct !DILexicalBlock(scope: !706, file: !3, line: 351, column: 17)
!706 = distinct !DILexicalBlock(scope: !700, file: !3, line: 350, column: 9)
!707 = !DILocation(line: 351, column: 18, scope: !705)
!708 = !DILocation(line: 351, column: 17, scope: !705)
!709 = !DILocation(line: 353, column: 28, scope: !710)
!710 = distinct !DILexicalBlock(scope: !705, file: !3, line: 352, column: 13)
!711 = !DILocation(line: 354, column: 17, scope: !710)
!712 = !DILocation(line: 356, column: 9, scope: !706)
!713 = !DILocation(line: 349, column: 31, scope: !700)
!714 = !DILocation(line: 349, column: 9, scope: !700)
!715 = distinct !{!715, !703, !716, !332}
!716 = !DILocation(line: 356, column: 9, scope: !696)
!717 = !DILocation(line: 357, column: 5, scope: !697)
!718 = !DILocation(line: 362, column: 12, scope: !719)
!719 = distinct !DILexicalBlock(scope: !662, file: !3, line: 362, column: 5)
!720 = !DILocation(line: 362, column: 10, scope: !719)
!721 = !DILocation(line: 362, column: 17, scope: !722)
!722 = distinct !DILexicalBlock(scope: !719, file: !3, line: 362, column: 5)
!723 = !DILocation(line: 362, column: 19, scope: !722)
!724 = !DILocation(line: 362, column: 5, scope: !719)
!725 = !DILocation(line: 364, column: 9, scope: !726)
!726 = distinct !DILexicalBlock(scope: !722, file: !3, line: 363, column: 5)
!727 = !DILocation(line: 364, column: 15, scope: !726)
!728 = !DILocation(line: 365, column: 9, scope: !726)
!729 = !DILocation(line: 365, column: 15, scope: !726)
!730 = !DILocation(line: 367, column: 16, scope: !731)
!731 = distinct !DILexicalBlock(scope: !726, file: !3, line: 367, column: 9)
!732 = !DILocation(line: 367, column: 14, scope: !731)
!733 = !DILocation(line: 367, column: 21, scope: !734)
!734 = distinct !DILexicalBlock(scope: !731, file: !3, line: 367, column: 9)
!735 = !DILocation(line: 367, column: 23, scope: !734)
!736 = !DILocation(line: 367, column: 9, scope: !731)
!737 = !DILocation(line: 369, column: 13, scope: !738)
!738 = distinct !DILexicalBlock(scope: !734, file: !3, line: 368, column: 9)
!739 = !DILocation(line: 369, column: 19, scope: !738)
!740 = !DILocation(line: 371, column: 20, scope: !741)
!741 = distinct !DILexicalBlock(scope: !738, file: !3, line: 371, column: 13)
!742 = !DILocation(line: 371, column: 18, scope: !741)
!743 = !DILocation(line: 371, column: 25, scope: !744)
!744 = distinct !DILexicalBlock(scope: !741, file: !3, line: 371, column: 13)
!745 = !DILocation(line: 371, column: 27, scope: !744)
!746 = !DILocation(line: 371, column: 13, scope: !741)
!747 = !DILocation(line: 373, column: 26, scope: !748)
!748 = distinct !DILexicalBlock(scope: !744, file: !3, line: 372, column: 13)
!749 = !DILocation(line: 373, column: 29, scope: !748)
!750 = !DILocation(line: 373, column: 31, scope: !748)
!751 = !DILocation(line: 373, column: 17, scope: !748)
!752 = !DILocation(line: 374, column: 27, scope: !748)
!753 = !DILocation(line: 374, column: 39, scope: !748)
!754 = !DILocation(line: 374, column: 30, scope: !748)
!755 = !DILocation(line: 374, column: 17, scope: !748)
!756 = !DILocation(line: 375, column: 13, scope: !748)
!757 = !DILocation(line: 371, column: 32, scope: !744)
!758 = !DILocation(line: 371, column: 13, scope: !744)
!759 = distinct !{!759, !746, !760, !332}
!760 = !DILocation(line: 375, column: 13, scope: !741)
!761 = !DILocation(line: 376, column: 9, scope: !738)
!762 = !DILocation(line: 367, column: 38, scope: !734)
!763 = !DILocation(line: 367, column: 9, scope: !734)
!764 = distinct !{!764, !736, !765, !332}
!765 = !DILocation(line: 376, column: 9, scope: !731)
!766 = !DILocation(line: 377, column: 5, scope: !726)
!767 = !DILocation(line: 362, column: 33, scope: !722)
!768 = !DILocation(line: 362, column: 5, scope: !722)
!769 = distinct !{!769, !724, !770, !332}
!770 = !DILocation(line: 377, column: 5, scope: !719)
!771 = !DILocation(line: 379, column: 12, scope: !772)
!772 = distinct !DILexicalBlock(scope: !662, file: !3, line: 379, column: 5)
!773 = !DILocation(line: 379, column: 10, scope: !772)
!774 = !DILocation(line: 379, column: 17, scope: !775)
!775 = distinct !DILexicalBlock(scope: !772, file: !3, line: 379, column: 5)
!776 = !DILocation(line: 379, column: 19, scope: !775)
!777 = !DILocation(line: 379, column: 5, scope: !772)
!778 = !DILocation(line: 380, column: 37, scope: !775)
!779 = !DILocation(line: 380, column: 28, scope: !775)
!780 = !DILocation(line: 380, column: 53, scope: !775)
!781 = !DILocation(line: 380, column: 44, scope: !775)
!782 = !DILocation(line: 380, column: 69, scope: !775)
!783 = !DILocation(line: 380, column: 60, scope: !775)
!784 = !DILocation(line: 380, column: 7, scope: !775)
!785 = !DILocation(line: 379, column: 24, scope: !775)
!786 = !DILocation(line: 379, column: 5, scope: !775)
!787 = distinct !{!787, !777, !788, !332}
!788 = !DILocation(line: 380, column: 74, scope: !772)
!789 = !DILocation(line: 387, column: 12, scope: !662)
!790 = !DILocation(line: 387, column: 5, scope: !662)
!791 = !DILocation(line: 389, column: 5, scope: !662)
