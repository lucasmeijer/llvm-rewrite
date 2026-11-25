; @source: tests/e2e/src/float/long_double.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/long_double.c'
source_filename = "tests/e2e/src/float/long_double.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [18 x i8] c"%.18Lf %d %.18Lf\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [15 x i8] c"%.17g %lld %d\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !25 {
  %1 = alloca i32, align 4
  %2 = alloca x86_fp80, align 16
  %3 = alloca x86_fp80, align 16
  %4 = alloca x86_fp80, align 16
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  %7 = alloca i64, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !30, !DIExpression(), !31)
  store x86_fp80 f0x3FFDAAAAAAAAAAAAAAAB, ptr %2, align 16, !dbg !31
    #dbg_declare(ptr %3, !32, !DIExpression(), !33)
  %8 = load x86_fp80, ptr %2, align 16, !dbg !34
  %9 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %8, x86_fp80 3.000000e+00, x86_fp80 -1.000000e+00), !dbg !35
  store x86_fp80 %9, ptr %3, align 16, !dbg !33
    #dbg_declare(ptr %4, !36, !DIExpression(), !37)
  store x86_fp80 0.000000e+00, ptr %4, align 16, !dbg !37
    #dbg_declare(ptr %5, !38, !DIExpression(), !40)
  store i32 1, ptr %5, align 4, !dbg !40
  br label %10, !dbg !41

10:                                               ; preds = %22, %0
  %11 = load i32, ptr %5, align 4, !dbg !42
  %12 = icmp sle i32 %11, 50, !dbg !44
  br i1 %12, label %13, label %25, !dbg !45

13:                                               ; preds = %10
  %14 = load i32, ptr %5, align 4, !dbg !46
  %15 = sitofp i32 %14 to x86_fp80, !dbg !47
  %16 = load i32, ptr %5, align 4, !dbg !48
  %17 = sitofp i32 %16 to x86_fp80, !dbg !48
  %18 = fmul x86_fp80 %15, %17, !dbg !49
  %19 = fdiv x86_fp80 1.000000e+00, %18, !dbg !50
  %20 = load x86_fp80, ptr %4, align 16, !dbg !51
  %21 = fadd x86_fp80 %20, %19, !dbg !51
  store x86_fp80 %21, ptr %4, align 16, !dbg !51
  br label %22, !dbg !52

22:                                               ; preds = %13
  %23 = load i32, ptr %5, align 4, !dbg !53
  %24 = add nsw i32 %23, 1, !dbg !53
  store i32 %24, ptr %5, align 4, !dbg !53
  br label %10, !dbg !54, !llvm.loop !55

25:                                               ; preds = %10
  %26 = load x86_fp80, ptr %2, align 16, !dbg !58
  %27 = load x86_fp80, ptr %3, align 16, !dbg !59
  %28 = fcmp olt x86_fp80 %27, 1.000000e-10, !dbg !60
  br i1 %28, label %29, label %32, !dbg !61

29:                                               ; preds = %25
  %30 = load x86_fp80, ptr %3, align 16, !dbg !62
  %31 = fcmp ogt x86_fp80 %30, -1.000000e-10, !dbg !63
  br label %32

32:                                               ; preds = %29, %25
  %33 = phi i1 [ false, %25 ], [ %31, %29 ], !dbg !64
  %34 = zext i1 %33 to i32, !dbg !61
  %35 = load x86_fp80, ptr %4, align 16, !dbg !65
  %36 = call i32 (ptr, ...) @printf(ptr noundef @.str, x86_fp80 noundef %26, i32 noundef %34, x86_fp80 noundef %35), !dbg !66
    #dbg_declare(ptr %6, !67, !DIExpression(), !68)
  %37 = load x86_fp80, ptr %4, align 16, !dbg !69
  %38 = fptrunc x86_fp80 %37 to double, !dbg !70
  store double %38, ptr %6, align 8, !dbg !68
    #dbg_declare(ptr %7, !71, !DIExpression(), !72)
  %39 = load x86_fp80, ptr %4, align 16, !dbg !73
  %40 = fmul x86_fp80 %39, 1.000000e+15, !dbg !74
  %41 = fptosi x86_fp80 %40 to i64, !dbg !75
  store i64 %41, ptr %7, align 8, !dbg !72
  %42 = load double, ptr %6, align 8, !dbg !76
  %43 = load i64, ptr %7, align 8, !dbg !77
  %44 = load x86_fp80, ptr %2, align 16, !dbg !78
  %45 = fcmp olt x86_fp80 %44, 3.400000e-01, !dbg !79
  %46 = zext i1 %45 to i32, !dbg !79
  %47 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %42, i64 noundef %43, i32 noundef %46), !dbg !80
  ret i32 0, !dbg !81
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!18, !19, !20, !21, !22, !23}
!llvm.ident = !{!24}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/float/long_double.c", directory: ".", checksumkind: CSK_MD5, checksum: "5b01609bf73d91da6ecfe93b688031b2")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 144, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 18)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 120, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 15)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !17, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14, !15, !16}
!14 = !DIBasicType(name: "long double", size: 128, encoding: DW_ATE_float)
!15 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!16 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!17 = !{!0, !7}
!18 = !{i32 7, !"Dwarf Version", i32 5}
!19 = !{i32 2, !"Debug Info Version", i32 3}
!20 = !{i32 8, !"PIC Level", i32 2}
!21 = !{i32 7, !"PIE Level", i32 2}
!22 = !{i32 7, !"uwtable", i32 2}
!23 = !{i32 7, !"frame-pointer", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !26, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !29)
!26 = !DISubroutineType(types: !27)
!27 = !{!28}
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !{}
!30 = !DILocalVariable(name: "a", scope: !25, file: !2, line: 3, type: !14)
!31 = !DILocation(line: 3, column: 15, scope: !25)
!32 = !DILocalVariable(name: "b", scope: !25, file: !2, line: 4, type: !14)
!33 = !DILocation(line: 4, column: 15, scope: !25)
!34 = !DILocation(line: 4, column: 19, scope: !25)
!35 = !DILocation(line: 4, column: 28, scope: !25)
!36 = !DILocalVariable(name: "c", scope: !25, file: !2, line: 5, type: !14)
!37 = !DILocation(line: 5, column: 15, scope: !25)
!38 = !DILocalVariable(name: "i", scope: !39, file: !2, line: 6, type: !28)
!39 = distinct !DILexicalBlock(scope: !25, file: !2, line: 6, column: 3)
!40 = !DILocation(line: 6, column: 12, scope: !39)
!41 = !DILocation(line: 6, column: 8, scope: !39)
!42 = !DILocation(line: 6, column: 19, scope: !43)
!43 = distinct !DILexicalBlock(scope: !39, file: !2, line: 6, column: 3)
!44 = !DILocation(line: 6, column: 21, scope: !43)
!45 = !DILocation(line: 6, column: 3, scope: !39)
!46 = !DILocation(line: 6, column: 59, scope: !43)
!47 = !DILocation(line: 6, column: 46, scope: !43)
!48 = !DILocation(line: 6, column: 63, scope: !43)
!49 = !DILocation(line: 6, column: 61, scope: !43)
!50 = !DILocation(line: 6, column: 43, scope: !43)
!51 = !DILocation(line: 6, column: 35, scope: !43)
!52 = !DILocation(line: 6, column: 33, scope: !43)
!53 = !DILocation(line: 6, column: 29, scope: !43)
!54 = !DILocation(line: 6, column: 3, scope: !43)
!55 = distinct !{!55, !45, !56, !57}
!56 = !DILocation(line: 6, column: 64, scope: !39)
!57 = !{!"llvm.loop.mustprogress"}
!58 = !DILocation(line: 7, column: 32, scope: !25)
!59 = !DILocation(line: 7, column: 35, scope: !25)
!60 = !DILocation(line: 7, column: 37, scope: !25)
!61 = !DILocation(line: 7, column: 46, scope: !25)
!62 = !DILocation(line: 7, column: 49, scope: !25)
!63 = !DILocation(line: 7, column: 51, scope: !25)
!64 = !DILocation(line: 0, scope: !25)
!65 = !DILocation(line: 7, column: 62, scope: !25)
!66 = !DILocation(line: 7, column: 3, scope: !25)
!67 = !DILocalVariable(name: "d", scope: !25, file: !2, line: 8, type: !15)
!68 = !DILocation(line: 8, column: 10, scope: !25)
!69 = !DILocation(line: 8, column: 22, scope: !25)
!70 = !DILocation(line: 8, column: 14, scope: !25)
!71 = !DILocalVariable(name: "n", scope: !25, file: !2, line: 9, type: !16)
!72 = !DILocation(line: 9, column: 13, scope: !25)
!73 = !DILocation(line: 9, column: 29, scope: !25)
!74 = !DILocation(line: 9, column: 31, scope: !25)
!75 = !DILocation(line: 9, column: 17, scope: !25)
!76 = !DILocation(line: 10, column: 29, scope: !25)
!77 = !DILocation(line: 10, column: 32, scope: !25)
!78 = !DILocation(line: 10, column: 35, scope: !25)
!79 = !DILocation(line: 10, column: 37, scope: !25)
!80 = !DILocation(line: 10, column: 3, scope: !25)
!81 = !DILocation(line: 11, column: 3, scope: !25)
