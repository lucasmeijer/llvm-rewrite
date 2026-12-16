; @source: tests/function/src/abi/fp_abi.c
; @llc: -O0
; @driver: tests/function/src/abi/fp_abi.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/fp_abi.c'
source_filename = "tests/function/src/abi/fp_abi.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

; Function Attrs: noinline nounwind uwtable
define dso_local double @many_doubles(double noundef %0, double noundef %1, double noundef %2, double noundef %3, double noundef %4, double noundef %5, double noundef %6, double noundef %7, double noundef %8, double noundef %9, float noundef %10, double noundef %11) #0 !dbg !12 {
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
  %23 = alloca float, align 4
  %24 = alloca double, align 8
  store double %0, ptr %13, align 8
    #dbg_declare(ptr %13, !16, !DIExpression(), !17)
  store double %1, ptr %14, align 8
    #dbg_declare(ptr %14, !18, !DIExpression(), !19)
  store double %2, ptr %15, align 8
    #dbg_declare(ptr %15, !20, !DIExpression(), !21)
  store double %3, ptr %16, align 8
    #dbg_declare(ptr %16, !22, !DIExpression(), !23)
  store double %4, ptr %17, align 8
    #dbg_declare(ptr %17, !24, !DIExpression(), !25)
  store double %5, ptr %18, align 8
    #dbg_declare(ptr %18, !26, !DIExpression(), !27)
  store double %6, ptr %19, align 8
    #dbg_declare(ptr %19, !28, !DIExpression(), !29)
  store double %7, ptr %20, align 8
    #dbg_declare(ptr %20, !30, !DIExpression(), !31)
  store double %8, ptr %21, align 8
    #dbg_declare(ptr %21, !32, !DIExpression(), !33)
  store double %9, ptr %22, align 8
    #dbg_declare(ptr %22, !34, !DIExpression(), !35)
  store float %10, ptr %23, align 4
    #dbg_declare(ptr %23, !36, !DIExpression(), !37)
  store double %11, ptr %24, align 8
    #dbg_declare(ptr %24, !38, !DIExpression(), !39)
  %25 = load double, ptr %13, align 8, !dbg !40
  %26 = load double, ptr %14, align 8, !dbg !41
  %27 = fsub double %25, %26, !dbg !42
  %28 = load double, ptr %15, align 8, !dbg !43
  %29 = call double @llvm.fmuladd.f64(double %28, double 2.000000e+00, double %27), !dbg !44
  %30 = load double, ptr %16, align 8, !dbg !45
  %31 = fsub double %29, %30, !dbg !46
  %32 = load double, ptr %17, align 8, !dbg !47
  %33 = call double @llvm.fmuladd.f64(double %32, double 3.000000e+00, double %31), !dbg !48
  %34 = load double, ptr %18, align 8, !dbg !49
  %35 = fsub double %33, %34, !dbg !50
  %36 = load double, ptr %19, align 8, !dbg !51
  %37 = call double @llvm.fmuladd.f64(double %36, double 4.000000e+00, double %35), !dbg !52
  %38 = load double, ptr %20, align 8, !dbg !53
  %39 = fsub double %37, %38, !dbg !54
  %40 = load double, ptr %21, align 8, !dbg !55
  %41 = call double @llvm.fmuladd.f64(double %40, double 5.000000e+00, double %39), !dbg !56
  %42 = load double, ptr %22, align 8, !dbg !57
  %43 = fsub double %41, %42, !dbg !58
  %44 = load float, ptr %23, align 4, !dbg !59
  %45 = fmul float %44, 6.000000e+00, !dbg !60
  %46 = fpext float %45 to double, !dbg !59
  %47 = fadd double %43, %46, !dbg !61
  %48 = load double, ptr %24, align 8, !dbg !62
  %49 = fsub double %47, %48, !dbg !63
  ret double %49, !dbg !64
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

; Function Attrs: noinline nounwind uwtable
define dso_local x86_fp80 @ld_mix(i32 noundef %0, x86_fp80 noundef %1, double noundef %2, x86_fp80 noundef %3, float noundef %4, x86_fp80 noundef %5) #0 !dbg !65 {
  %7 = alloca i32, align 4
  %8 = alloca x86_fp80, align 16
  %9 = alloca double, align 8
  %10 = alloca x86_fp80, align 16
  %11 = alloca float, align 4
  %12 = alloca x86_fp80, align 16
  store i32 %0, ptr %7, align 4
    #dbg_declare(ptr %7, !70, !DIExpression(), !71)
  store x86_fp80 %1, ptr %8, align 16
    #dbg_declare(ptr %8, !72, !DIExpression(), !73)
  store double %2, ptr %9, align 8
    #dbg_declare(ptr %9, !74, !DIExpression(), !75)
  store x86_fp80 %3, ptr %10, align 16
    #dbg_declare(ptr %10, !76, !DIExpression(), !77)
  store float %4, ptr %11, align 4
    #dbg_declare(ptr %11, !78, !DIExpression(), !79)
  store x86_fp80 %5, ptr %12, align 16
    #dbg_declare(ptr %12, !80, !DIExpression(), !81)
  %13 = load i32, ptr %7, align 4, !dbg !82
  %14 = sitofp i32 %13 to x86_fp80, !dbg !82
  %15 = load x86_fp80, ptr %8, align 16, !dbg !83
  %16 = load double, ptr %9, align 8, !dbg !84
  %17 = fpext double %16 to x86_fp80, !dbg !84
  %18 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %14, x86_fp80 %15, x86_fp80 %17), !dbg !85
  %19 = load x86_fp80, ptr %10, align 16, !dbg !86
  %20 = load float, ptr %11, align 4, !dbg !87
  %21 = fpext float %20 to x86_fp80, !dbg !87
  %22 = fneg x86_fp80 %19, !dbg !88
  %23 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %22, x86_fp80 %21, x86_fp80 %18), !dbg !88
  %24 = load x86_fp80, ptr %12, align 16, !dbg !89
  %25 = fadd x86_fp80 %23, %24, !dbg !90
  ret x86_fp80 %25, !dbg !91
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #1

; Function Attrs: noinline nounwind uwtable
define dso_local x86_fp80 @ld_ret(x86_fp80 noundef %0) #0 !dbg !92 {
  %2 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %2, align 16
    #dbg_declare(ptr %2, !95, !DIExpression(), !96)
  %3 = load x86_fp80, ptr %2, align 16, !dbg !97
  %4 = load x86_fp80, ptr %2, align 16, !dbg !98
  %5 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %3, x86_fp80 %4, x86_fp80 -1.000000e+00), !dbg !99
  ret x86_fp80 %5, !dbg !100
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @ld_to_d(x86_fp80 noundef %0) #0 !dbg !101 {
  %2 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %2, align 16
    #dbg_declare(ptr %2, !104, !DIExpression(), !105)
  %3 = load x86_fp80, ptr %2, align 16, !dbg !106
  %4 = fptrunc x86_fp80 %3 to double, !dbg !107
  %5 = fdiv double %4, 3.000000e+00, !dbg !108
  ret double %5, !dbg !109
}

; Function Attrs: noinline nounwind uwtable
define dso_local half @h_add(half noundef %0, half noundef %1) #0 !dbg !110 {
  %3 = alloca half, align 2
  %4 = alloca half, align 2
  store half %0, ptr %3, align 2
    #dbg_declare(ptr %3, !114, !DIExpression(), !115)
  store half %1, ptr %4, align 2
    #dbg_declare(ptr %4, !116, !DIExpression(), !117)
  %5 = load half, ptr %3, align 2, !dbg !118
  %6 = fpext half %5 to float, !dbg !119
  %7 = load half, ptr %4, align 2, !dbg !120
  %8 = fpext half %7 to float, !dbg !119
  %9 = fadd float %6, %8, !dbg !119
  %10 = fptrunc float %9 to half, !dbg !119
  ret half %10, !dbg !121
}

; Function Attrs: noinline nounwind uwtable
define dso_local float @h_widen(half noundef %0, i32 noundef %1) #0 !dbg !122 {
  %3 = alloca half, align 2
  %4 = alloca i32, align 4
  store half %0, ptr %3, align 2
    #dbg_declare(ptr %3, !125, !DIExpression(), !126)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !127, !DIExpression(), !128)
  %5 = load half, ptr %3, align 2, !dbg !129
  %6 = fpext half %5 to float, !dbg !130
  %7 = load i32, ptr %4, align 4, !dbg !131
  %8 = sitofp i32 %7 to float, !dbg !131
  %9 = fmul float %6, %8, !dbg !132
  ret float %9, !dbg !133
}

; Function Attrs: noinline nounwind uwtable
define dso_local double @callback(ptr noundef %0, double noundef %1) #0 !dbg !134 {
  %3 = alloca ptr, align 8
  %4 = alloca double, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !140, !DIExpression(), !141)
  store double %1, ptr %4, align 8
    #dbg_declare(ptr %4, !142, !DIExpression(), !143)
  %5 = load ptr, ptr %3, align 8, !dbg !144
  %6 = load double, ptr %4, align 8, !dbg !145
  %7 = call double %5(double noundef %6, x86_fp80 noundef 5.000000e-01), !dbg !144
  %8 = load ptr, ptr %3, align 8, !dbg !146
  %9 = load double, ptr %4, align 8, !dbg !147
  %10 = fneg double %9, !dbg !148
  %11 = call double %8(double noundef %10, x86_fp80 noundef 2.000000e+00), !dbg !146
  %12 = fadd double %7, %11, !dbg !149
  ret double %12, !dbg !150
}

; Function Attrs: noinline nounwind uwtable
define dso_local x86_fp80 @ld_varargs(i32 noundef %0, ...) #0 !dbg !151 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca x86_fp80, align 16
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !154, !DIExpression(), !155)
    #dbg_declare(ptr %3, !156, !DIExpression(), !171)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !172
  call void @llvm.va_start.p0(ptr %6), !dbg !172
    #dbg_declare(ptr %4, !173, !DIExpression(), !174)
  store x86_fp80 0.000000e+00, ptr %4, align 16, !dbg !174
    #dbg_declare(ptr %5, !175, !DIExpression(), !177)
  store i32 0, ptr %5, align 4, !dbg !177
  br label %7, !dbg !178

7:                                                ; preds = %46, %1
  %8 = load i32, ptr %5, align 4, !dbg !179
  %9 = load i32, ptr %2, align 4, !dbg !181
  %10 = icmp slt i32 %8, %9, !dbg !182
  br i1 %10, label %11, label %49, !dbg !183

11:                                               ; preds = %7
  %12 = load i32, ptr %5, align 4, !dbg !184
  %13 = srem i32 %12, 2, !dbg !187
  %14 = icmp ne i32 %13, 0, !dbg !187
  br i1 %14, label %15, label %25, !dbg !187

15:                                               ; preds = %11
  %16 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !188
  %17 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %16, i32 0, i32 2, !dbg !188
  %18 = load ptr, ptr %17, align 8, !dbg !188
  %19 = getelementptr inbounds i8, ptr %18, i32 15, !dbg !188
  %20 = call ptr @llvm.ptrmask.p0.i64(ptr %19, i64 -16), !dbg !188
  %21 = getelementptr i8, ptr %20, i32 16, !dbg !188
  store ptr %21, ptr %17, align 8, !dbg !188
  %22 = load x86_fp80, ptr %20, align 16, !dbg !188
  %23 = load x86_fp80, ptr %4, align 16, !dbg !189
  %24 = fadd x86_fp80 %23, %22, !dbg !189
  store x86_fp80 %24, ptr %4, align 16, !dbg !189
  br label %45, !dbg !190

25:                                               ; preds = %11
  %26 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !191
  %27 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %26, i32 0, i32 1, !dbg !191
  %28 = load i32, ptr %27, align 4, !dbg !191
  %29 = icmp ule i32 %28, 160, !dbg !191
  br i1 %29, label %30, label %35, !dbg !191

30:                                               ; preds = %25
  %31 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %26, i32 0, i32 3, !dbg !191
  %32 = load ptr, ptr %31, align 16, !dbg !191
  %33 = getelementptr i8, ptr %32, i32 %28, !dbg !191
  %34 = add i32 %28, 16, !dbg !191
  store i32 %34, ptr %27, align 4, !dbg !191
  br label %39, !dbg !191

35:                                               ; preds = %25
  %36 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %26, i32 0, i32 2, !dbg !191
  %37 = load ptr, ptr %36, align 8, !dbg !191
  %38 = getelementptr i8, ptr %37, i32 8, !dbg !191
  store ptr %38, ptr %36, align 8, !dbg !191
  br label %39, !dbg !191

39:                                               ; preds = %35, %30
  %40 = phi ptr [ %33, %30 ], [ %37, %35 ], !dbg !191
  %41 = load double, ptr %40, align 8, !dbg !191
  %42 = fpext double %41 to x86_fp80, !dbg !191
  %43 = load x86_fp80, ptr %4, align 16, !dbg !192
  %44 = fsub x86_fp80 %43, %42, !dbg !192
  store x86_fp80 %44, ptr %4, align 16, !dbg !192
  br label %45

45:                                               ; preds = %39, %15
  br label %46, !dbg !193

46:                                               ; preds = %45
  %47 = load i32, ptr %5, align 4, !dbg !194
  %48 = add nsw i32 %47, 1, !dbg !194
  store i32 %48, ptr %5, align 4, !dbg !194
  br label %7, !dbg !195, !llvm.loop !196

49:                                               ; preds = %7
  %50 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !199
  call void @llvm.va_end.p0(ptr %50), !dbg !199
  %51 = load x86_fp80, ptr %4, align 16, !dbg !200
  ret x86_fp80 %51, !dbg !201
}

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare ptr @llvm.ptrmask.p0.i64(ptr, i64) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nofree nosync nounwind willreturn }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!5, !6, !7, !8, !9, !10}
!llvm.ident = !{!11}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/fp_abi.c", directory: ".", checksumkind: CSK_MD5, checksum: "7c7b8f0a2fdd18f191f079627b8fb8f1")
!2 = !{!3, !4}
!3 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!4 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!5 = !{i32 7, !"Dwarf Version", i32 5}
!6 = !{i32 2, !"Debug Info Version", i32 3}
!7 = !{i32 8, !"PIC Level", i32 2}
!8 = !{i32 7, !"PIE Level", i32 2}
!9 = !{i32 7, !"uwtable", i32 2}
!10 = !{i32 7, !"frame-pointer", i32 2}
!11 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!12 = distinct !DISubprogram(name: "many_doubles", scope: !1, file: !1, line: 5, type: !13, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !15)
!13 = !DISubroutineType(types: !14)
!14 = !{!3, !3, !3, !3, !3, !3, !3, !3, !3, !3, !3, !4, !3}
!15 = !{}
!16 = !DILocalVariable(name: "a", arg: 1, scope: !12, file: !1, line: 5, type: !3)
!17 = !DILocation(line: 5, column: 28, scope: !12)
!18 = !DILocalVariable(name: "b", arg: 2, scope: !12, file: !1, line: 5, type: !3)
!19 = !DILocation(line: 5, column: 38, scope: !12)
!20 = !DILocalVariable(name: "c", arg: 3, scope: !12, file: !1, line: 5, type: !3)
!21 = !DILocation(line: 5, column: 48, scope: !12)
!22 = !DILocalVariable(name: "d", arg: 4, scope: !12, file: !1, line: 5, type: !3)
!23 = !DILocation(line: 5, column: 58, scope: !12)
!24 = !DILocalVariable(name: "e", arg: 5, scope: !12, file: !1, line: 5, type: !3)
!25 = !DILocation(line: 5, column: 68, scope: !12)
!26 = !DILocalVariable(name: "f", arg: 6, scope: !12, file: !1, line: 5, type: !3)
!27 = !DILocation(line: 5, column: 78, scope: !12)
!28 = !DILocalVariable(name: "g", arg: 7, scope: !12, file: !1, line: 5, type: !3)
!29 = !DILocation(line: 5, column: 88, scope: !12)
!30 = !DILocalVariable(name: "h", arg: 8, scope: !12, file: !1, line: 5, type: !3)
!31 = !DILocation(line: 5, column: 98, scope: !12)
!32 = !DILocalVariable(name: "i", arg: 9, scope: !12, file: !1, line: 5, type: !3)
!33 = !DILocation(line: 5, column: 108, scope: !12)
!34 = !DILocalVariable(name: "j", arg: 10, scope: !12, file: !1, line: 6, type: !3)
!35 = !DILocation(line: 6, column: 28, scope: !12)
!36 = !DILocalVariable(name: "k", arg: 11, scope: !12, file: !1, line: 6, type: !4)
!37 = !DILocation(line: 6, column: 37, scope: !12)
!38 = !DILocalVariable(name: "l", arg: 12, scope: !12, file: !1, line: 6, type: !3)
!39 = !DILocation(line: 6, column: 47, scope: !12)
!40 = !DILocation(line: 7, column: 12, scope: !12)
!41 = !DILocation(line: 7, column: 16, scope: !12)
!42 = !DILocation(line: 7, column: 14, scope: !12)
!43 = !DILocation(line: 7, column: 20, scope: !12)
!44 = !DILocation(line: 7, column: 18, scope: !12)
!45 = !DILocation(line: 7, column: 28, scope: !12)
!46 = !DILocation(line: 7, column: 26, scope: !12)
!47 = !DILocation(line: 7, column: 32, scope: !12)
!48 = !DILocation(line: 7, column: 30, scope: !12)
!49 = !DILocation(line: 7, column: 40, scope: !12)
!50 = !DILocation(line: 7, column: 38, scope: !12)
!51 = !DILocation(line: 7, column: 44, scope: !12)
!52 = !DILocation(line: 7, column: 42, scope: !12)
!53 = !DILocation(line: 7, column: 52, scope: !12)
!54 = !DILocation(line: 7, column: 50, scope: !12)
!55 = !DILocation(line: 7, column: 56, scope: !12)
!56 = !DILocation(line: 7, column: 54, scope: !12)
!57 = !DILocation(line: 7, column: 64, scope: !12)
!58 = !DILocation(line: 7, column: 62, scope: !12)
!59 = !DILocation(line: 7, column: 68, scope: !12)
!60 = !DILocation(line: 7, column: 70, scope: !12)
!61 = !DILocation(line: 7, column: 66, scope: !12)
!62 = !DILocation(line: 7, column: 76, scope: !12)
!63 = !DILocation(line: 7, column: 74, scope: !12)
!64 = !DILocation(line: 7, column: 5, scope: !12)
!65 = distinct !DISubprogram(name: "ld_mix", scope: !1, file: !1, line: 9, type: !66, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !15)
!66 = !DISubroutineType(types: !67)
!67 = !{!68, !69, !68, !3, !68, !4, !68}
!68 = !DIBasicType(name: "long double", size: 128, encoding: DW_ATE_float)
!69 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!70 = !DILocalVariable(name: "n", arg: 1, scope: !65, file: !1, line: 9, type: !69)
!71 = !DILocation(line: 9, column: 24, scope: !65)
!72 = !DILocalVariable(name: "a", arg: 2, scope: !65, file: !1, line: 9, type: !68)
!73 = !DILocation(line: 9, column: 39, scope: !65)
!74 = !DILocalVariable(name: "b", arg: 3, scope: !65, file: !1, line: 9, type: !3)
!75 = !DILocation(line: 9, column: 49, scope: !65)
!76 = !DILocalVariable(name: "c", arg: 4, scope: !65, file: !1, line: 9, type: !68)
!77 = !DILocation(line: 9, column: 64, scope: !65)
!78 = !DILocalVariable(name: "d", arg: 5, scope: !65, file: !1, line: 9, type: !4)
!79 = !DILocation(line: 9, column: 73, scope: !65)
!80 = !DILocalVariable(name: "e", arg: 6, scope: !65, file: !1, line: 9, type: !68)
!81 = !DILocation(line: 9, column: 88, scope: !65)
!82 = !DILocation(line: 10, column: 12, scope: !65)
!83 = !DILocation(line: 10, column: 16, scope: !65)
!84 = !DILocation(line: 10, column: 20, scope: !65)
!85 = !DILocation(line: 10, column: 18, scope: !65)
!86 = !DILocation(line: 10, column: 24, scope: !65)
!87 = !DILocation(line: 10, column: 28, scope: !65)
!88 = !DILocation(line: 10, column: 22, scope: !65)
!89 = !DILocation(line: 10, column: 32, scope: !65)
!90 = !DILocation(line: 10, column: 30, scope: !65)
!91 = !DILocation(line: 10, column: 5, scope: !65)
!92 = distinct !DISubprogram(name: "ld_ret", scope: !1, file: !1, line: 12, type: !93, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !15)
!93 = !DISubroutineType(types: !94)
!94 = !{!68, !68}
!95 = !DILocalVariable(name: "a", arg: 1, scope: !92, file: !1, line: 12, type: !68)
!96 = !DILocation(line: 12, column: 32, scope: !92)
!97 = !DILocation(line: 12, column: 44, scope: !92)
!98 = !DILocation(line: 12, column: 48, scope: !92)
!99 = !DILocation(line: 12, column: 50, scope: !92)
!100 = !DILocation(line: 12, column: 37, scope: !92)
!101 = distinct !DISubprogram(name: "ld_to_d", scope: !1, file: !1, line: 13, type: !102, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !15)
!102 = !DISubroutineType(types: !103)
!103 = !{!3, !68}
!104 = !DILocalVariable(name: "a", arg: 1, scope: !101, file: !1, line: 13, type: !68)
!105 = !DILocation(line: 13, column: 28, scope: !101)
!106 = !DILocation(line: 13, column: 48, scope: !101)
!107 = !DILocation(line: 13, column: 40, scope: !101)
!108 = !DILocation(line: 13, column: 50, scope: !101)
!109 = !DILocation(line: 13, column: 33, scope: !101)
!110 = distinct !DISubprogram(name: "h_add", scope: !1, file: !1, line: 14, type: !111, scopeLine: 14, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !15)
!111 = !DISubroutineType(types: !112)
!112 = !{!113, !113, !113}
!113 = !DIBasicType(name: "_Float16", size: 16, encoding: DW_ATE_float)
!114 = !DILocalVariable(name: "a", arg: 1, scope: !110, file: !1, line: 14, type: !113)
!115 = !DILocation(line: 14, column: 25, scope: !110)
!116 = !DILocalVariable(name: "b", arg: 2, scope: !110, file: !1, line: 14, type: !113)
!117 = !DILocation(line: 14, column: 37, scope: !110)
!118 = !DILocation(line: 14, column: 49, scope: !110)
!119 = !DILocation(line: 14, column: 51, scope: !110)
!120 = !DILocation(line: 14, column: 53, scope: !110)
!121 = !DILocation(line: 14, column: 42, scope: !110)
!122 = distinct !DISubprogram(name: "h_widen", scope: !1, file: !1, line: 15, type: !123, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !15)
!123 = !DISubroutineType(types: !124)
!124 = !{!4, !113, !69}
!125 = !DILocalVariable(name: "a", arg: 1, scope: !122, file: !1, line: 15, type: !113)
!126 = !DILocation(line: 15, column: 24, scope: !122)
!127 = !DILocalVariable(name: "k", arg: 2, scope: !122, file: !1, line: 15, type: !69)
!128 = !DILocation(line: 15, column: 31, scope: !122)
!129 = !DILocation(line: 15, column: 50, scope: !122)
!130 = !DILocation(line: 15, column: 43, scope: !122)
!131 = !DILocation(line: 15, column: 54, scope: !122)
!132 = !DILocation(line: 15, column: 52, scope: !122)
!133 = !DILocation(line: 15, column: 36, scope: !122)
!134 = distinct !DISubprogram(name: "callback", scope: !1, file: !1, line: 16, type: !135, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !15)
!135 = !DISubroutineType(types: !136)
!136 = !{!3, !137, !3}
!137 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !138, size: 64)
!138 = !DISubroutineType(types: !139)
!139 = !{!3, !3, !68}
!140 = !DILocalVariable(name: "f", arg: 1, scope: !134, file: !1, line: 16, type: !137)
!141 = !DILocation(line: 16, column: 26, scope: !134)
!142 = !DILocalVariable(name: "x", arg: 2, scope: !134, file: !1, line: 16, type: !3)
!143 = !DILocation(line: 16, column: 58, scope: !134)
!144 = !DILocation(line: 16, column: 70, scope: !134)
!145 = !DILocation(line: 16, column: 72, scope: !134)
!146 = !DILocation(line: 16, column: 83, scope: !134)
!147 = !DILocation(line: 16, column: 86, scope: !134)
!148 = !DILocation(line: 16, column: 85, scope: !134)
!149 = !DILocation(line: 16, column: 81, scope: !134)
!150 = !DILocation(line: 16, column: 63, scope: !134)
!151 = distinct !DISubprogram(name: "ld_varargs", scope: !1, file: !1, line: 17, type: !152, scopeLine: 17, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !15)
!152 = !DISubroutineType(types: !153)
!153 = !{!68, !69, null}
!154 = !DILocalVariable(name: "n", arg: 1, scope: !151, file: !1, line: 17, type: !69)
!155 = !DILocation(line: 17, column: 28, scope: !151)
!156 = !DILocalVariable(name: "ap", scope: !151, file: !1, line: 18, type: !157)
!157 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !158, line: 12, baseType: !159)
!158 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "7bd78a282b99fcfe41a9e3c566d14f7d")
!159 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !1, baseType: !160)
!160 = !DICompositeType(tag: DW_TAG_array_type, baseType: !161, size: 192, elements: !169)
!161 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !162)
!162 = !{!163, !165, !166, !168}
!163 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !161, file: !1, line: 18, baseType: !164, size: 32)
!164 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!165 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !161, file: !1, line: 18, baseType: !164, size: 32, offset: 32)
!166 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !161, file: !1, line: 18, baseType: !167, size: 64, offset: 64)
!167 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!168 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !161, file: !1, line: 18, baseType: !167, size: 64, offset: 128)
!169 = !{!170}
!170 = !DISubrange(count: 1)
!171 = !DILocation(line: 18, column: 13, scope: !151)
!172 = !DILocation(line: 19, column: 5, scope: !151)
!173 = !DILocalVariable(name: "s", scope: !151, file: !1, line: 20, type: !68)
!174 = !DILocation(line: 20, column: 17, scope: !151)
!175 = !DILocalVariable(name: "i", scope: !176, file: !1, line: 21, type: !69)
!176 = distinct !DILexicalBlock(scope: !151, file: !1, line: 21, column: 5)
!177 = !DILocation(line: 21, column: 14, scope: !176)
!178 = !DILocation(line: 21, column: 10, scope: !176)
!179 = !DILocation(line: 21, column: 21, scope: !180)
!180 = distinct !DILexicalBlock(scope: !176, file: !1, line: 21, column: 5)
!181 = !DILocation(line: 21, column: 25, scope: !180)
!182 = !DILocation(line: 21, column: 23, scope: !180)
!183 = !DILocation(line: 21, column: 5, scope: !176)
!184 = !DILocation(line: 22, column: 13, scope: !185)
!185 = distinct !DILexicalBlock(scope: !186, file: !1, line: 22, column: 13)
!186 = distinct !DILexicalBlock(scope: !180, file: !1, line: 21, column: 33)
!187 = !DILocation(line: 22, column: 15, scope: !185)
!188 = !DILocation(line: 22, column: 25, scope: !185)
!189 = !DILocation(line: 22, column: 22, scope: !185)
!190 = !DILocation(line: 22, column: 20, scope: !185)
!191 = !DILocation(line: 23, column: 19, scope: !185)
!192 = !DILocation(line: 23, column: 16, scope: !185)
!193 = !DILocation(line: 24, column: 5, scope: !186)
!194 = !DILocation(line: 21, column: 29, scope: !180)
!195 = !DILocation(line: 21, column: 5, scope: !180)
!196 = distinct !{!196, !183, !197, !198}
!197 = !DILocation(line: 24, column: 5, scope: !176)
!198 = !{!"llvm.loop.mustprogress"}
!199 = !DILocation(line: 25, column: 5, scope: !151)
!200 = !DILocation(line: 26, column: 12, scope: !151)
!201 = !DILocation(line: 26, column: 5, scope: !151)
