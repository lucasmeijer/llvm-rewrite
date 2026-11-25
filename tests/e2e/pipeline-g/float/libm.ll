; @source: tests/e2e/src/float/libm.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/libm.c'
source_filename = "tests/e2e/src/float/libm.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [31 x i8] c"%.12f %.12f %.12f %.12f %.12f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [21 x i8] c"%.3f %.3f %.3f %.3f\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [11 x i8] c"%.6f %.6f\0A\00", align 1, !dbg !12

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !30 {
  %1 = alloca i32, align 4
  %2 = alloca double, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #5, !dbg !38
    #dbg_declare(ptr %2, !35, !DIExpression(), !39)
  store double 1.000000e-01, ptr %2, align 8, !dbg !40, !tbaa !41
  br label %3, !dbg !38

3:                                                ; preds = %19, %0
  %4 = load double, ptr %2, align 8, !dbg !43, !tbaa !41
  %5 = fcmp olt double %4, 3.000000e+00, !dbg !45
  br i1 %5, label %7, label %6, !dbg !46

6:                                                ; preds = %3
  call void @llvm.lifetime.end.p0(ptr %2) #5, !dbg !47
  br label %22

7:                                                ; preds = %3
  %8 = load double, ptr %2, align 8, !dbg !48, !tbaa !41
  %9 = call double @sqrt(double noundef %8) #5, !dbg !49
  %10 = load double, ptr %2, align 8, !dbg !50, !tbaa !41
  %11 = call double @sin(double noundef %10) #5, !dbg !51
  %12 = load double, ptr %2, align 8, !dbg !52, !tbaa !41
  %13 = call double @exp(double noundef %12) #5, !dbg !53
  %14 = load double, ptr %2, align 8, !dbg !54, !tbaa !41
  %15 = call double @log(double noundef %14) #5, !dbg !55
  %16 = load double, ptr %2, align 8, !dbg !56, !tbaa !41
  %17 = call double @pow(double noundef %16, double noundef 1.500000e+00) #5, !dbg !57
  %18 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %9, double noundef %11, double noundef %13, double noundef %15, double noundef %17), !dbg !58
  br label %19, !dbg !59

19:                                               ; preds = %7
  %20 = load double, ptr %2, align 8, !dbg !60, !tbaa !41
  %21 = fadd double %20, f0x3FE6666666666666, !dbg !61
  store double %21, ptr %2, align 8, !dbg !62, !tbaa !41
  br label %3, !dbg !47, !llvm.loop !63

22:                                               ; preds = %6
  %23 = call double @llvm.floor.f64(double -2.500000e+00), !dbg !67
  %24 = call double @llvm.ceil.f64(double -2.500000e+00), !dbg !68
  %25 = call double @llvm.fabs.f64(double -3.250000e+00), !dbg !69
  %26 = call double @fmod(double noundef 1.050000e+01, double noundef 3.000000e+00) #5, !dbg !70
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %23, double noundef %24, double noundef %25, double noundef %26), !dbg !71
  %28 = call float @sqrtf(float noundef 2.000000e+00) #5, !dbg !72
  %29 = fpext float %28 to double, !dbg !72
  %30 = call nsz float @llvm.maxnum.f32(float 1.000000e+00, float -2.000000e+00), !dbg !73
  %31 = fpext float %30 to double, !dbg !73
  %32 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %29, double noundef %31), !dbg !74
  ret i32 0, !dbg !75
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !76 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nounwind
declare !dbg !83 double @sqrt(double noundef) #3

; Function Attrs: nounwind
declare !dbg !87 double @sin(double noundef) #3

; Function Attrs: nounwind
declare !dbg !88 double @exp(double noundef) #3

; Function Attrs: nounwind
declare !dbg !89 double @log(double noundef) #3

; Function Attrs: nounwind
declare !dbg !90 double @pow(double noundef, double noundef) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.floor.f64(double) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.ceil.f64(double) #4

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #4

; Function Attrs: nounwind
declare !dbg !93 double @fmod(double noundef, double noundef) #3

; Function Attrs: nounwind
declare !dbg !94 float @sqrtf(float noundef) #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.maxnum.f32(float, float) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!19, !20, !21, !22, !23}
!llvm.ident = !{!24}
!llvm.errno.tbaa = !{!25}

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
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !18, splitDebugInlining: false, nameTableKind: None)
!18 = !{!0, !7, !12}
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = !{!26, !27, i64 0}
!26 = !{!"__libc_errno", !27, i64 0}
!27 = !{!"int", !28, i64 0}
!28 = !{!"omnipotent char", !29, i64 0}
!29 = !{!"Simple C/C++ TBAA"}
!30 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !31, scopeLine: 3, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !34, keyInstructions: true)
!31 = !DISubroutineType(types: !32)
!32 = !{!33}
!33 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!34 = !{!35}
!35 = !DILocalVariable(name: "x", scope: !36, file: !2, line: 4, type: !37)
!36 = distinct !DILexicalBlock(scope: !30, file: !2, line: 4, column: 3)
!37 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!38 = !DILocation(line: 4, column: 8, scope: !36)
!39 = !DILocation(line: 4, column: 15, scope: !36)
!40 = !DILocation(line: 4, column: 15, scope: !36, atomGroup: 1, atomRank: 1)
!41 = !{!42, !42, i64 0}
!42 = !{!"double", !28, i64 0}
!43 = !DILocation(line: 4, column: 24, scope: !44)
!44 = distinct !DILexicalBlock(scope: !36, file: !2, line: 4, column: 3)
!45 = !DILocation(line: 4, column: 26, scope: !44, atomGroup: 2, atomRank: 1)
!46 = !DILocation(line: 4, column: 3, scope: !36, atomGroup: 3, atomRank: 1)
!47 = !DILocation(line: 4, column: 3, scope: !44)
!48 = !DILocation(line: 5, column: 52, scope: !44)
!49 = !DILocation(line: 5, column: 47, scope: !44)
!50 = !DILocation(line: 5, column: 60, scope: !44)
!51 = !DILocation(line: 5, column: 56, scope: !44)
!52 = !DILocation(line: 5, column: 68, scope: !44)
!53 = !DILocation(line: 5, column: 64, scope: !44)
!54 = !DILocation(line: 5, column: 76, scope: !44)
!55 = !DILocation(line: 5, column: 72, scope: !44)
!56 = !DILocation(line: 5, column: 84, scope: !44)
!57 = !DILocation(line: 5, column: 80, scope: !44)
!58 = !DILocation(line: 5, column: 5, scope: !44)
!59 = !DILocation(line: 5, column: 5, scope: !44, atomGroup: 5, atomRank: 1)
!60 = !DILocation(line: 4, column: 35, scope: !44)
!61 = !DILocation(line: 4, column: 35, scope: !44, atomGroup: 4, atomRank: 2)
!62 = !DILocation(line: 4, column: 35, scope: !44, atomGroup: 4, atomRank: 1)
!63 = distinct !{!63, !64, !65, !66}
!64 = !DILocation(line: 4, column: 3, scope: !36)
!65 = !DILocation(line: 5, column: 91, scope: !36)
!66 = !{!"llvm.loop.mustprogress"}
!67 = !DILocation(line: 6, column: 35, scope: !30)
!68 = !DILocation(line: 6, column: 48, scope: !30)
!69 = !DILocation(line: 6, column: 60, scope: !30)
!70 = !DILocation(line: 6, column: 73, scope: !30)
!71 = !DILocation(line: 6, column: 3, scope: !30)
!72 = !DILocation(line: 7, column: 25, scope: !30)
!73 = !DILocation(line: 7, column: 38, scope: !30)
!74 = !DILocation(line: 7, column: 3, scope: !30)
!75 = !DILocation(line: 8, column: 3, scope: !30, atomGroup: 6, atomRank: 1)
!76 = !DISubprogram(name: "printf", scope: !77, file: !77, line: 370, type: !78, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!77 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!78 = !DISubroutineType(types: !79)
!79 = !{!33, !80, null}
!80 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !81)
!81 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !82, size: 64)
!82 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!83 = !DISubprogram(name: "sqrt", scope: !84, file: !84, line: 180, type: !85, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!84 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/mathcalls.h", directory: "", checksumkind: CSK_MD5, checksum: "c7445dc6a6cd37d12b4fe7a1fc71c2cd")
!85 = !DISubroutineType(types: !86)
!86 = !{!37, !37}
!87 = !DISubprogram(name: "sin", scope: !84, file: !84, line: 64, type: !85, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!88 = !DISubprogram(name: "exp", scope: !84, file: !84, line: 117, type: !85, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!89 = !DISubprogram(name: "log", scope: !84, file: !84, line: 126, type: !85, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!90 = !DISubprogram(name: "pow", scope: !84, file: !84, line: 177, type: !91, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!91 = !DISubroutineType(types: !92)
!92 = !{!37, !37, !37}
!93 = !DISubprogram(name: "fmod", scope: !84, file: !84, line: 222, type: !91, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!94 = !DISubprogram(name: "sqrtf", scope: !84, file: !84, line: 180, type: !95, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!95 = !DISubroutineType(types: !96)
!96 = !{!97, !97}
!97 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
