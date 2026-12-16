; @source: tests/function/src/abi/fp_abi.c
; @opt: -O2
; @llc: -O2
; @driver: tests/function/src/abi/fp_abi.driver.c
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/fp_abi.c'
source_filename = "tests/function/src/abi/fp_abi.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.__va_list_tag = type { i32, i32, ptr, ptr }

; Function Attrs: nounwind uwtable
define dso_local double @many_doubles(double noundef %0, double noundef %1, double noundef %2, double noundef %3, double noundef %4, double noundef %5, double noundef %6, double noundef %7, double noundef %8, double noundef %9, float noundef %10, double noundef %11) #0 !dbg !16 {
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
  store double %0, ptr %13, align 8, !tbaa !32
    #dbg_declare(ptr %13, !20, !DIExpression(), !34)
  store double %1, ptr %14, align 8, !tbaa !32
    #dbg_declare(ptr %14, !21, !DIExpression(), !35)
  store double %2, ptr %15, align 8, !tbaa !32
    #dbg_declare(ptr %15, !22, !DIExpression(), !36)
  store double %3, ptr %16, align 8, !tbaa !32
    #dbg_declare(ptr %16, !23, !DIExpression(), !37)
  store double %4, ptr %17, align 8, !tbaa !32
    #dbg_declare(ptr %17, !24, !DIExpression(), !38)
  store double %5, ptr %18, align 8, !tbaa !32
    #dbg_declare(ptr %18, !25, !DIExpression(), !39)
  store double %6, ptr %19, align 8, !tbaa !32
    #dbg_declare(ptr %19, !26, !DIExpression(), !40)
  store double %7, ptr %20, align 8, !tbaa !32
    #dbg_declare(ptr %20, !27, !DIExpression(), !41)
  store double %8, ptr %21, align 8, !tbaa !32
    #dbg_declare(ptr %21, !28, !DIExpression(), !42)
  store double %9, ptr %22, align 8, !tbaa !32
    #dbg_declare(ptr %22, !29, !DIExpression(), !43)
  store float %10, ptr %23, align 4, !tbaa !44
    #dbg_declare(ptr %23, !30, !DIExpression(), !46)
  store double %11, ptr %24, align 8, !tbaa !32
    #dbg_declare(ptr %24, !31, !DIExpression(), !47)
  %25 = load double, ptr %13, align 8, !dbg !48, !tbaa !32
  %26 = load double, ptr %14, align 8, !dbg !49, !tbaa !32
  %27 = fsub double %25, %26, !dbg !50
  %28 = load double, ptr %15, align 8, !dbg !51, !tbaa !32
  %29 = call double @llvm.fmuladd.f64(double %28, double 2.000000e+00, double %27), !dbg !52
  %30 = load double, ptr %16, align 8, !dbg !53, !tbaa !32
  %31 = fsub double %29, %30, !dbg !54
  %32 = load double, ptr %17, align 8, !dbg !55, !tbaa !32
  %33 = call double @llvm.fmuladd.f64(double %32, double 3.000000e+00, double %31), !dbg !56
  %34 = load double, ptr %18, align 8, !dbg !57, !tbaa !32
  %35 = fsub double %33, %34, !dbg !58
  %36 = load double, ptr %19, align 8, !dbg !59, !tbaa !32
  %37 = call double @llvm.fmuladd.f64(double %36, double 4.000000e+00, double %35), !dbg !60
  %38 = load double, ptr %20, align 8, !dbg !61, !tbaa !32
  %39 = fsub double %37, %38, !dbg !62
  %40 = load double, ptr %21, align 8, !dbg !63, !tbaa !32
  %41 = call double @llvm.fmuladd.f64(double %40, double 5.000000e+00, double %39), !dbg !64
  %42 = load double, ptr %22, align 8, !dbg !65, !tbaa !32
  %43 = fsub double %41, %42, !dbg !66
  %44 = load float, ptr %23, align 4, !dbg !67, !tbaa !44
  %45 = fmul float %44, 6.000000e+00, !dbg !68
  %46 = fpext float %45 to double, !dbg !67
  %47 = fadd double %43, %46, !dbg !69
  %48 = load double, ptr %24, align 8, !dbg !70, !tbaa !32
  %49 = fsub double %47, %48, !dbg !71
  ret double %49, !dbg !72
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

; Function Attrs: nounwind uwtable
define dso_local x86_fp80 @ld_mix(i32 noundef %0, x86_fp80 noundef %1, double noundef %2, x86_fp80 noundef %3, float noundef %4, x86_fp80 noundef %5) #0 !dbg !73 {
  %7 = alloca i32, align 4
  %8 = alloca x86_fp80, align 16
  %9 = alloca double, align 8
  %10 = alloca x86_fp80, align 16
  %11 = alloca float, align 4
  %12 = alloca x86_fp80, align 16
  store i32 %0, ptr %7, align 4, !tbaa !85
    #dbg_declare(ptr %7, !79, !DIExpression(), !86)
  store x86_fp80 %1, ptr %8, align 16, !tbaa !87
    #dbg_declare(ptr %8, !80, !DIExpression(), !89)
  store double %2, ptr %9, align 8, !tbaa !32
    #dbg_declare(ptr %9, !81, !DIExpression(), !90)
  store x86_fp80 %3, ptr %10, align 16, !tbaa !87
    #dbg_declare(ptr %10, !82, !DIExpression(), !91)
  store float %4, ptr %11, align 4, !tbaa !44
    #dbg_declare(ptr %11, !83, !DIExpression(), !92)
  store x86_fp80 %5, ptr %12, align 16, !tbaa !87
    #dbg_declare(ptr %12, !84, !DIExpression(), !93)
  %13 = load i32, ptr %7, align 4, !dbg !94, !tbaa !85
  %14 = sitofp i32 %13 to x86_fp80, !dbg !94
  %15 = load x86_fp80, ptr %8, align 16, !dbg !95, !tbaa !87
  %16 = load double, ptr %9, align 8, !dbg !96, !tbaa !32
  %17 = fpext double %16 to x86_fp80, !dbg !96
  %18 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %14, x86_fp80 %15, x86_fp80 %17), !dbg !97
  %19 = load x86_fp80, ptr %10, align 16, !dbg !98, !tbaa !87
  %20 = load float, ptr %11, align 4, !dbg !99, !tbaa !44
  %21 = fpext float %20 to x86_fp80, !dbg !99
  %22 = fneg x86_fp80 %19, !dbg !100
  %23 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %22, x86_fp80 %21, x86_fp80 %18), !dbg !100
  %24 = load x86_fp80, ptr %12, align 16, !dbg !101, !tbaa !87
  %25 = fadd x86_fp80 %23, %24, !dbg !102
  ret x86_fp80 %25, !dbg !103
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #1

; Function Attrs: nounwind uwtable
define dso_local x86_fp80 @ld_ret(x86_fp80 noundef %0) #0 !dbg !104 {
  %2 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %2, align 16, !tbaa !87
    #dbg_declare(ptr %2, !108, !DIExpression(), !109)
  %3 = load x86_fp80, ptr %2, align 16, !dbg !110, !tbaa !87
  %4 = load x86_fp80, ptr %2, align 16, !dbg !111, !tbaa !87
  %5 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %3, x86_fp80 %4, x86_fp80 -1.000000e+00), !dbg !112
  ret x86_fp80 %5, !dbg !113
}

; Function Attrs: nounwind uwtable
define dso_local double @ld_to_d(x86_fp80 noundef %0) #0 !dbg !114 {
  %2 = alloca x86_fp80, align 16
  store x86_fp80 %0, ptr %2, align 16, !tbaa !87
    #dbg_declare(ptr %2, !118, !DIExpression(), !119)
  %3 = load x86_fp80, ptr %2, align 16, !dbg !120, !tbaa !87
  %4 = fptrunc x86_fp80 %3 to double, !dbg !121
  %5 = fdiv double %4, 3.000000e+00, !dbg !122
  ret double %5, !dbg !123
}

; Function Attrs: nounwind uwtable
define dso_local half @h_add(half noundef %0, half noundef %1) #0 !dbg !124 {
  %3 = alloca half, align 2
  %4 = alloca half, align 2
  store half %0, ptr %3, align 2, !tbaa !131
    #dbg_declare(ptr %3, !129, !DIExpression(), !133)
  store half %1, ptr %4, align 2, !tbaa !131
    #dbg_declare(ptr %4, !130, !DIExpression(), !134)
  %5 = load half, ptr %3, align 2, !dbg !135, !tbaa !131
  %6 = fpext half %5 to float, !dbg !136
  %7 = load half, ptr %4, align 2, !dbg !137, !tbaa !131
  %8 = fpext half %7 to float, !dbg !136
  %9 = fadd float %6, %8, !dbg !138
  %10 = fptrunc float %9 to half, !dbg !139
  ret half %10, !dbg !140
}

; Function Attrs: nounwind uwtable
define dso_local float @h_widen(half noundef %0, i32 noundef %1) #0 !dbg !141 {
  %3 = alloca half, align 2
  %4 = alloca i32, align 4
  store half %0, ptr %3, align 2, !tbaa !131
    #dbg_declare(ptr %3, !145, !DIExpression(), !147)
  store i32 %1, ptr %4, align 4, !tbaa !85
    #dbg_declare(ptr %4, !146, !DIExpression(), !148)
  %5 = load half, ptr %3, align 2, !dbg !149, !tbaa !131
  %6 = fpext half %5 to float, !dbg !150
  %7 = load i32, ptr %4, align 4, !dbg !151, !tbaa !85
  %8 = sitofp i32 %7 to float, !dbg !151
  %9 = fmul float %6, %8, !dbg !152
  ret float %9, !dbg !153
}

; Function Attrs: nounwind uwtable
define dso_local double @callback(ptr noundef %0, double noundef %1) #0 !dbg !154 {
  %3 = alloca ptr, align 8
  %4 = alloca double, align 8
  store ptr %0, ptr %3, align 8, !tbaa !163
    #dbg_declare(ptr %3, !161, !DIExpression(), !165)
  store double %1, ptr %4, align 8, !tbaa !32
    #dbg_declare(ptr %4, !162, !DIExpression(), !166)
  %5 = load ptr, ptr %3, align 8, !dbg !167, !tbaa !163
  %6 = load double, ptr %4, align 8, !dbg !168, !tbaa !32
  %7 = call double %5(double noundef %6, x86_fp80 noundef 5.000000e-01), !dbg !167
  %8 = load ptr, ptr %3, align 8, !dbg !169, !tbaa !163
  %9 = load double, ptr %4, align 8, !dbg !170, !tbaa !32
  %10 = fneg double %9, !dbg !171
  %11 = call double %8(double noundef %10, x86_fp80 noundef 2.000000e+00), !dbg !169
  %12 = fadd double %7, %11, !dbg !172
  ret double %12, !dbg !173
}

; Function Attrs: nounwind uwtable
define dso_local x86_fp80 @ld_varargs(i32 noundef %0, ...) #0 !dbg !174 {
  %2 = alloca i32, align 4
  %3 = alloca [1 x %struct.__va_list_tag], align 16
  %4 = alloca x86_fp80, align 16
  %5 = alloca i32, align 4
  store i32 %0, ptr %2, align 4, !tbaa !85
    #dbg_declare(ptr %2, !178, !DIExpression(), !197)
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !198
    #dbg_declare(ptr %3, !179, !DIExpression(), !199)
  %6 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !200
  call void @llvm.va_start.p0(ptr %6), !dbg !200
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !201
    #dbg_declare(ptr %4, !194, !DIExpression(), !202)
  store x86_fp80 0.000000e+00, ptr %4, align 16, !dbg !203, !tbaa !87
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !204
    #dbg_declare(ptr %5, !195, !DIExpression(), !205)
  store i32 0, ptr %5, align 4, !dbg !206, !tbaa !85
  br label %7, !dbg !204

7:                                                ; preds = %47, %1
  %8 = load i32, ptr %5, align 4, !dbg !207, !tbaa !85
  %9 = load i32, ptr %2, align 4, !dbg !209, !tbaa !85
  %10 = icmp slt i32 %8, %9, !dbg !210
  br i1 %10, label %12, label %11, !dbg !211

11:                                               ; preds = %7
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !212
  br label %50

12:                                               ; preds = %7
  %13 = load i32, ptr %5, align 4, !dbg !213, !tbaa !85
  %14 = srem i32 %13, 2, !dbg !216
  %15 = icmp ne i32 %14, 0, !dbg !217
  br i1 %15, label %16, label %26, !dbg !218

16:                                               ; preds = %12
  %17 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !219
  %18 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %17, i32 0, i32 2, !dbg !219
  %19 = load ptr, ptr %18, align 8, !dbg !219
  %20 = getelementptr inbounds i8, ptr %19, i32 15, !dbg !219
  %21 = call ptr @llvm.ptrmask.p0.i64(ptr %20, i64 -16), !dbg !219
  %22 = getelementptr i8, ptr %21, i32 16, !dbg !219
  store ptr %22, ptr %18, align 8, !dbg !219
  %23 = load x86_fp80, ptr %21, align 16, !dbg !219, !tbaa !87
  %24 = load x86_fp80, ptr %4, align 16, !dbg !220, !tbaa !87
  %25 = fadd x86_fp80 %24, %23, !dbg !221
  store x86_fp80 %25, ptr %4, align 16, !dbg !222, !tbaa !87
  br label %46, !dbg !223

26:                                               ; preds = %12
  %27 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !224
  %28 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %27, i32 0, i32 1, !dbg !224
  %29 = load i32, ptr %28, align 4, !dbg !224
  %30 = icmp ule i32 %29, 160, !dbg !224
  br i1 %30, label %31, label %36, !dbg !224

31:                                               ; preds = %26
  %32 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %27, i32 0, i32 3, !dbg !224
  %33 = load ptr, ptr %32, align 16, !dbg !224
  %34 = getelementptr i8, ptr %33, i32 %29, !dbg !224
  %35 = add i32 %29, 16, !dbg !224
  store i32 %35, ptr %28, align 4, !dbg !224
  br label %40, !dbg !224

36:                                               ; preds = %26
  %37 = getelementptr inbounds nuw %struct.__va_list_tag, ptr %27, i32 0, i32 2, !dbg !224
  %38 = load ptr, ptr %37, align 8, !dbg !224
  %39 = getelementptr i8, ptr %38, i32 8, !dbg !224
  store ptr %39, ptr %37, align 8, !dbg !224
  br label %40, !dbg !224

40:                                               ; preds = %36, %31
  %41 = phi ptr [ %34, %31 ], [ %38, %36 ], !dbg !224
  %42 = load double, ptr %41, align 8, !dbg !224, !tbaa !32
  %43 = fpext double %42 to x86_fp80, !dbg !224
  %44 = load x86_fp80, ptr %4, align 16, !dbg !225, !tbaa !87
  %45 = fsub x86_fp80 %44, %43, !dbg !226
  store x86_fp80 %45, ptr %4, align 16, !dbg !227, !tbaa !87
  br label %46

46:                                               ; preds = %40, %16
  br label %47, !dbg !228

47:                                               ; preds = %46
  %48 = load i32, ptr %5, align 4, !dbg !229, !tbaa !85
  %49 = add nsw i32 %48, 1, !dbg !230
  store i32 %49, ptr %5, align 4, !dbg !231, !tbaa !85
  br label %7, !dbg !212, !llvm.loop !232

50:                                               ; preds = %11
  %51 = getelementptr inbounds [1 x %struct.__va_list_tag], ptr %3, i64 0, i64 0, !dbg !236
  call void @llvm.va_end.p0(ptr %51), !dbg !236
  %52 = load x86_fp80, ptr %4, align 16, !dbg !237, !tbaa !87
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !238
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !238
  ret x86_fp80 %52, !dbg !239
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_start.p0(ptr) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare ptr @llvm.ptrmask.p0.i64(ptr, i64) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn
declare void @llvm.va_end.p0(ptr) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nocallback nofree nosync nounwind willreturn }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!5, !6, !7, !8, !9}
!llvm.ident = !{!10}
!llvm.errno.tbaa = !{!11}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/fp_abi.c", directory: ".", checksumkind: CSK_MD5, checksum: "7c7b8f0a2fdd18f191f079627b8fb8f1")
!2 = !{!3, !4}
!3 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!4 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!5 = !{i32 7, !"Dwarf Version", i32 5}
!6 = !{i32 2, !"Debug Info Version", i32 3}
!7 = !{i32 8, !"PIC Level", i32 2}
!8 = !{i32 7, !"PIE Level", i32 2}
!9 = !{i32 7, !"uwtable", i32 2}
!10 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!11 = !{!12, !13, i64 0}
!12 = !{!"__libc_errno", !13, i64 0}
!13 = !{!"int", !14, i64 0}
!14 = !{!"omnipotent char", !15, i64 0}
!15 = !{!"Simple C/C++ TBAA"}
!16 = distinct !DISubprogram(name: "many_doubles", scope: !1, file: !1, line: 5, type: !17, scopeLine: 6, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !19, keyInstructions: true)
!17 = !DISubroutineType(types: !18)
!18 = !{!3, !3, !3, !3, !3, !3, !3, !3, !3, !3, !3, !4, !3}
!19 = !{!20, !21, !22, !23, !24, !25, !26, !27, !28, !29, !30, !31}
!20 = !DILocalVariable(name: "a", arg: 1, scope: !16, file: !1, line: 5, type: !3)
!21 = !DILocalVariable(name: "b", arg: 2, scope: !16, file: !1, line: 5, type: !3)
!22 = !DILocalVariable(name: "c", arg: 3, scope: !16, file: !1, line: 5, type: !3)
!23 = !DILocalVariable(name: "d", arg: 4, scope: !16, file: !1, line: 5, type: !3)
!24 = !DILocalVariable(name: "e", arg: 5, scope: !16, file: !1, line: 5, type: !3)
!25 = !DILocalVariable(name: "f", arg: 6, scope: !16, file: !1, line: 5, type: !3)
!26 = !DILocalVariable(name: "g", arg: 7, scope: !16, file: !1, line: 5, type: !3)
!27 = !DILocalVariable(name: "h", arg: 8, scope: !16, file: !1, line: 5, type: !3)
!28 = !DILocalVariable(name: "i", arg: 9, scope: !16, file: !1, line: 5, type: !3)
!29 = !DILocalVariable(name: "j", arg: 10, scope: !16, file: !1, line: 6, type: !3)
!30 = !DILocalVariable(name: "k", arg: 11, scope: !16, file: !1, line: 6, type: !4)
!31 = !DILocalVariable(name: "l", arg: 12, scope: !16, file: !1, line: 6, type: !3)
!32 = !{!33, !33, i64 0}
!33 = !{!"double", !14, i64 0}
!34 = !DILocation(line: 5, column: 28, scope: !16)
!35 = !DILocation(line: 5, column: 38, scope: !16)
!36 = !DILocation(line: 5, column: 48, scope: !16)
!37 = !DILocation(line: 5, column: 58, scope: !16)
!38 = !DILocation(line: 5, column: 68, scope: !16)
!39 = !DILocation(line: 5, column: 78, scope: !16)
!40 = !DILocation(line: 5, column: 88, scope: !16)
!41 = !DILocation(line: 5, column: 98, scope: !16)
!42 = !DILocation(line: 5, column: 108, scope: !16)
!43 = !DILocation(line: 6, column: 28, scope: !16)
!44 = !{!45, !45, i64 0}
!45 = !{!"float", !14, i64 0}
!46 = !DILocation(line: 6, column: 37, scope: !16)
!47 = !DILocation(line: 6, column: 47, scope: !16)
!48 = !DILocation(line: 7, column: 12, scope: !16)
!49 = !DILocation(line: 7, column: 16, scope: !16)
!50 = !DILocation(line: 7, column: 14, scope: !16)
!51 = !DILocation(line: 7, column: 20, scope: !16)
!52 = !DILocation(line: 7, column: 18, scope: !16)
!53 = !DILocation(line: 7, column: 28, scope: !16)
!54 = !DILocation(line: 7, column: 26, scope: !16)
!55 = !DILocation(line: 7, column: 32, scope: !16)
!56 = !DILocation(line: 7, column: 30, scope: !16)
!57 = !DILocation(line: 7, column: 40, scope: !16)
!58 = !DILocation(line: 7, column: 38, scope: !16)
!59 = !DILocation(line: 7, column: 44, scope: !16)
!60 = !DILocation(line: 7, column: 42, scope: !16)
!61 = !DILocation(line: 7, column: 52, scope: !16)
!62 = !DILocation(line: 7, column: 50, scope: !16)
!63 = !DILocation(line: 7, column: 56, scope: !16)
!64 = !DILocation(line: 7, column: 54, scope: !16)
!65 = !DILocation(line: 7, column: 64, scope: !16)
!66 = !DILocation(line: 7, column: 62, scope: !16)
!67 = !DILocation(line: 7, column: 68, scope: !16)
!68 = !DILocation(line: 7, column: 70, scope: !16)
!69 = !DILocation(line: 7, column: 66, scope: !16)
!70 = !DILocation(line: 7, column: 76, scope: !16)
!71 = !DILocation(line: 7, column: 74, scope: !16, atomGroup: 1, atomRank: 2)
!72 = !DILocation(line: 7, column: 5, scope: !16, atomGroup: 1, atomRank: 1)
!73 = distinct !DISubprogram(name: "ld_mix", scope: !1, file: !1, line: 9, type: !74, scopeLine: 9, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !78, keyInstructions: true)
!74 = !DISubroutineType(types: !75)
!75 = !{!76, !77, !76, !3, !76, !4, !76}
!76 = !DIBasicType(name: "long double", size: 128, encoding: DW_ATE_float)
!77 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!78 = !{!79, !80, !81, !82, !83, !84}
!79 = !DILocalVariable(name: "n", arg: 1, scope: !73, file: !1, line: 9, type: !77)
!80 = !DILocalVariable(name: "a", arg: 2, scope: !73, file: !1, line: 9, type: !76)
!81 = !DILocalVariable(name: "b", arg: 3, scope: !73, file: !1, line: 9, type: !3)
!82 = !DILocalVariable(name: "c", arg: 4, scope: !73, file: !1, line: 9, type: !76)
!83 = !DILocalVariable(name: "d", arg: 5, scope: !73, file: !1, line: 9, type: !4)
!84 = !DILocalVariable(name: "e", arg: 6, scope: !73, file: !1, line: 9, type: !76)
!85 = !{!13, !13, i64 0}
!86 = !DILocation(line: 9, column: 24, scope: !73)
!87 = !{!88, !88, i64 0}
!88 = !{!"long double", !14, i64 0}
!89 = !DILocation(line: 9, column: 39, scope: !73)
!90 = !DILocation(line: 9, column: 49, scope: !73)
!91 = !DILocation(line: 9, column: 64, scope: !73)
!92 = !DILocation(line: 9, column: 73, scope: !73)
!93 = !DILocation(line: 9, column: 88, scope: !73)
!94 = !DILocation(line: 10, column: 12, scope: !73)
!95 = !DILocation(line: 10, column: 16, scope: !73)
!96 = !DILocation(line: 10, column: 20, scope: !73)
!97 = !DILocation(line: 10, column: 18, scope: !73)
!98 = !DILocation(line: 10, column: 24, scope: !73)
!99 = !DILocation(line: 10, column: 28, scope: !73)
!100 = !DILocation(line: 10, column: 22, scope: !73)
!101 = !DILocation(line: 10, column: 32, scope: !73)
!102 = !DILocation(line: 10, column: 30, scope: !73, atomGroup: 1, atomRank: 2)
!103 = !DILocation(line: 10, column: 5, scope: !73, atomGroup: 1, atomRank: 1)
!104 = distinct !DISubprogram(name: "ld_ret", scope: !1, file: !1, line: 12, type: !105, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !107, keyInstructions: true)
!105 = !DISubroutineType(types: !106)
!106 = !{!76, !76}
!107 = !{!108}
!108 = !DILocalVariable(name: "a", arg: 1, scope: !104, file: !1, line: 12, type: !76)
!109 = !DILocation(line: 12, column: 32, scope: !104)
!110 = !DILocation(line: 12, column: 44, scope: !104)
!111 = !DILocation(line: 12, column: 48, scope: !104)
!112 = !DILocation(line: 12, column: 50, scope: !104, atomGroup: 1, atomRank: 2)
!113 = !DILocation(line: 12, column: 37, scope: !104, atomGroup: 1, atomRank: 1)
!114 = distinct !DISubprogram(name: "ld_to_d", scope: !1, file: !1, line: 13, type: !115, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !117, keyInstructions: true)
!115 = !DISubroutineType(types: !116)
!116 = !{!3, !76}
!117 = !{!118}
!118 = !DILocalVariable(name: "a", arg: 1, scope: !114, file: !1, line: 13, type: !76)
!119 = !DILocation(line: 13, column: 28, scope: !114)
!120 = !DILocation(line: 13, column: 48, scope: !114)
!121 = !DILocation(line: 13, column: 40, scope: !114)
!122 = !DILocation(line: 13, column: 50, scope: !114, atomGroup: 1, atomRank: 2)
!123 = !DILocation(line: 13, column: 33, scope: !114, atomGroup: 1, atomRank: 1)
!124 = distinct !DISubprogram(name: "h_add", scope: !1, file: !1, line: 14, type: !125, scopeLine: 14, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !128, keyInstructions: true)
!125 = !DISubroutineType(types: !126)
!126 = !{!127, !127, !127}
!127 = !DIBasicType(name: "_Float16", size: 16, encoding: DW_ATE_float)
!128 = !{!129, !130}
!129 = !DILocalVariable(name: "a", arg: 1, scope: !124, file: !1, line: 14, type: !127)
!130 = !DILocalVariable(name: "b", arg: 2, scope: !124, file: !1, line: 14, type: !127)
!131 = !{!132, !132, i64 0}
!132 = !{!"_Float16", !14, i64 0}
!133 = !DILocation(line: 14, column: 25, scope: !124)
!134 = !DILocation(line: 14, column: 37, scope: !124)
!135 = !DILocation(line: 14, column: 49, scope: !124)
!136 = !DILocation(line: 14, column: 51, scope: !124)
!137 = !DILocation(line: 14, column: 53, scope: !124)
!138 = !DILocation(line: 14, column: 51, scope: !124, atomGroup: 1, atomRank: 3)
!139 = !DILocation(line: 14, column: 51, scope: !124, atomGroup: 1, atomRank: 2)
!140 = !DILocation(line: 14, column: 42, scope: !124, atomGroup: 1, atomRank: 1)
!141 = distinct !DISubprogram(name: "h_widen", scope: !1, file: !1, line: 15, type: !142, scopeLine: 15, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !144, keyInstructions: true)
!142 = !DISubroutineType(types: !143)
!143 = !{!4, !127, !77}
!144 = !{!145, !146}
!145 = !DILocalVariable(name: "a", arg: 1, scope: !141, file: !1, line: 15, type: !127)
!146 = !DILocalVariable(name: "k", arg: 2, scope: !141, file: !1, line: 15, type: !77)
!147 = !DILocation(line: 15, column: 24, scope: !141)
!148 = !DILocation(line: 15, column: 31, scope: !141)
!149 = !DILocation(line: 15, column: 50, scope: !141)
!150 = !DILocation(line: 15, column: 43, scope: !141)
!151 = !DILocation(line: 15, column: 54, scope: !141)
!152 = !DILocation(line: 15, column: 52, scope: !141, atomGroup: 1, atomRank: 2)
!153 = !DILocation(line: 15, column: 36, scope: !141, atomGroup: 1, atomRank: 1)
!154 = distinct !DISubprogram(name: "callback", scope: !1, file: !1, line: 16, type: !155, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !160, keyInstructions: true)
!155 = !DISubroutineType(types: !156)
!156 = !{!3, !157, !3}
!157 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !158, size: 64)
!158 = !DISubroutineType(types: !159)
!159 = !{!3, !3, !76}
!160 = !{!161, !162}
!161 = !DILocalVariable(name: "f", arg: 1, scope: !154, file: !1, line: 16, type: !157)
!162 = !DILocalVariable(name: "x", arg: 2, scope: !154, file: !1, line: 16, type: !3)
!163 = !{!164, !164, i64 0}
!164 = !{!"any pointer", !14, i64 0}
!165 = !DILocation(line: 16, column: 26, scope: !154)
!166 = !DILocation(line: 16, column: 58, scope: !154)
!167 = !DILocation(line: 16, column: 70, scope: !154)
!168 = !DILocation(line: 16, column: 72, scope: !154)
!169 = !DILocation(line: 16, column: 83, scope: !154)
!170 = !DILocation(line: 16, column: 86, scope: !154)
!171 = !DILocation(line: 16, column: 85, scope: !154)
!172 = !DILocation(line: 16, column: 81, scope: !154, atomGroup: 1, atomRank: 2)
!173 = !DILocation(line: 16, column: 63, scope: !154, atomGroup: 1, atomRank: 1)
!174 = distinct !DISubprogram(name: "ld_varargs", scope: !1, file: !1, line: 17, type: !175, scopeLine: 17, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !177, keyInstructions: true)
!175 = !DISubroutineType(types: !176)
!176 = !{!76, !77, null}
!177 = !{!178, !179, !194, !195}
!178 = !DILocalVariable(name: "n", arg: 1, scope: !174, file: !1, line: 17, type: !77)
!179 = !DILocalVariable(name: "ap", scope: !174, file: !1, line: 18, type: !180)
!180 = !DIDerivedType(tag: DW_TAG_typedef, name: "va_list", file: !181, line: 12, baseType: !182)
!181 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stdarg_va_list.h", directory: "", checksumkind: CSK_MD5, checksum: "7bd78a282b99fcfe41a9e3c566d14f7d")
!182 = !DIDerivedType(tag: DW_TAG_typedef, name: "__builtin_va_list", file: !1, baseType: !183)
!183 = !DICompositeType(tag: DW_TAG_array_type, baseType: !184, size: 192, elements: !192)
!184 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "__va_list_tag", size: 192, elements: !185)
!185 = !{!186, !188, !189, !191}
!186 = !DIDerivedType(tag: DW_TAG_member, name: "gp_offset", scope: !184, file: !1, line: 18, baseType: !187, size: 32)
!187 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!188 = !DIDerivedType(tag: DW_TAG_member, name: "fp_offset", scope: !184, file: !1, line: 18, baseType: !187, size: 32, offset: 32)
!189 = !DIDerivedType(tag: DW_TAG_member, name: "overflow_arg_area", scope: !184, file: !1, line: 18, baseType: !190, size: 64, offset: 64)
!190 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!191 = !DIDerivedType(tag: DW_TAG_member, name: "reg_save_area", scope: !184, file: !1, line: 18, baseType: !190, size: 64, offset: 128)
!192 = !{!193}
!193 = !DISubrange(count: 1)
!194 = !DILocalVariable(name: "s", scope: !174, file: !1, line: 20, type: !76)
!195 = !DILocalVariable(name: "i", scope: !196, file: !1, line: 21, type: !77)
!196 = distinct !DILexicalBlock(scope: !174, file: !1, line: 21, column: 5)
!197 = !DILocation(line: 17, column: 28, scope: !174)
!198 = !DILocation(line: 18, column: 5, scope: !174)
!199 = !DILocation(line: 18, column: 13, scope: !174)
!200 = !DILocation(line: 19, column: 5, scope: !174)
!201 = !DILocation(line: 20, column: 5, scope: !174)
!202 = !DILocation(line: 20, column: 17, scope: !174)
!203 = !DILocation(line: 20, column: 17, scope: !174, atomGroup: 1, atomRank: 1)
!204 = !DILocation(line: 21, column: 10, scope: !196)
!205 = !DILocation(line: 21, column: 14, scope: !196)
!206 = !DILocation(line: 21, column: 14, scope: !196, atomGroup: 2, atomRank: 1)
!207 = !DILocation(line: 21, column: 21, scope: !208)
!208 = distinct !DILexicalBlock(scope: !196, file: !1, line: 21, column: 5)
!209 = !DILocation(line: 21, column: 25, scope: !208)
!210 = !DILocation(line: 21, column: 23, scope: !208, atomGroup: 3, atomRank: 1)
!211 = !DILocation(line: 21, column: 5, scope: !196, atomGroup: 4, atomRank: 1)
!212 = !DILocation(line: 21, column: 5, scope: !208)
!213 = !DILocation(line: 22, column: 13, scope: !214)
!214 = distinct !DILexicalBlock(scope: !215, file: !1, line: 22, column: 13)
!215 = distinct !DILexicalBlock(scope: !208, file: !1, line: 21, column: 33)
!216 = !DILocation(line: 22, column: 15, scope: !214)
!217 = !DILocation(line: 22, column: 15, scope: !214, atomGroup: 5, atomRank: 2)
!218 = !DILocation(line: 22, column: 15, scope: !214, atomGroup: 5, atomRank: 1)
!219 = !DILocation(line: 22, column: 25, scope: !214)
!220 = !DILocation(line: 22, column: 22, scope: !214)
!221 = !DILocation(line: 22, column: 22, scope: !214, atomGroup: 6, atomRank: 2)
!222 = !DILocation(line: 22, column: 22, scope: !214, atomGroup: 6, atomRank: 1)
!223 = !DILocation(line: 22, column: 20, scope: !214)
!224 = !DILocation(line: 23, column: 19, scope: !214)
!225 = !DILocation(line: 23, column: 16, scope: !214)
!226 = !DILocation(line: 23, column: 16, scope: !214, atomGroup: 7, atomRank: 2)
!227 = !DILocation(line: 23, column: 16, scope: !214, atomGroup: 7, atomRank: 1)
!228 = !DILocation(line: 24, column: 5, scope: !215, atomGroup: 9, atomRank: 1)
!229 = !DILocation(line: 21, column: 29, scope: !208)
!230 = !DILocation(line: 21, column: 29, scope: !208, atomGroup: 8, atomRank: 2)
!231 = !DILocation(line: 21, column: 29, scope: !208, atomGroup: 8, atomRank: 1)
!232 = distinct !{!232, !233, !234, !235}
!233 = !DILocation(line: 21, column: 5, scope: !196)
!234 = !DILocation(line: 24, column: 5, scope: !196)
!235 = !{!"llvm.loop.mustprogress"}
!236 = !DILocation(line: 25, column: 5, scope: !174)
!237 = !DILocation(line: 26, column: 12, scope: !174, atomGroup: 11, atomRank: 2)
!238 = !DILocation(line: 27, column: 1, scope: !174)
!239 = !DILocation(line: 26, column: 5, scope: !174, atomGroup: 11, atomRank: 1)
