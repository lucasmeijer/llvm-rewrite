; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-11-Popcount-ffs-fls.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-11-Popcount-ffs-fls.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-11-Popcount-ffs-fls.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@nlz10b.table = internal global [64 x i8] c" \14\13cc\12c\07\0A\11cc\0Ec\06cc\09c\10cc\01\1Ac\0Dcc\18\05ccc\15c\08\0Bc\0Fcccc\02\1B\00\19c\16c\0Ccc\03\1Cc\17c\04\1Dcc\1E\1F", align 16, !dbg !0
@ntz8.table = internal global [64 x i8] c" \00\01\0C\02\06c\0D\03c\07cccc\0E\0A\04cc\08cc\19ccccc\15\1B\0F\1F\0B\05ccccc\09cc\18cc\14\1A\1Ecccc\17c\13\1Dc\16\12\1C\11\10c", align 16, !dbg !47
@i = dso_local global i32 0, align 4, !dbg !43
@.str = private unnamed_addr constant [54 x i8] c"LLVM: n: %d, clz(n): %d, popcount(n): %d, ctz(n): %d\0A\00", align 1, !dbg !10
@.str.1 = private unnamed_addr constant [54 x i8] c"REF : n: %d, clz(n): %d, popcount(n): %d, ctz(n): %d\0A\00", align 1, !dbg !16
@.str.2 = private unnamed_addr constant [9 x i8] c"  ***  \0A\00", align 1, !dbg !18
@.str.3 = private unnamed_addr constant [56 x i8] c"LLVM: n: %lld, clz(n): %d, popcount(n): %d, ctz(n): %d\0A\00", align 1, !dbg !23
@.str.4 = private unnamed_addr constant [64 x i8] c"REF LO BITS : n: %lld, clz(n): %d, popcount(n): %d, ctz(n): %d\0A\00", align 1, !dbg !28
@.str.5 = private unnamed_addr constant [58 x i8] c"FFS: 0:%d, 1:%d, 2:%d, 7:%d, 1024:%d, 1234:%d i:%d, l:%d\0A\00", align 1, !dbg !33
@.str.6 = private unnamed_addr constant [67 x i8] c"__builtin_ffs: 0:%d, 1:%d, 2:%d, 7:%d, 1024:%d, 1234:%d i:%d l:%d\0A\00", align 1, !dbg !38

; Function Attrs: nounwind uwtable
define dso_local i32 @nlz10b(i32 noundef %0) #0 !dbg !2 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !63
    #dbg_declare(ptr %2, !46, !DIExpression(), !64)
  %3 = load i32, ptr %2, align 4, !dbg !65, !tbaa !63
  %4 = load i32, ptr %2, align 4, !dbg !66, !tbaa !63
  %5 = lshr i32 %4, 1, !dbg !67
  %6 = or i32 %3, %5, !dbg !68
  store i32 %6, ptr %2, align 4, !dbg !69, !tbaa !63
  %7 = load i32, ptr %2, align 4, !dbg !70, !tbaa !63
  %8 = load i32, ptr %2, align 4, !dbg !71, !tbaa !63
  %9 = lshr i32 %8, 2, !dbg !72
  %10 = or i32 %7, %9, !dbg !73
  store i32 %10, ptr %2, align 4, !dbg !74, !tbaa !63
  %11 = load i32, ptr %2, align 4, !dbg !75, !tbaa !63
  %12 = load i32, ptr %2, align 4, !dbg !76, !tbaa !63
  %13 = lshr i32 %12, 4, !dbg !77
  %14 = or i32 %11, %13, !dbg !78
  store i32 %14, ptr %2, align 4, !dbg !79, !tbaa !63
  %15 = load i32, ptr %2, align 4, !dbg !80, !tbaa !63
  %16 = load i32, ptr %2, align 4, !dbg !81, !tbaa !63
  %17 = lshr i32 %16, 8, !dbg !82
  %18 = or i32 %15, %17, !dbg !83
  store i32 %18, ptr %2, align 4, !dbg !84, !tbaa !63
  %19 = load i32, ptr %2, align 4, !dbg !85, !tbaa !63
  %20 = load i32, ptr %2, align 4, !dbg !86, !tbaa !63
  %21 = lshr i32 %20, 16, !dbg !87
  %22 = xor i32 %21, -1, !dbg !88
  %23 = and i32 %19, %22, !dbg !89
  store i32 %23, ptr %2, align 4, !dbg !90, !tbaa !63
  %24 = load i32, ptr %2, align 4, !dbg !91, !tbaa !63
  %25 = shl i32 %24, 9, !dbg !92
  %26 = load i32, ptr %2, align 4, !dbg !93, !tbaa !63
  %27 = sub i32 %25, %26, !dbg !94
  store i32 %27, ptr %2, align 4, !dbg !95, !tbaa !63
  %28 = load i32, ptr %2, align 4, !dbg !96, !tbaa !63
  %29 = shl i32 %28, 11, !dbg !97
  %30 = load i32, ptr %2, align 4, !dbg !98, !tbaa !63
  %31 = sub i32 %29, %30, !dbg !99
  store i32 %31, ptr %2, align 4, !dbg !100, !tbaa !63
  %32 = load i32, ptr %2, align 4, !dbg !101, !tbaa !63
  %33 = shl i32 %32, 14, !dbg !102
  %34 = load i32, ptr %2, align 4, !dbg !103, !tbaa !63
  %35 = sub i32 %33, %34, !dbg !104
  store i32 %35, ptr %2, align 4, !dbg !105, !tbaa !63
  %36 = load i32, ptr %2, align 4, !dbg !106, !tbaa !63
  %37 = lshr i32 %36, 26, !dbg !107
  %38 = zext i32 %37 to i64, !dbg !108
  %39 = getelementptr inbounds nuw [64 x i8], ptr @nlz10b.table, i64 0, i64 %38, !dbg !108
  %40 = load i8, ptr %39, align 1, !dbg !109, !tbaa !110
  %41 = sext i8 %40 to i32, !dbg !111
  ret i32 %41, !dbg !112
}

; Function Attrs: nounwind uwtable
define dso_local i32 @nlzll(i64 noundef %0) #0 !dbg !113 {
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  store i64 %0, ptr %3, align 8, !tbaa !119
    #dbg_declare(ptr %3, !118, !DIExpression(), !121)
  %4 = load i64, ptr %3, align 8, !dbg !122, !tbaa !119
  %5 = lshr i64 %4, 32, !dbg !124
  %6 = icmp eq i64 %5, 0, !dbg !125
  br i1 %6, label %7, label %12, !dbg !126

7:                                                ; preds = %1
  %8 = load i64, ptr %3, align 8, !dbg !127, !tbaa !119
  %9 = trunc i64 %8 to i32, !dbg !127
  %10 = call i32 @nlz10b(i32 noundef %9), !dbg !128
  %11 = add nsw i32 %10, 32, !dbg !129
  store i32 %11, ptr %2, align 4, !dbg !130
  br label %17, !dbg !130

12:                                               ; preds = %1
  %13 = load i64, ptr %3, align 8, !dbg !131, !tbaa !119
  %14 = lshr i64 %13, 32, !dbg !132
  %15 = trunc i64 %14 to i32, !dbg !131
  %16 = call i32 @nlz10b(i32 noundef %15), !dbg !133
  store i32 %16, ptr %2, align 4, !dbg !134
  br label %17, !dbg !134

17:                                               ; preds = %12, %7
  %18 = load i32, ptr %2, align 4, !dbg !135
  ret i32 %18, !dbg !136
}

; Function Attrs: nounwind uwtable
define dso_local i32 @pop(i32 noundef %0) #0 !dbg !137 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !63
    #dbg_declare(ptr %2, !139, !DIExpression(), !140)
  %3 = load i32, ptr %2, align 4, !dbg !141, !tbaa !63
  %4 = load i32, ptr %2, align 4, !dbg !142, !tbaa !63
  %5 = lshr i32 %4, 1, !dbg !143
  %6 = and i32 %5, 1431655765, !dbg !144
  %7 = sub i32 %3, %6, !dbg !145
  store i32 %7, ptr %2, align 4, !dbg !146, !tbaa !63
  %8 = load i32, ptr %2, align 4, !dbg !147, !tbaa !63
  %9 = and i32 %8, 858993459, !dbg !148
  %10 = load i32, ptr %2, align 4, !dbg !149, !tbaa !63
  %11 = lshr i32 %10, 2, !dbg !150
  %12 = and i32 %11, 858993459, !dbg !151
  %13 = add i32 %9, %12, !dbg !152
  store i32 %13, ptr %2, align 4, !dbg !153, !tbaa !63
  %14 = load i32, ptr %2, align 4, !dbg !154, !tbaa !63
  %15 = load i32, ptr %2, align 4, !dbg !155, !tbaa !63
  %16 = lshr i32 %15, 4, !dbg !156
  %17 = add i32 %14, %16, !dbg !157
  %18 = and i32 %17, 252645135, !dbg !158
  store i32 %18, ptr %2, align 4, !dbg !159, !tbaa !63
  %19 = load i32, ptr %2, align 4, !dbg !160, !tbaa !63
  %20 = load i32, ptr %2, align 4, !dbg !161, !tbaa !63
  %21 = shl i32 %20, 8, !dbg !162
  %22 = add i32 %19, %21, !dbg !163
  store i32 %22, ptr %2, align 4, !dbg !164, !tbaa !63
  %23 = load i32, ptr %2, align 4, !dbg !165, !tbaa !63
  %24 = load i32, ptr %2, align 4, !dbg !166, !tbaa !63
  %25 = shl i32 %24, 16, !dbg !167
  %26 = add i32 %23, %25, !dbg !168
  store i32 %26, ptr %2, align 4, !dbg !169, !tbaa !63
  %27 = load i32, ptr %2, align 4, !dbg !170, !tbaa !63
  %28 = lshr i32 %27, 24, !dbg !171
  ret i32 %28, !dbg !172
}

; Function Attrs: nounwind uwtable
define dso_local i32 @popll(i64 noundef %0) #0 !dbg !173 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8, !tbaa !119
    #dbg_declare(ptr %2, !175, !DIExpression(), !176)
  %3 = load i64, ptr %2, align 8, !dbg !177, !tbaa !119
  %4 = trunc i64 %3 to i32, !dbg !177
  %5 = call i32 @pop(i32 noundef %4), !dbg !178
  %6 = load i64, ptr %2, align 8, !dbg !179, !tbaa !119
  %7 = lshr i64 %6, 32, !dbg !180
  %8 = trunc i64 %7 to i32, !dbg !179
  %9 = call i32 @pop(i32 noundef %8), !dbg !181
  %10 = add nsw i32 %5, %9, !dbg !182
  ret i32 %10, !dbg !183
}

; Function Attrs: nounwind uwtable
define dso_local i32 @ntz8(i32 noundef %0) #0 !dbg !49 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !63
    #dbg_declare(ptr %2, !51, !DIExpression(), !184)
  %3 = load i32, ptr %2, align 4, !dbg !185, !tbaa !63
  %4 = load i32, ptr %2, align 4, !dbg !186, !tbaa !63
  %5 = sub i32 0, %4, !dbg !187
  %6 = and i32 %3, %5, !dbg !188
  %7 = mul i32 %6, 72416175, !dbg !189
  store i32 %7, ptr %2, align 4, !dbg !190, !tbaa !63
  %8 = load i32, ptr %2, align 4, !dbg !191, !tbaa !63
  %9 = lshr i32 %8, 26, !dbg !192
  %10 = zext i32 %9 to i64, !dbg !193
  %11 = getelementptr inbounds nuw [64 x i8], ptr @ntz8.table, i64 0, i64 %10, !dbg !193
  %12 = load i8, ptr %11, align 1, !dbg !194, !tbaa !110
  %13 = sext i8 %12 to i32, !dbg !195
  ret i32 %13, !dbg !196
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !197 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #6, !dbg !203
    #dbg_declare(ptr %2, !201, !DIExpression(), !204)
  store i32 10, ptr @i, align 4, !dbg !205, !tbaa !63
  br label %3, !dbg !207

3:                                                ; preds = %26, %0
  %4 = load i32, ptr @i, align 4, !dbg !208, !tbaa !63
  %5 = icmp slt i32 %4, 139045193, !dbg !210
  br i1 %5, label %6, label %29, !dbg !211

6:                                                ; preds = %3
  %7 = load i32, ptr @i, align 4, !dbg !212, !tbaa !63
  %8 = load i32, ptr @i, align 4, !dbg !214, !tbaa !63
  %9 = call i32 @llvm.ctlz.i32(i32 %8, i1 true), !dbg !215
  %10 = load i32, ptr @i, align 4, !dbg !216, !tbaa !63
  %11 = call i32 @llvm.ctpop.i32(i32 %10), !dbg !217
  %12 = load i32, ptr @i, align 4, !dbg !218, !tbaa !63
  %13 = call i32 @llvm.cttz.i32(i32 %12, i1 true), !dbg !219
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7, i32 noundef %9, i32 noundef %11, i32 noundef %13), !dbg !220
  %15 = load i32, ptr @i, align 4, !dbg !221, !tbaa !63
  %16 = load i32, ptr @i, align 4, !dbg !222, !tbaa !63
  %17 = call i32 @nlz10b(i32 noundef %16), !dbg !223
  %18 = load i32, ptr @i, align 4, !dbg !224, !tbaa !63
  %19 = call i32 @pop(i32 noundef %18), !dbg !225
  %20 = load i32, ptr @i, align 4, !dbg !226, !tbaa !63
  %21 = call i32 @ntz8(i32 noundef %20), !dbg !227
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %15, i32 noundef %17, i32 noundef %19, i32 noundef %21), !dbg !228
  %23 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !229
  %24 = load i32, ptr @i, align 4, !dbg !230, !tbaa !63
  %25 = add nsw i32 %24, 1, !dbg !231
  store i32 %25, ptr @i, align 4, !dbg !232, !tbaa !63
  br label %26, !dbg !233

26:                                               ; preds = %6
  %27 = load i32, ptr @i, align 4, !dbg !234, !tbaa !63
  %28 = mul nsw i32 %27, -3, !dbg !235
  store i32 %28, ptr @i, align 4, !dbg !236, !tbaa !63
  br label %3, !dbg !237, !llvm.loop !238

29:                                               ; preds = %3
  store i64 -10000, ptr %2, align 8, !dbg !242, !tbaa !119
  br label %30, !dbg !244

30:                                               ; preds = %57, %29
  %31 = load i64, ptr %2, align 8, !dbg !245, !tbaa !119
  %32 = icmp slt i64 %31, 1390451930000, !dbg !247
  br i1 %32, label %33, label %60, !dbg !248

33:                                               ; preds = %30
  %34 = load i64, ptr %2, align 8, !dbg !249, !tbaa !119
  %35 = load i64, ptr %2, align 8, !dbg !251, !tbaa !119
  %36 = call i64 @llvm.ctlz.i64(i64 %35, i1 true), !dbg !252
  %37 = trunc i64 %36 to i32, !dbg !252
  %38 = load i64, ptr %2, align 8, !dbg !253, !tbaa !119
  %39 = call i64 @llvm.ctpop.i64(i64 %38), !dbg !254
  %40 = trunc i64 %39 to i32, !dbg !254
  %41 = load i64, ptr %2, align 8, !dbg !255, !tbaa !119
  %42 = trunc i64 %41 to i32, !dbg !255
  %43 = call i32 @llvm.cttz.i32(i32 %42, i1 true), !dbg !256
  %44 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %34, i32 noundef %37, i32 noundef %40, i32 noundef %43), !dbg !257
  %45 = load i64, ptr %2, align 8, !dbg !258, !tbaa !119
  %46 = load i64, ptr %2, align 8, !dbg !259, !tbaa !119
  %47 = call i32 @nlzll(i64 noundef %46), !dbg !260
  %48 = load i64, ptr %2, align 8, !dbg !261, !tbaa !119
  %49 = call i32 @popll(i64 noundef %48), !dbg !262
  %50 = load i64, ptr %2, align 8, !dbg !263, !tbaa !119
  %51 = trunc i64 %50 to i32, !dbg !263
  %52 = call i32 @ntz8(i32 noundef %51), !dbg !264
  %53 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %45, i32 noundef %47, i32 noundef %49, i32 noundef %52), !dbg !265
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !266
  %55 = load i64, ptr %2, align 8, !dbg !267, !tbaa !119
  %56 = add nsw i64 %55, 1, !dbg !268
  store i64 %56, ptr %2, align 8, !dbg !269, !tbaa !119
  br label %57, !dbg !270

57:                                               ; preds = %33
  %58 = load i64, ptr %2, align 8, !dbg !271, !tbaa !119
  %59 = mul nsw i64 %58, -3, !dbg !272
  store i64 %59, ptr %2, align 8, !dbg !273, !tbaa !119
  br label %30, !dbg !274, !llvm.loop !275

60:                                               ; preds = %30
  %61 = call i32 @ffs(i32 noundef 0) #7, !dbg !278
  %62 = call i32 @ffs(i32 noundef 1) #7, !dbg !279
  %63 = call i32 @ffs(i32 noundef 2) #7, !dbg !280
  %64 = call i32 @ffs(i32 noundef 7) #7, !dbg !281
  %65 = call i32 @ffs(i32 noundef 1024) #7, !dbg !282
  %66 = call i32 @ffs(i32 noundef 1234) #7, !dbg !283
  %67 = load i32, ptr @i, align 4, !dbg !284, !tbaa !63
  %68 = call i32 @ffs(i32 noundef %67) #7, !dbg !285
  %69 = load i64, ptr %2, align 8, !dbg !286, !tbaa !119
  %70 = call i32 @ffsl(i64 noundef %69) #7, !dbg !287
  %71 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %61, i32 noundef %62, i32 noundef %63, i32 noundef %64, i32 noundef %65, i32 noundef %66, i32 noundef %68, i32 noundef %70), !dbg !288
  %72 = load i32, ptr @i, align 4, !dbg !289, !tbaa !63
  %73 = call i32 @llvm.cttz.i32(i32 %72, i1 true), !dbg !290
  %74 = add i32 %73, 1, !dbg !290
  %75 = icmp eq i32 %72, 0, !dbg !290
  %76 = select i1 %75, i32 0, i32 %74, !dbg !290
  %77 = load i64, ptr %2, align 8, !dbg !291, !tbaa !119
  %78 = call i64 @llvm.cttz.i64(i64 %77, i1 true), !dbg !292
  %79 = add i64 %78, 1, !dbg !292
  %80 = icmp eq i64 %77, 0, !dbg !292
  %81 = select i1 %80, i64 0, i64 %79, !dbg !292
  %82 = trunc i64 %81 to i32, !dbg !292
  %83 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef 0, i32 noundef 1, i32 noundef 2, i32 noundef 1, i32 noundef 11, i32 noundef 2, i32 noundef %76, i32 noundef %82), !dbg !293
  call void @llvm.lifetime.end.p0(ptr %2) #6, !dbg !294
  ret i32 0, !dbg !295
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !296 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #4

; Function Attrs: nounwind willreturn memory(none)
declare !dbg !303 i32 @ffs(i32 noundef) #5

; Function Attrs: nounwind willreturn memory(none)
declare !dbg !307 i32 @ffsl(i64 noundef) #5

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nounwind willreturn memory(none) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind }
attributes #7 = { nounwind willreturn memory(none) }

!llvm.dbg.cu = !{!8}
!llvm.module.flags = !{!52, !53, !54, !55, !56}
!llvm.ident = !{!57}
!llvm.errno.tbaa = !{!58}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "table", scope: !2, file: !3, line: 19, type: !30, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "nlz10b", scope: !3, file: !3, line: 17, type: !4, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !8, retainedNodes: !45, keyInstructions: true)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-11-Popcount-ffs-fls.c", directory: ".", checksumkind: CSK_MD5, checksum: "2638d496c09f83809f89ccd4f31b2288")
!4 = !DISubroutineType(types: !5)
!5 = !{!6, !7}
!6 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!7 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!8 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !9, splitDebugInlining: false, nameTableKind: None)
!9 = !{!10, !16, !18, !23, !28, !33, !38, !43}
!10 = !DIGlobalVariableExpression(var: !11, expr: !DIExpression())
!11 = distinct !DIGlobalVariable(scope: null, file: !3, line: 96, type: !12, isLocal: true, isDefinition: true)
!12 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 432, elements: !14)
!13 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!14 = !{!15}
!15 = !DISubrange(count: 54)
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !3, line: 98, type: !12, isLocal: true, isDefinition: true)
!18 = !DIGlobalVariableExpression(var: !19, expr: !DIExpression())
!19 = distinct !DIGlobalVariable(scope: null, file: !3, line: 100, type: !20, isLocal: true, isDefinition: true)
!20 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 72, elements: !21)
!21 = !{!22}
!22 = !DISubrange(count: 9)
!23 = !DIGlobalVariableExpression(var: !24, expr: !DIExpression())
!24 = distinct !DIGlobalVariable(scope: null, file: !3, line: 105, type: !25, isLocal: true, isDefinition: true)
!25 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 448, elements: !26)
!26 = !{!27}
!27 = !DISubrange(count: 56)
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(scope: null, file: !3, line: 107, type: !30, isLocal: true, isDefinition: true)
!30 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 512, elements: !31)
!31 = !{!32}
!32 = !DISubrange(count: 64)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(scope: null, file: !3, line: 114, type: !35, isLocal: true, isDefinition: true)
!35 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 464, elements: !36)
!36 = !{!37}
!37 = !DISubrange(count: 58)
!38 = !DIGlobalVariableExpression(var: !39, expr: !DIExpression())
!39 = distinct !DIGlobalVariable(scope: null, file: !3, line: 116, type: !40, isLocal: true, isDefinition: true)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 536, elements: !41)
!41 = !{!42}
!42 = !DISubrange(count: 67)
!43 = !DIGlobalVariableExpression(var: !44, expr: !DIExpression())
!44 = distinct !DIGlobalVariable(name: "i", scope: !8, file: !3, line: 87, type: !6, isLocal: false, isDefinition: true)
!45 = !{!46, !0}
!46 = !DILocalVariable(name: "x", arg: 1, scope: !2, file: !3, line: 17, type: !7)
!47 = !DIGlobalVariableExpression(var: !48, expr: !DIExpression())
!48 = distinct !DIGlobalVariable(name: "table", scope: !49, file: !3, line: 57, type: !30, isLocal: true, isDefinition: true)
!49 = distinct !DISubprogram(name: "ntz8", scope: !3, file: !3, line: 55, type: !4, scopeLine: 55, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !8, retainedNodes: !50, keyInstructions: true)
!50 = !{!51, !47}
!51 = !DILocalVariable(name: "x", arg: 1, scope: !49, file: !3, line: 55, type: !7)
!52 = !{i32 7, !"Dwarf Version", i32 5}
!53 = !{i32 2, !"Debug Info Version", i32 3}
!54 = !{i32 8, !"PIC Level", i32 2}
!55 = !{i32 7, !"PIE Level", i32 2}
!56 = !{i32 7, !"uwtable", i32 2}
!57 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!58 = !{!59, !60, i64 0}
!59 = !{!"__libc_errno", !60, i64 0}
!60 = !{!"int", !61, i64 0}
!61 = !{!"omnipotent char", !62, i64 0}
!62 = !{!"Simple C/C++ TBAA"}
!63 = !{!60, !60, i64 0}
!64 = !DILocation(line: 17, column: 21, scope: !2)
!65 = !DILocation(line: 25, column: 8, scope: !2)
!66 = !DILocation(line: 25, column: 13, scope: !2)
!67 = !DILocation(line: 25, column: 15, scope: !2)
!68 = !DILocation(line: 25, column: 10, scope: !2, atomGroup: 1, atomRank: 2)
!69 = !DILocation(line: 25, column: 6, scope: !2, atomGroup: 1, atomRank: 1)
!70 = !DILocation(line: 26, column: 8, scope: !2)
!71 = !DILocation(line: 26, column: 13, scope: !2)
!72 = !DILocation(line: 26, column: 15, scope: !2)
!73 = !DILocation(line: 26, column: 10, scope: !2, atomGroup: 2, atomRank: 2)
!74 = !DILocation(line: 26, column: 6, scope: !2, atomGroup: 2, atomRank: 1)
!75 = !DILocation(line: 27, column: 8, scope: !2)
!76 = !DILocation(line: 27, column: 13, scope: !2)
!77 = !DILocation(line: 27, column: 15, scope: !2)
!78 = !DILocation(line: 27, column: 10, scope: !2, atomGroup: 3, atomRank: 2)
!79 = !DILocation(line: 27, column: 6, scope: !2, atomGroup: 3, atomRank: 1)
!80 = !DILocation(line: 28, column: 8, scope: !2)
!81 = !DILocation(line: 28, column: 13, scope: !2)
!82 = !DILocation(line: 28, column: 15, scope: !2)
!83 = !DILocation(line: 28, column: 10, scope: !2, atomGroup: 4, atomRank: 2)
!84 = !DILocation(line: 28, column: 6, scope: !2, atomGroup: 4, atomRank: 1)
!85 = !DILocation(line: 29, column: 8, scope: !2)
!86 = !DILocation(line: 29, column: 14, scope: !2)
!87 = !DILocation(line: 29, column: 16, scope: !2)
!88 = !DILocation(line: 29, column: 12, scope: !2)
!89 = !DILocation(line: 29, column: 10, scope: !2, atomGroup: 5, atomRank: 2)
!90 = !DILocation(line: 29, column: 6, scope: !2, atomGroup: 5, atomRank: 1)
!91 = !DILocation(line: 30, column: 9, scope: !2)
!92 = !DILocation(line: 30, column: 11, scope: !2)
!93 = !DILocation(line: 30, column: 19, scope: !2)
!94 = !DILocation(line: 30, column: 17, scope: !2, atomGroup: 6, atomRank: 2)
!95 = !DILocation(line: 30, column: 6, scope: !2, atomGroup: 6, atomRank: 1)
!96 = !DILocation(line: 31, column: 9, scope: !2)
!97 = !DILocation(line: 31, column: 11, scope: !2)
!98 = !DILocation(line: 31, column: 20, scope: !2)
!99 = !DILocation(line: 31, column: 18, scope: !2, atomGroup: 7, atomRank: 2)
!100 = !DILocation(line: 31, column: 6, scope: !2, atomGroup: 7, atomRank: 1)
!101 = !DILocation(line: 32, column: 9, scope: !2)
!102 = !DILocation(line: 32, column: 11, scope: !2)
!103 = !DILocation(line: 32, column: 20, scope: !2)
!104 = !DILocation(line: 32, column: 18, scope: !2, atomGroup: 8, atomRank: 2)
!105 = !DILocation(line: 32, column: 6, scope: !2, atomGroup: 8, atomRank: 1)
!106 = !DILocation(line: 33, column: 17, scope: !2)
!107 = !DILocation(line: 33, column: 19, scope: !2)
!108 = !DILocation(line: 33, column: 11, scope: !2)
!109 = !DILocation(line: 33, column: 11, scope: !2, atomGroup: 9, atomRank: 3)
!110 = !{!61, !61, i64 0}
!111 = !DILocation(line: 33, column: 11, scope: !2, atomGroup: 9, atomRank: 2)
!112 = !DILocation(line: 33, column: 4, scope: !2, atomGroup: 9, atomRank: 1)
!113 = distinct !DISubprogram(name: "nlzll", scope: !3, file: !3, line: 36, type: !114, scopeLine: 36, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !8, retainedNodes: !117, keyInstructions: true)
!114 = !DISubroutineType(types: !115)
!115 = !{!6, !116}
!116 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!117 = !{!118}
!118 = !DILocalVariable(name: "x", arg: 1, scope: !113, file: !3, line: 36, type: !116)
!119 = !{!120, !120, i64 0}
!120 = !{!"long long", !61, i64 0}
!121 = !DILocation(line: 36, column: 30, scope: !113)
!122 = !DILocation(line: 37, column: 8, scope: !123)
!123 = distinct !DILexicalBlock(scope: !113, file: !3, line: 37, column: 7)
!124 = !DILocation(line: 37, column: 10, scope: !123)
!125 = !DILocation(line: 37, column: 17, scope: !123, atomGroup: 1, atomRank: 2)
!126 = !DILocation(line: 37, column: 17, scope: !123, atomGroup: 1, atomRank: 1)
!127 = !DILocation(line: 38, column: 19, scope: !123)
!128 = !DILocation(line: 38, column: 12, scope: !123)
!129 = !DILocation(line: 38, column: 21, scope: !123, atomGroup: 2, atomRank: 2)
!130 = !DILocation(line: 38, column: 5, scope: !123, atomGroup: 2, atomRank: 1)
!131 = !DILocation(line: 39, column: 17, scope: !113)
!132 = !DILocation(line: 39, column: 18, scope: !113)
!133 = !DILocation(line: 39, column: 10, scope: !113, atomGroup: 3, atomRank: 2)
!134 = !DILocation(line: 39, column: 3, scope: !113, atomGroup: 3, atomRank: 1)
!135 = !DILocation(line: 40, column: 1, scope: !113, atomGroup: 4, atomRank: 2)
!136 = !DILocation(line: 40, column: 1, scope: !113, atomGroup: 4, atomRank: 1)
!137 = distinct !DISubprogram(name: "pop", scope: !3, file: !3, line: 42, type: !4, scopeLine: 42, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !8, retainedNodes: !138, keyInstructions: true)
!138 = !{!139}
!139 = !DILocalVariable(name: "x", arg: 1, scope: !137, file: !3, line: 42, type: !7)
!140 = !DILocation(line: 42, column: 18, scope: !137)
!141 = !DILocation(line: 43, column: 8, scope: !137)
!142 = !DILocation(line: 43, column: 14, scope: !137)
!143 = !DILocation(line: 43, column: 16, scope: !137)
!144 = !DILocation(line: 43, column: 22, scope: !137)
!145 = !DILocation(line: 43, column: 10, scope: !137, atomGroup: 1, atomRank: 2)
!146 = !DILocation(line: 43, column: 6, scope: !137, atomGroup: 1, atomRank: 1)
!147 = !DILocation(line: 44, column: 9, scope: !137)
!148 = !DILocation(line: 44, column: 11, scope: !137)
!149 = !DILocation(line: 44, column: 29, scope: !137)
!150 = !DILocation(line: 44, column: 31, scope: !137)
!151 = !DILocation(line: 44, column: 37, scope: !137)
!152 = !DILocation(line: 44, column: 25, scope: !137, atomGroup: 2, atomRank: 2)
!153 = !DILocation(line: 44, column: 6, scope: !137, atomGroup: 2, atomRank: 1)
!154 = !DILocation(line: 45, column: 9, scope: !137)
!155 = !DILocation(line: 45, column: 14, scope: !137)
!156 = !DILocation(line: 45, column: 16, scope: !137)
!157 = !DILocation(line: 45, column: 11, scope: !137)
!158 = !DILocation(line: 45, column: 23, scope: !137, atomGroup: 3, atomRank: 2)
!159 = !DILocation(line: 45, column: 6, scope: !137, atomGroup: 3, atomRank: 1)
!160 = !DILocation(line: 46, column: 8, scope: !137)
!161 = !DILocation(line: 46, column: 13, scope: !137)
!162 = !DILocation(line: 46, column: 15, scope: !137)
!163 = !DILocation(line: 46, column: 10, scope: !137, atomGroup: 4, atomRank: 2)
!164 = !DILocation(line: 46, column: 6, scope: !137, atomGroup: 4, atomRank: 1)
!165 = !DILocation(line: 47, column: 8, scope: !137)
!166 = !DILocation(line: 47, column: 13, scope: !137)
!167 = !DILocation(line: 47, column: 15, scope: !137)
!168 = !DILocation(line: 47, column: 10, scope: !137, atomGroup: 5, atomRank: 2)
!169 = !DILocation(line: 47, column: 6, scope: !137, atomGroup: 5, atomRank: 1)
!170 = !DILocation(line: 48, column: 11, scope: !137)
!171 = !DILocation(line: 48, column: 13, scope: !137, atomGroup: 6, atomRank: 2)
!172 = !DILocation(line: 48, column: 4, scope: !137, atomGroup: 6, atomRank: 1)
!173 = distinct !DISubprogram(name: "popll", scope: !3, file: !3, line: 51, type: !114, scopeLine: 51, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !8, retainedNodes: !174, keyInstructions: true)
!174 = !{!175}
!175 = !DILocalVariable(name: "x", arg: 1, scope: !173, file: !3, line: 51, type: !116)
!176 = !DILocation(line: 51, column: 30, scope: !173)
!177 = !DILocation(line: 52, column: 14, scope: !173)
!178 = !DILocation(line: 52, column: 10, scope: !173)
!179 = !DILocation(line: 52, column: 23, scope: !173)
!180 = !DILocation(line: 52, column: 25, scope: !173)
!181 = !DILocation(line: 52, column: 19, scope: !173)
!182 = !DILocation(line: 52, column: 17, scope: !173, atomGroup: 1, atomRank: 2)
!183 = !DILocation(line: 52, column: 3, scope: !173, atomGroup: 1, atomRank: 1)
!184 = !DILocation(line: 55, column: 19, scope: !49)
!185 = !DILocation(line: 63, column: 9, scope: !49)
!186 = !DILocation(line: 63, column: 14, scope: !49)
!187 = !DILocation(line: 63, column: 13, scope: !49)
!188 = !DILocation(line: 63, column: 11, scope: !49)
!189 = !DILocation(line: 63, column: 16, scope: !49, atomGroup: 1, atomRank: 2)
!190 = !DILocation(line: 63, column: 6, scope: !49, atomGroup: 1, atomRank: 1)
!191 = !DILocation(line: 64, column: 17, scope: !49)
!192 = !DILocation(line: 64, column: 19, scope: !49)
!193 = !DILocation(line: 64, column: 11, scope: !49)
!194 = !DILocation(line: 64, column: 11, scope: !49, atomGroup: 2, atomRank: 3)
!195 = !DILocation(line: 64, column: 11, scope: !49, atomGroup: 2, atomRank: 2)
!196 = !DILocation(line: 64, column: 4, scope: !49, atomGroup: 2, atomRank: 1)
!197 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 88, type: !198, scopeLine: 88, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !8, retainedNodes: !200, keyInstructions: true)
!198 = !DISubroutineType(types: !199)
!199 = !{!6}
!200 = !{!201}
!201 = !DILocalVariable(name: "l", scope: !197, file: !3, line: 89, type: !202)
!202 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!203 = !DILocation(line: 89, column: 3, scope: !197)
!204 = !DILocation(line: 89, column: 13, scope: !197)
!205 = !DILocation(line: 95, column: 8, scope: !206, atomGroup: 1, atomRank: 1)
!206 = distinct !DILexicalBlock(scope: !197, file: !3, line: 95, column: 3)
!207 = !DILocation(line: 95, column: 7, scope: !206)
!208 = !DILocation(line: 95, column: 13, scope: !209)
!209 = distinct !DILexicalBlock(scope: !206, file: !3, line: 95, column: 3)
!210 = !DILocation(line: 95, column: 14, scope: !209, atomGroup: 2, atomRank: 1)
!211 = !DILocation(line: 95, column: 3, scope: !206, atomGroup: 3, atomRank: 1)
!212 = !DILocation(line: 97, column: 2, scope: !213)
!213 = distinct !DILexicalBlock(scope: !209, file: !3, line: 95, column: 33)
!214 = !DILocation(line: 97, column: 19, scope: !213)
!215 = !DILocation(line: 97, column: 5, scope: !213)
!216 = !DILocation(line: 97, column: 42, scope: !213)
!217 = !DILocation(line: 97, column: 23, scope: !213)
!218 = !DILocation(line: 97, column: 60, scope: !213)
!219 = !DILocation(line: 97, column: 46, scope: !213)
!220 = !DILocation(line: 96, column: 5, scope: !213)
!221 = !DILocation(line: 99, column: 2, scope: !213)
!222 = !DILocation(line: 99, column: 12, scope: !213)
!223 = !DILocation(line: 99, column: 5, scope: !213)
!224 = !DILocation(line: 99, column: 20, scope: !213)
!225 = !DILocation(line: 99, column: 16, scope: !213)
!226 = !DILocation(line: 99, column: 29, scope: !213)
!227 = !DILocation(line: 99, column: 24, scope: !213)
!228 = !DILocation(line: 98, column: 5, scope: !213)
!229 = !DILocation(line: 100, column: 5, scope: !213)
!230 = !DILocation(line: 101, column: 6, scope: !213)
!231 = !DILocation(line: 101, column: 6, scope: !213, atomGroup: 4, atomRank: 2)
!232 = !DILocation(line: 101, column: 6, scope: !213, atomGroup: 4, atomRank: 1)
!233 = !DILocation(line: 102, column: 3, scope: !213, atomGroup: 6, atomRank: 1)
!234 = !DILocation(line: 95, column: 27, scope: !209)
!235 = !DILocation(line: 95, column: 27, scope: !209, atomGroup: 5, atomRank: 2)
!236 = !DILocation(line: 95, column: 27, scope: !209, atomGroup: 5, atomRank: 1)
!237 = !DILocation(line: 95, column: 3, scope: !209)
!238 = distinct !{!238, !239, !240, !241}
!239 = !DILocation(line: 95, column: 3, scope: !206)
!240 = !DILocation(line: 102, column: 3, scope: !206)
!241 = !{!"llvm.loop.mustprogress"}
!242 = !DILocation(line: 104, column: 8, scope: !243, atomGroup: 7, atomRank: 1)
!243 = distinct !DILexicalBlock(scope: !197, file: !3, line: 104, column: 3)
!244 = !DILocation(line: 104, column: 7, scope: !243)
!245 = !DILocation(line: 104, column: 17, scope: !246)
!246 = distinct !DILexicalBlock(scope: !243, file: !3, line: 104, column: 3)
!247 = !DILocation(line: 104, column: 18, scope: !246, atomGroup: 8, atomRank: 1)
!248 = !DILocation(line: 104, column: 3, scope: !243, atomGroup: 9, atomRank: 1)
!249 = !DILocation(line: 106, column: 2, scope: !250)
!250 = distinct !DILexicalBlock(scope: !246, file: !3, line: 104, column: 45)
!251 = !DILocation(line: 106, column: 21, scope: !250)
!252 = !DILocation(line: 106, column: 5, scope: !250)
!253 = !DILocation(line: 106, column: 46, scope: !250)
!254 = !DILocation(line: 106, column: 25, scope: !250)
!255 = !DILocation(line: 106, column: 64, scope: !250)
!256 = !DILocation(line: 106, column: 50, scope: !250)
!257 = !DILocation(line: 105, column: 5, scope: !250)
!258 = !DILocation(line: 108, column: 2, scope: !250)
!259 = !DILocation(line: 108, column: 11, scope: !250)
!260 = !DILocation(line: 108, column: 5, scope: !250)
!261 = !DILocation(line: 108, column: 21, scope: !250)
!262 = !DILocation(line: 108, column: 15, scope: !250)
!263 = !DILocation(line: 108, column: 30, scope: !250)
!264 = !DILocation(line: 108, column: 25, scope: !250)
!265 = !DILocation(line: 107, column: 5, scope: !250)
!266 = !DILocation(line: 109, column: 5, scope: !250)
!267 = !DILocation(line: 110, column: 6, scope: !250)
!268 = !DILocation(line: 110, column: 6, scope: !250, atomGroup: 10, atomRank: 2)
!269 = !DILocation(line: 110, column: 6, scope: !250, atomGroup: 10, atomRank: 1)
!270 = !DILocation(line: 111, column: 3, scope: !250, atomGroup: 12, atomRank: 1)
!271 = !DILocation(line: 104, column: 39, scope: !246)
!272 = !DILocation(line: 104, column: 39, scope: !246, atomGroup: 11, atomRank: 2)
!273 = !DILocation(line: 104, column: 39, scope: !246, atomGroup: 11, atomRank: 1)
!274 = !DILocation(line: 104, column: 3, scope: !246)
!275 = distinct !{!275, !276, !277, !241}
!276 = !DILocation(line: 104, column: 3, scope: !243)
!277 = !DILocation(line: 111, column: 3, scope: !243)
!278 = !DILocation(line: 115, column: 7, scope: !197)
!279 = !DILocation(line: 115, column: 15, scope: !197)
!280 = !DILocation(line: 115, column: 23, scope: !197)
!281 = !DILocation(line: 115, column: 31, scope: !197)
!282 = !DILocation(line: 115, column: 39, scope: !197)
!283 = !DILocation(line: 115, column: 50, scope: !197)
!284 = !DILocation(line: 115, column: 65, scope: !197)
!285 = !DILocation(line: 115, column: 61, scope: !197)
!286 = !DILocation(line: 115, column: 74, scope: !197)
!287 = !DILocation(line: 115, column: 69, scope: !197)
!288 = !DILocation(line: 114, column: 3, scope: !197)
!289 = !DILocation(line: 118, column: 63, scope: !197)
!290 = !DILocation(line: 118, column: 49, scope: !197)
!291 = !DILocation(line: 118, column: 82, scope: !197)
!292 = !DILocation(line: 118, column: 67, scope: !197)
!293 = !DILocation(line: 116, column: 3, scope: !197)
!294 = !DILocation(line: 121, column: 1, scope: !197)
!295 = !DILocation(line: 120, column: 3, scope: !197, atomGroup: 14, atomRank: 1)
!296 = !DISubprogram(name: "printf", scope: !297, file: !297, line: 370, type: !298, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!297 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!298 = !DISubroutineType(types: !299)
!299 = !{!6, !300, null}
!300 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !301)
!301 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !302, size: 64)
!302 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !13)
!303 = !DISubprogram(name: "ffs", scope: !304, file: !304, line: 104, type: !305, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!304 = !DIFile(filename: "/usr/include/strings.h", directory: "", checksumkind: CSK_MD5, checksum: "1d3a925cbe8357c7919685233f8ad96e")
!305 = !DISubroutineType(types: !306)
!306 = !{!6, !6}
!307 = !DISubprogram(name: "ffsl", scope: !304, file: !304, line: 110, type: !308, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!308 = !DISubroutineType(types: !309)
!309 = !{!6, !310}
!310 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
