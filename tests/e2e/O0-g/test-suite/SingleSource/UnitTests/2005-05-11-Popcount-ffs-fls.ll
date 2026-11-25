; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-11-Popcount-ffs-fls.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-11-Popcount-ffs-fls.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-11-Popcount-ffs-fls.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@nlz10b.table = internal global [64 x i8] c" \14\13cc\12c\07\0A\11cc\0Ec\06cc\09c\10cc\01\1Ac\0Dcc\18\05ccc\15c\08\0Bc\0Fcccc\02\1B\00\19c\16c\0Ccc\03\1Cc\17c\04\1Dcc\1E\1F", align 16, !dbg !0
@ntz8.table = internal global [64 x i8] c" \00\01\0C\02\06c\0D\03c\07cccc\0E\0A\04cc\08cc\19ccccc\15\1B\0F\1F\0B\05ccccc\09cc\18cc\14\1A\1Ecccc\17c\13\1Dc\16\12\1C\11\10c", align 16, !dbg !46
@i = dso_local global i32 0, align 4, !dbg !43
@.str = private unnamed_addr constant [54 x i8] c"LLVM: n: %d, clz(n): %d, popcount(n): %d, ctz(n): %d\0A\00", align 1, !dbg !10
@.str.1 = private unnamed_addr constant [54 x i8] c"REF : n: %d, clz(n): %d, popcount(n): %d, ctz(n): %d\0A\00", align 1, !dbg !16
@.str.2 = private unnamed_addr constant [9 x i8] c"  ***  \0A\00", align 1, !dbg !18
@.str.3 = private unnamed_addr constant [56 x i8] c"LLVM: n: %lld, clz(n): %d, popcount(n): %d, ctz(n): %d\0A\00", align 1, !dbg !23
@.str.4 = private unnamed_addr constant [64 x i8] c"REF LO BITS : n: %lld, clz(n): %d, popcount(n): %d, ctz(n): %d\0A\00", align 1, !dbg !28
@.str.5 = private unnamed_addr constant [58 x i8] c"FFS: 0:%d, 1:%d, 2:%d, 7:%d, 1024:%d, 1234:%d i:%d, l:%d\0A\00", align 1, !dbg !33
@.str.6 = private unnamed_addr constant [67 x i8] c"__builtin_ffs: 0:%d, 1:%d, 2:%d, 7:%d, 1024:%d, 1234:%d i:%d l:%d\0A\00", align 1, !dbg !38

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @nlz10b(i32 noundef %0) #0 !dbg !2 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !57, !DIExpression(), !58)
  %3 = load i32, ptr %2, align 4, !dbg !59
  %4 = load i32, ptr %2, align 4, !dbg !60
  %5 = lshr i32 %4, 1, !dbg !61
  %6 = or i32 %3, %5, !dbg !62
  store i32 %6, ptr %2, align 4, !dbg !63
  %7 = load i32, ptr %2, align 4, !dbg !64
  %8 = load i32, ptr %2, align 4, !dbg !65
  %9 = lshr i32 %8, 2, !dbg !66
  %10 = or i32 %7, %9, !dbg !67
  store i32 %10, ptr %2, align 4, !dbg !68
  %11 = load i32, ptr %2, align 4, !dbg !69
  %12 = load i32, ptr %2, align 4, !dbg !70
  %13 = lshr i32 %12, 4, !dbg !71
  %14 = or i32 %11, %13, !dbg !72
  store i32 %14, ptr %2, align 4, !dbg !73
  %15 = load i32, ptr %2, align 4, !dbg !74
  %16 = load i32, ptr %2, align 4, !dbg !75
  %17 = lshr i32 %16, 8, !dbg !76
  %18 = or i32 %15, %17, !dbg !77
  store i32 %18, ptr %2, align 4, !dbg !78
  %19 = load i32, ptr %2, align 4, !dbg !79
  %20 = load i32, ptr %2, align 4, !dbg !80
  %21 = lshr i32 %20, 16, !dbg !81
  %22 = xor i32 %21, -1, !dbg !82
  %23 = and i32 %19, %22, !dbg !83
  store i32 %23, ptr %2, align 4, !dbg !84
  %24 = load i32, ptr %2, align 4, !dbg !85
  %25 = shl i32 %24, 9, !dbg !86
  %26 = load i32, ptr %2, align 4, !dbg !87
  %27 = sub i32 %25, %26, !dbg !88
  store i32 %27, ptr %2, align 4, !dbg !89
  %28 = load i32, ptr %2, align 4, !dbg !90
  %29 = shl i32 %28, 11, !dbg !91
  %30 = load i32, ptr %2, align 4, !dbg !92
  %31 = sub i32 %29, %30, !dbg !93
  store i32 %31, ptr %2, align 4, !dbg !94
  %32 = load i32, ptr %2, align 4, !dbg !95
  %33 = shl i32 %32, 14, !dbg !96
  %34 = load i32, ptr %2, align 4, !dbg !97
  %35 = sub i32 %33, %34, !dbg !98
  store i32 %35, ptr %2, align 4, !dbg !99
  %36 = load i32, ptr %2, align 4, !dbg !100
  %37 = lshr i32 %36, 26, !dbg !101
  %38 = zext i32 %37 to i64, !dbg !102
  %39 = getelementptr inbounds nuw [64 x i8], ptr @nlz10b.table, i64 0, i64 %38, !dbg !102
  %40 = load i8, ptr %39, align 1, !dbg !102
  %41 = sext i8 %40 to i32, !dbg !102
  ret i32 %41, !dbg !103
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @nlzll(i64 noundef %0) #0 !dbg !104 {
  %2 = alloca i32, align 4
  %3 = alloca i64, align 8
  store i64 %0, ptr %3, align 8
    #dbg_declare(ptr %3, !109, !DIExpression(), !110)
  %4 = load i64, ptr %3, align 8, !dbg !111
  %5 = lshr i64 %4, 32, !dbg !113
  %6 = icmp eq i64 %5, 0, !dbg !114
  br i1 %6, label %7, label %12, !dbg !114

7:                                                ; preds = %1
  %8 = load i64, ptr %3, align 8, !dbg !115
  %9 = trunc i64 %8 to i32, !dbg !115
  %10 = call i32 @nlz10b(i32 noundef %9), !dbg !116
  %11 = add nsw i32 %10, 32, !dbg !117
  store i32 %11, ptr %2, align 4, !dbg !118
  br label %17, !dbg !118

12:                                               ; preds = %1
  %13 = load i64, ptr %3, align 8, !dbg !119
  %14 = lshr i64 %13, 32, !dbg !120
  %15 = trunc i64 %14 to i32, !dbg !119
  %16 = call i32 @nlz10b(i32 noundef %15), !dbg !121
  store i32 %16, ptr %2, align 4, !dbg !122
  br label %17, !dbg !122

17:                                               ; preds = %12, %7
  %18 = load i32, ptr %2, align 4, !dbg !123
  ret i32 %18, !dbg !123
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @pop(i32 noundef %0) #0 !dbg !124 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !125, !DIExpression(), !126)
  %3 = load i32, ptr %2, align 4, !dbg !127
  %4 = load i32, ptr %2, align 4, !dbg !128
  %5 = lshr i32 %4, 1, !dbg !129
  %6 = and i32 %5, 1431655765, !dbg !130
  %7 = sub i32 %3, %6, !dbg !131
  store i32 %7, ptr %2, align 4, !dbg !132
  %8 = load i32, ptr %2, align 4, !dbg !133
  %9 = and i32 %8, 858993459, !dbg !134
  %10 = load i32, ptr %2, align 4, !dbg !135
  %11 = lshr i32 %10, 2, !dbg !136
  %12 = and i32 %11, 858993459, !dbg !137
  %13 = add i32 %9, %12, !dbg !138
  store i32 %13, ptr %2, align 4, !dbg !139
  %14 = load i32, ptr %2, align 4, !dbg !140
  %15 = load i32, ptr %2, align 4, !dbg !141
  %16 = lshr i32 %15, 4, !dbg !142
  %17 = add i32 %14, %16, !dbg !143
  %18 = and i32 %17, 252645135, !dbg !144
  store i32 %18, ptr %2, align 4, !dbg !145
  %19 = load i32, ptr %2, align 4, !dbg !146
  %20 = load i32, ptr %2, align 4, !dbg !147
  %21 = shl i32 %20, 8, !dbg !148
  %22 = add i32 %19, %21, !dbg !149
  store i32 %22, ptr %2, align 4, !dbg !150
  %23 = load i32, ptr %2, align 4, !dbg !151
  %24 = load i32, ptr %2, align 4, !dbg !152
  %25 = shl i32 %24, 16, !dbg !153
  %26 = add i32 %23, %25, !dbg !154
  store i32 %26, ptr %2, align 4, !dbg !155
  %27 = load i32, ptr %2, align 4, !dbg !156
  %28 = lshr i32 %27, 24, !dbg !157
  ret i32 %28, !dbg !158
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @popll(i64 noundef %0) #0 !dbg !159 {
  %2 = alloca i64, align 8
  store i64 %0, ptr %2, align 8
    #dbg_declare(ptr %2, !160, !DIExpression(), !161)
  %3 = load i64, ptr %2, align 8, !dbg !162
  %4 = trunc i64 %3 to i32, !dbg !162
  %5 = call i32 @pop(i32 noundef %4), !dbg !163
  %6 = load i64, ptr %2, align 8, !dbg !164
  %7 = lshr i64 %6, 32, !dbg !165
  %8 = trunc i64 %7 to i32, !dbg !164
  %9 = call i32 @pop(i32 noundef %8), !dbg !166
  %10 = add nsw i32 %5, %9, !dbg !167
  ret i32 %10, !dbg !168
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @ntz8(i32 noundef %0) #0 !dbg !48 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !169, !DIExpression(), !170)
  %3 = load i32, ptr %2, align 4, !dbg !171
  %4 = load i32, ptr %2, align 4, !dbg !172
  %5 = sub i32 0, %4, !dbg !173
  %6 = and i32 %3, %5, !dbg !174
  %7 = mul i32 %6, 72416175, !dbg !175
  store i32 %7, ptr %2, align 4, !dbg !176
  %8 = load i32, ptr %2, align 4, !dbg !177
  %9 = lshr i32 %8, 26, !dbg !178
  %10 = zext i32 %9 to i64, !dbg !179
  %11 = getelementptr inbounds nuw [64 x i8], ptr @ntz8.table, i64 0, i64 %10, !dbg !179
  %12 = load i8, ptr %11, align 1, !dbg !179
  %13 = sext i8 %12 to i32, !dbg !179
  ret i32 %13, !dbg !180
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !181 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !184, !DIExpression(), !186)
  store i32 10, ptr @i, align 4, !dbg !187
  br label %3, !dbg !189

3:                                                ; preds = %26, %0
  %4 = load i32, ptr @i, align 4, !dbg !190
  %5 = icmp slt i32 %4, 139045193, !dbg !192
  br i1 %5, label %6, label %29, !dbg !193

6:                                                ; preds = %3
  %7 = load i32, ptr @i, align 4, !dbg !194
  %8 = load i32, ptr @i, align 4, !dbg !196
  %9 = call i32 @llvm.ctlz.i32(i32 %8, i1 true), !dbg !197
  %10 = load i32, ptr @i, align 4, !dbg !198
  %11 = call i32 @llvm.ctpop.i32(i32 %10), !dbg !199
  %12 = load i32, ptr @i, align 4, !dbg !200
  %13 = call i32 @llvm.cttz.i32(i32 %12, i1 true), !dbg !201
  %14 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %7, i32 noundef %9, i32 noundef %11, i32 noundef %13), !dbg !202
  %15 = load i32, ptr @i, align 4, !dbg !203
  %16 = load i32, ptr @i, align 4, !dbg !204
  %17 = call i32 @nlz10b(i32 noundef %16), !dbg !205
  %18 = load i32, ptr @i, align 4, !dbg !206
  %19 = call i32 @pop(i32 noundef %18), !dbg !207
  %20 = load i32, ptr @i, align 4, !dbg !208
  %21 = call i32 @ntz8(i32 noundef %20), !dbg !209
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %15, i32 noundef %17, i32 noundef %19, i32 noundef %21), !dbg !210
  %23 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !211
  %24 = load i32, ptr @i, align 4, !dbg !212
  %25 = add nsw i32 %24, 1, !dbg !212
  store i32 %25, ptr @i, align 4, !dbg !212
  br label %26, !dbg !213

26:                                               ; preds = %6
  %27 = load i32, ptr @i, align 4, !dbg !214
  %28 = mul nsw i32 %27, -3, !dbg !214
  store i32 %28, ptr @i, align 4, !dbg !214
  br label %3, !dbg !215, !llvm.loop !216

29:                                               ; preds = %3
  store i64 -10000, ptr %2, align 8, !dbg !219
  br label %30, !dbg !221

30:                                               ; preds = %57, %29
  %31 = load i64, ptr %2, align 8, !dbg !222
  %32 = icmp slt i64 %31, 1390451930000, !dbg !224
  br i1 %32, label %33, label %60, !dbg !225

33:                                               ; preds = %30
  %34 = load i64, ptr %2, align 8, !dbg !226
  %35 = load i64, ptr %2, align 8, !dbg !228
  %36 = call i64 @llvm.ctlz.i64(i64 %35, i1 true), !dbg !229
  %37 = trunc i64 %36 to i32, !dbg !229
  %38 = load i64, ptr %2, align 8, !dbg !230
  %39 = call i64 @llvm.ctpop.i64(i64 %38), !dbg !231
  %40 = trunc i64 %39 to i32, !dbg !231
  %41 = load i64, ptr %2, align 8, !dbg !232
  %42 = trunc i64 %41 to i32, !dbg !232
  %43 = call i32 @llvm.cttz.i32(i32 %42, i1 true), !dbg !233
  %44 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %34, i32 noundef %37, i32 noundef %40, i32 noundef %43), !dbg !234
  %45 = load i64, ptr %2, align 8, !dbg !235
  %46 = load i64, ptr %2, align 8, !dbg !236
  %47 = call i32 @nlzll(i64 noundef %46), !dbg !237
  %48 = load i64, ptr %2, align 8, !dbg !238
  %49 = call i32 @popll(i64 noundef %48), !dbg !239
  %50 = load i64, ptr %2, align 8, !dbg !240
  %51 = trunc i64 %50 to i32, !dbg !240
  %52 = call i32 @ntz8(i32 noundef %51), !dbg !241
  %53 = call i32 (ptr, ...) @printf(ptr noundef @.str.4, i64 noundef %45, i32 noundef %47, i32 noundef %49, i32 noundef %52), !dbg !242
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.2), !dbg !243
  %55 = load i64, ptr %2, align 8, !dbg !244
  %56 = add nsw i64 %55, 1, !dbg !244
  store i64 %56, ptr %2, align 8, !dbg !244
  br label %57, !dbg !245

57:                                               ; preds = %33
  %58 = load i64, ptr %2, align 8, !dbg !246
  %59 = mul nsw i64 %58, -3, !dbg !246
  store i64 %59, ptr %2, align 8, !dbg !246
  br label %30, !dbg !247, !llvm.loop !248

60:                                               ; preds = %30
  %61 = call i32 @ffs(i32 noundef 0) #5, !dbg !250
  %62 = call i32 @ffs(i32 noundef 1) #5, !dbg !251
  %63 = call i32 @ffs(i32 noundef 2) #5, !dbg !252
  %64 = call i32 @ffs(i32 noundef 7) #5, !dbg !253
  %65 = call i32 @ffs(i32 noundef 1024) #5, !dbg !254
  %66 = call i32 @ffs(i32 noundef 1234) #5, !dbg !255
  %67 = load i32, ptr @i, align 4, !dbg !256
  %68 = call i32 @ffs(i32 noundef %67) #5, !dbg !257
  %69 = load i64, ptr %2, align 8, !dbg !258
  %70 = call i32 @ffsl(i64 noundef %69) #5, !dbg !259
  %71 = call i32 (ptr, ...) @printf(ptr noundef @.str.5, i32 noundef %61, i32 noundef %62, i32 noundef %63, i32 noundef %64, i32 noundef %65, i32 noundef %66, i32 noundef %68, i32 noundef %70), !dbg !260
  %72 = load i32, ptr @i, align 4, !dbg !261
  %73 = call i32 @llvm.cttz.i32(i32 %72, i1 true), !dbg !262
  %74 = add i32 %73, 1, !dbg !262
  %75 = icmp eq i32 %72, 0, !dbg !262
  %76 = select i1 %75, i32 0, i32 %74, !dbg !262
  %77 = load i64, ptr %2, align 8, !dbg !263
  %78 = call i64 @llvm.cttz.i64(i64 %77, i1 true), !dbg !264
  %79 = add i64 %78, 1, !dbg !264
  %80 = icmp eq i64 %77, 0, !dbg !264
  %81 = select i1 %80, i64 0, i64 %79, !dbg !264
  %82 = trunc i64 %81 to i32, !dbg !264
  %83 = call i32 (ptr, ...) @printf(ptr noundef @.str.6, i32 noundef 0, i32 noundef 1, i32 noundef 2, i32 noundef 1, i32 noundef 11, i32 noundef 2, i32 noundef %76, i32 noundef %82), !dbg !265
  ret i32 0, !dbg !266
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctlz.i32(i32, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.ctpop.i32(i32) #3

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.cttz.i32(i32, i1 immarg) #2

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctlz.i64(i64, i1 immarg) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #3

; Function Attrs: nounwind willreturn memory(none)
declare i32 @ffs(i32 noundef) #4

; Function Attrs: nounwind willreturn memory(none)
declare i32 @ffsl(i64 noundef) #4

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind willreturn memory(none) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind willreturn memory(none) }

!llvm.dbg.cu = !{!8}
!llvm.module.flags = !{!50, !51, !52, !53, !54, !55}
!llvm.ident = !{!56}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "table", scope: !2, file: !3, line: 19, type: !30, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "nlz10b", scope: !3, file: !3, line: 17, type: !4, scopeLine: 17, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !8, retainedNodes: !45)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-11-Popcount-ffs-fls.c", directory: ".", checksumkind: CSK_MD5, checksum: "2638d496c09f83809f89ccd4f31b2288")
!4 = !DISubroutineType(types: !5)
!5 = !{!6, !7}
!6 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!7 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!8 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !9, splitDebugInlining: false, nameTableKind: None)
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
!45 = !{!0}
!46 = !DIGlobalVariableExpression(var: !47, expr: !DIExpression())
!47 = distinct !DIGlobalVariable(name: "table", scope: !48, file: !3, line: 57, type: !30, isLocal: true, isDefinition: true)
!48 = distinct !DISubprogram(name: "ntz8", scope: !3, file: !3, line: 55, type: !4, scopeLine: 55, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !8, retainedNodes: !49)
!49 = !{!46}
!50 = !{i32 7, !"Dwarf Version", i32 5}
!51 = !{i32 2, !"Debug Info Version", i32 3}
!52 = !{i32 8, !"PIC Level", i32 2}
!53 = !{i32 7, !"PIE Level", i32 2}
!54 = !{i32 7, !"uwtable", i32 2}
!55 = !{i32 7, !"frame-pointer", i32 2}
!56 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!57 = !DILocalVariable(name: "x", arg: 1, scope: !2, file: !3, line: 17, type: !7)
!58 = !DILocation(line: 17, column: 21, scope: !2)
!59 = !DILocation(line: 25, column: 8, scope: !2)
!60 = !DILocation(line: 25, column: 13, scope: !2)
!61 = !DILocation(line: 25, column: 15, scope: !2)
!62 = !DILocation(line: 25, column: 10, scope: !2)
!63 = !DILocation(line: 25, column: 6, scope: !2)
!64 = !DILocation(line: 26, column: 8, scope: !2)
!65 = !DILocation(line: 26, column: 13, scope: !2)
!66 = !DILocation(line: 26, column: 15, scope: !2)
!67 = !DILocation(line: 26, column: 10, scope: !2)
!68 = !DILocation(line: 26, column: 6, scope: !2)
!69 = !DILocation(line: 27, column: 8, scope: !2)
!70 = !DILocation(line: 27, column: 13, scope: !2)
!71 = !DILocation(line: 27, column: 15, scope: !2)
!72 = !DILocation(line: 27, column: 10, scope: !2)
!73 = !DILocation(line: 27, column: 6, scope: !2)
!74 = !DILocation(line: 28, column: 8, scope: !2)
!75 = !DILocation(line: 28, column: 13, scope: !2)
!76 = !DILocation(line: 28, column: 15, scope: !2)
!77 = !DILocation(line: 28, column: 10, scope: !2)
!78 = !DILocation(line: 28, column: 6, scope: !2)
!79 = !DILocation(line: 29, column: 8, scope: !2)
!80 = !DILocation(line: 29, column: 14, scope: !2)
!81 = !DILocation(line: 29, column: 16, scope: !2)
!82 = !DILocation(line: 29, column: 12, scope: !2)
!83 = !DILocation(line: 29, column: 10, scope: !2)
!84 = !DILocation(line: 29, column: 6, scope: !2)
!85 = !DILocation(line: 30, column: 9, scope: !2)
!86 = !DILocation(line: 30, column: 11, scope: !2)
!87 = !DILocation(line: 30, column: 19, scope: !2)
!88 = !DILocation(line: 30, column: 17, scope: !2)
!89 = !DILocation(line: 30, column: 6, scope: !2)
!90 = !DILocation(line: 31, column: 9, scope: !2)
!91 = !DILocation(line: 31, column: 11, scope: !2)
!92 = !DILocation(line: 31, column: 20, scope: !2)
!93 = !DILocation(line: 31, column: 18, scope: !2)
!94 = !DILocation(line: 31, column: 6, scope: !2)
!95 = !DILocation(line: 32, column: 9, scope: !2)
!96 = !DILocation(line: 32, column: 11, scope: !2)
!97 = !DILocation(line: 32, column: 20, scope: !2)
!98 = !DILocation(line: 32, column: 18, scope: !2)
!99 = !DILocation(line: 32, column: 6, scope: !2)
!100 = !DILocation(line: 33, column: 17, scope: !2)
!101 = !DILocation(line: 33, column: 19, scope: !2)
!102 = !DILocation(line: 33, column: 11, scope: !2)
!103 = !DILocation(line: 33, column: 4, scope: !2)
!104 = distinct !DISubprogram(name: "nlzll", scope: !3, file: !3, line: 36, type: !105, scopeLine: 36, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !8, retainedNodes: !108)
!105 = !DISubroutineType(types: !106)
!106 = !{!6, !107}
!107 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!108 = !{}
!109 = !DILocalVariable(name: "x", arg: 1, scope: !104, file: !3, line: 36, type: !107)
!110 = !DILocation(line: 36, column: 30, scope: !104)
!111 = !DILocation(line: 37, column: 8, scope: !112)
!112 = distinct !DILexicalBlock(scope: !104, file: !3, line: 37, column: 7)
!113 = !DILocation(line: 37, column: 10, scope: !112)
!114 = !DILocation(line: 37, column: 17, scope: !112)
!115 = !DILocation(line: 38, column: 19, scope: !112)
!116 = !DILocation(line: 38, column: 12, scope: !112)
!117 = !DILocation(line: 38, column: 21, scope: !112)
!118 = !DILocation(line: 38, column: 5, scope: !112)
!119 = !DILocation(line: 39, column: 17, scope: !104)
!120 = !DILocation(line: 39, column: 18, scope: !104)
!121 = !DILocation(line: 39, column: 10, scope: !104)
!122 = !DILocation(line: 39, column: 3, scope: !104)
!123 = !DILocation(line: 40, column: 1, scope: !104)
!124 = distinct !DISubprogram(name: "pop", scope: !3, file: !3, line: 42, type: !4, scopeLine: 42, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !8, retainedNodes: !108)
!125 = !DILocalVariable(name: "x", arg: 1, scope: !124, file: !3, line: 42, type: !7)
!126 = !DILocation(line: 42, column: 18, scope: !124)
!127 = !DILocation(line: 43, column: 8, scope: !124)
!128 = !DILocation(line: 43, column: 14, scope: !124)
!129 = !DILocation(line: 43, column: 16, scope: !124)
!130 = !DILocation(line: 43, column: 22, scope: !124)
!131 = !DILocation(line: 43, column: 10, scope: !124)
!132 = !DILocation(line: 43, column: 6, scope: !124)
!133 = !DILocation(line: 44, column: 9, scope: !124)
!134 = !DILocation(line: 44, column: 11, scope: !124)
!135 = !DILocation(line: 44, column: 29, scope: !124)
!136 = !DILocation(line: 44, column: 31, scope: !124)
!137 = !DILocation(line: 44, column: 37, scope: !124)
!138 = !DILocation(line: 44, column: 25, scope: !124)
!139 = !DILocation(line: 44, column: 6, scope: !124)
!140 = !DILocation(line: 45, column: 9, scope: !124)
!141 = !DILocation(line: 45, column: 14, scope: !124)
!142 = !DILocation(line: 45, column: 16, scope: !124)
!143 = !DILocation(line: 45, column: 11, scope: !124)
!144 = !DILocation(line: 45, column: 23, scope: !124)
!145 = !DILocation(line: 45, column: 6, scope: !124)
!146 = !DILocation(line: 46, column: 8, scope: !124)
!147 = !DILocation(line: 46, column: 13, scope: !124)
!148 = !DILocation(line: 46, column: 15, scope: !124)
!149 = !DILocation(line: 46, column: 10, scope: !124)
!150 = !DILocation(line: 46, column: 6, scope: !124)
!151 = !DILocation(line: 47, column: 8, scope: !124)
!152 = !DILocation(line: 47, column: 13, scope: !124)
!153 = !DILocation(line: 47, column: 15, scope: !124)
!154 = !DILocation(line: 47, column: 10, scope: !124)
!155 = !DILocation(line: 47, column: 6, scope: !124)
!156 = !DILocation(line: 48, column: 11, scope: !124)
!157 = !DILocation(line: 48, column: 13, scope: !124)
!158 = !DILocation(line: 48, column: 4, scope: !124)
!159 = distinct !DISubprogram(name: "popll", scope: !3, file: !3, line: 51, type: !105, scopeLine: 51, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !8, retainedNodes: !108)
!160 = !DILocalVariable(name: "x", arg: 1, scope: !159, file: !3, line: 51, type: !107)
!161 = !DILocation(line: 51, column: 30, scope: !159)
!162 = !DILocation(line: 52, column: 14, scope: !159)
!163 = !DILocation(line: 52, column: 10, scope: !159)
!164 = !DILocation(line: 52, column: 23, scope: !159)
!165 = !DILocation(line: 52, column: 25, scope: !159)
!166 = !DILocation(line: 52, column: 19, scope: !159)
!167 = !DILocation(line: 52, column: 17, scope: !159)
!168 = !DILocation(line: 52, column: 3, scope: !159)
!169 = !DILocalVariable(name: "x", arg: 1, scope: !48, file: !3, line: 55, type: !7)
!170 = !DILocation(line: 55, column: 19, scope: !48)
!171 = !DILocation(line: 63, column: 9, scope: !48)
!172 = !DILocation(line: 63, column: 14, scope: !48)
!173 = !DILocation(line: 63, column: 13, scope: !48)
!174 = !DILocation(line: 63, column: 11, scope: !48)
!175 = !DILocation(line: 63, column: 16, scope: !48)
!176 = !DILocation(line: 63, column: 6, scope: !48)
!177 = !DILocation(line: 64, column: 17, scope: !48)
!178 = !DILocation(line: 64, column: 19, scope: !48)
!179 = !DILocation(line: 64, column: 11, scope: !48)
!180 = !DILocation(line: 64, column: 4, scope: !48)
!181 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 88, type: !182, scopeLine: 88, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !8, retainedNodes: !108)
!182 = !DISubroutineType(types: !183)
!183 = !{!6}
!184 = !DILocalVariable(name: "l", scope: !181, file: !3, line: 89, type: !185)
!185 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!186 = !DILocation(line: 89, column: 13, scope: !181)
!187 = !DILocation(line: 95, column: 8, scope: !188)
!188 = distinct !DILexicalBlock(scope: !181, file: !3, line: 95, column: 3)
!189 = !DILocation(line: 95, column: 7, scope: !188)
!190 = !DILocation(line: 95, column: 13, scope: !191)
!191 = distinct !DILexicalBlock(scope: !188, file: !3, line: 95, column: 3)
!192 = !DILocation(line: 95, column: 14, scope: !191)
!193 = !DILocation(line: 95, column: 3, scope: !188)
!194 = !DILocation(line: 97, column: 2, scope: !195)
!195 = distinct !DILexicalBlock(scope: !191, file: !3, line: 95, column: 33)
!196 = !DILocation(line: 97, column: 19, scope: !195)
!197 = !DILocation(line: 97, column: 5, scope: !195)
!198 = !DILocation(line: 97, column: 42, scope: !195)
!199 = !DILocation(line: 97, column: 23, scope: !195)
!200 = !DILocation(line: 97, column: 60, scope: !195)
!201 = !DILocation(line: 97, column: 46, scope: !195)
!202 = !DILocation(line: 96, column: 5, scope: !195)
!203 = !DILocation(line: 99, column: 2, scope: !195)
!204 = !DILocation(line: 99, column: 12, scope: !195)
!205 = !DILocation(line: 99, column: 5, scope: !195)
!206 = !DILocation(line: 99, column: 20, scope: !195)
!207 = !DILocation(line: 99, column: 16, scope: !195)
!208 = !DILocation(line: 99, column: 29, scope: !195)
!209 = !DILocation(line: 99, column: 24, scope: !195)
!210 = !DILocation(line: 98, column: 5, scope: !195)
!211 = !DILocation(line: 100, column: 5, scope: !195)
!212 = !DILocation(line: 101, column: 6, scope: !195)
!213 = !DILocation(line: 102, column: 3, scope: !195)
!214 = !DILocation(line: 95, column: 27, scope: !191)
!215 = !DILocation(line: 95, column: 3, scope: !191)
!216 = distinct !{!216, !193, !217, !218}
!217 = !DILocation(line: 102, column: 3, scope: !188)
!218 = !{!"llvm.loop.mustprogress"}
!219 = !DILocation(line: 104, column: 8, scope: !220)
!220 = distinct !DILexicalBlock(scope: !181, file: !3, line: 104, column: 3)
!221 = !DILocation(line: 104, column: 7, scope: !220)
!222 = !DILocation(line: 104, column: 17, scope: !223)
!223 = distinct !DILexicalBlock(scope: !220, file: !3, line: 104, column: 3)
!224 = !DILocation(line: 104, column: 18, scope: !223)
!225 = !DILocation(line: 104, column: 3, scope: !220)
!226 = !DILocation(line: 106, column: 2, scope: !227)
!227 = distinct !DILexicalBlock(scope: !223, file: !3, line: 104, column: 45)
!228 = !DILocation(line: 106, column: 21, scope: !227)
!229 = !DILocation(line: 106, column: 5, scope: !227)
!230 = !DILocation(line: 106, column: 46, scope: !227)
!231 = !DILocation(line: 106, column: 25, scope: !227)
!232 = !DILocation(line: 106, column: 64, scope: !227)
!233 = !DILocation(line: 106, column: 50, scope: !227)
!234 = !DILocation(line: 105, column: 5, scope: !227)
!235 = !DILocation(line: 108, column: 2, scope: !227)
!236 = !DILocation(line: 108, column: 11, scope: !227)
!237 = !DILocation(line: 108, column: 5, scope: !227)
!238 = !DILocation(line: 108, column: 21, scope: !227)
!239 = !DILocation(line: 108, column: 15, scope: !227)
!240 = !DILocation(line: 108, column: 30, scope: !227)
!241 = !DILocation(line: 108, column: 25, scope: !227)
!242 = !DILocation(line: 107, column: 5, scope: !227)
!243 = !DILocation(line: 109, column: 5, scope: !227)
!244 = !DILocation(line: 110, column: 6, scope: !227)
!245 = !DILocation(line: 111, column: 3, scope: !227)
!246 = !DILocation(line: 104, column: 39, scope: !223)
!247 = !DILocation(line: 104, column: 3, scope: !223)
!248 = distinct !{!248, !225, !249, !218}
!249 = !DILocation(line: 111, column: 3, scope: !220)
!250 = !DILocation(line: 115, column: 7, scope: !181)
!251 = !DILocation(line: 115, column: 15, scope: !181)
!252 = !DILocation(line: 115, column: 23, scope: !181)
!253 = !DILocation(line: 115, column: 31, scope: !181)
!254 = !DILocation(line: 115, column: 39, scope: !181)
!255 = !DILocation(line: 115, column: 50, scope: !181)
!256 = !DILocation(line: 115, column: 65, scope: !181)
!257 = !DILocation(line: 115, column: 61, scope: !181)
!258 = !DILocation(line: 115, column: 74, scope: !181)
!259 = !DILocation(line: 115, column: 69, scope: !181)
!260 = !DILocation(line: 114, column: 3, scope: !181)
!261 = !DILocation(line: 118, column: 63, scope: !181)
!262 = !DILocation(line: 118, column: 49, scope: !181)
!263 = !DILocation(line: 118, column: 82, scope: !181)
!264 = !DILocation(line: 118, column: 67, scope: !181)
!265 = !DILocation(line: 116, column: 3, scope: !181)
!266 = !DILocation(line: 120, column: 3, scope: !181)
