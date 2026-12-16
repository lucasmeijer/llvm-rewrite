; @source: tests/e2e/src/float/fp_conversions_edge.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/fp_conversions_edge.c'
source_filename = "tests/e2e/src/float/fp_conversions_edge.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [19 x i8] c"u64 %llu -> %a %a\0A\00", align 1, !dbg !0
@u64s = internal global [9 x i64] [i64 0, i64 1, i64 9223372036854775807, i64 -9223372036854775808, i64 -9223372036854775807, i64 -9223372036854773759, i64 -2048, i64 -1, i64 12345678901234567], align 16, !dbg !7
@.str.1 = private unnamed_addr constant [19 x i8] c"s64 %lld -> %a %a\0A\00", align 1, !dbg !22
@s64s = internal global [6 x i64] [i64 0, i64 -1, i64 1, i64 -9007199254740993, i64 9007199254740993, i64 -9223372036854775808], align 16, !dbg !67
@.str.2 = private unnamed_addr constant [17 x i8] c"u32 %u -> %a %a\0A\00", align 1, !dbg !24
@u32s = internal global [7 x i32] [i32 0, i32 1, i32 2147483647, i32 -2147483648, i32 -2147483647, i32 -1, i32 16777217], align 16, !dbg !73
@ds = internal global [12 x double] [double 0.000000e+00, double 5.000000e-01, double 1.500000e+00, double -1.500000e+00, double 2.500000e+00, double 1.000000e+09, double f0x41EFFFFFFFE00000, double f0x43DFFFFFFFFFFFFF, double f0x43E0000000000000, double f0x43EFFFFFFFFFFFFF, double 1.000000e-300, double f0x400FFFFFFFDDA3E8], align 16, !dbg !77
@.str.3 = private unnamed_addr constant [10 x i8] c"d %a f %a\00", align 1, !dbg !29
@.str.4 = private unnamed_addr constant [10 x i8] c" u64 %llu\00", align 1, !dbg !34
@.str.5 = private unnamed_addr constant [10 x i8] c" s64 %lld\00", align 1, !dbg !36
@.str.6 = private unnamed_addr constant [8 x i8] c" u32 %u\00", align 1, !dbg !38
@.str.7 = private unnamed_addr constant [8 x i8] c" s32 %d\00", align 1, !dbg !43
@.str.8 = private unnamed_addr constant [7 x i8] c" u8 %u\00", align 1, !dbg !45
@.str.9 = private unnamed_addr constant [8 x i8] c" s16 %d\00", align 1, !dbg !50
@.str.10 = private unnamed_addr constant [11 x i8] c" fu64 %llu\00", align 1, !dbg !52
@.str.11 = private unnamed_addr constant [2 x i8] c"\0A\00", align 1, !dbg !57
@.str.12 = private unnamed_addr constant [20 x i8] c"narrow %a %a %a %a\0A\00", align 1, !dbg !62

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !94 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  %7 = alloca float, align 4
  %8 = alloca i32, align 4
  %9 = alloca i8, align 1
  %10 = alloca i8, align 1
  %11 = alloca i16, align 2
  %12 = alloca i16, align 2
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !98, !DIExpression(), !100)
  store i32 0, ptr %2, align 4, !dbg !100
  br label %13, !dbg !101

13:                                               ; preds = %34, %0
  %14 = load i32, ptr %2, align 4, !dbg !102
  %15 = zext i32 %14 to i64, !dbg !102
  %16 = icmp ult i64 %15, 9, !dbg !104
  br i1 %16, label %17, label %37, !dbg !105

17:                                               ; preds = %13
  %18 = load i32, ptr %2, align 4, !dbg !106
  %19 = zext i32 %18 to i64, !dbg !107
  %20 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %19, !dbg !107
  %21 = load volatile i64, ptr %20, align 8, !dbg !107
  %22 = load i32, ptr %2, align 4, !dbg !108
  %23 = zext i32 %22 to i64, !dbg !109
  %24 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %23, !dbg !109
  %25 = load volatile i64, ptr %24, align 8, !dbg !109
  %26 = uitofp i64 %25 to double, !dbg !110
  %27 = load i32, ptr %2, align 4, !dbg !111
  %28 = zext i32 %27 to i64, !dbg !112
  %29 = getelementptr inbounds nuw [9 x i64], ptr @u64s, i64 0, i64 %28, !dbg !112
  %30 = load volatile i64, ptr %29, align 8, !dbg !112
  %31 = uitofp i64 %30 to float, !dbg !113
  %32 = fpext float %31 to double, !dbg !114
  %33 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %21, double noundef %26, double noundef %32), !dbg !115
  br label %34, !dbg !115

34:                                               ; preds = %17
  %35 = load i32, ptr %2, align 4, !dbg !116
  %36 = add i32 %35, 1, !dbg !116
  store i32 %36, ptr %2, align 4, !dbg !116
  br label %13, !dbg !117, !llvm.loop !118

37:                                               ; preds = %13
    #dbg_declare(ptr %3, !121, !DIExpression(), !123)
  store i32 0, ptr %3, align 4, !dbg !123
  br label %38, !dbg !124

38:                                               ; preds = %59, %37
  %39 = load i32, ptr %3, align 4, !dbg !125
  %40 = zext i32 %39 to i64, !dbg !125
  %41 = icmp ult i64 %40, 6, !dbg !127
  br i1 %41, label %42, label %62, !dbg !128

42:                                               ; preds = %38
  %43 = load i32, ptr %3, align 4, !dbg !129
  %44 = zext i32 %43 to i64, !dbg !130
  %45 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %44, !dbg !130
  %46 = load volatile i64, ptr %45, align 8, !dbg !130
  %47 = load i32, ptr %3, align 4, !dbg !131
  %48 = zext i32 %47 to i64, !dbg !132
  %49 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %48, !dbg !132
  %50 = load volatile i64, ptr %49, align 8, !dbg !132
  %51 = sitofp i64 %50 to double, !dbg !133
  %52 = load i32, ptr %3, align 4, !dbg !134
  %53 = zext i32 %52 to i64, !dbg !135
  %54 = getelementptr inbounds nuw [6 x i64], ptr @s64s, i64 0, i64 %53, !dbg !135
  %55 = load volatile i64, ptr %54, align 8, !dbg !135
  %56 = sitofp i64 %55 to float, !dbg !136
  %57 = fpext float %56 to double, !dbg !137
  %58 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %46, double noundef %51, double noundef %57), !dbg !138
  br label %59, !dbg !138

59:                                               ; preds = %42
  %60 = load i32, ptr %3, align 4, !dbg !139
  %61 = add i32 %60, 1, !dbg !139
  store i32 %61, ptr %3, align 4, !dbg !139
  br label %38, !dbg !140, !llvm.loop !141

62:                                               ; preds = %38
    #dbg_declare(ptr %4, !143, !DIExpression(), !145)
  store i32 0, ptr %4, align 4, !dbg !145
  br label %63, !dbg !146

63:                                               ; preds = %84, %62
  %64 = load i32, ptr %4, align 4, !dbg !147
  %65 = zext i32 %64 to i64, !dbg !147
  %66 = icmp ult i64 %65, 7, !dbg !149
  br i1 %66, label %67, label %87, !dbg !150

67:                                               ; preds = %63
  %68 = load i32, ptr %4, align 4, !dbg !151
  %69 = zext i32 %68 to i64, !dbg !152
  %70 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %69, !dbg !152
  %71 = load volatile i32, ptr %70, align 4, !dbg !152
  %72 = load i32, ptr %4, align 4, !dbg !153
  %73 = zext i32 %72 to i64, !dbg !154
  %74 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %73, !dbg !154
  %75 = load volatile i32, ptr %74, align 4, !dbg !154
  %76 = uitofp i32 %75 to double, !dbg !155
  %77 = load i32, ptr %4, align 4, !dbg !156
  %78 = zext i32 %77 to i64, !dbg !157
  %79 = getelementptr inbounds nuw [7 x i32], ptr @u32s, i64 0, i64 %78, !dbg !157
  %80 = load volatile i32, ptr %79, align 4, !dbg !157
  %81 = uitofp i32 %80 to float, !dbg !158
  %82 = fpext float %81 to double, !dbg !159
  %83 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %71, double noundef %76, double noundef %82), !dbg !160
  br label %84, !dbg !160

84:                                               ; preds = %67
  %85 = load i32, ptr %4, align 4, !dbg !161
  %86 = add i32 %85, 1, !dbg !161
  store i32 %86, ptr %4, align 4, !dbg !161
  br label %63, !dbg !162, !llvm.loop !163

87:                                               ; preds = %63
    #dbg_declare(ptr %5, !165, !DIExpression(), !167)
  store i32 0, ptr %5, align 4, !dbg !167
  br label %88, !dbg !168

88:                                               ; preds = %176, %87
  %89 = load i32, ptr %5, align 4, !dbg !169
  %90 = zext i32 %89 to i64, !dbg !169
  %91 = icmp ult i64 %90, 12, !dbg !171
  br i1 %91, label %92, label %179, !dbg !172

92:                                               ; preds = %88
    #dbg_declare(ptr %6, !173, !DIExpression(), !175)
  %93 = load i32, ptr %5, align 4, !dbg !176
  %94 = zext i32 %93 to i64, !dbg !177
  %95 = getelementptr inbounds nuw [12 x double], ptr @ds, i64 0, i64 %94, !dbg !177
  %96 = load volatile double, ptr %95, align 8, !dbg !177
  store double %96, ptr %6, align 8, !dbg !175
    #dbg_declare(ptr %7, !178, !DIExpression(), !179)
  %97 = load double, ptr %6, align 8, !dbg !180
  %98 = fptrunc double %97 to float, !dbg !181
  store float %98, ptr %7, align 4, !dbg !179
  %99 = load double, ptr %6, align 8, !dbg !182
  %100 = load float, ptr %7, align 4, !dbg !183
  %101 = fpext float %100 to double, !dbg !184
  %102 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %99, double noundef %101), !dbg !185
  %103 = load double, ptr %6, align 8, !dbg !186
  %104 = fcmp oge double %103, 0.000000e+00, !dbg !188
  br i1 %104, label %105, label %112, !dbg !189

105:                                              ; preds = %92
  %106 = load double, ptr %6, align 8, !dbg !190
  %107 = fcmp olt double %106, f0x43F0000000000000, !dbg !191
  br i1 %107, label %108, label %112, !dbg !189

108:                                              ; preds = %105
  %109 = load double, ptr %6, align 8, !dbg !192
  %110 = fptoui double %109 to i64, !dbg !193
  %111 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %110), !dbg !194
  br label %112, !dbg !194

112:                                              ; preds = %108, %105, %92
  %113 = load double, ptr %6, align 8, !dbg !195
  %114 = fcmp ogt double %113, f0xC3E0000000000000, !dbg !197
  br i1 %114, label %115, label %122, !dbg !198

115:                                              ; preds = %112
  %116 = load double, ptr %6, align 8, !dbg !199
  %117 = fcmp olt double %116, f0x43E0000000000000, !dbg !200
  br i1 %117, label %118, label %122, !dbg !198

118:                                              ; preds = %115
  %119 = load double, ptr %6, align 8, !dbg !201
  %120 = fptosi double %119 to i64, !dbg !202
  %121 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i64 noundef %120), !dbg !203
  br label %122, !dbg !203

122:                                              ; preds = %118, %115, %112
  %123 = load double, ptr %6, align 8, !dbg !204
  %124 = fcmp oge double %123, 0.000000e+00, !dbg !206
  br i1 %124, label %125, label %132, !dbg !207

125:                                              ; preds = %122
  %126 = load double, ptr %6, align 8, !dbg !208
  %127 = fcmp olt double %126, f0x41F0000000000000, !dbg !209
  br i1 %127, label %128, label %132, !dbg !207

128:                                              ; preds = %125
  %129 = load double, ptr %6, align 8, !dbg !210
  %130 = fptoui double %129 to i32, !dbg !211
  %131 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef %130), !dbg !212
  br label %132, !dbg !212

132:                                              ; preds = %128, %125, %122
  %133 = load double, ptr %6, align 8, !dbg !213
  %134 = fcmp ogt double %133, f0xC1E0000000200000, !dbg !215
  br i1 %134, label %135, label %142, !dbg !216

135:                                              ; preds = %132
  %136 = load double, ptr %6, align 8, !dbg !217
  %137 = fcmp olt double %136, f0x41E0000000000000, !dbg !218
  br i1 %137, label %138, label %142, !dbg !216

138:                                              ; preds = %135
  %139 = load double, ptr %6, align 8, !dbg !219
  %140 = fptosi double %139 to i32, !dbg !220
  %141 = call i32 (ptr, ...) @printf(ptr noundef @.str.7, i32 noundef %140), !dbg !221
  br label %142, !dbg !221

142:                                              ; preds = %138, %135, %132
  %143 = load double, ptr %6, align 8, !dbg !222
  %144 = fcmp oge double %143, 0.000000e+00, !dbg !224
  br i1 %144, label %145, label %153, !dbg !225

145:                                              ; preds = %142
  %146 = load double, ptr %6, align 8, !dbg !226
  %147 = fcmp olt double %146, 2.560000e+02, !dbg !227
  br i1 %147, label %148, label %153, !dbg !225

148:                                              ; preds = %145
  %149 = load double, ptr %6, align 8, !dbg !228
  %150 = fptoui double %149 to i8, !dbg !229
  %151 = zext i8 %150 to i32, !dbg !230
  %152 = call i32 (ptr, ...) @printf(ptr noundef @.str.8, i32 noundef %151), !dbg !231
  br label %153, !dbg !231

153:                                              ; preds = %148, %145, %142
  %154 = load double, ptr %6, align 8, !dbg !232
  %155 = fcmp ogt double %154, -3.276900e+04, !dbg !234
  br i1 %155, label %156, label %164, !dbg !235

156:                                              ; preds = %153
  %157 = load double, ptr %6, align 8, !dbg !236
  %158 = fcmp olt double %157, 3.276800e+04, !dbg !237
  br i1 %158, label %159, label %164, !dbg !235

159:                                              ; preds = %156
  %160 = load double, ptr %6, align 8, !dbg !238
  %161 = fptosi double %160 to i16, !dbg !239
  %162 = sext i16 %161 to i32, !dbg !240
  %163 = call i32 (ptr, ...) @printf(ptr noundef @.str.9, i32 noundef %162), !dbg !241
  br label %164, !dbg !241

164:                                              ; preds = %159, %156, %153
  %165 = load float, ptr %7, align 4, !dbg !242
  %166 = fcmp oge float %165, 0.000000e+00, !dbg !244
  br i1 %166, label %167, label %174, !dbg !245

167:                                              ; preds = %164
  %168 = load float, ptr %7, align 4, !dbg !246
  %169 = fcmp olt float %168, f0x5F800000, !dbg !247
  br i1 %169, label %170, label %174, !dbg !245

170:                                              ; preds = %167
  %171 = load float, ptr %7, align 4, !dbg !248
  %172 = fptoui float %171 to i64, !dbg !249
  %173 = call i32 (ptr, ...) @printf(ptr noundef @.str.10, i64 noundef %172), !dbg !250
  br label %174, !dbg !250

174:                                              ; preds = %170, %167, %164
  %175 = call i32 (ptr, ...) @printf(ptr noundef @.str.11), !dbg !251
  br label %176, !dbg !252

176:                                              ; preds = %174
  %177 = load i32, ptr %5, align 4, !dbg !253
  %178 = add i32 %177, 1, !dbg !253
  store i32 %178, ptr %5, align 4, !dbg !253
  br label %88, !dbg !254, !llvm.loop !255

179:                                              ; preds = %88
    #dbg_declare(ptr %8, !257, !DIExpression(), !259)
  store i32 -3, ptr %8, align 4, !dbg !259
  br label %180, !dbg !260

180:                                              ; preds = %207, %179
  %181 = load i32, ptr %8, align 4, !dbg !261
  %182 = icmp sle i32 %181, 3, !dbg !263
  br i1 %182, label %183, label %210, !dbg !264

183:                                              ; preds = %180
    #dbg_declare(ptr %9, !265, !DIExpression(), !267)
  %184 = load i32, ptr %8, align 4, !dbg !268
  %185 = mul nsw i32 %184, 40, !dbg !269
  %186 = trunc i32 %185 to i8, !dbg !270
  store i8 %186, ptr %9, align 1, !dbg !267
    #dbg_declare(ptr %10, !271, !DIExpression(), !272)
  %187 = load i32, ptr %8, align 4, !dbg !273
  %188 = mul nsw i32 %187, 70, !dbg !274
  %189 = trunc i32 %188 to i8, !dbg !275
  store i8 %189, ptr %10, align 1, !dbg !272
    #dbg_declare(ptr %11, !276, !DIExpression(), !277)
  %190 = load i32, ptr %8, align 4, !dbg !278
  %191 = mul nsw i32 %190, 10000, !dbg !279
  %192 = trunc i32 %191 to i16, !dbg !280
  store i16 %192, ptr %11, align 2, !dbg !277
    #dbg_declare(ptr %12, !281, !DIExpression(), !282)
  %193 = load i32, ptr %8, align 4, !dbg !283
  %194 = mul nsw i32 %193, 20000, !dbg !284
  %195 = trunc i32 %194 to i16, !dbg !285
  store i16 %195, ptr %12, align 2, !dbg !282
  %196 = load i8, ptr %9, align 1, !dbg !286
  %197 = sitofp i8 %196 to double, !dbg !287
  %198 = load i8, ptr %10, align 1, !dbg !288
  %199 = uitofp i8 %198 to float, !dbg !289
  %200 = fpext float %199 to double, !dbg !290
  %201 = load i16, ptr %11, align 2, !dbg !291
  %202 = sitofp i16 %201 to double, !dbg !292
  %203 = load i16, ptr %12, align 2, !dbg !293
  %204 = uitofp i16 %203 to float, !dbg !294
  %205 = fpext float %204 to double, !dbg !295
  %206 = call i32 (ptr, ...) @printf(ptr noundef @.str.12, double noundef %197, double noundef %200, double noundef %202, double noundef %205), !dbg !296
  br label %207, !dbg !297

207:                                              ; preds = %183
  %208 = load i32, ptr %8, align 4, !dbg !298
  %209 = add nsw i32 %208, 1, !dbg !298
  store i32 %209, ptr %8, align 4, !dbg !298
  br label %180, !dbg !299, !llvm.loop !300

210:                                              ; preds = %180
  ret i32 0, !dbg !302
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!87, !88, !89, !90, !91, !92}
!llvm.ident = !{!93}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/float/fp_conversions_edge.c", directory: ".", checksumkind: CSK_MD5, checksum: "3a4d3b49f8724116e8b4013a95390e70")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 152, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 19)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "u64s", scope: !9, file: !2, line: 5, type: !83, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !21, splitDebugInlining: false, nameTableKind: None)
!10 = !{!11, !12, !13, !14, !15, !16, !17, !18, !19, !20}
!11 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!12 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!13 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!14 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!15 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!16 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!17 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!18 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!19 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!20 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!21 = !{!0, !22, !24, !29, !34, !36, !38, !43, !45, !50, !52, !57, !62, !7, !67, !73, !77}
!22 = !DIGlobalVariableExpression(var: !23, expr: !DIExpression())
!23 = distinct !DIGlobalVariable(scope: null, file: !2, line: 16, type: !3, isLocal: true, isDefinition: true)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(scope: null, file: !2, line: 18, type: !26, isLocal: true, isDefinition: true)
!26 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 136, elements: !27)
!27 = !{!28}
!28 = !DISubrange(count: 17)
!29 = !DIGlobalVariableExpression(var: !30, expr: !DIExpression())
!30 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !31, isLocal: true, isDefinition: true)
!31 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 80, elements: !32)
!32 = !{!33}
!33 = !DISubrange(count: 10)
!34 = !DIGlobalVariableExpression(var: !35, expr: !DIExpression())
!35 = distinct !DIGlobalVariable(scope: null, file: !2, line: 23, type: !31, isLocal: true, isDefinition: true)
!36 = !DIGlobalVariableExpression(var: !37, expr: !DIExpression())
!37 = distinct !DIGlobalVariable(scope: null, file: !2, line: 24, type: !31, isLocal: true, isDefinition: true)
!38 = !DIGlobalVariableExpression(var: !39, expr: !DIExpression())
!39 = distinct !DIGlobalVariable(scope: null, file: !2, line: 25, type: !40, isLocal: true, isDefinition: true)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !41)
!41 = !{!42}
!42 = !DISubrange(count: 8)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(scope: null, file: !2, line: 26, type: !40, isLocal: true, isDefinition: true)
!45 = !DIGlobalVariableExpression(var: !46, expr: !DIExpression())
!46 = distinct !DIGlobalVariable(scope: null, file: !2, line: 27, type: !47, isLocal: true, isDefinition: true)
!47 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !48)
!48 = !{!49}
!49 = !DISubrange(count: 7)
!50 = !DIGlobalVariableExpression(var: !51, expr: !DIExpression())
!51 = distinct !DIGlobalVariable(scope: null, file: !2, line: 28, type: !40, isLocal: true, isDefinition: true)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(scope: null, file: !2, line: 29, type: !54, isLocal: true, isDefinition: true)
!54 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !55)
!55 = !{!56}
!56 = !DISubrange(count: 11)
!57 = !DIGlobalVariableExpression(var: !58, expr: !DIExpression())
!58 = distinct !DIGlobalVariable(scope: null, file: !2, line: 30, type: !59, isLocal: true, isDefinition: true)
!59 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 16, elements: !60)
!60 = !{!61}
!61 = !DISubrange(count: 2)
!62 = !DIGlobalVariableExpression(var: !63, expr: !DIExpression())
!63 = distinct !DIGlobalVariable(scope: null, file: !2, line: 37, type: !64, isLocal: true, isDefinition: true)
!64 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 160, elements: !65)
!65 = !{!66}
!66 = !DISubrange(count: 20)
!67 = !DIGlobalVariableExpression(var: !68, expr: !DIExpression())
!68 = distinct !DIGlobalVariable(name: "s64s", scope: !9, file: !2, line: 7, type: !69, isLocal: true, isDefinition: true)
!69 = !DICompositeType(tag: DW_TAG_array_type, baseType: !70, size: 384, elements: !71)
!70 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !14)
!71 = !{!72}
!72 = !DISubrange(count: 6)
!73 = !DIGlobalVariableExpression(var: !74, expr: !DIExpression())
!74 = distinct !DIGlobalVariable(name: "u32s", scope: !9, file: !2, line: 8, type: !75, isLocal: true, isDefinition: true)
!75 = !DICompositeType(tag: DW_TAG_array_type, baseType: !76, size: 224, elements: !48)
!76 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !15)
!77 = !DIGlobalVariableExpression(var: !78, expr: !DIExpression())
!78 = distinct !DIGlobalVariable(name: "ds", scope: !9, file: !2, line: 9, type: !79, isLocal: true, isDefinition: true)
!79 = !DICompositeType(tag: DW_TAG_array_type, baseType: !80, size: 768, elements: !81)
!80 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !11)
!81 = !{!82}
!82 = !DISubrange(count: 12)
!83 = !DICompositeType(tag: DW_TAG_array_type, baseType: !84, size: 576, elements: !85)
!84 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !13)
!85 = !{!86}
!86 = !DISubrange(count: 9)
!87 = !{i32 7, !"Dwarf Version", i32 5}
!88 = !{i32 2, !"Debug Info Version", i32 3}
!89 = !{i32 8, !"PIC Level", i32 2}
!90 = !{i32 7, !"PIE Level", i32 2}
!91 = !{i32 7, !"uwtable", i32 2}
!92 = !{i32 7, !"frame-pointer", i32 2}
!93 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!94 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 12, type: !95, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !97)
!95 = !DISubroutineType(types: !96)
!96 = !{!16}
!97 = !{}
!98 = !DILocalVariable(name: "i", scope: !99, file: !2, line: 13, type: !15)
!99 = distinct !DILexicalBlock(scope: !94, file: !2, line: 13, column: 5)
!100 = !DILocation(line: 13, column: 19, scope: !99)
!101 = !DILocation(line: 13, column: 10, scope: !99)
!102 = !DILocation(line: 13, column: 26, scope: !103)
!103 = distinct !DILexicalBlock(scope: !99, file: !2, line: 13, column: 5)
!104 = !DILocation(line: 13, column: 28, scope: !103)
!105 = !DILocation(line: 13, column: 5, scope: !99)
!106 = !DILocation(line: 14, column: 44, scope: !103)
!107 = !DILocation(line: 14, column: 39, scope: !103)
!108 = !DILocation(line: 14, column: 61, scope: !103)
!109 = !DILocation(line: 14, column: 56, scope: !103)
!110 = !DILocation(line: 14, column: 48, scope: !103)
!111 = !DILocation(line: 14, column: 85, scope: !103)
!112 = !DILocation(line: 14, column: 80, scope: !103)
!113 = !DILocation(line: 14, column: 73, scope: !103)
!114 = !DILocation(line: 14, column: 65, scope: !103)
!115 = !DILocation(line: 14, column: 9, scope: !103)
!116 = !DILocation(line: 13, column: 61, scope: !103)
!117 = !DILocation(line: 13, column: 5, scope: !103)
!118 = distinct !{!118, !105, !119, !120}
!119 = !DILocation(line: 14, column: 87, scope: !99)
!120 = !{!"llvm.loop.mustprogress"}
!121 = !DILocalVariable(name: "i", scope: !122, file: !2, line: 15, type: !15)
!122 = distinct !DILexicalBlock(scope: !94, file: !2, line: 15, column: 5)
!123 = !DILocation(line: 15, column: 19, scope: !122)
!124 = !DILocation(line: 15, column: 10, scope: !122)
!125 = !DILocation(line: 15, column: 26, scope: !126)
!126 = distinct !DILexicalBlock(scope: !122, file: !2, line: 15, column: 5)
!127 = !DILocation(line: 15, column: 28, scope: !126)
!128 = !DILocation(line: 15, column: 5, scope: !122)
!129 = !DILocation(line: 16, column: 44, scope: !126)
!130 = !DILocation(line: 16, column: 39, scope: !126)
!131 = !DILocation(line: 16, column: 61, scope: !126)
!132 = !DILocation(line: 16, column: 56, scope: !126)
!133 = !DILocation(line: 16, column: 48, scope: !126)
!134 = !DILocation(line: 16, column: 85, scope: !126)
!135 = !DILocation(line: 16, column: 80, scope: !126)
!136 = !DILocation(line: 16, column: 73, scope: !126)
!137 = !DILocation(line: 16, column: 65, scope: !126)
!138 = !DILocation(line: 16, column: 9, scope: !126)
!139 = !DILocation(line: 15, column: 61, scope: !126)
!140 = !DILocation(line: 15, column: 5, scope: !126)
!141 = distinct !{!141, !128, !142, !120}
!142 = !DILocation(line: 16, column: 87, scope: !122)
!143 = !DILocalVariable(name: "i", scope: !144, file: !2, line: 17, type: !15)
!144 = distinct !DILexicalBlock(scope: !94, file: !2, line: 17, column: 5)
!145 = !DILocation(line: 17, column: 19, scope: !144)
!146 = !DILocation(line: 17, column: 10, scope: !144)
!147 = !DILocation(line: 17, column: 26, scope: !148)
!148 = distinct !DILexicalBlock(scope: !144, file: !2, line: 17, column: 5)
!149 = !DILocation(line: 17, column: 28, scope: !148)
!150 = !DILocation(line: 17, column: 5, scope: !144)
!151 = !DILocation(line: 18, column: 42, scope: !148)
!152 = !DILocation(line: 18, column: 37, scope: !148)
!153 = !DILocation(line: 18, column: 59, scope: !148)
!154 = !DILocation(line: 18, column: 54, scope: !148)
!155 = !DILocation(line: 18, column: 46, scope: !148)
!156 = !DILocation(line: 18, column: 83, scope: !148)
!157 = !DILocation(line: 18, column: 78, scope: !148)
!158 = !DILocation(line: 18, column: 71, scope: !148)
!159 = !DILocation(line: 18, column: 63, scope: !148)
!160 = !DILocation(line: 18, column: 9, scope: !148)
!161 = !DILocation(line: 17, column: 61, scope: !148)
!162 = !DILocation(line: 17, column: 5, scope: !148)
!163 = distinct !{!163, !150, !164, !120}
!164 = !DILocation(line: 18, column: 85, scope: !144)
!165 = !DILocalVariable(name: "i", scope: !166, file: !2, line: 19, type: !15)
!166 = distinct !DILexicalBlock(scope: !94, file: !2, line: 19, column: 5)
!167 = !DILocation(line: 19, column: 19, scope: !166)
!168 = !DILocation(line: 19, column: 10, scope: !166)
!169 = !DILocation(line: 19, column: 26, scope: !170)
!170 = distinct !DILexicalBlock(scope: !166, file: !2, line: 19, column: 5)
!171 = !DILocation(line: 19, column: 28, scope: !170)
!172 = !DILocation(line: 19, column: 5, scope: !166)
!173 = !DILocalVariable(name: "d", scope: !174, file: !2, line: 20, type: !11)
!174 = distinct !DILexicalBlock(scope: !170, file: !2, line: 19, column: 61)
!175 = !DILocation(line: 20, column: 16, scope: !174)
!176 = !DILocation(line: 20, column: 23, scope: !174)
!177 = !DILocation(line: 20, column: 20, scope: !174)
!178 = !DILocalVariable(name: "f", scope: !174, file: !2, line: 21, type: !12)
!179 = !DILocation(line: 21, column: 15, scope: !174)
!180 = !DILocation(line: 21, column: 26, scope: !174)
!181 = !DILocation(line: 21, column: 19, scope: !174)
!182 = !DILocation(line: 22, column: 29, scope: !174)
!183 = !DILocation(line: 22, column: 40, scope: !174)
!184 = !DILocation(line: 22, column: 32, scope: !174)
!185 = !DILocation(line: 22, column: 9, scope: !174)
!186 = !DILocation(line: 23, column: 13, scope: !187)
!187 = distinct !DILexicalBlock(scope: !174, file: !2, line: 23, column: 13)
!188 = !DILocation(line: 23, column: 15, scope: !187)
!189 = !DILocation(line: 23, column: 20, scope: !187)
!190 = !DILocation(line: 23, column: 23, scope: !187)
!191 = !DILocation(line: 23, column: 25, scope: !187)
!192 = !DILocation(line: 23, column: 91, scope: !187)
!193 = !DILocation(line: 23, column: 71, scope: !187)
!194 = !DILocation(line: 23, column: 51, scope: !187)
!195 = !DILocation(line: 24, column: 13, scope: !196)
!196 = distinct !DILexicalBlock(scope: !174, file: !2, line: 24, column: 13)
!197 = !DILocation(line: 24, column: 15, scope: !196)
!198 = !DILocation(line: 24, column: 40, scope: !196)
!199 = !DILocation(line: 24, column: 43, scope: !196)
!200 = !DILocation(line: 24, column: 45, scope: !196)
!201 = !DILocation(line: 24, column: 101, scope: !196)
!202 = !DILocation(line: 24, column: 90, scope: !196)
!203 = !DILocation(line: 24, column: 70, scope: !196)
!204 = !DILocation(line: 25, column: 13, scope: !205)
!205 = distinct !DILexicalBlock(scope: !174, file: !2, line: 25, column: 13)
!206 = !DILocation(line: 25, column: 15, scope: !205)
!207 = !DILocation(line: 25, column: 20, scope: !205)
!208 = !DILocation(line: 25, column: 23, scope: !205)
!209 = !DILocation(line: 25, column: 25, scope: !205)
!210 = !DILocation(line: 25, column: 69, scope: !205)
!211 = !DILocation(line: 25, column: 59, scope: !205)
!212 = !DILocation(line: 25, column: 41, scope: !205)
!213 = !DILocation(line: 26, column: 13, scope: !214)
!214 = distinct !DILexicalBlock(scope: !174, file: !2, line: 26, column: 13)
!215 = !DILocation(line: 26, column: 15, scope: !214)
!216 = !DILocation(line: 26, column: 31, scope: !214)
!217 = !DILocation(line: 26, column: 34, scope: !214)
!218 = !DILocation(line: 26, column: 36, scope: !214)
!219 = !DILocation(line: 26, column: 75, scope: !214)
!220 = !DILocation(line: 26, column: 70, scope: !214)
!221 = !DILocation(line: 26, column: 52, scope: !214)
!222 = !DILocation(line: 27, column: 13, scope: !223)
!223 = distinct !DILexicalBlock(scope: !174, file: !2, line: 27, column: 13)
!224 = !DILocation(line: 27, column: 15, scope: !223)
!225 = !DILocation(line: 27, column: 20, scope: !223)
!226 = !DILocation(line: 27, column: 23, scope: !223)
!227 = !DILocation(line: 27, column: 25, scope: !223)
!228 = !DILocation(line: 27, column: 76, scope: !223)
!229 = !DILocation(line: 27, column: 61, scope: !223)
!230 = !DILocation(line: 27, column: 51, scope: !223)
!231 = !DILocation(line: 27, column: 34, scope: !223)
!232 = !DILocation(line: 28, column: 13, scope: !233)
!233 = distinct !DILexicalBlock(scope: !174, file: !2, line: 28, column: 13)
!234 = !DILocation(line: 28, column: 15, scope: !233)
!235 = !DILocation(line: 28, column: 26, scope: !233)
!236 = !DILocation(line: 28, column: 29, scope: !233)
!237 = !DILocation(line: 28, column: 31, scope: !233)
!238 = !DILocation(line: 28, column: 72, scope: !233)
!239 = !DILocation(line: 28, column: 65, scope: !233)
!240 = !DILocation(line: 28, column: 60, scope: !233)
!241 = !DILocation(line: 28, column: 42, scope: !233)
!242 = !DILocation(line: 29, column: 13, scope: !243)
!243 = distinct !DILexicalBlock(scope: !174, file: !2, line: 29, column: 13)
!244 = !DILocation(line: 29, column: 15, scope: !243)
!245 = !DILocation(line: 29, column: 20, scope: !243)
!246 = !DILocation(line: 29, column: 23, scope: !243)
!247 = !DILocation(line: 29, column: 25, scope: !243)
!248 = !DILocation(line: 29, column: 93, scope: !243)
!249 = !DILocation(line: 29, column: 73, scope: !243)
!250 = !DILocation(line: 29, column: 52, scope: !243)
!251 = !DILocation(line: 30, column: 9, scope: !174)
!252 = !DILocation(line: 31, column: 5, scope: !174)
!253 = !DILocation(line: 19, column: 57, scope: !170)
!254 = !DILocation(line: 19, column: 5, scope: !170)
!255 = distinct !{!255, !172, !256, !120}
!256 = !DILocation(line: 31, column: 5, scope: !166)
!257 = !DILocalVariable(name: "i", scope: !258, file: !2, line: 32, type: !16)
!258 = distinct !DILexicalBlock(scope: !94, file: !2, line: 32, column: 5)
!259 = !DILocation(line: 32, column: 14, scope: !258)
!260 = !DILocation(line: 32, column: 10, scope: !258)
!261 = !DILocation(line: 32, column: 22, scope: !262)
!262 = distinct !DILexicalBlock(scope: !258, file: !2, line: 32, column: 5)
!263 = !DILocation(line: 32, column: 24, scope: !262)
!264 = !DILocation(line: 32, column: 5, scope: !258)
!265 = !DILocalVariable(name: "c", scope: !266, file: !2, line: 33, type: !19)
!266 = distinct !DILexicalBlock(scope: !262, file: !2, line: 32, column: 35)
!267 = !DILocation(line: 33, column: 21, scope: !266)
!268 = !DILocation(line: 33, column: 39, scope: !266)
!269 = !DILocation(line: 33, column: 41, scope: !266)
!270 = !DILocation(line: 33, column: 25, scope: !266)
!271 = !DILocalVariable(name: "uc", scope: !266, file: !2, line: 34, type: !17)
!272 = !DILocation(line: 34, column: 23, scope: !266)
!273 = !DILocation(line: 34, column: 44, scope: !266)
!274 = !DILocation(line: 34, column: 46, scope: !266)
!275 = !DILocation(line: 34, column: 28, scope: !266)
!276 = !DILocalVariable(name: "s", scope: !266, file: !2, line: 35, type: !18)
!277 = !DILocation(line: 35, column: 15, scope: !266)
!278 = !DILocation(line: 35, column: 27, scope: !266)
!279 = !DILocation(line: 35, column: 29, scope: !266)
!280 = !DILocation(line: 35, column: 19, scope: !266)
!281 = !DILocalVariable(name: "us", scope: !266, file: !2, line: 36, type: !20)
!282 = !DILocation(line: 36, column: 24, scope: !266)
!283 = !DILocation(line: 36, column: 46, scope: !266)
!284 = !DILocation(line: 36, column: 48, scope: !266)
!285 = !DILocation(line: 36, column: 29, scope: !266)
!286 = !DILocation(line: 37, column: 48, scope: !266)
!287 = !DILocation(line: 37, column: 40, scope: !266)
!288 = !DILocation(line: 37, column: 66, scope: !266)
!289 = !DILocation(line: 37, column: 59, scope: !266)
!290 = !DILocation(line: 37, column: 51, scope: !266)
!291 = !DILocation(line: 37, column: 78, scope: !266)
!292 = !DILocation(line: 37, column: 70, scope: !266)
!293 = !DILocation(line: 37, column: 96, scope: !266)
!294 = !DILocation(line: 37, column: 89, scope: !266)
!295 = !DILocation(line: 37, column: 81, scope: !266)
!296 = !DILocation(line: 37, column: 9, scope: !266)
!297 = !DILocation(line: 38, column: 5, scope: !266)
!298 = !DILocation(line: 32, column: 31, scope: !262)
!299 = !DILocation(line: 32, column: 5, scope: !262)
!300 = distinct !{!300, !264, !301, !120}
!301 = !DILocation(line: 38, column: 5, scope: !258)
!302 = !DILocation(line: 39, column: 5, scope: !94)
