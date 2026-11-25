; @source: tests/e2e/src/float/libm.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/libm.c'
source_filename = "tests/e2e/src/float/libm.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [31 x i8] c"%.12f %.12f %.12f %.12f %.12f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [21 x i8] c"%.3f %.3f %.3f %.3f\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [11 x i8] c"%.6f %.6f\0A\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !26 {
  %1 = alloca i32, align 4
  %2 = alloca double, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !31, !DIExpression(), !34)
  store double 1.000000e-01, ptr %2, align 8, !dbg !34
  br label %3, !dbg !35

3:                                                ; preds = %18, %0
  %4 = load double, ptr %2, align 8, !dbg !36
  %5 = fcmp olt double %4, 3.000000e+00, !dbg !38
  br i1 %5, label %6, label %21, !dbg !39

6:                                                ; preds = %3
  %7 = load double, ptr %2, align 8, !dbg !40
  %8 = call double @sqrt(double noundef %7) #4, !dbg !41
  %9 = load double, ptr %2, align 8, !dbg !42
  %10 = call double @sin(double noundef %9) #4, !dbg !43
  %11 = load double, ptr %2, align 8, !dbg !44
  %12 = call double @exp(double noundef %11) #4, !dbg !45
  %13 = load double, ptr %2, align 8, !dbg !46
  %14 = call double @log(double noundef %13) #4, !dbg !47
  %15 = load double, ptr %2, align 8, !dbg !48
  %16 = call double @pow(double noundef %15, double noundef 1.500000e+00) #4, !dbg !49
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %8, double noundef %10, double noundef %12, double noundef %14, double noundef %16), !dbg !50
  br label %18, !dbg !50

18:                                               ; preds = %6
  %19 = load double, ptr %2, align 8, !dbg !51
  %20 = fadd double %19, f0x3FE6666666666666, !dbg !51
  store double %20, ptr %2, align 8, !dbg !51
  br label %3, !dbg !52, !llvm.loop !53

21:                                               ; preds = %3
  %22 = call double @llvm.floor.f64(double -2.500000e+00), !dbg !56
  %23 = call double @llvm.ceil.f64(double -2.500000e+00), !dbg !57
  %24 = call double @llvm.fabs.f64(double -3.250000e+00), !dbg !58
  %25 = call double @fmod(double noundef 1.050000e+01, double noundef 3.000000e+00) #4, !dbg !59
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %22, double noundef %23, double noundef %24, double noundef %25), !dbg !60
  %27 = call float @sqrtf(float noundef 2.000000e+00) #4, !dbg !61
  %28 = fpext float %27 to double, !dbg !61
  %29 = call nsz float @llvm.maxnum.f32(float 1.000000e+00, float -2.000000e+00), !dbg !62
  %30 = fpext float %29 to double, !dbg !62
  %31 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %28, double noundef %30), !dbg !63
  ret i32 0, !dbg !64
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind
declare double @sqrt(double noundef) #2

; Function Attrs: nounwind
declare double @sin(double noundef) #2

; Function Attrs: nounwind
declare double @exp(double noundef) #2

; Function Attrs: nounwind
declare double @log(double noundef) #2

; Function Attrs: nounwind
declare double @pow(double noundef, double noundef) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.floor.f64(double) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.ceil.f64(double) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #3

; Function Attrs: nounwind
declare double @fmod(double noundef, double noundef) #2

; Function Attrs: nounwind
declare float @sqrtf(float noundef) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.maxnum.f32(float, float) #3

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!19, !20, !21, !22, !23, !24}
!llvm.ident = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/float/libm.c", directory: ".", checksumkind: CSK_MD5, checksum: "805cd4f5e46598c1694d2eae720137fc")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 248, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 31)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 21)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 11)
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !18, splitDebugInlining: false, nameTableKind: None)
!18 = !{!0, !7, !12}
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{i32 7, !"frame-pointer", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !27, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !17, retainedNodes: !30)
!27 = !DISubroutineType(types: !28)
!28 = !{!29}
!29 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!30 = !{}
!31 = !DILocalVariable(name: "x", scope: !32, file: !2, line: 4, type: !33)
!32 = distinct !DILexicalBlock(scope: !26, file: !2, line: 4, column: 3)
!33 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!34 = !DILocation(line: 4, column: 15, scope: !32)
!35 = !DILocation(line: 4, column: 8, scope: !32)
!36 = !DILocation(line: 4, column: 24, scope: !37)
!37 = distinct !DILexicalBlock(scope: !32, file: !2, line: 4, column: 3)
!38 = !DILocation(line: 4, column: 26, scope: !37)
!39 = !DILocation(line: 4, column: 3, scope: !32)
!40 = !DILocation(line: 5, column: 52, scope: !37)
!41 = !DILocation(line: 5, column: 47, scope: !37)
!42 = !DILocation(line: 5, column: 60, scope: !37)
!43 = !DILocation(line: 5, column: 56, scope: !37)
!44 = !DILocation(line: 5, column: 68, scope: !37)
!45 = !DILocation(line: 5, column: 64, scope: !37)
!46 = !DILocation(line: 5, column: 76, scope: !37)
!47 = !DILocation(line: 5, column: 72, scope: !37)
!48 = !DILocation(line: 5, column: 84, scope: !37)
!49 = !DILocation(line: 5, column: 80, scope: !37)
!50 = !DILocation(line: 5, column: 5, scope: !37)
!51 = !DILocation(line: 4, column: 35, scope: !37)
!52 = !DILocation(line: 4, column: 3, scope: !37)
!53 = distinct !{!53, !39, !54, !55}
!54 = !DILocation(line: 5, column: 91, scope: !32)
!55 = !{!"llvm.loop.mustprogress"}
!56 = !DILocation(line: 6, column: 35, scope: !26)
!57 = !DILocation(line: 6, column: 48, scope: !26)
!58 = !DILocation(line: 6, column: 60, scope: !26)
!59 = !DILocation(line: 6, column: 73, scope: !26)
!60 = !DILocation(line: 6, column: 3, scope: !26)
!61 = !DILocation(line: 7, column: 25, scope: !26)
!62 = !DILocation(line: 7, column: 38, scope: !26)
!63 = !DILocation(line: 7, column: 3, scope: !26)
!64 = !DILocation(line: 8, column: 3, scope: !26)
