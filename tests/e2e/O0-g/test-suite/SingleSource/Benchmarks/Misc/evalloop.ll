; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/evalloop.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/evalloop.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/evalloop.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@sum = dso_local global i32 0, align 4, !dbg !0
@eval.dispatch = internal global [32 x ptr] [ptr blockaddress(@eval, %8), ptr blockaddress(@eval, %12), ptr blockaddress(@eval, %21), ptr blockaddress(@eval, %30), ptr blockaddress(@eval, %39), ptr blockaddress(@eval, %48), ptr blockaddress(@eval, %57), ptr blockaddress(@eval, %66), ptr blockaddress(@eval, %75), ptr blockaddress(@eval, %84), ptr blockaddress(@eval, %93), ptr blockaddress(@eval, %102), ptr blockaddress(@eval, %111), ptr blockaddress(@eval, %120), ptr blockaddress(@eval, %129), ptr blockaddress(@eval, %138), ptr blockaddress(@eval, %147), ptr blockaddress(@eval, %156), ptr blockaddress(@eval, %165), ptr blockaddress(@eval, %174), ptr blockaddress(@eval, %183), ptr blockaddress(@eval, %192), ptr blockaddress(@eval, %201), ptr blockaddress(@eval, %210), ptr blockaddress(@eval, %219), ptr blockaddress(@eval, %228), ptr blockaddress(@eval, %237), ptr blockaddress(@eval, %246), ptr blockaddress(@eval, %255), ptr blockaddress(@eval, %264), ptr blockaddress(@eval, %273), ptr blockaddress(@eval, %282)], align 16, !dbg !16
@.str = private unnamed_addr constant [9 x i8] c"Sum: %u\0A\00", align 1, !dbg !5

; Function Attrs: noinline nounwind uwtable
define dso_local void @execute(i32 noundef %0) #0 !dbg !35 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !39, !DIExpression(), !40)
  %3 = load i32, ptr %2, align 4, !dbg !41
  %4 = load i32, ptr @sum, align 4, !dbg !42
  %5 = add i32 %4, %3, !dbg !42
  store i32 %5, ptr @sum, align 4, !dbg !42
  ret void, !dbg !43
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @eval(ptr noundef %0) #0 !dbg !18 {
  %2 = alloca ptr, align 8
  %3 = alloca i32, align 4
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !44, !DIExpression(), !45)
    #dbg_declare(ptr %3, !46, !DIExpression(), !47)
  store i32 0, ptr %3, align 4, !dbg !47
  br label %4, !dbg !48

4:                                                ; preds = %1, %291
  %5 = load ptr, ptr %2, align 8, !dbg !49
  %6 = getelementptr inbounds nuw i32, ptr %5, i32 1, !dbg !49
  store ptr %6, ptr %2, align 8, !dbg !49
  %7 = load i32, ptr %5, align 4, !dbg !51
  switch i32 %7, label %291 [
    i32 0, label %9
    i32 1, label %13
    i32 2, label %22
    i32 3, label %31
    i32 4, label %40
    i32 5, label %49
    i32 6, label %58
    i32 7, label %67
    i32 8, label %76
    i32 9, label %85
    i32 10, label %94
    i32 11, label %103
    i32 12, label %112
    i32 13, label %121
    i32 14, label %130
    i32 15, label %139
    i32 16, label %148
    i32 17, label %157
    i32 18, label %166
    i32 19, label %175
    i32 20, label %184
    i32 21, label %193
    i32 22, label %202
    i32 23, label %211
    i32 24, label %220
    i32 25, label %229
    i32 26, label %238
    i32 27, label %247
    i32 28, label %256
    i32 29, label %265
    i32 30, label %274
    i32 31, label %283
  ], !dbg !52

8:                                                ; preds = %10
    #dbg_label(!53, !55)
  store i32 0, ptr %3, align 4, !dbg !55
  br label %9, !dbg !55

9:                                                ; preds = %4, %8
  ret void, !dbg !56

10:                                               ; preds = %283, %274, %265, %256, %247, %238, %229, %220, %211, %202, %193, %184, %175, %166, %157, %148, %139, %130, %121, %112, %103, %94, %85, %76, %67, %58, %49, %40, %31, %22, %13
  %11 = phi ptr [ %20, %13 ], [ %29, %22 ], [ %38, %31 ], [ %47, %40 ], [ %56, %49 ], [ %65, %58 ], [ %74, %67 ], [ %83, %76 ], [ %92, %85 ], [ %101, %94 ], [ %110, %103 ], [ %119, %112 ], [ %128, %121 ], [ %137, %130 ], [ %146, %139 ], [ %155, %148 ], [ %164, %157 ], [ %173, %166 ], [ %182, %175 ], [ %191, %184 ], [ %200, %193 ], [ %209, %202 ], [ %218, %211 ], [ %227, %220 ], [ %236, %229 ], [ %245, %238 ], [ %254, %247 ], [ %263, %256 ], [ %272, %265 ], [ %281, %274 ], [ %290, %283 ]
  indirectbr ptr %11, [label %8, label %12, label %21, label %30, label %39, label %48, label %57, label %66, label %75, label %84, label %93, label %102, label %111, label %120, label %129, label %138, label %147, label %156, label %165, label %174, label %183, label %192, label %201, label %210, label %219, label %228, label %237, label %246, label %255, label %264, label %273, label %282]

12:                                               ; preds = %10
    #dbg_label(!58, !59)
  store i32 1, ptr %3, align 4, !dbg !59
  br label %13, !dbg !59

13:                                               ; preds = %4, %12
  %14 = load i32, ptr %3, align 4, !dbg !60
  call void @execute(i32 noundef %14), !dbg !62
  %15 = load ptr, ptr %2, align 8, !dbg !63
  %16 = getelementptr inbounds nuw i32, ptr %15, i32 1, !dbg !63
  store ptr %16, ptr %2, align 8, !dbg !63
  %17 = load i32, ptr %15, align 4, !dbg !64
  %18 = sext i32 %17 to i64, !dbg !65
  %19 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %18, !dbg !65
  %20 = load ptr, ptr %19, align 8, !dbg !65
  br label %10, !dbg !66

21:                                               ; preds = %10
    #dbg_label(!67, !68)
  store i32 2, ptr %3, align 4, !dbg !68
  br label %22, !dbg !68

22:                                               ; preds = %4, %21
  %23 = load i32, ptr %3, align 4, !dbg !69
  call void @execute(i32 noundef %23), !dbg !71
  %24 = load ptr, ptr %2, align 8, !dbg !72
  %25 = getelementptr inbounds nuw i32, ptr %24, i32 1, !dbg !72
  store ptr %25, ptr %2, align 8, !dbg !72
  %26 = load i32, ptr %24, align 4, !dbg !73
  %27 = sext i32 %26 to i64, !dbg !74
  %28 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %27, !dbg !74
  %29 = load ptr, ptr %28, align 8, !dbg !74
  br label %10, !dbg !75

30:                                               ; preds = %10
    #dbg_label(!76, !77)
  store i32 3, ptr %3, align 4, !dbg !77
  br label %31, !dbg !77

31:                                               ; preds = %4, %30
  %32 = load i32, ptr %3, align 4, !dbg !78
  call void @execute(i32 noundef %32), !dbg !80
  %33 = load ptr, ptr %2, align 8, !dbg !81
  %34 = getelementptr inbounds nuw i32, ptr %33, i32 1, !dbg !81
  store ptr %34, ptr %2, align 8, !dbg !81
  %35 = load i32, ptr %33, align 4, !dbg !82
  %36 = sext i32 %35 to i64, !dbg !83
  %37 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %36, !dbg !83
  %38 = load ptr, ptr %37, align 8, !dbg !83
  br label %10, !dbg !84

39:                                               ; preds = %10
    #dbg_label(!85, !86)
  store i32 4, ptr %3, align 4, !dbg !86
  br label %40, !dbg !86

40:                                               ; preds = %4, %39
  %41 = load i32, ptr %3, align 4, !dbg !87
  call void @execute(i32 noundef %41), !dbg !89
  %42 = load ptr, ptr %2, align 8, !dbg !90
  %43 = getelementptr inbounds nuw i32, ptr %42, i32 1, !dbg !90
  store ptr %43, ptr %2, align 8, !dbg !90
  %44 = load i32, ptr %42, align 4, !dbg !91
  %45 = sext i32 %44 to i64, !dbg !92
  %46 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %45, !dbg !92
  %47 = load ptr, ptr %46, align 8, !dbg !92
  br label %10, !dbg !93

48:                                               ; preds = %10
    #dbg_label(!94, !95)
  store i32 5, ptr %3, align 4, !dbg !95
  br label %49, !dbg !95

49:                                               ; preds = %4, %48
  %50 = load i32, ptr %3, align 4, !dbg !96
  call void @execute(i32 noundef %50), !dbg !98
  %51 = load ptr, ptr %2, align 8, !dbg !99
  %52 = getelementptr inbounds nuw i32, ptr %51, i32 1, !dbg !99
  store ptr %52, ptr %2, align 8, !dbg !99
  %53 = load i32, ptr %51, align 4, !dbg !100
  %54 = sext i32 %53 to i64, !dbg !101
  %55 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %54, !dbg !101
  %56 = load ptr, ptr %55, align 8, !dbg !101
  br label %10, !dbg !102

57:                                               ; preds = %10
    #dbg_label(!103, !104)
  store i32 6, ptr %3, align 4, !dbg !104
  br label %58, !dbg !104

58:                                               ; preds = %4, %57
  %59 = load i32, ptr %3, align 4, !dbg !105
  call void @execute(i32 noundef %59), !dbg !107
  %60 = load ptr, ptr %2, align 8, !dbg !108
  %61 = getelementptr inbounds nuw i32, ptr %60, i32 1, !dbg !108
  store ptr %61, ptr %2, align 8, !dbg !108
  %62 = load i32, ptr %60, align 4, !dbg !109
  %63 = sext i32 %62 to i64, !dbg !110
  %64 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %63, !dbg !110
  %65 = load ptr, ptr %64, align 8, !dbg !110
  br label %10, !dbg !111

66:                                               ; preds = %10
    #dbg_label(!112, !113)
  store i32 7, ptr %3, align 4, !dbg !113
  br label %67, !dbg !113

67:                                               ; preds = %4, %66
  %68 = load i32, ptr %3, align 4, !dbg !114
  call void @execute(i32 noundef %68), !dbg !116
  %69 = load ptr, ptr %2, align 8, !dbg !117
  %70 = getelementptr inbounds nuw i32, ptr %69, i32 1, !dbg !117
  store ptr %70, ptr %2, align 8, !dbg !117
  %71 = load i32, ptr %69, align 4, !dbg !118
  %72 = sext i32 %71 to i64, !dbg !119
  %73 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %72, !dbg !119
  %74 = load ptr, ptr %73, align 8, !dbg !119
  br label %10, !dbg !120

75:                                               ; preds = %10
    #dbg_label(!121, !122)
  store i32 8, ptr %3, align 4, !dbg !122
  br label %76, !dbg !122

76:                                               ; preds = %4, %75
  %77 = load i32, ptr %3, align 4, !dbg !123
  call void @execute(i32 noundef %77), !dbg !125
  %78 = load ptr, ptr %2, align 8, !dbg !126
  %79 = getelementptr inbounds nuw i32, ptr %78, i32 1, !dbg !126
  store ptr %79, ptr %2, align 8, !dbg !126
  %80 = load i32, ptr %78, align 4, !dbg !127
  %81 = sext i32 %80 to i64, !dbg !128
  %82 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %81, !dbg !128
  %83 = load ptr, ptr %82, align 8, !dbg !128
  br label %10, !dbg !129

84:                                               ; preds = %10
    #dbg_label(!130, !131)
  store i32 9, ptr %3, align 4, !dbg !131
  br label %85, !dbg !131

85:                                               ; preds = %4, %84
  %86 = load i32, ptr %3, align 4, !dbg !132
  call void @execute(i32 noundef %86), !dbg !134
  %87 = load ptr, ptr %2, align 8, !dbg !135
  %88 = getelementptr inbounds nuw i32, ptr %87, i32 1, !dbg !135
  store ptr %88, ptr %2, align 8, !dbg !135
  %89 = load i32, ptr %87, align 4, !dbg !136
  %90 = sext i32 %89 to i64, !dbg !137
  %91 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %90, !dbg !137
  %92 = load ptr, ptr %91, align 8, !dbg !137
  br label %10, !dbg !138

93:                                               ; preds = %10
    #dbg_label(!139, !140)
  store i32 10, ptr %3, align 4, !dbg !140
  br label %94, !dbg !140

94:                                               ; preds = %4, %93
  %95 = load i32, ptr %3, align 4, !dbg !141
  call void @execute(i32 noundef %95), !dbg !143
  %96 = load ptr, ptr %2, align 8, !dbg !144
  %97 = getelementptr inbounds nuw i32, ptr %96, i32 1, !dbg !144
  store ptr %97, ptr %2, align 8, !dbg !144
  %98 = load i32, ptr %96, align 4, !dbg !145
  %99 = sext i32 %98 to i64, !dbg !146
  %100 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %99, !dbg !146
  %101 = load ptr, ptr %100, align 8, !dbg !146
  br label %10, !dbg !147

102:                                              ; preds = %10
    #dbg_label(!148, !149)
  store i32 11, ptr %3, align 4, !dbg !149
  br label %103, !dbg !149

103:                                              ; preds = %4, %102
  %104 = load i32, ptr %3, align 4, !dbg !150
  call void @execute(i32 noundef %104), !dbg !152
  %105 = load ptr, ptr %2, align 8, !dbg !153
  %106 = getelementptr inbounds nuw i32, ptr %105, i32 1, !dbg !153
  store ptr %106, ptr %2, align 8, !dbg !153
  %107 = load i32, ptr %105, align 4, !dbg !154
  %108 = sext i32 %107 to i64, !dbg !155
  %109 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %108, !dbg !155
  %110 = load ptr, ptr %109, align 8, !dbg !155
  br label %10, !dbg !156

111:                                              ; preds = %10
    #dbg_label(!157, !158)
  store i32 12, ptr %3, align 4, !dbg !158
  br label %112, !dbg !158

112:                                              ; preds = %4, %111
  %113 = load i32, ptr %3, align 4, !dbg !159
  call void @execute(i32 noundef %113), !dbg !161
  %114 = load ptr, ptr %2, align 8, !dbg !162
  %115 = getelementptr inbounds nuw i32, ptr %114, i32 1, !dbg !162
  store ptr %115, ptr %2, align 8, !dbg !162
  %116 = load i32, ptr %114, align 4, !dbg !163
  %117 = sext i32 %116 to i64, !dbg !164
  %118 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %117, !dbg !164
  %119 = load ptr, ptr %118, align 8, !dbg !164
  br label %10, !dbg !165

120:                                              ; preds = %10
    #dbg_label(!166, !167)
  store i32 13, ptr %3, align 4, !dbg !167
  br label %121, !dbg !167

121:                                              ; preds = %4, %120
  %122 = load i32, ptr %3, align 4, !dbg !168
  call void @execute(i32 noundef %122), !dbg !170
  %123 = load ptr, ptr %2, align 8, !dbg !171
  %124 = getelementptr inbounds nuw i32, ptr %123, i32 1, !dbg !171
  store ptr %124, ptr %2, align 8, !dbg !171
  %125 = load i32, ptr %123, align 4, !dbg !172
  %126 = sext i32 %125 to i64, !dbg !173
  %127 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %126, !dbg !173
  %128 = load ptr, ptr %127, align 8, !dbg !173
  br label %10, !dbg !174

129:                                              ; preds = %10
    #dbg_label(!175, !176)
  store i32 14, ptr %3, align 4, !dbg !176
  br label %130, !dbg !176

130:                                              ; preds = %4, %129
  %131 = load i32, ptr %3, align 4, !dbg !177
  call void @execute(i32 noundef %131), !dbg !179
  %132 = load ptr, ptr %2, align 8, !dbg !180
  %133 = getelementptr inbounds nuw i32, ptr %132, i32 1, !dbg !180
  store ptr %133, ptr %2, align 8, !dbg !180
  %134 = load i32, ptr %132, align 4, !dbg !181
  %135 = sext i32 %134 to i64, !dbg !182
  %136 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %135, !dbg !182
  %137 = load ptr, ptr %136, align 8, !dbg !182
  br label %10, !dbg !183

138:                                              ; preds = %10
    #dbg_label(!184, !185)
  store i32 15, ptr %3, align 4, !dbg !185
  br label %139, !dbg !185

139:                                              ; preds = %4, %138
  %140 = load i32, ptr %3, align 4, !dbg !186
  call void @execute(i32 noundef %140), !dbg !188
  %141 = load ptr, ptr %2, align 8, !dbg !189
  %142 = getelementptr inbounds nuw i32, ptr %141, i32 1, !dbg !189
  store ptr %142, ptr %2, align 8, !dbg !189
  %143 = load i32, ptr %141, align 4, !dbg !190
  %144 = sext i32 %143 to i64, !dbg !191
  %145 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %144, !dbg !191
  %146 = load ptr, ptr %145, align 8, !dbg !191
  br label %10, !dbg !192

147:                                              ; preds = %10
    #dbg_label(!193, !194)
  store i32 16, ptr %3, align 4, !dbg !194
  br label %148, !dbg !194

148:                                              ; preds = %4, %147
  %149 = load i32, ptr %3, align 4, !dbg !195
  call void @execute(i32 noundef %149), !dbg !197
  %150 = load ptr, ptr %2, align 8, !dbg !198
  %151 = getelementptr inbounds nuw i32, ptr %150, i32 1, !dbg !198
  store ptr %151, ptr %2, align 8, !dbg !198
  %152 = load i32, ptr %150, align 4, !dbg !199
  %153 = sext i32 %152 to i64, !dbg !200
  %154 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %153, !dbg !200
  %155 = load ptr, ptr %154, align 8, !dbg !200
  br label %10, !dbg !201

156:                                              ; preds = %10
    #dbg_label(!202, !203)
  store i32 17, ptr %3, align 4, !dbg !203
  br label %157, !dbg !203

157:                                              ; preds = %4, %156
  %158 = load i32, ptr %3, align 4, !dbg !204
  call void @execute(i32 noundef %158), !dbg !206
  %159 = load ptr, ptr %2, align 8, !dbg !207
  %160 = getelementptr inbounds nuw i32, ptr %159, i32 1, !dbg !207
  store ptr %160, ptr %2, align 8, !dbg !207
  %161 = load i32, ptr %159, align 4, !dbg !208
  %162 = sext i32 %161 to i64, !dbg !209
  %163 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %162, !dbg !209
  %164 = load ptr, ptr %163, align 8, !dbg !209
  br label %10, !dbg !210

165:                                              ; preds = %10
    #dbg_label(!211, !212)
  store i32 18, ptr %3, align 4, !dbg !212
  br label %166, !dbg !212

166:                                              ; preds = %4, %165
  %167 = load i32, ptr %3, align 4, !dbg !213
  call void @execute(i32 noundef %167), !dbg !215
  %168 = load ptr, ptr %2, align 8, !dbg !216
  %169 = getelementptr inbounds nuw i32, ptr %168, i32 1, !dbg !216
  store ptr %169, ptr %2, align 8, !dbg !216
  %170 = load i32, ptr %168, align 4, !dbg !217
  %171 = sext i32 %170 to i64, !dbg !218
  %172 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %171, !dbg !218
  %173 = load ptr, ptr %172, align 8, !dbg !218
  br label %10, !dbg !219

174:                                              ; preds = %10
    #dbg_label(!220, !221)
  store i32 19, ptr %3, align 4, !dbg !221
  br label %175, !dbg !221

175:                                              ; preds = %4, %174
  %176 = load i32, ptr %3, align 4, !dbg !222
  call void @execute(i32 noundef %176), !dbg !224
  %177 = load ptr, ptr %2, align 8, !dbg !225
  %178 = getelementptr inbounds nuw i32, ptr %177, i32 1, !dbg !225
  store ptr %178, ptr %2, align 8, !dbg !225
  %179 = load i32, ptr %177, align 4, !dbg !226
  %180 = sext i32 %179 to i64, !dbg !227
  %181 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %180, !dbg !227
  %182 = load ptr, ptr %181, align 8, !dbg !227
  br label %10, !dbg !228

183:                                              ; preds = %10
    #dbg_label(!229, !230)
  store i32 20, ptr %3, align 4, !dbg !230
  br label %184, !dbg !230

184:                                              ; preds = %4, %183
  %185 = load i32, ptr %3, align 4, !dbg !231
  call void @execute(i32 noundef %185), !dbg !233
  %186 = load ptr, ptr %2, align 8, !dbg !234
  %187 = getelementptr inbounds nuw i32, ptr %186, i32 1, !dbg !234
  store ptr %187, ptr %2, align 8, !dbg !234
  %188 = load i32, ptr %186, align 4, !dbg !235
  %189 = sext i32 %188 to i64, !dbg !236
  %190 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %189, !dbg !236
  %191 = load ptr, ptr %190, align 8, !dbg !236
  br label %10, !dbg !237

192:                                              ; preds = %10
    #dbg_label(!238, !239)
  store i32 21, ptr %3, align 4, !dbg !239
  br label %193, !dbg !239

193:                                              ; preds = %4, %192
  %194 = load i32, ptr %3, align 4, !dbg !240
  call void @execute(i32 noundef %194), !dbg !242
  %195 = load ptr, ptr %2, align 8, !dbg !243
  %196 = getelementptr inbounds nuw i32, ptr %195, i32 1, !dbg !243
  store ptr %196, ptr %2, align 8, !dbg !243
  %197 = load i32, ptr %195, align 4, !dbg !244
  %198 = sext i32 %197 to i64, !dbg !245
  %199 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %198, !dbg !245
  %200 = load ptr, ptr %199, align 8, !dbg !245
  br label %10, !dbg !246

201:                                              ; preds = %10
    #dbg_label(!247, !248)
  store i32 22, ptr %3, align 4, !dbg !248
  br label %202, !dbg !248

202:                                              ; preds = %4, %201
  %203 = load i32, ptr %3, align 4, !dbg !249
  call void @execute(i32 noundef %203), !dbg !251
  %204 = load ptr, ptr %2, align 8, !dbg !252
  %205 = getelementptr inbounds nuw i32, ptr %204, i32 1, !dbg !252
  store ptr %205, ptr %2, align 8, !dbg !252
  %206 = load i32, ptr %204, align 4, !dbg !253
  %207 = sext i32 %206 to i64, !dbg !254
  %208 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %207, !dbg !254
  %209 = load ptr, ptr %208, align 8, !dbg !254
  br label %10, !dbg !255

210:                                              ; preds = %10
    #dbg_label(!256, !257)
  store i32 23, ptr %3, align 4, !dbg !257
  br label %211, !dbg !257

211:                                              ; preds = %4, %210
  %212 = load i32, ptr %3, align 4, !dbg !258
  call void @execute(i32 noundef %212), !dbg !260
  %213 = load ptr, ptr %2, align 8, !dbg !261
  %214 = getelementptr inbounds nuw i32, ptr %213, i32 1, !dbg !261
  store ptr %214, ptr %2, align 8, !dbg !261
  %215 = load i32, ptr %213, align 4, !dbg !262
  %216 = sext i32 %215 to i64, !dbg !263
  %217 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %216, !dbg !263
  %218 = load ptr, ptr %217, align 8, !dbg !263
  br label %10, !dbg !264

219:                                              ; preds = %10
    #dbg_label(!265, !266)
  store i32 24, ptr %3, align 4, !dbg !266
  br label %220, !dbg !266

220:                                              ; preds = %4, %219
  %221 = load i32, ptr %3, align 4, !dbg !267
  call void @execute(i32 noundef %221), !dbg !269
  %222 = load ptr, ptr %2, align 8, !dbg !270
  %223 = getelementptr inbounds nuw i32, ptr %222, i32 1, !dbg !270
  store ptr %223, ptr %2, align 8, !dbg !270
  %224 = load i32, ptr %222, align 4, !dbg !271
  %225 = sext i32 %224 to i64, !dbg !272
  %226 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %225, !dbg !272
  %227 = load ptr, ptr %226, align 8, !dbg !272
  br label %10, !dbg !273

228:                                              ; preds = %10
    #dbg_label(!274, !275)
  store i32 25, ptr %3, align 4, !dbg !275
  br label %229, !dbg !275

229:                                              ; preds = %4, %228
  %230 = load i32, ptr %3, align 4, !dbg !276
  call void @execute(i32 noundef %230), !dbg !278
  %231 = load ptr, ptr %2, align 8, !dbg !279
  %232 = getelementptr inbounds nuw i32, ptr %231, i32 1, !dbg !279
  store ptr %232, ptr %2, align 8, !dbg !279
  %233 = load i32, ptr %231, align 4, !dbg !280
  %234 = sext i32 %233 to i64, !dbg !281
  %235 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %234, !dbg !281
  %236 = load ptr, ptr %235, align 8, !dbg !281
  br label %10, !dbg !282

237:                                              ; preds = %10
    #dbg_label(!283, !284)
  store i32 26, ptr %3, align 4, !dbg !284
  br label %238, !dbg !284

238:                                              ; preds = %4, %237
  %239 = load i32, ptr %3, align 4, !dbg !285
  call void @execute(i32 noundef %239), !dbg !287
  %240 = load ptr, ptr %2, align 8, !dbg !288
  %241 = getelementptr inbounds nuw i32, ptr %240, i32 1, !dbg !288
  store ptr %241, ptr %2, align 8, !dbg !288
  %242 = load i32, ptr %240, align 4, !dbg !289
  %243 = sext i32 %242 to i64, !dbg !290
  %244 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %243, !dbg !290
  %245 = load ptr, ptr %244, align 8, !dbg !290
  br label %10, !dbg !291

246:                                              ; preds = %10
    #dbg_label(!292, !293)
  store i32 27, ptr %3, align 4, !dbg !293
  br label %247, !dbg !293

247:                                              ; preds = %4, %246
  %248 = load i32, ptr %3, align 4, !dbg !294
  call void @execute(i32 noundef %248), !dbg !296
  %249 = load ptr, ptr %2, align 8, !dbg !297
  %250 = getelementptr inbounds nuw i32, ptr %249, i32 1, !dbg !297
  store ptr %250, ptr %2, align 8, !dbg !297
  %251 = load i32, ptr %249, align 4, !dbg !298
  %252 = sext i32 %251 to i64, !dbg !299
  %253 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %252, !dbg !299
  %254 = load ptr, ptr %253, align 8, !dbg !299
  br label %10, !dbg !300

255:                                              ; preds = %10
    #dbg_label(!301, !302)
  store i32 28, ptr %3, align 4, !dbg !302
  br label %256, !dbg !302

256:                                              ; preds = %4, %255
  %257 = load i32, ptr %3, align 4, !dbg !303
  call void @execute(i32 noundef %257), !dbg !305
  %258 = load ptr, ptr %2, align 8, !dbg !306
  %259 = getelementptr inbounds nuw i32, ptr %258, i32 1, !dbg !306
  store ptr %259, ptr %2, align 8, !dbg !306
  %260 = load i32, ptr %258, align 4, !dbg !307
  %261 = sext i32 %260 to i64, !dbg !308
  %262 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %261, !dbg !308
  %263 = load ptr, ptr %262, align 8, !dbg !308
  br label %10, !dbg !309

264:                                              ; preds = %10
    #dbg_label(!310, !311)
  store i32 29, ptr %3, align 4, !dbg !311
  br label %265, !dbg !311

265:                                              ; preds = %4, %264
  %266 = load i32, ptr %3, align 4, !dbg !312
  call void @execute(i32 noundef %266), !dbg !314
  %267 = load ptr, ptr %2, align 8, !dbg !315
  %268 = getelementptr inbounds nuw i32, ptr %267, i32 1, !dbg !315
  store ptr %268, ptr %2, align 8, !dbg !315
  %269 = load i32, ptr %267, align 4, !dbg !316
  %270 = sext i32 %269 to i64, !dbg !317
  %271 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %270, !dbg !317
  %272 = load ptr, ptr %271, align 8, !dbg !317
  br label %10, !dbg !318

273:                                              ; preds = %10
    #dbg_label(!319, !320)
  store i32 30, ptr %3, align 4, !dbg !320
  br label %274, !dbg !320

274:                                              ; preds = %4, %273
  %275 = load i32, ptr %3, align 4, !dbg !321
  call void @execute(i32 noundef %275), !dbg !323
  %276 = load ptr, ptr %2, align 8, !dbg !324
  %277 = getelementptr inbounds nuw i32, ptr %276, i32 1, !dbg !324
  store ptr %277, ptr %2, align 8, !dbg !324
  %278 = load i32, ptr %276, align 4, !dbg !325
  %279 = sext i32 %278 to i64, !dbg !326
  %280 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %279, !dbg !326
  %281 = load ptr, ptr %280, align 8, !dbg !326
  br label %10, !dbg !327

282:                                              ; preds = %10
    #dbg_label(!328, !329)
  store i32 31, ptr %3, align 4, !dbg !329
  br label %283, !dbg !329

283:                                              ; preds = %4, %282
  %284 = load i32, ptr %3, align 4, !dbg !330
  call void @execute(i32 noundef %284), !dbg !332
  %285 = load ptr, ptr %2, align 8, !dbg !333
  %286 = getelementptr inbounds nuw i32, ptr %285, i32 1, !dbg !333
  store ptr %286, ptr %2, align 8, !dbg !333
  %287 = load i32, ptr %285, align 4, !dbg !334
  %288 = sext i32 %287 to i64, !dbg !335
  %289 = getelementptr inbounds [32 x ptr], ptr @eval.dispatch, i64 0, i64 %288, !dbg !335
  %290 = load ptr, ptr %289, align 8, !dbg !335
  br label %10, !dbg !336

291:                                              ; preds = %4
  br label %4, !dbg !48, !llvm.loop !337
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !339 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !342, !DIExpression(), !344)
  store i32 2048, ptr %2, align 4, !dbg !344
  %6 = call ptr @llvm.stacksave.p0(), !dbg !345
  store ptr %6, ptr %3, align 8, !dbg !345
  %7 = alloca i32, i64 2048, align 16, !dbg !345
    #dbg_declare(ptr %7, !346, !DIExpression(), !350)
    #dbg_declare(ptr %4, !351, !DIExpression(), !353)
  store i32 0, ptr %4, align 4, !dbg !353
  br label %8, !dbg !354

8:                                                ; preds = %18, %0
  %9 = load i32, ptr %4, align 4, !dbg !355
  %10 = icmp slt i32 %9, 2047, !dbg !357
  br i1 %10, label %11, label %21, !dbg !358

11:                                               ; preds = %8
  %12 = load i32, ptr %4, align 4, !dbg !359
  %13 = srem i32 %12, 31, !dbg !360
  %14 = add nsw i32 %13, 1, !dbg !361
  %15 = load i32, ptr %4, align 4, !dbg !362
  %16 = sext i32 %15 to i64, !dbg !363
  %17 = getelementptr inbounds i32, ptr %7, i64 %16, !dbg !363
  store i32 %14, ptr %17, align 4, !dbg !364
  br label %18, !dbg !363

18:                                               ; preds = %11
  %19 = load i32, ptr %4, align 4, !dbg !365
  %20 = add nsw i32 %19, 1, !dbg !365
  store i32 %20, ptr %4, align 4, !dbg !365
  br label %8, !dbg !366, !llvm.loop !367

21:                                               ; preds = %8
  %22 = getelementptr inbounds i32, ptr %7, i64 2047, !dbg !370
  store i32 0, ptr %22, align 4, !dbg !371
    #dbg_declare(ptr %5, !372, !DIExpression(), !374)
  store i32 0, ptr %5, align 4, !dbg !374
  br label %23, !dbg !375

23:                                               ; preds = %27, %21
  %24 = load i32, ptr %5, align 4, !dbg !376
  %25 = icmp slt i32 %24, 100000, !dbg !378
  br i1 %25, label %26, label %30, !dbg !379

26:                                               ; preds = %23
  call void @eval(ptr noundef %7), !dbg !380
  br label %27, !dbg !382

27:                                               ; preds = %26
  %28 = load i32, ptr %5, align 4, !dbg !383
  %29 = add nsw i32 %28, 1, !dbg !383
  store i32 %29, ptr %5, align 4, !dbg !383
  br label %23, !dbg !384, !llvm.loop !385

30:                                               ; preds = %23
  %31 = load i32, ptr @sum, align 4, !dbg !387
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %31), !dbg !388
  store i32 0, ptr %1, align 4, !dbg !389
  %33 = load ptr, ptr %3, align 8, !dbg !390
  call void @llvm.stackrestore.p0(ptr %33), !dbg !390
  %34 = load i32, ptr %1, align 4, !dbg !390
  ret i32 %34, !dbg !390
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare ptr @llvm.stacksave.p0() #1

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.stackrestore.p0(ptr) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!28, !29, !30, !31, !32, !33}
!llvm.ident = !{!34}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "sum", scope: !2, file: !3, line: 20, type: !11, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/evalloop.c", directory: ".", checksumkind: CSK_MD5, checksum: "b3ac16b612518acdb31c69066fae9f1f")
!4 = !{!0, !5}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 119, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 72, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 9)
!11 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !12, line: 26, baseType: !13)
!12 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "ec277c3090dac8ed1009245094b87678")
!13 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !14, line: 42, baseType: !15)
!14 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "bcb6d4a34cad6d89d16a897638e8f5b7")
!15 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(name: "dispatch", scope: !18, file: !3, line: 30, type: !24, isLocal: true, isDefinition: true)
!18 = distinct !DISubprogram(name: "eval", scope: !3, file: !3, line: 29, type: !19, scopeLine: 29, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !23)
!19 = !DISubroutineType(types: !20)
!20 = !{null, !21}
!21 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !22, size: 64)
!22 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!23 = !{!16}
!24 = !DICompositeType(tag: DW_TAG_array_type, baseType: !25, size: 2048, elements: !26)
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!26 = !{!27}
!27 = !DISubrange(count: 32)
!28 = !{i32 7, !"Dwarf Version", i32 5}
!29 = !{i32 2, !"Debug Info Version", i32 3}
!30 = !{i32 8, !"PIC Level", i32 2}
!31 = !{i32 7, !"PIE Level", i32 2}
!32 = !{i32 7, !"uwtable", i32 2}
!33 = !{i32 7, !"frame-pointer", i32 2}
!34 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!35 = distinct !DISubprogram(name: "execute", scope: !3, file: !3, line: 25, type: !36, scopeLine: 25, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !38)
!36 = !DISubroutineType(types: !37)
!37 = !{null, !22}
!38 = !{}
!39 = !DILocalVariable(name: "code", arg: 1, scope: !35, file: !3, line: 25, type: !22)
!40 = !DILocation(line: 25, column: 18, scope: !35)
!41 = !DILocation(line: 26, column: 10, scope: !35)
!42 = !DILocation(line: 26, column: 7, scope: !35)
!43 = !DILocation(line: 27, column: 1, scope: !35)
!44 = !DILocalVariable(name: "p", arg: 1, scope: !18, file: !3, line: 29, type: !21)
!45 = !DILocation(line: 29, column: 16, scope: !18)
!46 = !DILocalVariable(name: "opcode", scope: !18, file: !3, line: 65, type: !22)
!47 = !DILocation(line: 65, column: 7, scope: !18)
!48 = !DILocation(line: 66, column: 3, scope: !18)
!49 = !DILocation(line: 67, column: 14, scope: !50)
!50 = distinct !DILexicalBlock(scope: !18, file: !3, line: 66, column: 13)
!51 = !DILocation(line: 67, column: 12, scope: !50)
!52 = !DILocation(line: 67, column: 5, scope: !50)
!53 = !DILabel(scope: !54, name: "L0", file: !3, line: 68, column: 7)
!54 = distinct !DILexicalBlock(scope: !50, file: !3, line: 67, column: 18)
!55 = !DILocation(line: 68, column: 7, scope: !54)
!56 = !DILocation(line: 68, column: 19, scope: !57)
!57 = distinct !DILexicalBlock(scope: !54, file: !3, line: 68, column: 17)
!58 = !DILabel(scope: !54, name: "L1", file: !3, line: 69, column: 7)
!59 = !DILocation(line: 69, column: 7, scope: !54)
!60 = !DILocation(line: 69, column: 28, scope: !61)
!61 = distinct !DILexicalBlock(scope: !54, file: !3, line: 69, column: 17)
!62 = !DILocation(line: 69, column: 19, scope: !61)
!63 = !DILocation(line: 69, column: 54, scope: !61)
!64 = !DILocation(line: 69, column: 52, scope: !61)
!65 = !DILocation(line: 69, column: 43, scope: !61)
!66 = !DILocation(line: 69, column: 37, scope: !61)
!67 = !DILabel(scope: !54, name: "L2", file: !3, line: 70, column: 7)
!68 = !DILocation(line: 70, column: 7, scope: !54)
!69 = !DILocation(line: 70, column: 28, scope: !70)
!70 = distinct !DILexicalBlock(scope: !54, file: !3, line: 70, column: 17)
!71 = !DILocation(line: 70, column: 19, scope: !70)
!72 = !DILocation(line: 70, column: 54, scope: !70)
!73 = !DILocation(line: 70, column: 52, scope: !70)
!74 = !DILocation(line: 70, column: 43, scope: !70)
!75 = !DILocation(line: 70, column: 37, scope: !70)
!76 = !DILabel(scope: !54, name: "L3", file: !3, line: 71, column: 7)
!77 = !DILocation(line: 71, column: 7, scope: !54)
!78 = !DILocation(line: 71, column: 28, scope: !79)
!79 = distinct !DILexicalBlock(scope: !54, file: !3, line: 71, column: 17)
!80 = !DILocation(line: 71, column: 19, scope: !79)
!81 = !DILocation(line: 71, column: 54, scope: !79)
!82 = !DILocation(line: 71, column: 52, scope: !79)
!83 = !DILocation(line: 71, column: 43, scope: !79)
!84 = !DILocation(line: 71, column: 37, scope: !79)
!85 = !DILabel(scope: !54, name: "L4", file: !3, line: 72, column: 7)
!86 = !DILocation(line: 72, column: 7, scope: !54)
!87 = !DILocation(line: 72, column: 28, scope: !88)
!88 = distinct !DILexicalBlock(scope: !54, file: !3, line: 72, column: 17)
!89 = !DILocation(line: 72, column: 19, scope: !88)
!90 = !DILocation(line: 72, column: 54, scope: !88)
!91 = !DILocation(line: 72, column: 52, scope: !88)
!92 = !DILocation(line: 72, column: 43, scope: !88)
!93 = !DILocation(line: 72, column: 37, scope: !88)
!94 = !DILabel(scope: !54, name: "L5", file: !3, line: 73, column: 7)
!95 = !DILocation(line: 73, column: 7, scope: !54)
!96 = !DILocation(line: 73, column: 28, scope: !97)
!97 = distinct !DILexicalBlock(scope: !54, file: !3, line: 73, column: 17)
!98 = !DILocation(line: 73, column: 19, scope: !97)
!99 = !DILocation(line: 73, column: 54, scope: !97)
!100 = !DILocation(line: 73, column: 52, scope: !97)
!101 = !DILocation(line: 73, column: 43, scope: !97)
!102 = !DILocation(line: 73, column: 37, scope: !97)
!103 = !DILabel(scope: !54, name: "L6", file: !3, line: 74, column: 7)
!104 = !DILocation(line: 74, column: 7, scope: !54)
!105 = !DILocation(line: 74, column: 28, scope: !106)
!106 = distinct !DILexicalBlock(scope: !54, file: !3, line: 74, column: 17)
!107 = !DILocation(line: 74, column: 19, scope: !106)
!108 = !DILocation(line: 74, column: 54, scope: !106)
!109 = !DILocation(line: 74, column: 52, scope: !106)
!110 = !DILocation(line: 74, column: 43, scope: !106)
!111 = !DILocation(line: 74, column: 37, scope: !106)
!112 = !DILabel(scope: !54, name: "L7", file: !3, line: 75, column: 7)
!113 = !DILocation(line: 75, column: 7, scope: !54)
!114 = !DILocation(line: 75, column: 28, scope: !115)
!115 = distinct !DILexicalBlock(scope: !54, file: !3, line: 75, column: 17)
!116 = !DILocation(line: 75, column: 19, scope: !115)
!117 = !DILocation(line: 75, column: 54, scope: !115)
!118 = !DILocation(line: 75, column: 52, scope: !115)
!119 = !DILocation(line: 75, column: 43, scope: !115)
!120 = !DILocation(line: 75, column: 37, scope: !115)
!121 = !DILabel(scope: !54, name: "L8", file: !3, line: 76, column: 7)
!122 = !DILocation(line: 76, column: 7, scope: !54)
!123 = !DILocation(line: 76, column: 28, scope: !124)
!124 = distinct !DILexicalBlock(scope: !54, file: !3, line: 76, column: 17)
!125 = !DILocation(line: 76, column: 19, scope: !124)
!126 = !DILocation(line: 76, column: 54, scope: !124)
!127 = !DILocation(line: 76, column: 52, scope: !124)
!128 = !DILocation(line: 76, column: 43, scope: !124)
!129 = !DILocation(line: 76, column: 37, scope: !124)
!130 = !DILabel(scope: !54, name: "L9", file: !3, line: 77, column: 7)
!131 = !DILocation(line: 77, column: 7, scope: !54)
!132 = !DILocation(line: 77, column: 28, scope: !133)
!133 = distinct !DILexicalBlock(scope: !54, file: !3, line: 77, column: 17)
!134 = !DILocation(line: 77, column: 19, scope: !133)
!135 = !DILocation(line: 77, column: 54, scope: !133)
!136 = !DILocation(line: 77, column: 52, scope: !133)
!137 = !DILocation(line: 77, column: 43, scope: !133)
!138 = !DILocation(line: 77, column: 37, scope: !133)
!139 = !DILabel(scope: !54, name: "L10", file: !3, line: 78, column: 7)
!140 = !DILocation(line: 78, column: 7, scope: !54)
!141 = !DILocation(line: 78, column: 29, scope: !142)
!142 = distinct !DILexicalBlock(scope: !54, file: !3, line: 78, column: 18)
!143 = !DILocation(line: 78, column: 20, scope: !142)
!144 = !DILocation(line: 78, column: 55, scope: !142)
!145 = !DILocation(line: 78, column: 53, scope: !142)
!146 = !DILocation(line: 78, column: 44, scope: !142)
!147 = !DILocation(line: 78, column: 38, scope: !142)
!148 = !DILabel(scope: !54, name: "L11", file: !3, line: 79, column: 7)
!149 = !DILocation(line: 79, column: 7, scope: !54)
!150 = !DILocation(line: 79, column: 29, scope: !151)
!151 = distinct !DILexicalBlock(scope: !54, file: !3, line: 79, column: 18)
!152 = !DILocation(line: 79, column: 20, scope: !151)
!153 = !DILocation(line: 79, column: 55, scope: !151)
!154 = !DILocation(line: 79, column: 53, scope: !151)
!155 = !DILocation(line: 79, column: 44, scope: !151)
!156 = !DILocation(line: 79, column: 38, scope: !151)
!157 = !DILabel(scope: !54, name: "L12", file: !3, line: 80, column: 7)
!158 = !DILocation(line: 80, column: 7, scope: !54)
!159 = !DILocation(line: 80, column: 29, scope: !160)
!160 = distinct !DILexicalBlock(scope: !54, file: !3, line: 80, column: 18)
!161 = !DILocation(line: 80, column: 20, scope: !160)
!162 = !DILocation(line: 80, column: 55, scope: !160)
!163 = !DILocation(line: 80, column: 53, scope: !160)
!164 = !DILocation(line: 80, column: 44, scope: !160)
!165 = !DILocation(line: 80, column: 38, scope: !160)
!166 = !DILabel(scope: !54, name: "L13", file: !3, line: 81, column: 7)
!167 = !DILocation(line: 81, column: 7, scope: !54)
!168 = !DILocation(line: 81, column: 29, scope: !169)
!169 = distinct !DILexicalBlock(scope: !54, file: !3, line: 81, column: 18)
!170 = !DILocation(line: 81, column: 20, scope: !169)
!171 = !DILocation(line: 81, column: 55, scope: !169)
!172 = !DILocation(line: 81, column: 53, scope: !169)
!173 = !DILocation(line: 81, column: 44, scope: !169)
!174 = !DILocation(line: 81, column: 38, scope: !169)
!175 = !DILabel(scope: !54, name: "L14", file: !3, line: 82, column: 7)
!176 = !DILocation(line: 82, column: 7, scope: !54)
!177 = !DILocation(line: 82, column: 29, scope: !178)
!178 = distinct !DILexicalBlock(scope: !54, file: !3, line: 82, column: 18)
!179 = !DILocation(line: 82, column: 20, scope: !178)
!180 = !DILocation(line: 82, column: 55, scope: !178)
!181 = !DILocation(line: 82, column: 53, scope: !178)
!182 = !DILocation(line: 82, column: 44, scope: !178)
!183 = !DILocation(line: 82, column: 38, scope: !178)
!184 = !DILabel(scope: !54, name: "L15", file: !3, line: 83, column: 7)
!185 = !DILocation(line: 83, column: 7, scope: !54)
!186 = !DILocation(line: 83, column: 29, scope: !187)
!187 = distinct !DILexicalBlock(scope: !54, file: !3, line: 83, column: 18)
!188 = !DILocation(line: 83, column: 20, scope: !187)
!189 = !DILocation(line: 83, column: 55, scope: !187)
!190 = !DILocation(line: 83, column: 53, scope: !187)
!191 = !DILocation(line: 83, column: 44, scope: !187)
!192 = !DILocation(line: 83, column: 38, scope: !187)
!193 = !DILabel(scope: !54, name: "L16", file: !3, line: 84, column: 7)
!194 = !DILocation(line: 84, column: 7, scope: !54)
!195 = !DILocation(line: 84, column: 29, scope: !196)
!196 = distinct !DILexicalBlock(scope: !54, file: !3, line: 84, column: 18)
!197 = !DILocation(line: 84, column: 20, scope: !196)
!198 = !DILocation(line: 84, column: 55, scope: !196)
!199 = !DILocation(line: 84, column: 53, scope: !196)
!200 = !DILocation(line: 84, column: 44, scope: !196)
!201 = !DILocation(line: 84, column: 38, scope: !196)
!202 = !DILabel(scope: !54, name: "L17", file: !3, line: 85, column: 7)
!203 = !DILocation(line: 85, column: 7, scope: !54)
!204 = !DILocation(line: 85, column: 29, scope: !205)
!205 = distinct !DILexicalBlock(scope: !54, file: !3, line: 85, column: 18)
!206 = !DILocation(line: 85, column: 20, scope: !205)
!207 = !DILocation(line: 85, column: 55, scope: !205)
!208 = !DILocation(line: 85, column: 53, scope: !205)
!209 = !DILocation(line: 85, column: 44, scope: !205)
!210 = !DILocation(line: 85, column: 38, scope: !205)
!211 = !DILabel(scope: !54, name: "L18", file: !3, line: 86, column: 7)
!212 = !DILocation(line: 86, column: 7, scope: !54)
!213 = !DILocation(line: 86, column: 29, scope: !214)
!214 = distinct !DILexicalBlock(scope: !54, file: !3, line: 86, column: 18)
!215 = !DILocation(line: 86, column: 20, scope: !214)
!216 = !DILocation(line: 86, column: 55, scope: !214)
!217 = !DILocation(line: 86, column: 53, scope: !214)
!218 = !DILocation(line: 86, column: 44, scope: !214)
!219 = !DILocation(line: 86, column: 38, scope: !214)
!220 = !DILabel(scope: !54, name: "L19", file: !3, line: 87, column: 7)
!221 = !DILocation(line: 87, column: 7, scope: !54)
!222 = !DILocation(line: 87, column: 29, scope: !223)
!223 = distinct !DILexicalBlock(scope: !54, file: !3, line: 87, column: 18)
!224 = !DILocation(line: 87, column: 20, scope: !223)
!225 = !DILocation(line: 87, column: 55, scope: !223)
!226 = !DILocation(line: 87, column: 53, scope: !223)
!227 = !DILocation(line: 87, column: 44, scope: !223)
!228 = !DILocation(line: 87, column: 38, scope: !223)
!229 = !DILabel(scope: !54, name: "L20", file: !3, line: 88, column: 7)
!230 = !DILocation(line: 88, column: 7, scope: !54)
!231 = !DILocation(line: 88, column: 29, scope: !232)
!232 = distinct !DILexicalBlock(scope: !54, file: !3, line: 88, column: 18)
!233 = !DILocation(line: 88, column: 20, scope: !232)
!234 = !DILocation(line: 88, column: 55, scope: !232)
!235 = !DILocation(line: 88, column: 53, scope: !232)
!236 = !DILocation(line: 88, column: 44, scope: !232)
!237 = !DILocation(line: 88, column: 38, scope: !232)
!238 = !DILabel(scope: !54, name: "L21", file: !3, line: 89, column: 7)
!239 = !DILocation(line: 89, column: 7, scope: !54)
!240 = !DILocation(line: 89, column: 29, scope: !241)
!241 = distinct !DILexicalBlock(scope: !54, file: !3, line: 89, column: 18)
!242 = !DILocation(line: 89, column: 20, scope: !241)
!243 = !DILocation(line: 89, column: 55, scope: !241)
!244 = !DILocation(line: 89, column: 53, scope: !241)
!245 = !DILocation(line: 89, column: 44, scope: !241)
!246 = !DILocation(line: 89, column: 38, scope: !241)
!247 = !DILabel(scope: !54, name: "L22", file: !3, line: 90, column: 7)
!248 = !DILocation(line: 90, column: 7, scope: !54)
!249 = !DILocation(line: 90, column: 29, scope: !250)
!250 = distinct !DILexicalBlock(scope: !54, file: !3, line: 90, column: 18)
!251 = !DILocation(line: 90, column: 20, scope: !250)
!252 = !DILocation(line: 90, column: 55, scope: !250)
!253 = !DILocation(line: 90, column: 53, scope: !250)
!254 = !DILocation(line: 90, column: 44, scope: !250)
!255 = !DILocation(line: 90, column: 38, scope: !250)
!256 = !DILabel(scope: !54, name: "L23", file: !3, line: 91, column: 7)
!257 = !DILocation(line: 91, column: 7, scope: !54)
!258 = !DILocation(line: 91, column: 29, scope: !259)
!259 = distinct !DILexicalBlock(scope: !54, file: !3, line: 91, column: 18)
!260 = !DILocation(line: 91, column: 20, scope: !259)
!261 = !DILocation(line: 91, column: 55, scope: !259)
!262 = !DILocation(line: 91, column: 53, scope: !259)
!263 = !DILocation(line: 91, column: 44, scope: !259)
!264 = !DILocation(line: 91, column: 38, scope: !259)
!265 = !DILabel(scope: !54, name: "L24", file: !3, line: 92, column: 7)
!266 = !DILocation(line: 92, column: 7, scope: !54)
!267 = !DILocation(line: 92, column: 29, scope: !268)
!268 = distinct !DILexicalBlock(scope: !54, file: !3, line: 92, column: 18)
!269 = !DILocation(line: 92, column: 20, scope: !268)
!270 = !DILocation(line: 92, column: 55, scope: !268)
!271 = !DILocation(line: 92, column: 53, scope: !268)
!272 = !DILocation(line: 92, column: 44, scope: !268)
!273 = !DILocation(line: 92, column: 38, scope: !268)
!274 = !DILabel(scope: !54, name: "L25", file: !3, line: 93, column: 7)
!275 = !DILocation(line: 93, column: 7, scope: !54)
!276 = !DILocation(line: 93, column: 29, scope: !277)
!277 = distinct !DILexicalBlock(scope: !54, file: !3, line: 93, column: 18)
!278 = !DILocation(line: 93, column: 20, scope: !277)
!279 = !DILocation(line: 93, column: 55, scope: !277)
!280 = !DILocation(line: 93, column: 53, scope: !277)
!281 = !DILocation(line: 93, column: 44, scope: !277)
!282 = !DILocation(line: 93, column: 38, scope: !277)
!283 = !DILabel(scope: !54, name: "L26", file: !3, line: 94, column: 7)
!284 = !DILocation(line: 94, column: 7, scope: !54)
!285 = !DILocation(line: 94, column: 29, scope: !286)
!286 = distinct !DILexicalBlock(scope: !54, file: !3, line: 94, column: 18)
!287 = !DILocation(line: 94, column: 20, scope: !286)
!288 = !DILocation(line: 94, column: 55, scope: !286)
!289 = !DILocation(line: 94, column: 53, scope: !286)
!290 = !DILocation(line: 94, column: 44, scope: !286)
!291 = !DILocation(line: 94, column: 38, scope: !286)
!292 = !DILabel(scope: !54, name: "L27", file: !3, line: 95, column: 7)
!293 = !DILocation(line: 95, column: 7, scope: !54)
!294 = !DILocation(line: 95, column: 29, scope: !295)
!295 = distinct !DILexicalBlock(scope: !54, file: !3, line: 95, column: 18)
!296 = !DILocation(line: 95, column: 20, scope: !295)
!297 = !DILocation(line: 95, column: 55, scope: !295)
!298 = !DILocation(line: 95, column: 53, scope: !295)
!299 = !DILocation(line: 95, column: 44, scope: !295)
!300 = !DILocation(line: 95, column: 38, scope: !295)
!301 = !DILabel(scope: !54, name: "L28", file: !3, line: 96, column: 7)
!302 = !DILocation(line: 96, column: 7, scope: !54)
!303 = !DILocation(line: 96, column: 29, scope: !304)
!304 = distinct !DILexicalBlock(scope: !54, file: !3, line: 96, column: 18)
!305 = !DILocation(line: 96, column: 20, scope: !304)
!306 = !DILocation(line: 96, column: 55, scope: !304)
!307 = !DILocation(line: 96, column: 53, scope: !304)
!308 = !DILocation(line: 96, column: 44, scope: !304)
!309 = !DILocation(line: 96, column: 38, scope: !304)
!310 = !DILabel(scope: !54, name: "L29", file: !3, line: 97, column: 7)
!311 = !DILocation(line: 97, column: 7, scope: !54)
!312 = !DILocation(line: 97, column: 29, scope: !313)
!313 = distinct !DILexicalBlock(scope: !54, file: !3, line: 97, column: 18)
!314 = !DILocation(line: 97, column: 20, scope: !313)
!315 = !DILocation(line: 97, column: 55, scope: !313)
!316 = !DILocation(line: 97, column: 53, scope: !313)
!317 = !DILocation(line: 97, column: 44, scope: !313)
!318 = !DILocation(line: 97, column: 38, scope: !313)
!319 = !DILabel(scope: !54, name: "L30", file: !3, line: 98, column: 7)
!320 = !DILocation(line: 98, column: 7, scope: !54)
!321 = !DILocation(line: 98, column: 29, scope: !322)
!322 = distinct !DILexicalBlock(scope: !54, file: !3, line: 98, column: 18)
!323 = !DILocation(line: 98, column: 20, scope: !322)
!324 = !DILocation(line: 98, column: 55, scope: !322)
!325 = !DILocation(line: 98, column: 53, scope: !322)
!326 = !DILocation(line: 98, column: 44, scope: !322)
!327 = !DILocation(line: 98, column: 38, scope: !322)
!328 = !DILabel(scope: !54, name: "L31", file: !3, line: 99, column: 7)
!329 = !DILocation(line: 99, column: 7, scope: !54)
!330 = !DILocation(line: 99, column: 29, scope: !331)
!331 = distinct !DILexicalBlock(scope: !54, file: !3, line: 99, column: 18)
!332 = !DILocation(line: 99, column: 20, scope: !331)
!333 = !DILocation(line: 99, column: 55, scope: !331)
!334 = !DILocation(line: 99, column: 53, scope: !331)
!335 = !DILocation(line: 99, column: 44, scope: !331)
!336 = !DILocation(line: 99, column: 38, scope: !331)
!337 = distinct !{!337, !48, !338}
!338 = !DILocation(line: 101, column: 3, scope: !18)
!339 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 104, type: !340, scopeLine: 104, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !38)
!340 = !DISubroutineType(types: !341)
!341 = !{!22}
!342 = !DILocalVariable(name: "BUFSIZE", scope: !339, file: !3, line: 105, type: !343)
!343 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !22)
!344 = !DILocation(line: 105, column: 13, scope: !339)
!345 = !DILocation(line: 108, column: 3, scope: !339)
!346 = !DILocalVariable(name: "cmds", scope: !339, file: !3, line: 108, type: !347)
!347 = !DICompositeType(tag: DW_TAG_array_type, baseType: !22, elements: !348)
!348 = !{!349}
!349 = !DISubrange(count: 2048)
!350 = !DILocation(line: 108, column: 7, scope: !339)
!351 = !DILocalVariable(name: "i", scope: !352, file: !3, line: 109, type: !22)
!352 = distinct !DILexicalBlock(scope: !339, file: !3, line: 109, column: 3)
!353 = !DILocation(line: 109, column: 12, scope: !352)
!354 = !DILocation(line: 109, column: 8, scope: !352)
!355 = !DILocation(line: 109, column: 19, scope: !356)
!356 = distinct !DILexicalBlock(scope: !352, file: !3, line: 109, column: 3)
!357 = !DILocation(line: 109, column: 21, scope: !356)
!358 = !DILocation(line: 109, column: 3, scope: !352)
!359 = !DILocation(line: 110, column: 15, scope: !356)
!360 = !DILocation(line: 110, column: 17, scope: !356)
!361 = !DILocation(line: 110, column: 22, scope: !356)
!362 = !DILocation(line: 110, column: 10, scope: !356)
!363 = !DILocation(line: 110, column: 5, scope: !356)
!364 = !DILocation(line: 110, column: 13, scope: !356)
!365 = !DILocation(line: 109, column: 36, scope: !356)
!366 = !DILocation(line: 109, column: 3, scope: !356)
!367 = distinct !{!367, !358, !368, !369}
!368 = !DILocation(line: 110, column: 24, scope: !352)
!369 = !{!"llvm.loop.mustprogress"}
!370 = !DILocation(line: 111, column: 3, scope: !339)
!371 = !DILocation(line: 111, column: 21, scope: !339)
!372 = !DILocalVariable(name: "i", scope: !373, file: !3, line: 115, type: !22)
!373 = distinct !DILexicalBlock(scope: !339, file: !3, line: 115, column: 3)
!374 = !DILocation(line: 115, column: 12, scope: !373)
!375 = !DILocation(line: 115, column: 8, scope: !373)
!376 = !DILocation(line: 115, column: 19, scope: !377)
!377 = distinct !DILexicalBlock(scope: !373, file: !3, line: 115, column: 3)
!378 = !DILocation(line: 115, column: 21, scope: !377)
!379 = !DILocation(line: 115, column: 3, scope: !373)
!380 = !DILocation(line: 116, column: 5, scope: !381)
!381 = distinct !DILexicalBlock(scope: !377, file: !3, line: 115, column: 36)
!382 = !DILocation(line: 117, column: 3, scope: !381)
!383 = !DILocation(line: 115, column: 31, scope: !377)
!384 = !DILocation(line: 115, column: 3, scope: !377)
!385 = distinct !{!385, !379, !386, !369}
!386 = !DILocation(line: 117, column: 3, scope: !373)
!387 = !DILocation(line: 119, column: 23, scope: !339)
!388 = !DILocation(line: 119, column: 3, scope: !339)
!389 = !DILocation(line: 120, column: 3, scope: !339)
!390 = !DILocation(line: 121, column: 1, scope: !339)
