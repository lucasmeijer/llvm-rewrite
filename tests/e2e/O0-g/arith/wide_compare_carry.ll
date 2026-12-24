; @source: tests/e2e/src/arith/wide_compare_carry.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/wide_compare_carry.c'
source_filename = "tests/e2e/src/arith/wide_compare_carry.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [28 x i8] c"compares and carries: %llx\0A\00", align 1, !dbg !0
@__const.main.a = private unnamed_addr constant [4 x i64] [i64 -1, i64 -1, i64 5, i64 0], align 16
@__const.main.b = private unnamed_addr constant [4 x i64] [i64 1, i64 0, i64 -1, i64 7], align 16
@.str.1 = private unnamed_addr constant [27 x i8] c"add4: %llx %llx %llx %llx\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [27 x i8] c"sub4: %llx %llx %llx %llx\0A\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !33 {
  %1 = alloca i32, align 4
  %2 = alloca [7 x i64], align 16
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i128, align 16
  %9 = alloca i128, align 16
  %10 = alloca i128, align 8
  %11 = alloca i128, align 8
  %12 = alloca i128, align 8
  %13 = alloca i128, align 8
  %14 = alloca i128, align 8
  %15 = alloca i128, align 8
  %16 = alloca i32, align 4
  %17 = alloca [4 x i64], align 16
  %18 = alloca [4 x i64], align 16
  %19 = alloca [4 x i64], align 16
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !38, !DIExpression(), !43)
  call void @llvm.memset.p0.i64(ptr align 16 %2, i8 0, i64 56, i1 false), !dbg !43
  %20 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 1, !dbg !43
  store i64 1, ptr %20, align 8, !dbg !43
  %21 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 2, !dbg !43
  store i64 2, ptr %21, align 16, !dbg !43
  %22 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 3, !dbg !43
  store i64 9223372036854775807, ptr %22, align 8, !dbg !43
  %23 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 4, !dbg !43
  store i64 -9223372036854775808, ptr %23, align 16, !dbg !43
  %24 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 5, !dbg !43
  store i64 -1, ptr %24, align 8, !dbg !43
  %25 = getelementptr inbounds [7 x i64], ptr %2, i32 0, i32 6, !dbg !43
  store i64 81985529216486895, ptr %25, align 16, !dbg !43
    #dbg_declare(ptr %3, !44, !DIExpression(), !46)
  store i32 7, ptr %3, align 4, !dbg !46
    #dbg_declare(ptr %4, !47, !DIExpression(), !48)
  store i64 0, ptr %4, align 8, !dbg !48
    #dbg_declare(ptr %5, !49, !DIExpression(), !51)
  store i32 0, ptr %5, align 4, !dbg !51
  br label %26, !dbg !52

26:                                               ; preds = %172, %0
  %27 = load i32, ptr %5, align 4, !dbg !53
  %28 = icmp slt i32 %27, 7, !dbg !55
  br i1 %28, label %29, label %175, !dbg !56

29:                                               ; preds = %26
    #dbg_declare(ptr %6, !57, !DIExpression(), !59)
  store i32 0, ptr %6, align 4, !dbg !59
  br label %30, !dbg !60

30:                                               ; preds = %168, %29
  %31 = load i32, ptr %6, align 4, !dbg !61
  %32 = icmp slt i32 %31, 7, !dbg !63
  br i1 %32, label %33, label %171, !dbg !64

33:                                               ; preds = %30
    #dbg_declare(ptr %7, !65, !DIExpression(), !67)
  store i32 0, ptr %7, align 4, !dbg !67
  br label %34, !dbg !68

34:                                               ; preds = %164, %33
  %35 = load i32, ptr %7, align 4, !dbg !69
  %36 = icmp slt i32 %35, 7, !dbg !71
  br i1 %36, label %37, label %167, !dbg !72

37:                                               ; preds = %34
    #dbg_declare(ptr %8, !73, !DIExpression(), !75)
  %38 = load i32, ptr %5, align 4, !dbg !76
  %39 = sext i32 %38 to i64, !dbg !77
  %40 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %39, !dbg !77
  %41 = load i64, ptr %40, align 8, !dbg !77
  %42 = zext i64 %41 to i128, !dbg !78
  %43 = shl i128 %42, 64, !dbg !79
  %44 = load i32, ptr %6, align 4, !dbg !80
  %45 = sext i32 %44 to i64, !dbg !81
  %46 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %45, !dbg !81
  %47 = load i64, ptr %46, align 8, !dbg !81
  %48 = zext i64 %47 to i128, !dbg !81
  %49 = or i128 %43, %48, !dbg !82
  store i128 %49, ptr %8, align 16, !dbg !75
    #dbg_declare(ptr %9, !83, !DIExpression(), !84)
  %50 = load i32, ptr %6, align 4, !dbg !85
  %51 = sext i32 %50 to i64, !dbg !86
  %52 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %51, !dbg !86
  %53 = load i64, ptr %52, align 8, !dbg !86
  %54 = zext i64 %53 to i128, !dbg !87
  %55 = shl i128 %54, 64, !dbg !88
  %56 = load i32, ptr %7, align 4, !dbg !89
  %57 = sext i32 %56 to i64, !dbg !90
  %58 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %57, !dbg !90
  %59 = load i64, ptr %58, align 8, !dbg !90
  %60 = zext i64 %59 to i128, !dbg !90
  %61 = or i128 %55, %60, !dbg !91
  store i128 %61, ptr %9, align 16, !dbg !84
    #dbg_declare(ptr %10, !92, !DIExpression(), !93)
  %62 = load i128, ptr %8, align 16, !dbg !94
  %63 = trunc i128 %62 to i72, !dbg !95
  %64 = zext i72 %63 to i128, !dbg !93
  store i128 %64, ptr %10, align 8, !dbg !93
    #dbg_declare(ptr %11, !96, !DIExpression(), !97)
  %65 = load i128, ptr %9, align 16, !dbg !98
  %66 = trunc i128 %65 to i72, !dbg !99
  %67 = zext i72 %66 to i128, !dbg !97
  store i128 %67, ptr %11, align 8, !dbg !97
  %68 = load i64, ptr %4, align 8, !dbg !100
  %69 = mul i64 %68, 31, !dbg !101
  %70 = load i128, ptr %10, align 8, !dbg !102
  %71 = trunc i128 %70 to i72, !dbg !102
  %72 = load i128, ptr %11, align 8, !dbg !103
  %73 = trunc i128 %72 to i72, !dbg !103
  %74 = zext i72 %71 to i128, !dbg !104
  store i128 %74, ptr %12, align 8, !dbg !104
  %75 = getelementptr inbounds nuw { i64, i64 }, ptr %12, i32 0, i32 0, !dbg !104
  %76 = load i64, ptr %75, align 8, !dbg !104
  %77 = getelementptr inbounds nuw { i64, i64 }, ptr %12, i32 0, i32 1, !dbg !104
  %78 = load i64, ptr %77, align 8, !dbg !104
  %79 = zext i72 %73 to i128, !dbg !104
  store i128 %79, ptr %13, align 8, !dbg !104
  %80 = getelementptr inbounds nuw { i64, i64 }, ptr %13, i32 0, i32 0, !dbg !104
  %81 = load i64, ptr %80, align 8, !dbg !104
  %82 = getelementptr inbounds nuw { i64, i64 }, ptr %13, i32 0, i32 1, !dbg !104
  %83 = load i64, ptr %82, align 8, !dbg !104
  %84 = call i32 @cmp72(i64 noundef %76, i64 noundef %78, i64 noundef %81, i64 noundef %83), !dbg !104
  %85 = zext i32 %84 to i64, !dbg !104
  %86 = add i64 %69, %85, !dbg !105
  store i64 %86, ptr %4, align 8, !dbg !106
  %87 = load i64, ptr %4, align 8, !dbg !107
  %88 = mul i64 %87, 31, !dbg !108
  %89 = load i128, ptr %10, align 8, !dbg !109
  %90 = trunc i128 %89 to i72, !dbg !109
  %91 = load i128, ptr %10, align 8, !dbg !110
  %92 = trunc i128 %91 to i72, !dbg !110
  %93 = zext i72 %90 to i128, !dbg !111
  store i128 %93, ptr %14, align 8, !dbg !111
  %94 = getelementptr inbounds nuw { i64, i64 }, ptr %14, i32 0, i32 0, !dbg !111
  %95 = load i64, ptr %94, align 8, !dbg !111
  %96 = getelementptr inbounds nuw { i64, i64 }, ptr %14, i32 0, i32 1, !dbg !111
  %97 = load i64, ptr %96, align 8, !dbg !111
  %98 = zext i72 %92 to i128, !dbg !111
  store i128 %98, ptr %15, align 8, !dbg !111
  %99 = getelementptr inbounds nuw { i64, i64 }, ptr %15, i32 0, i32 0, !dbg !111
  %100 = load i64, ptr %99, align 8, !dbg !111
  %101 = getelementptr inbounds nuw { i64, i64 }, ptr %15, i32 0, i32 1, !dbg !111
  %102 = load i64, ptr %101, align 8, !dbg !111
  %103 = call i32 @cmp72(i64 noundef %95, i64 noundef %97, i64 noundef %100, i64 noundef %102), !dbg !111
  %104 = zext i32 %103 to i64, !dbg !111
  %105 = add i64 %88, %104, !dbg !112
  store i64 %105, ptr %4, align 8, !dbg !113
  %106 = load i64, ptr %4, align 8, !dbg !114
  %107 = mul i64 %106, 31, !dbg !115
  %108 = load i128, ptr %8, align 16, !dbg !116
  %109 = load i128, ptr %9, align 16, !dbg !117
  %110 = call i32 @cmp128(i128 noundef %108, i128 noundef %109), !dbg !118
  %111 = zext i32 %110 to i64, !dbg !118
  %112 = add i64 %107, %111, !dbg !119
  store i64 %112, ptr %4, align 8, !dbg !120
  %113 = load i64, ptr %4, align 8, !dbg !121
  %114 = mul i64 %113, 31, !dbg !122
  %115 = load i128, ptr %9, align 16, !dbg !123
  %116 = load i128, ptr %9, align 16, !dbg !124
  %117 = call i32 @cmp128(i128 noundef %115, i128 noundef %116), !dbg !125
  %118 = zext i32 %117 to i64, !dbg !125
  %119 = add i64 %114, %118, !dbg !126
  store i64 %119, ptr %4, align 8, !dbg !127
  %120 = load i64, ptr %4, align 8, !dbg !128
  %121 = mul i64 %120, 31, !dbg !129
  %122 = load i128, ptr %8, align 16, !dbg !130
  %123 = call i32 @kcmp128(i128 noundef %122), !dbg !131
  %124 = zext i32 %123 to i64, !dbg !131
  %125 = add i64 %121, %124, !dbg !132
  store i64 %125, ptr %4, align 8, !dbg !133
    #dbg_declare(ptr %16, !134, !DIExpression(), !135)
  %126 = load i64, ptr %4, align 8, !dbg !136
  %127 = mul i64 %126, 31, !dbg !137
  %128 = load i32, ptr %5, align 4, !dbg !138
  %129 = sext i32 %128 to i64, !dbg !139
  %130 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %129, !dbg !139
  %131 = load i64, ptr %130, align 8, !dbg !139
  %132 = load i32, ptr %6, align 4, !dbg !140
  %133 = sext i32 %132 to i64, !dbg !141
  %134 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %133, !dbg !141
  %135 = load i64, ptr %134, align 8, !dbg !141
  %136 = load i32, ptr %7, align 4, !dbg !142
  %137 = and i32 %136, 1, !dbg !143
  %138 = call i64 @addc(i64 noundef %131, i64 noundef %135, i32 noundef %137, ptr noundef %16), !dbg !144
  %139 = add i64 %127, %138, !dbg !145
  store i64 %139, ptr %4, align 8, !dbg !146
  %140 = load i64, ptr %4, align 8, !dbg !147
  %141 = mul i64 %140, 31, !dbg !148
  %142 = load i32, ptr %16, align 4, !dbg !149
  %143 = sext i32 %142 to i64, !dbg !149
  %144 = add i64 %141, %143, !dbg !150
  store i64 %144, ptr %4, align 8, !dbg !151
  %145 = load i64, ptr %4, align 8, !dbg !152
  %146 = mul i64 %145, 31, !dbg !153
  %147 = load i32, ptr %5, align 4, !dbg !154
  %148 = sext i32 %147 to i64, !dbg !155
  %149 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %148, !dbg !155
  %150 = load i64, ptr %149, align 8, !dbg !155
  %151 = load i32, ptr %6, align 4, !dbg !156
  %152 = sext i32 %151 to i64, !dbg !157
  %153 = getelementptr inbounds [7 x i64], ptr %2, i64 0, i64 %152, !dbg !157
  %154 = load i64, ptr %153, align 8, !dbg !157
  %155 = load i32, ptr %7, align 4, !dbg !158
  %156 = and i32 %155, 1, !dbg !159
  %157 = call i64 @subb(i64 noundef %150, i64 noundef %154, i32 noundef %156, ptr noundef %16), !dbg !160
  %158 = add i64 %146, %157, !dbg !161
  store i64 %158, ptr %4, align 8, !dbg !162
  %159 = load i64, ptr %4, align 8, !dbg !163
  %160 = mul i64 %159, 31, !dbg !164
  %161 = load i32, ptr %16, align 4, !dbg !165
  %162 = sext i32 %161 to i64, !dbg !165
  %163 = add i64 %160, %162, !dbg !166
  store i64 %163, ptr %4, align 8, !dbg !167
  br label %164, !dbg !168

164:                                              ; preds = %37
  %165 = load i32, ptr %7, align 4, !dbg !169
  %166 = add nsw i32 %165, 1, !dbg !169
  store i32 %166, ptr %7, align 4, !dbg !169
  br label %34, !dbg !170, !llvm.loop !171

167:                                              ; preds = %34
  br label %168, !dbg !172

168:                                              ; preds = %167
  %169 = load i32, ptr %6, align 4, !dbg !174
  %170 = add nsw i32 %169, 1, !dbg !174
  store i32 %170, ptr %6, align 4, !dbg !174
  br label %30, !dbg !175, !llvm.loop !176

171:                                              ; preds = %30
  br label %172, !dbg !177

172:                                              ; preds = %171
  %173 = load i32, ptr %5, align 4, !dbg !178
  %174 = add nsw i32 %173, 1, !dbg !178
  store i32 %174, ptr %5, align 4, !dbg !178
  br label %26, !dbg !179, !llvm.loop !180

175:                                              ; preds = %26
  %176 = load i64, ptr %4, align 8, !dbg !182
  %177 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %176), !dbg !183
    #dbg_declare(ptr %17, !184, !DIExpression(), !188)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %17, ptr align 16 @__const.main.a, i64 32, i1 false), !dbg !188
    #dbg_declare(ptr %18, !189, !DIExpression(), !190)
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %18, ptr align 16 @__const.main.b, i64 32, i1 false), !dbg !190
    #dbg_declare(ptr %19, !191, !DIExpression(), !192)
  %178 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0, !dbg !193
  %179 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0, !dbg !194
  %180 = getelementptr inbounds [4 x i64], ptr %18, i64 0, i64 0, !dbg !195
  call void @add4(ptr noundef %178, ptr noundef %179, ptr noundef %180), !dbg !196
  %181 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 3, !dbg !197
  %182 = load i64, ptr %181, align 8, !dbg !197
  %183 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 2, !dbg !198
  %184 = load i64, ptr %183, align 16, !dbg !198
  %185 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 1, !dbg !199
  %186 = load i64, ptr %185, align 8, !dbg !199
  %187 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0, !dbg !200
  %188 = load i64, ptr %187, align 16, !dbg !200
  %189 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %182, i64 noundef %184, i64 noundef %186, i64 noundef %188), !dbg !201
  %190 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0, !dbg !202
  %191 = getelementptr inbounds [4 x i64], ptr %18, i64 0, i64 0, !dbg !203
  %192 = getelementptr inbounds [4 x i64], ptr %17, i64 0, i64 0, !dbg !204
  call void @sub4(ptr noundef %190, ptr noundef %191, ptr noundef %192), !dbg !205
  %193 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 3, !dbg !206
  %194 = load i64, ptr %193, align 8, !dbg !206
  %195 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 2, !dbg !207
  %196 = load i64, ptr %195, align 16, !dbg !207
  %197 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 1, !dbg !208
  %198 = load i64, ptr %197, align 8, !dbg !208
  %199 = getelementptr inbounds [4 x i64], ptr %19, i64 0, i64 0, !dbg !209
  %200 = load i64, ptr %199, align 16, !dbg !209
  %201 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %194, i64 noundef %196, i64 noundef %198, i64 noundef %200), !dbg !210
  ret i32 0, !dbg !211
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

; Function Attrs: noinline nounwind uwtable
define internal i32 @cmp72(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3) #0 !dbg !212 {
  %5 = alloca i128, align 8
  %6 = alloca i128, align 8
  %7 = alloca i128, align 8
  %8 = alloca i128, align 8
  %9 = alloca i128, align 8
  %10 = alloca i128, align 8
  %11 = alloca i32, align 4
  %12 = getelementptr inbounds nuw { i64, i64 }, ptr %5, i32 0, i32 0
  store i64 %0, ptr %12, align 8
  %13 = getelementptr inbounds nuw { i64, i64 }, ptr %5, i32 0, i32 1
  store i64 %1, ptr %13, align 8
  %14 = load i128, ptr %5, align 8
  %15 = trunc i128 %14 to i72
  %16 = getelementptr inbounds nuw { i64, i64 }, ptr %6, i32 0, i32 0
  store i64 %2, ptr %16, align 8
  %17 = getelementptr inbounds nuw { i64, i64 }, ptr %6, i32 0, i32 1
  store i64 %3, ptr %17, align 8
  %18 = load i128, ptr %6, align 8
  %19 = trunc i128 %18 to i72
  %20 = zext i72 %15 to i128
  store i128 %20, ptr %7, align 8
    #dbg_declare(ptr %7, !216, !DIExpression(), !217)
  %21 = zext i72 %19 to i128
  store i128 %21, ptr %8, align 8
    #dbg_declare(ptr %8, !218, !DIExpression(), !217)
    #dbg_declare(ptr %9, !219, !DIExpression(), !217)
  %22 = load i128, ptr %7, align 8, !dbg !217
  %23 = trunc i128 %22 to i72, !dbg !217
  %24 = sext i72 %23 to i128, !dbg !217
  store i128 %24, ptr %9, align 8, !dbg !217
    #dbg_declare(ptr %10, !220, !DIExpression(), !217)
  %25 = load i128, ptr %8, align 8, !dbg !217
  %26 = trunc i128 %25 to i72, !dbg !217
  %27 = sext i72 %26 to i128, !dbg !217
  store i128 %27, ptr %10, align 8, !dbg !217
    #dbg_declare(ptr %11, !221, !DIExpression(), !217)
  %28 = load i128, ptr %7, align 8, !dbg !217
  %29 = trunc i128 %28 to i72, !dbg !217
  %30 = load i128, ptr %8, align 8, !dbg !217
  %31 = trunc i128 %30 to i72, !dbg !217
  %32 = icmp eq i72 %29, %31, !dbg !217
  %33 = zext i1 %32 to i32, !dbg !217
  store i32 %33, ptr %11, align 4, !dbg !217
  %34 = load i32, ptr %11, align 4, !dbg !217
  %35 = mul i32 %34, 3, !dbg !217
  %36 = load i128, ptr %7, align 8, !dbg !217
  %37 = trunc i128 %36 to i72, !dbg !217
  %38 = load i128, ptr %8, align 8, !dbg !217
  %39 = trunc i128 %38 to i72, !dbg !217
  %40 = icmp ne i72 %37, %39, !dbg !217
  %41 = zext i1 %40 to i32, !dbg !217
  %42 = add i32 %35, %41, !dbg !217
  store i32 %42, ptr %11, align 4, !dbg !217
  %43 = load i32, ptr %11, align 4, !dbg !217
  %44 = mul i32 %43, 3, !dbg !217
  %45 = load i128, ptr %7, align 8, !dbg !217
  %46 = trunc i128 %45 to i72, !dbg !217
  %47 = load i128, ptr %8, align 8, !dbg !217
  %48 = trunc i128 %47 to i72, !dbg !217
  %49 = icmp ult i72 %46, %48, !dbg !217
  %50 = zext i1 %49 to i32, !dbg !217
  %51 = add i32 %44, %50, !dbg !217
  store i32 %51, ptr %11, align 4, !dbg !217
  %52 = load i32, ptr %11, align 4, !dbg !217
  %53 = mul i32 %52, 3, !dbg !217
  %54 = load i128, ptr %7, align 8, !dbg !217
  %55 = trunc i128 %54 to i72, !dbg !217
  %56 = load i128, ptr %8, align 8, !dbg !217
  %57 = trunc i128 %56 to i72, !dbg !217
  %58 = icmp ule i72 %55, %57, !dbg !217
  %59 = zext i1 %58 to i32, !dbg !217
  %60 = add i32 %53, %59, !dbg !217
  store i32 %60, ptr %11, align 4, !dbg !217
  %61 = load i32, ptr %11, align 4, !dbg !217
  %62 = mul i32 %61, 3, !dbg !217
  %63 = load i128, ptr %7, align 8, !dbg !217
  %64 = trunc i128 %63 to i72, !dbg !217
  %65 = load i128, ptr %8, align 8, !dbg !217
  %66 = trunc i128 %65 to i72, !dbg !217
  %67 = icmp ugt i72 %64, %66, !dbg !217
  %68 = zext i1 %67 to i32, !dbg !217
  %69 = add i32 %62, %68, !dbg !217
  store i32 %69, ptr %11, align 4, !dbg !217
  %70 = load i32, ptr %11, align 4, !dbg !217
  %71 = mul i32 %70, 3, !dbg !217
  %72 = load i128, ptr %7, align 8, !dbg !217
  %73 = trunc i128 %72 to i72, !dbg !217
  %74 = load i128, ptr %8, align 8, !dbg !217
  %75 = trunc i128 %74 to i72, !dbg !217
  %76 = icmp uge i72 %73, %75, !dbg !217
  %77 = zext i1 %76 to i32, !dbg !217
  %78 = add i32 %71, %77, !dbg !217
  store i32 %78, ptr %11, align 4, !dbg !217
  %79 = load i32, ptr %11, align 4, !dbg !217
  %80 = mul i32 %79, 3, !dbg !217
  %81 = load i128, ptr %9, align 8, !dbg !217
  %82 = trunc i128 %81 to i72, !dbg !217
  %83 = load i128, ptr %10, align 8, !dbg !217
  %84 = trunc i128 %83 to i72, !dbg !217
  %85 = icmp slt i72 %82, %84, !dbg !217
  %86 = zext i1 %85 to i32, !dbg !217
  %87 = add i32 %80, %86, !dbg !217
  store i32 %87, ptr %11, align 4, !dbg !217
  %88 = load i32, ptr %11, align 4, !dbg !217
  %89 = mul i32 %88, 3, !dbg !217
  %90 = load i128, ptr %9, align 8, !dbg !217
  %91 = trunc i128 %90 to i72, !dbg !217
  %92 = load i128, ptr %10, align 8, !dbg !217
  %93 = trunc i128 %92 to i72, !dbg !217
  %94 = icmp sle i72 %91, %93, !dbg !217
  %95 = zext i1 %94 to i32, !dbg !217
  %96 = add i32 %89, %95, !dbg !217
  store i32 %96, ptr %11, align 4, !dbg !217
  %97 = load i32, ptr %11, align 4, !dbg !217
  %98 = mul i32 %97, 3, !dbg !217
  %99 = load i128, ptr %9, align 8, !dbg !217
  %100 = trunc i128 %99 to i72, !dbg !217
  %101 = load i128, ptr %10, align 8, !dbg !217
  %102 = trunc i128 %101 to i72, !dbg !217
  %103 = icmp sgt i72 %100, %102, !dbg !217
  %104 = zext i1 %103 to i32, !dbg !217
  %105 = add i32 %98, %104, !dbg !217
  store i32 %105, ptr %11, align 4, !dbg !217
  %106 = load i32, ptr %11, align 4, !dbg !217
  %107 = mul i32 %106, 3, !dbg !217
  %108 = load i128, ptr %9, align 8, !dbg !217
  %109 = trunc i128 %108 to i72, !dbg !217
  %110 = load i128, ptr %10, align 8, !dbg !217
  %111 = trunc i128 %110 to i72, !dbg !217
  %112 = icmp sge i72 %109, %111, !dbg !217
  %113 = zext i1 %112 to i32, !dbg !217
  %114 = add i32 %107, %113, !dbg !217
  ret i32 %114, !dbg !217
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @cmp128(i128 noundef %0, i128 noundef %1) #0 !dbg !222 {
  %3 = alloca i128, align 16
  %4 = alloca i128, align 16
  %5 = alloca i128, align 16
  %6 = alloca i128, align 16
  %7 = alloca i32, align 4
  store i128 %0, ptr %3, align 16
    #dbg_declare(ptr %3, !225, !DIExpression(), !226)
  store i128 %1, ptr %4, align 16
    #dbg_declare(ptr %4, !227, !DIExpression(), !226)
    #dbg_declare(ptr %5, !228, !DIExpression(), !226)
  %8 = load i128, ptr %3, align 16, !dbg !226
  store i128 %8, ptr %5, align 16, !dbg !226
    #dbg_declare(ptr %6, !229, !DIExpression(), !226)
  %9 = load i128, ptr %4, align 16, !dbg !226
  store i128 %9, ptr %6, align 16, !dbg !226
    #dbg_declare(ptr %7, !230, !DIExpression(), !226)
  %10 = load i128, ptr %3, align 16, !dbg !226
  %11 = load i128, ptr %4, align 16, !dbg !226
  %12 = icmp eq i128 %10, %11, !dbg !226
  %13 = zext i1 %12 to i32, !dbg !226
  store i32 %13, ptr %7, align 4, !dbg !226
  %14 = load i32, ptr %7, align 4, !dbg !226
  %15 = mul i32 %14, 3, !dbg !226
  %16 = load i128, ptr %3, align 16, !dbg !226
  %17 = load i128, ptr %4, align 16, !dbg !226
  %18 = icmp ne i128 %16, %17, !dbg !226
  %19 = zext i1 %18 to i32, !dbg !226
  %20 = add i32 %15, %19, !dbg !226
  store i32 %20, ptr %7, align 4, !dbg !226
  %21 = load i32, ptr %7, align 4, !dbg !226
  %22 = mul i32 %21, 3, !dbg !226
  %23 = load i128, ptr %3, align 16, !dbg !226
  %24 = load i128, ptr %4, align 16, !dbg !226
  %25 = icmp ult i128 %23, %24, !dbg !226
  %26 = zext i1 %25 to i32, !dbg !226
  %27 = add i32 %22, %26, !dbg !226
  store i32 %27, ptr %7, align 4, !dbg !226
  %28 = load i32, ptr %7, align 4, !dbg !226
  %29 = mul i32 %28, 3, !dbg !226
  %30 = load i128, ptr %3, align 16, !dbg !226
  %31 = load i128, ptr %4, align 16, !dbg !226
  %32 = icmp ule i128 %30, %31, !dbg !226
  %33 = zext i1 %32 to i32, !dbg !226
  %34 = add i32 %29, %33, !dbg !226
  store i32 %34, ptr %7, align 4, !dbg !226
  %35 = load i32, ptr %7, align 4, !dbg !226
  %36 = mul i32 %35, 3, !dbg !226
  %37 = load i128, ptr %3, align 16, !dbg !226
  %38 = load i128, ptr %4, align 16, !dbg !226
  %39 = icmp ugt i128 %37, %38, !dbg !226
  %40 = zext i1 %39 to i32, !dbg !226
  %41 = add i32 %36, %40, !dbg !226
  store i32 %41, ptr %7, align 4, !dbg !226
  %42 = load i32, ptr %7, align 4, !dbg !226
  %43 = mul i32 %42, 3, !dbg !226
  %44 = load i128, ptr %3, align 16, !dbg !226
  %45 = load i128, ptr %4, align 16, !dbg !226
  %46 = icmp uge i128 %44, %45, !dbg !226
  %47 = zext i1 %46 to i32, !dbg !226
  %48 = add i32 %43, %47, !dbg !226
  store i32 %48, ptr %7, align 4, !dbg !226
  %49 = load i32, ptr %7, align 4, !dbg !226
  %50 = mul i32 %49, 3, !dbg !226
  %51 = load i128, ptr %5, align 16, !dbg !226
  %52 = load i128, ptr %6, align 16, !dbg !226
  %53 = icmp slt i128 %51, %52, !dbg !226
  %54 = zext i1 %53 to i32, !dbg !226
  %55 = add i32 %50, %54, !dbg !226
  store i32 %55, ptr %7, align 4, !dbg !226
  %56 = load i32, ptr %7, align 4, !dbg !226
  %57 = mul i32 %56, 3, !dbg !226
  %58 = load i128, ptr %5, align 16, !dbg !226
  %59 = load i128, ptr %6, align 16, !dbg !226
  %60 = icmp sle i128 %58, %59, !dbg !226
  %61 = zext i1 %60 to i32, !dbg !226
  %62 = add i32 %57, %61, !dbg !226
  store i32 %62, ptr %7, align 4, !dbg !226
  %63 = load i32, ptr %7, align 4, !dbg !226
  %64 = mul i32 %63, 3, !dbg !226
  %65 = load i128, ptr %5, align 16, !dbg !226
  %66 = load i128, ptr %6, align 16, !dbg !226
  %67 = icmp sgt i128 %65, %66, !dbg !226
  %68 = zext i1 %67 to i32, !dbg !226
  %69 = add i32 %64, %68, !dbg !226
  store i32 %69, ptr %7, align 4, !dbg !226
  %70 = load i32, ptr %7, align 4, !dbg !226
  %71 = mul i32 %70, 3, !dbg !226
  %72 = load i128, ptr %5, align 16, !dbg !226
  %73 = load i128, ptr %6, align 16, !dbg !226
  %74 = icmp sge i128 %72, %73, !dbg !226
  %75 = zext i1 %74 to i32, !dbg !226
  %76 = add i32 %71, %75, !dbg !226
  ret i32 %76, !dbg !226
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @kcmp128(i128 noundef %0) #0 !dbg !231 {
  %2 = alloca i128, align 16
  %3 = alloca i128, align 16
  %4 = alloca i32, align 4
  store i128 %0, ptr %2, align 16
    #dbg_declare(ptr %2, !234, !DIExpression(), !235)
    #dbg_declare(ptr %3, !236, !DIExpression(), !238)
  store i128 18446744073709551616, ptr %3, align 16, !dbg !238
    #dbg_declare(ptr %4, !239, !DIExpression(), !240)
  %5 = load i128, ptr %2, align 16, !dbg !241
  %6 = icmp ult i128 %5, 18446744073709551616, !dbg !242
  %7 = zext i1 %6 to i32, !dbg !242
  store i32 %7, ptr %4, align 4, !dbg !240
  %8 = load i32, ptr %4, align 4, !dbg !243
  %9 = mul i32 %8, 3, !dbg !244
  %10 = load i128, ptr %2, align 16, !dbg !245
  %11 = icmp ule i128 %10, 18446744073709551616, !dbg !246
  %12 = zext i1 %11 to i32, !dbg !246
  %13 = add i32 %9, %12, !dbg !247
  store i32 %13, ptr %4, align 4, !dbg !248
  %14 = load i32, ptr %4, align 4, !dbg !249
  %15 = mul i32 %14, 3, !dbg !250
  %16 = load i128, ptr %2, align 16, !dbg !251
  %17 = icmp ugt i128 %16, 18446744073709551616, !dbg !252
  %18 = zext i1 %17 to i32, !dbg !252
  %19 = add i32 %15, %18, !dbg !253
  store i32 %19, ptr %4, align 4, !dbg !254
  %20 = load i32, ptr %4, align 4, !dbg !255
  %21 = mul i32 %20, 3, !dbg !256
  %22 = load i128, ptr %2, align 16, !dbg !257
  %23 = icmp uge i128 %22, 18446744073709551616, !dbg !258
  %24 = zext i1 %23 to i32, !dbg !258
  %25 = add i32 %21, %24, !dbg !259
  store i32 %25, ptr %4, align 4, !dbg !260
  %26 = load i32, ptr %4, align 4, !dbg !261
  %27 = mul i32 %26, 3, !dbg !262
  %28 = load i128, ptr %2, align 16, !dbg !263
  %29 = icmp slt i128 %28, 0, !dbg !264
  %30 = zext i1 %29 to i32, !dbg !264
  %31 = add i32 %27, %30, !dbg !265
  store i32 %31, ptr %4, align 4, !dbg !266
  %32 = load i32, ptr %4, align 4, !dbg !267
  %33 = mul i32 %32, 3, !dbg !268
  %34 = load i128, ptr %2, align 16, !dbg !269
  %35 = icmp sgt i128 %34, -1, !dbg !270
  %36 = zext i1 %35 to i32, !dbg !270
  %37 = add i32 %33, %36, !dbg !271
  store i32 %37, ptr %4, align 4, !dbg !272
  %38 = load i32, ptr %4, align 4, !dbg !273
  %39 = mul i32 %38, 3, !dbg !274
  %40 = load i128, ptr %2, align 16, !dbg !275
  %41 = icmp eq i128 %40, -1, !dbg !276
  %42 = zext i1 %41 to i32, !dbg !276
  %43 = add i32 %39, %42, !dbg !277
  store i32 %43, ptr %4, align 4, !dbg !278
  %44 = load i32, ptr %4, align 4, !dbg !279
  %45 = mul i32 %44, 3, !dbg !280
  %46 = load i128, ptr %2, align 16, !dbg !281
  %47 = icmp sgt i128 %46, 100, !dbg !282
  %48 = zext i1 %47 to i32, !dbg !282
  %49 = add i32 %45, %48, !dbg !283
  store i32 %49, ptr %4, align 4, !dbg !284
  %50 = load i32, ptr %4, align 4, !dbg !285
  %51 = mul i32 %50, 3, !dbg !286
  %52 = load i128, ptr %2, align 16, !dbg !287
  %53 = icmp ult i128 %52, 5, !dbg !288
  %54 = zext i1 %53 to i32, !dbg !288
  %55 = add i32 %51, %54, !dbg !289
  store i32 %55, ptr %4, align 4, !dbg !290
  %56 = load i32, ptr %4, align 4, !dbg !291
  %57 = mul i32 %56, 3, !dbg !292
  %58 = load i128, ptr %2, align 16, !dbg !293
  %59 = icmp uge i128 %58, 5, !dbg !294
  %60 = zext i1 %59 to i32, !dbg !294
  %61 = add i32 %57, %60, !dbg !295
  ret i32 %61, !dbg !296
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @addc(i64 noundef %0, i64 noundef %1, i32 noundef %2, ptr noundef %3) #0 !dbg !297 {
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i64 %0, ptr %5, align 8
    #dbg_declare(ptr %5, !301, !DIExpression(), !302)
  store i64 %1, ptr %6, align 8
    #dbg_declare(ptr %6, !303, !DIExpression(), !304)
  store i32 %2, ptr %7, align 4
    #dbg_declare(ptr %7, !305, !DIExpression(), !306)
  store ptr %3, ptr %8, align 8
    #dbg_declare(ptr %8, !307, !DIExpression(), !308)
    #dbg_declare(ptr %9, !309, !DIExpression(), !310)
    #dbg_declare(ptr %10, !311, !DIExpression(), !312)
    #dbg_declare(ptr %11, !313, !DIExpression(), !314)
  %13 = load i64, ptr %5, align 8, !dbg !315
  %14 = load i64, ptr %6, align 8, !dbg !316
  %15 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %13, i64 %14), !dbg !317
  %16 = extractvalue { i64, i1 } %15, 1, !dbg !317
  %17 = extractvalue { i64, i1 } %15, 0, !dbg !317
  store i64 %17, ptr %9, align 8, !dbg !317
  %18 = zext i1 %16 to i32, !dbg !317
  store i32 %18, ptr %11, align 4, !dbg !314
    #dbg_declare(ptr %12, !318, !DIExpression(), !319)
  %19 = load i64, ptr %9, align 8, !dbg !320
  %20 = load i32, ptr %7, align 4, !dbg !321
  %21 = sext i32 %20 to i64, !dbg !322
  %22 = call { i64, i1 } @llvm.uadd.with.overflow.i64(i64 %19, i64 %21), !dbg !323
  %23 = extractvalue { i64, i1 } %22, 1, !dbg !323
  %24 = extractvalue { i64, i1 } %22, 0, !dbg !323
  store i64 %24, ptr %10, align 8, !dbg !323
  %25 = zext i1 %23 to i32, !dbg !323
  store i32 %25, ptr %12, align 4, !dbg !319
  %26 = load i32, ptr %11, align 4, !dbg !324
  %27 = load i32, ptr %12, align 4, !dbg !325
  %28 = or i32 %26, %27, !dbg !326
  %29 = load ptr, ptr %8, align 8, !dbg !327
  store i32 %28, ptr %29, align 4, !dbg !328
  %30 = load i64, ptr %10, align 8, !dbg !329
  ret i64 %30, !dbg !330
}

; Function Attrs: noinline nounwind uwtable
define internal i64 @subb(i64 noundef %0, i64 noundef %1, i32 noundef %2, ptr noundef %3) #0 !dbg !331 {
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca ptr, align 8
  %9 = alloca i64, align 8
  %10 = alloca i64, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  store i64 %0, ptr %5, align 8
    #dbg_declare(ptr %5, !332, !DIExpression(), !333)
  store i64 %1, ptr %6, align 8
    #dbg_declare(ptr %6, !334, !DIExpression(), !335)
  store i32 %2, ptr %7, align 4
    #dbg_declare(ptr %7, !336, !DIExpression(), !337)
  store ptr %3, ptr %8, align 8
    #dbg_declare(ptr %8, !338, !DIExpression(), !339)
    #dbg_declare(ptr %9, !340, !DIExpression(), !341)
    #dbg_declare(ptr %10, !342, !DIExpression(), !343)
    #dbg_declare(ptr %11, !344, !DIExpression(), !345)
  %13 = load i64, ptr %5, align 8, !dbg !346
  %14 = load i64, ptr %6, align 8, !dbg !347
  %15 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %13, i64 %14), !dbg !348
  %16 = extractvalue { i64, i1 } %15, 1, !dbg !348
  %17 = extractvalue { i64, i1 } %15, 0, !dbg !348
  store i64 %17, ptr %9, align 8, !dbg !348
  %18 = zext i1 %16 to i32, !dbg !348
  store i32 %18, ptr %11, align 4, !dbg !345
    #dbg_declare(ptr %12, !349, !DIExpression(), !350)
  %19 = load i64, ptr %9, align 8, !dbg !351
  %20 = load i32, ptr %7, align 4, !dbg !352
  %21 = sext i32 %20 to i64, !dbg !353
  %22 = call { i64, i1 } @llvm.usub.with.overflow.i64(i64 %19, i64 %21), !dbg !354
  %23 = extractvalue { i64, i1 } %22, 1, !dbg !354
  %24 = extractvalue { i64, i1 } %22, 0, !dbg !354
  store i64 %24, ptr %10, align 8, !dbg !354
  %25 = zext i1 %23 to i32, !dbg !354
  store i32 %25, ptr %12, align 4, !dbg !350
  %26 = load i32, ptr %11, align 4, !dbg !355
  %27 = load i32, ptr %12, align 4, !dbg !356
  %28 = or i32 %26, %27, !dbg !357
  %29 = load ptr, ptr %8, align 8, !dbg !358
  store i32 %28, ptr %29, align 4, !dbg !359
  %30 = load i64, ptr %10, align 8, !dbg !360
  ret i64 %30, !dbg !361
}

declare i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #3

; Function Attrs: noinline nounwind uwtable
define internal void @add4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #0 !dbg !362 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !367, !DIExpression(), !368)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !369, !DIExpression(), !370)
  store ptr %2, ptr %6, align 8
    #dbg_declare(ptr %6, !371, !DIExpression(), !372)
    #dbg_declare(ptr %7, !373, !DIExpression(), !374)
  store i32 0, ptr %7, align 4, !dbg !374
    #dbg_declare(ptr %8, !375, !DIExpression(), !377)
  store i32 0, ptr %8, align 4, !dbg !377
  br label %9, !dbg !378

9:                                                ; preds = %29, %3
  %10 = load i32, ptr %8, align 4, !dbg !379
  %11 = icmp slt i32 %10, 4, !dbg !381
  br i1 %11, label %12, label %32, !dbg !382

12:                                               ; preds = %9
  %13 = load ptr, ptr %5, align 8, !dbg !383
  %14 = load i32, ptr %8, align 4, !dbg !384
  %15 = sext i32 %14 to i64, !dbg !383
  %16 = getelementptr inbounds i64, ptr %13, i64 %15, !dbg !383
  %17 = load i64, ptr %16, align 8, !dbg !383
  %18 = load ptr, ptr %6, align 8, !dbg !385
  %19 = load i32, ptr %8, align 4, !dbg !386
  %20 = sext i32 %19 to i64, !dbg !385
  %21 = getelementptr inbounds i64, ptr %18, i64 %20, !dbg !385
  %22 = load i64, ptr %21, align 8, !dbg !385
  %23 = load i32, ptr %7, align 4, !dbg !387
  %24 = call i64 @addc(i64 noundef %17, i64 noundef %22, i32 noundef %23, ptr noundef %7), !dbg !388
  %25 = load ptr, ptr %4, align 8, !dbg !389
  %26 = load i32, ptr %8, align 4, !dbg !390
  %27 = sext i32 %26 to i64, !dbg !389
  %28 = getelementptr inbounds i64, ptr %25, i64 %27, !dbg !389
  store i64 %24, ptr %28, align 8, !dbg !391
  br label %29, !dbg !389

29:                                               ; preds = %12
  %30 = load i32, ptr %8, align 4, !dbg !392
  %31 = add nsw i32 %30, 1, !dbg !392
  store i32 %31, ptr %8, align 4, !dbg !392
  br label %9, !dbg !393, !llvm.loop !394

32:                                               ; preds = %9
  ret void, !dbg !396
}

; Function Attrs: noinline nounwind uwtable
define internal void @sub4(ptr noundef %0, ptr noundef %1, ptr noundef %2) #0 !dbg !397 {
  %4 = alloca ptr, align 8
  %5 = alloca ptr, align 8
  %6 = alloca ptr, align 8
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  store ptr %0, ptr %4, align 8
    #dbg_declare(ptr %4, !398, !DIExpression(), !399)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !400, !DIExpression(), !401)
  store ptr %2, ptr %6, align 8
    #dbg_declare(ptr %6, !402, !DIExpression(), !403)
    #dbg_declare(ptr %7, !404, !DIExpression(), !405)
  store i32 0, ptr %7, align 4, !dbg !405
    #dbg_declare(ptr %8, !406, !DIExpression(), !408)
  store i32 0, ptr %8, align 4, !dbg !408
  br label %9, !dbg !409

9:                                                ; preds = %29, %3
  %10 = load i32, ptr %8, align 4, !dbg !410
  %11 = icmp slt i32 %10, 4, !dbg !412
  br i1 %11, label %12, label %32, !dbg !413

12:                                               ; preds = %9
  %13 = load ptr, ptr %5, align 8, !dbg !414
  %14 = load i32, ptr %8, align 4, !dbg !415
  %15 = sext i32 %14 to i64, !dbg !414
  %16 = getelementptr inbounds i64, ptr %13, i64 %15, !dbg !414
  %17 = load i64, ptr %16, align 8, !dbg !414
  %18 = load ptr, ptr %6, align 8, !dbg !416
  %19 = load i32, ptr %8, align 4, !dbg !417
  %20 = sext i32 %19 to i64, !dbg !416
  %21 = getelementptr inbounds i64, ptr %18, i64 %20, !dbg !416
  %22 = load i64, ptr %21, align 8, !dbg !416
  %23 = load i32, ptr %7, align 4, !dbg !418
  %24 = call i64 @subb(i64 noundef %17, i64 noundef %22, i32 noundef %23, ptr noundef %7), !dbg !419
  %25 = load ptr, ptr %4, align 8, !dbg !420
  %26 = load i32, ptr %8, align 4, !dbg !421
  %27 = sext i32 %26 to i64, !dbg !420
  %28 = getelementptr inbounds i64, ptr %25, i64 %27, !dbg !420
  store i64 %24, ptr %28, align 8, !dbg !422
  br label %29, !dbg !420

29:                                               ; preds = %12
  %30 = load i32, ptr %8, align 4, !dbg !423
  %31 = add nsw i32 %30, 1, !dbg !423
  store i32 %31, ptr %8, align 4, !dbg !423
  br label %9, !dbg !424, !llvm.loop !425

32:                                               ; preds = %9
  ret void, !dbg !427
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.uadd.with.overflow.i64(i64, i64) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.usub.with.overflow.i64(i64, i64) #4

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!14}
!llvm.module.flags = !{!26, !27, !28, !29, !30, !31}
!llvm.ident = !{!32}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 83, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/wide_compare_carry.c", directory: ".", checksumkind: CSK_MD5, checksum: "b19becfb07b5a0a958fcb434f6d16fa9")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 28)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 86, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 216, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 27)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 88, type: !9, isLocal: true, isDefinition: true)
!14 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !15, globals: !25, splitDebugInlining: false, nameTableKind: None)
!15 = !{!16, !18, !20, !22, !24}
!16 = !DIDerivedType(tag: DW_TAG_typedef, name: "u128", file: !2, line: 9, baseType: !17)
!17 = !DIBasicType(name: "unsigned __int128", size: 128, encoding: DW_ATE_unsigned)
!18 = !DIDerivedType(tag: DW_TAG_typedef, name: "u72", file: !2, line: 7, baseType: !19)
!19 = !DIBasicType(name: "unsigned _BitInt(72)", size: 128, dataSize: 72, encoding: DW_ATE_unsigned)
!20 = !DIDerivedType(tag: DW_TAG_typedef, name: "s72", file: !2, line: 8, baseType: !21)
!21 = !DIBasicType(name: "_BitInt(72)", size: 128, dataSize: 72, encoding: DW_ATE_signed)
!22 = !DIDerivedType(tag: DW_TAG_typedef, name: "s128", file: !2, line: 10, baseType: !23)
!23 = !DIBasicType(name: "__int128", size: 128, encoding: DW_ATE_signed)
!24 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!25 = !{!0, !7, !12}
!26 = !{i32 7, !"Dwarf Version", i32 5}
!27 = !{i32 2, !"Debug Info Version", i32 3}
!28 = !{i32 8, !"PIC Level", i32 2}
!29 = !{i32 7, !"PIE Level", i32 2}
!30 = !{i32 7, !"uwtable", i32 2}
!31 = !{i32 7, !"frame-pointer", i32 2}
!32 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!33 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 62, type: !34, scopeLine: 62, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !14, retainedNodes: !37)
!34 = !DISubroutineType(types: !35)
!35 = !{!36}
!36 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!37 = !{}
!38 = !DILocalVariable(name: "w", scope: !33, file: !2, line: 63, type: !39)
!39 = !DICompositeType(tag: DW_TAG_array_type, baseType: !40, size: 448, elements: !41)
!40 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !24)
!41 = !{!42}
!42 = !DISubrange(count: 7)
!43 = !DILocation(line: 63, column: 28, scope: !33)
!44 = !DILocalVariable(name: "nw", scope: !33, file: !2, line: 65, type: !45)
!45 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !36)
!46 = !DILocation(line: 65, column: 13, scope: !33)
!47 = !DILocalVariable(name: "h", scope: !33, file: !2, line: 66, type: !24)
!48 = !DILocation(line: 66, column: 22, scope: !33)
!49 = !DILocalVariable(name: "i", scope: !50, file: !2, line: 67, type: !36)
!50 = distinct !DILexicalBlock(scope: !33, file: !2, line: 67, column: 3)
!51 = !DILocation(line: 67, column: 12, scope: !50)
!52 = !DILocation(line: 67, column: 8, scope: !50)
!53 = !DILocation(line: 67, column: 19, scope: !54)
!54 = distinct !DILexicalBlock(scope: !50, file: !2, line: 67, column: 3)
!55 = !DILocation(line: 67, column: 21, scope: !54)
!56 = !DILocation(line: 67, column: 3, scope: !50)
!57 = !DILocalVariable(name: "j", scope: !58, file: !2, line: 68, type: !36)
!58 = distinct !DILexicalBlock(scope: !54, file: !2, line: 68, column: 5)
!59 = !DILocation(line: 68, column: 14, scope: !58)
!60 = !DILocation(line: 68, column: 10, scope: !58)
!61 = !DILocation(line: 68, column: 21, scope: !62)
!62 = distinct !DILexicalBlock(scope: !58, file: !2, line: 68, column: 5)
!63 = !DILocation(line: 68, column: 23, scope: !62)
!64 = !DILocation(line: 68, column: 5, scope: !58)
!65 = !DILocalVariable(name: "k", scope: !66, file: !2, line: 69, type: !36)
!66 = distinct !DILexicalBlock(scope: !62, file: !2, line: 69, column: 7)
!67 = !DILocation(line: 69, column: 16, scope: !66)
!68 = !DILocation(line: 69, column: 12, scope: !66)
!69 = !DILocation(line: 69, column: 23, scope: !70)
!70 = distinct !DILexicalBlock(scope: !66, file: !2, line: 69, column: 7)
!71 = !DILocation(line: 69, column: 25, scope: !70)
!72 = !DILocation(line: 69, column: 7, scope: !66)
!73 = !DILocalVariable(name: "a", scope: !74, file: !2, line: 70, type: !16)
!74 = distinct !DILexicalBlock(scope: !70, file: !2, line: 69, column: 36)
!75 = !DILocation(line: 70, column: 14, scope: !74)
!76 = !DILocation(line: 70, column: 26, scope: !74)
!77 = !DILocation(line: 70, column: 24, scope: !74)
!78 = !DILocation(line: 70, column: 18, scope: !74)
!79 = !DILocation(line: 70, column: 29, scope: !74)
!80 = !DILocation(line: 70, column: 39, scope: !74)
!81 = !DILocation(line: 70, column: 37, scope: !74)
!82 = !DILocation(line: 70, column: 35, scope: !74)
!83 = !DILocalVariable(name: "b", scope: !74, file: !2, line: 70, type: !16)
!84 = !DILocation(line: 70, column: 43, scope: !74)
!85 = !DILocation(line: 70, column: 55, scope: !74)
!86 = !DILocation(line: 70, column: 53, scope: !74)
!87 = !DILocation(line: 70, column: 47, scope: !74)
!88 = !DILocation(line: 70, column: 58, scope: !74)
!89 = !DILocation(line: 70, column: 68, scope: !74)
!90 = !DILocation(line: 70, column: 66, scope: !74)
!91 = !DILocation(line: 70, column: 64, scope: !74)
!92 = !DILocalVariable(name: "a72", scope: !74, file: !2, line: 71, type: !18)
!93 = !DILocation(line: 71, column: 13, scope: !74)
!94 = !DILocation(line: 71, column: 24, scope: !74)
!95 = !DILocation(line: 71, column: 19, scope: !74)
!96 = !DILocalVariable(name: "b72", scope: !74, file: !2, line: 71, type: !18)
!97 = !DILocation(line: 71, column: 27, scope: !74)
!98 = !DILocation(line: 71, column: 38, scope: !74)
!99 = !DILocation(line: 71, column: 33, scope: !74)
!100 = !DILocation(line: 72, column: 13, scope: !74)
!101 = !DILocation(line: 72, column: 15, scope: !74)
!102 = !DILocation(line: 72, column: 28, scope: !74)
!103 = !DILocation(line: 72, column: 33, scope: !74)
!104 = !DILocation(line: 72, column: 22, scope: !74)
!105 = !DILocation(line: 72, column: 20, scope: !74)
!106 = !DILocation(line: 72, column: 11, scope: !74)
!107 = !DILocation(line: 73, column: 13, scope: !74)
!108 = !DILocation(line: 73, column: 15, scope: !74)
!109 = !DILocation(line: 73, column: 28, scope: !74)
!110 = !DILocation(line: 73, column: 33, scope: !74)
!111 = !DILocation(line: 73, column: 22, scope: !74)
!112 = !DILocation(line: 73, column: 20, scope: !74)
!113 = !DILocation(line: 73, column: 11, scope: !74)
!114 = !DILocation(line: 74, column: 13, scope: !74)
!115 = !DILocation(line: 74, column: 15, scope: !74)
!116 = !DILocation(line: 74, column: 29, scope: !74)
!117 = !DILocation(line: 74, column: 32, scope: !74)
!118 = !DILocation(line: 74, column: 22, scope: !74)
!119 = !DILocation(line: 74, column: 20, scope: !74)
!120 = !DILocation(line: 74, column: 11, scope: !74)
!121 = !DILocation(line: 75, column: 13, scope: !74)
!122 = !DILocation(line: 75, column: 15, scope: !74)
!123 = !DILocation(line: 75, column: 29, scope: !74)
!124 = !DILocation(line: 75, column: 32, scope: !74)
!125 = !DILocation(line: 75, column: 22, scope: !74)
!126 = !DILocation(line: 75, column: 20, scope: !74)
!127 = !DILocation(line: 75, column: 11, scope: !74)
!128 = !DILocation(line: 76, column: 13, scope: !74)
!129 = !DILocation(line: 76, column: 15, scope: !74)
!130 = !DILocation(line: 76, column: 30, scope: !74)
!131 = !DILocation(line: 76, column: 22, scope: !74)
!132 = !DILocation(line: 76, column: 20, scope: !74)
!133 = !DILocation(line: 76, column: 11, scope: !74)
!134 = !DILocalVariable(name: "c", scope: !74, file: !2, line: 77, type: !36)
!135 = !DILocation(line: 77, column: 13, scope: !74)
!136 = !DILocation(line: 78, column: 13, scope: !74)
!137 = !DILocation(line: 78, column: 15, scope: !74)
!138 = !DILocation(line: 78, column: 29, scope: !74)
!139 = !DILocation(line: 78, column: 27, scope: !74)
!140 = !DILocation(line: 78, column: 35, scope: !74)
!141 = !DILocation(line: 78, column: 33, scope: !74)
!142 = !DILocation(line: 78, column: 39, scope: !74)
!143 = !DILocation(line: 78, column: 41, scope: !74)
!144 = !DILocation(line: 78, column: 22, scope: !74)
!145 = !DILocation(line: 78, column: 20, scope: !74)
!146 = !DILocation(line: 78, column: 11, scope: !74)
!147 = !DILocation(line: 79, column: 13, scope: !74)
!148 = !DILocation(line: 79, column: 15, scope: !74)
!149 = !DILocation(line: 79, column: 22, scope: !74)
!150 = !DILocation(line: 79, column: 20, scope: !74)
!151 = !DILocation(line: 79, column: 11, scope: !74)
!152 = !DILocation(line: 80, column: 13, scope: !74)
!153 = !DILocation(line: 80, column: 15, scope: !74)
!154 = !DILocation(line: 80, column: 29, scope: !74)
!155 = !DILocation(line: 80, column: 27, scope: !74)
!156 = !DILocation(line: 80, column: 35, scope: !74)
!157 = !DILocation(line: 80, column: 33, scope: !74)
!158 = !DILocation(line: 80, column: 39, scope: !74)
!159 = !DILocation(line: 80, column: 41, scope: !74)
!160 = !DILocation(line: 80, column: 22, scope: !74)
!161 = !DILocation(line: 80, column: 20, scope: !74)
!162 = !DILocation(line: 80, column: 11, scope: !74)
!163 = !DILocation(line: 81, column: 13, scope: !74)
!164 = !DILocation(line: 81, column: 15, scope: !74)
!165 = !DILocation(line: 81, column: 22, scope: !74)
!166 = !DILocation(line: 81, column: 20, scope: !74)
!167 = !DILocation(line: 81, column: 11, scope: !74)
!168 = !DILocation(line: 82, column: 7, scope: !74)
!169 = !DILocation(line: 69, column: 32, scope: !70)
!170 = !DILocation(line: 69, column: 7, scope: !70)
!171 = distinct !{!171, !72, !172, !173}
!172 = !DILocation(line: 82, column: 7, scope: !66)
!173 = !{!"llvm.loop.mustprogress"}
!174 = !DILocation(line: 68, column: 30, scope: !62)
!175 = !DILocation(line: 68, column: 5, scope: !62)
!176 = distinct !{!176, !64, !177, !173}
!177 = !DILocation(line: 82, column: 7, scope: !58)
!178 = !DILocation(line: 67, column: 28, scope: !54)
!179 = !DILocation(line: 67, column: 3, scope: !54)
!180 = distinct !{!180, !56, !181, !173}
!181 = !DILocation(line: 82, column: 7, scope: !50)
!182 = !DILocation(line: 83, column: 42, scope: !33)
!183 = !DILocation(line: 83, column: 3, scope: !33)
!184 = !DILocalVariable(name: "a", scope: !33, file: !2, line: 84, type: !185)
!185 = !DICompositeType(tag: DW_TAG_array_type, baseType: !24, size: 256, elements: !186)
!186 = !{!187}
!187 = !DISubrange(count: 4)
!188 = !DILocation(line: 84, column: 22, scope: !33)
!189 = !DILocalVariable(name: "b", scope: !33, file: !2, line: 84, type: !185)
!190 = !DILocation(line: 84, column: 51, scope: !33)
!191 = !DILocalVariable(name: "r", scope: !33, file: !2, line: 84, type: !185)
!192 = !DILocation(line: 84, column: 76, scope: !33)
!193 = !DILocation(line: 85, column: 8, scope: !33)
!194 = !DILocation(line: 85, column: 11, scope: !33)
!195 = !DILocation(line: 85, column: 14, scope: !33)
!196 = !DILocation(line: 85, column: 3, scope: !33)
!197 = !DILocation(line: 86, column: 41, scope: !33)
!198 = !DILocation(line: 86, column: 47, scope: !33)
!199 = !DILocation(line: 86, column: 53, scope: !33)
!200 = !DILocation(line: 86, column: 59, scope: !33)
!201 = !DILocation(line: 86, column: 3, scope: !33)
!202 = !DILocation(line: 87, column: 8, scope: !33)
!203 = !DILocation(line: 87, column: 11, scope: !33)
!204 = !DILocation(line: 87, column: 14, scope: !33)
!205 = !DILocation(line: 87, column: 3, scope: !33)
!206 = !DILocation(line: 88, column: 41, scope: !33)
!207 = !DILocation(line: 88, column: 47, scope: !33)
!208 = !DILocation(line: 88, column: 53, scope: !33)
!209 = !DILocation(line: 88, column: 59, scope: !33)
!210 = !DILocation(line: 88, column: 3, scope: !33)
!211 = !DILocation(line: 89, column: 3, scope: !33)
!212 = distinct !DISubprogram(name: "cmp72", scope: !2, file: !2, line: 21, type: !213, scopeLine: 21, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !14, retainedNodes: !37)
!213 = !DISubroutineType(types: !214)
!214 = !{!215, !18, !18}
!215 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!216 = !DILocalVariable(name: "a", arg: 1, scope: !212, file: !2, line: 21, type: !18)
!217 = !DILocation(line: 21, column: 1, scope: !212)
!218 = !DILocalVariable(name: "b", arg: 2, scope: !212, file: !2, line: 21, type: !18)
!219 = !DILocalVariable(name: "sa", scope: !212, file: !2, line: 21, type: !20)
!220 = !DILocalVariable(name: "sb", scope: !212, file: !2, line: 21, type: !20)
!221 = !DILocalVariable(name: "r", scope: !212, file: !2, line: 21, type: !215)
!222 = distinct !DISubprogram(name: "cmp128", scope: !2, file: !2, line: 22, type: !223, scopeLine: 22, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !14, retainedNodes: !37)
!223 = !DISubroutineType(types: !224)
!224 = !{!215, !16, !16}
!225 = !DILocalVariable(name: "a", arg: 1, scope: !222, file: !2, line: 22, type: !16)
!226 = !DILocation(line: 22, column: 1, scope: !222)
!227 = !DILocalVariable(name: "b", arg: 2, scope: !222, file: !2, line: 22, type: !16)
!228 = !DILocalVariable(name: "sa", scope: !222, file: !2, line: 22, type: !22)
!229 = !DILocalVariable(name: "sb", scope: !222, file: !2, line: 22, type: !22)
!230 = !DILocalVariable(name: "r", scope: !222, file: !2, line: 22, type: !215)
!231 = distinct !DISubprogram(name: "kcmp128", scope: !2, file: !2, line: 25, type: !232, scopeLine: 25, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !14, retainedNodes: !37)
!232 = !DISubroutineType(types: !233)
!233 = !{!215, !16}
!234 = !DILocalVariable(name: "a", arg: 1, scope: !231, file: !2, line: 25, type: !16)
!235 = !DILocation(line: 25, column: 56, scope: !231)
!236 = !DILocalVariable(name: "k", scope: !231, file: !2, line: 26, type: !237)
!237 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !16)
!238 = !DILocation(line: 26, column: 14, scope: !231)
!239 = !DILocalVariable(name: "r", scope: !231, file: !2, line: 27, type: !215)
!240 = !DILocation(line: 27, column: 12, scope: !231)
!241 = !DILocation(line: 27, column: 17, scope: !231)
!242 = !DILocation(line: 27, column: 19, scope: !231)
!243 = !DILocation(line: 28, column: 7, scope: !231)
!244 = !DILocation(line: 28, column: 9, scope: !231)
!245 = !DILocation(line: 28, column: 16, scope: !231)
!246 = !DILocation(line: 28, column: 18, scope: !231)
!247 = !DILocation(line: 28, column: 13, scope: !231)
!248 = !DILocation(line: 28, column: 5, scope: !231)
!249 = !DILocation(line: 28, column: 29, scope: !231)
!250 = !DILocation(line: 28, column: 31, scope: !231)
!251 = !DILocation(line: 28, column: 38, scope: !231)
!252 = !DILocation(line: 28, column: 40, scope: !231)
!253 = !DILocation(line: 28, column: 35, scope: !231)
!254 = !DILocation(line: 28, column: 27, scope: !231)
!255 = !DILocation(line: 28, column: 50, scope: !231)
!256 = !DILocation(line: 28, column: 52, scope: !231)
!257 = !DILocation(line: 28, column: 59, scope: !231)
!258 = !DILocation(line: 28, column: 61, scope: !231)
!259 = !DILocation(line: 28, column: 56, scope: !231)
!260 = !DILocation(line: 28, column: 48, scope: !231)
!261 = !DILocation(line: 28, column: 72, scope: !231)
!262 = !DILocation(line: 28, column: 74, scope: !231)
!263 = !DILocation(line: 28, column: 87, scope: !231)
!264 = !DILocation(line: 28, column: 89, scope: !231)
!265 = !DILocation(line: 28, column: 78, scope: !231)
!266 = !DILocation(line: 28, column: 70, scope: !231)
!267 = !DILocation(line: 29, column: 7, scope: !231)
!268 = !DILocation(line: 29, column: 9, scope: !231)
!269 = !DILocation(line: 29, column: 22, scope: !231)
!270 = !DILocation(line: 29, column: 24, scope: !231)
!271 = !DILocation(line: 29, column: 13, scope: !231)
!272 = !DILocation(line: 29, column: 5, scope: !231)
!273 = !DILocation(line: 29, column: 35, scope: !231)
!274 = !DILocation(line: 29, column: 37, scope: !231)
!275 = !DILocation(line: 29, column: 44, scope: !231)
!276 = !DILocation(line: 29, column: 46, scope: !231)
!277 = !DILocation(line: 29, column: 41, scope: !231)
!278 = !DILocation(line: 29, column: 33, scope: !231)
!279 = !DILocation(line: 29, column: 64, scope: !231)
!280 = !DILocation(line: 29, column: 66, scope: !231)
!281 = !DILocation(line: 29, column: 79, scope: !231)
!282 = !DILocation(line: 29, column: 81, scope: !231)
!283 = !DILocation(line: 29, column: 70, scope: !231)
!284 = !DILocation(line: 29, column: 62, scope: !231)
!285 = !DILocation(line: 29, column: 93, scope: !231)
!286 = !DILocation(line: 29, column: 95, scope: !231)
!287 = !DILocation(line: 29, column: 102, scope: !231)
!288 = !DILocation(line: 29, column: 104, scope: !231)
!289 = !DILocation(line: 29, column: 99, scope: !231)
!290 = !DILocation(line: 29, column: 91, scope: !231)
!291 = !DILocation(line: 30, column: 10, scope: !231)
!292 = !DILocation(line: 30, column: 12, scope: !231)
!293 = !DILocation(line: 30, column: 19, scope: !231)
!294 = !DILocation(line: 30, column: 21, scope: !231)
!295 = !DILocation(line: 30, column: 16, scope: !231)
!296 = !DILocation(line: 30, column: 3, scope: !231)
!297 = distinct !DISubprogram(name: "addc", scope: !2, file: !2, line: 34, type: !298, scopeLine: 35, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !14, retainedNodes: !37)
!298 = !DISubroutineType(types: !299)
!299 = !{!24, !24, !24, !36, !300}
!300 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !36, size: 64)
!301 = !DILocalVariable(name: "a", arg: 1, scope: !297, file: !2, line: 34, type: !24)
!302 = !DILocation(line: 34, column: 77, scope: !297)
!303 = !DILocalVariable(name: "b", arg: 2, scope: !297, file: !2, line: 34, type: !24)
!304 = !DILocation(line: 34, column: 99, scope: !297)
!305 = !DILocalVariable(name: "cin", arg: 3, scope: !297, file: !2, line: 34, type: !36)
!306 = !DILocation(line: 34, column: 106, scope: !297)
!307 = !DILocalVariable(name: "cout", arg: 4, scope: !297, file: !2, line: 35, type: !300)
!308 = !DILocation(line: 35, column: 62, scope: !297)
!309 = !DILocalVariable(name: "s", scope: !297, file: !2, line: 36, type: !24)
!310 = !DILocation(line: 36, column: 22, scope: !297)
!311 = !DILocalVariable(name: "t", scope: !297, file: !2, line: 36, type: !24)
!312 = !DILocation(line: 36, column: 25, scope: !297)
!313 = !DILocalVariable(name: "c1", scope: !297, file: !2, line: 37, type: !36)
!314 = !DILocation(line: 37, column: 7, scope: !297)
!315 = !DILocation(line: 37, column: 35, scope: !297)
!316 = !DILocation(line: 37, column: 38, scope: !297)
!317 = !DILocation(line: 37, column: 12, scope: !297)
!318 = !DILocalVariable(name: "c2", scope: !297, file: !2, line: 38, type: !36)
!319 = !DILocation(line: 38, column: 7, scope: !297)
!320 = !DILocation(line: 38, column: 35, scope: !297)
!321 = !DILocation(line: 38, column: 58, scope: !297)
!322 = !DILocation(line: 38, column: 38, scope: !297)
!323 = !DILocation(line: 38, column: 12, scope: !297)
!324 = !DILocation(line: 39, column: 11, scope: !297)
!325 = !DILocation(line: 39, column: 16, scope: !297)
!326 = !DILocation(line: 39, column: 14, scope: !297)
!327 = !DILocation(line: 39, column: 4, scope: !297)
!328 = !DILocation(line: 39, column: 9, scope: !297)
!329 = !DILocation(line: 40, column: 10, scope: !297)
!330 = !DILocation(line: 40, column: 3, scope: !297)
!331 = distinct !DISubprogram(name: "subb", scope: !2, file: !2, line: 42, type: !298, scopeLine: 43, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !14, retainedNodes: !37)
!332 = !DILocalVariable(name: "a", arg: 1, scope: !331, file: !2, line: 42, type: !24)
!333 = !DILocation(line: 42, column: 77, scope: !331)
!334 = !DILocalVariable(name: "b", arg: 2, scope: !331, file: !2, line: 42, type: !24)
!335 = !DILocation(line: 42, column: 99, scope: !331)
!336 = !DILocalVariable(name: "bin", arg: 3, scope: !331, file: !2, line: 42, type: !36)
!337 = !DILocation(line: 42, column: 106, scope: !331)
!338 = !DILocalVariable(name: "bout", arg: 4, scope: !331, file: !2, line: 43, type: !300)
!339 = !DILocation(line: 43, column: 62, scope: !331)
!340 = !DILocalVariable(name: "s", scope: !331, file: !2, line: 44, type: !24)
!341 = !DILocation(line: 44, column: 22, scope: !331)
!342 = !DILocalVariable(name: "t", scope: !331, file: !2, line: 44, type: !24)
!343 = !DILocation(line: 44, column: 25, scope: !331)
!344 = !DILocalVariable(name: "c1", scope: !331, file: !2, line: 45, type: !36)
!345 = !DILocation(line: 45, column: 7, scope: !331)
!346 = !DILocation(line: 45, column: 35, scope: !331)
!347 = !DILocation(line: 45, column: 38, scope: !331)
!348 = !DILocation(line: 45, column: 12, scope: !331)
!349 = !DILocalVariable(name: "c2", scope: !331, file: !2, line: 46, type: !36)
!350 = !DILocation(line: 46, column: 7, scope: !331)
!351 = !DILocation(line: 46, column: 35, scope: !331)
!352 = !DILocation(line: 46, column: 58, scope: !331)
!353 = !DILocation(line: 46, column: 38, scope: !331)
!354 = !DILocation(line: 46, column: 12, scope: !331)
!355 = !DILocation(line: 47, column: 11, scope: !331)
!356 = !DILocation(line: 47, column: 16, scope: !331)
!357 = !DILocation(line: 47, column: 14, scope: !331)
!358 = !DILocation(line: 47, column: 4, scope: !331)
!359 = !DILocation(line: 47, column: 9, scope: !331)
!360 = !DILocation(line: 48, column: 10, scope: !331)
!361 = !DILocation(line: 48, column: 3, scope: !331)
!362 = distinct !DISubprogram(name: "add4", scope: !2, file: !2, line: 51, type: !363, scopeLine: 52, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !14, retainedNodes: !37)
!363 = !DISubroutineType(types: !364)
!364 = !{null, !365, !366, !366}
!365 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !24, size: 64)
!366 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !40, size: 64)
!367 = !DILocalVariable(name: "r", arg: 1, scope: !362, file: !2, line: 51, type: !365)
!368 = !DILocation(line: 51, column: 64, scope: !362)
!369 = !DILocalVariable(name: "a", arg: 2, scope: !362, file: !2, line: 51, type: !366)
!370 = !DILocation(line: 51, column: 93, scope: !362)
!371 = !DILocalVariable(name: "b", arg: 3, scope: !362, file: !2, line: 52, type: !366)
!372 = !DILocation(line: 52, column: 70, scope: !362)
!373 = !DILocalVariable(name: "c", scope: !362, file: !2, line: 53, type: !36)
!374 = !DILocation(line: 53, column: 7, scope: !362)
!375 = !DILocalVariable(name: "i", scope: !376, file: !2, line: 54, type: !36)
!376 = distinct !DILexicalBlock(scope: !362, file: !2, line: 54, column: 3)
!377 = !DILocation(line: 54, column: 12, scope: !376)
!378 = !DILocation(line: 54, column: 8, scope: !376)
!379 = !DILocation(line: 54, column: 19, scope: !380)
!380 = distinct !DILexicalBlock(scope: !376, file: !2, line: 54, column: 3)
!381 = !DILocation(line: 54, column: 21, scope: !380)
!382 = !DILocation(line: 54, column: 3, scope: !376)
!383 = !DILocation(line: 54, column: 43, scope: !380)
!384 = !DILocation(line: 54, column: 45, scope: !380)
!385 = !DILocation(line: 54, column: 49, scope: !380)
!386 = !DILocation(line: 54, column: 51, scope: !380)
!387 = !DILocation(line: 54, column: 55, scope: !380)
!388 = !DILocation(line: 54, column: 38, scope: !380)
!389 = !DILocation(line: 54, column: 31, scope: !380)
!390 = !DILocation(line: 54, column: 33, scope: !380)
!391 = !DILocation(line: 54, column: 36, scope: !380)
!392 = !DILocation(line: 54, column: 27, scope: !380)
!393 = !DILocation(line: 54, column: 3, scope: !380)
!394 = distinct !{!394, !382, !395, !173}
!395 = !DILocation(line: 54, column: 60, scope: !376)
!396 = !DILocation(line: 55, column: 1, scope: !362)
!397 = distinct !DISubprogram(name: "sub4", scope: !2, file: !2, line: 56, type: !363, scopeLine: 57, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !14, retainedNodes: !37)
!398 = !DILocalVariable(name: "r", arg: 1, scope: !397, file: !2, line: 56, type: !365)
!399 = !DILocation(line: 56, column: 64, scope: !397)
!400 = !DILocalVariable(name: "a", arg: 2, scope: !397, file: !2, line: 56, type: !366)
!401 = !DILocation(line: 56, column: 93, scope: !397)
!402 = !DILocalVariable(name: "b", arg: 3, scope: !397, file: !2, line: 57, type: !366)
!403 = !DILocation(line: 57, column: 70, scope: !397)
!404 = !DILocalVariable(name: "c", scope: !397, file: !2, line: 58, type: !36)
!405 = !DILocation(line: 58, column: 7, scope: !397)
!406 = !DILocalVariable(name: "i", scope: !407, file: !2, line: 59, type: !36)
!407 = distinct !DILexicalBlock(scope: !397, file: !2, line: 59, column: 3)
!408 = !DILocation(line: 59, column: 12, scope: !407)
!409 = !DILocation(line: 59, column: 8, scope: !407)
!410 = !DILocation(line: 59, column: 19, scope: !411)
!411 = distinct !DILexicalBlock(scope: !407, file: !2, line: 59, column: 3)
!412 = !DILocation(line: 59, column: 21, scope: !411)
!413 = !DILocation(line: 59, column: 3, scope: !407)
!414 = !DILocation(line: 59, column: 43, scope: !411)
!415 = !DILocation(line: 59, column: 45, scope: !411)
!416 = !DILocation(line: 59, column: 49, scope: !411)
!417 = !DILocation(line: 59, column: 51, scope: !411)
!418 = !DILocation(line: 59, column: 55, scope: !411)
!419 = !DILocation(line: 59, column: 38, scope: !411)
!420 = !DILocation(line: 59, column: 31, scope: !411)
!421 = !DILocation(line: 59, column: 33, scope: !411)
!422 = !DILocation(line: 59, column: 36, scope: !411)
!423 = !DILocation(line: 59, column: 27, scope: !411)
!424 = !DILocation(line: 59, column: 3, scope: !411)
!425 = distinct !{!425, !413, !426, !173}
!426 = !DILocation(line: 59, column: 60, scope: !407)
!427 = !DILocation(line: 60, column: 1, scope: !397)
