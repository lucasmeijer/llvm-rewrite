; @source: tests/e2e/src/calls/mixed_int_float_args.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/mixed_int_float_args.c'
source_filename = "tests/e2e/src/calls/mixed_int_float_args.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"%.4f\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call double @f(i32 noundef 1, double noundef 2.500000e+00, i64 noundef 3, float noundef 4.250000e+00, i8 noundef signext 5, double noundef 6.125000e+00, i32 noundef 7, float noundef 8.500000e+00, double noundef 9.000000e+00, double noundef 1.000000e+01, double noundef 1.100000e+01, double noundef 1.200000e+01, double noundef 1.306250e+01), !dbg !20
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %2), !dbg !21
  ret i32 0, !dbg !22
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal double @f(i32 noundef %0, double noundef %1, i64 noundef %2, float noundef %3, i8 noundef signext %4, double noundef %5, i32 noundef %6, float noundef %7, double noundef %8, double noundef %9, double noundef %10, double noundef %11, double noundef %12) #0 !dbg !23 {
  %14 = alloca i32, align 4
  %15 = alloca double, align 8
  %16 = alloca i64, align 8
  %17 = alloca float, align 4
  %18 = alloca i8, align 1
  %19 = alloca double, align 8
  %20 = alloca i32, align 4
  %21 = alloca float, align 4
  %22 = alloca double, align 8
  %23 = alloca double, align 8
  %24 = alloca double, align 8
  %25 = alloca double, align 8
  %26 = alloca double, align 8
  store i32 %0, ptr %14, align 4
    #dbg_declare(ptr %14, !30, !DIExpression(), !31)
  store double %1, ptr %15, align 8
    #dbg_declare(ptr %15, !32, !DIExpression(), !33)
  store i64 %2, ptr %16, align 8
    #dbg_declare(ptr %16, !34, !DIExpression(), !35)
  store float %3, ptr %17, align 4
    #dbg_declare(ptr %17, !36, !DIExpression(), !37)
  store i8 %4, ptr %18, align 1
    #dbg_declare(ptr %18, !38, !DIExpression(), !39)
  store double %5, ptr %19, align 8
    #dbg_declare(ptr %19, !40, !DIExpression(), !41)
  store i32 %6, ptr %20, align 4
    #dbg_declare(ptr %20, !42, !DIExpression(), !43)
  store float %7, ptr %21, align 4
    #dbg_declare(ptr %21, !44, !DIExpression(), !45)
  store double %8, ptr %22, align 8
    #dbg_declare(ptr %22, !46, !DIExpression(), !47)
  store double %9, ptr %23, align 8
    #dbg_declare(ptr %23, !48, !DIExpression(), !49)
  store double %10, ptr %24, align 8
    #dbg_declare(ptr %24, !50, !DIExpression(), !51)
  store double %11, ptr %25, align 8
    #dbg_declare(ptr %25, !52, !DIExpression(), !53)
  store double %12, ptr %26, align 8
    #dbg_declare(ptr %26, !54, !DIExpression(), !55)
  %27 = load i32, ptr %14, align 4, !dbg !56
  %28 = sitofp i32 %27 to double, !dbg !56
  %29 = load double, ptr %15, align 8, !dbg !57
  %30 = fadd double %28, %29, !dbg !58
  %31 = load i64, ptr %16, align 8, !dbg !59
  %32 = sitofp i64 %31 to double, !dbg !59
  %33 = fadd double %30, %32, !dbg !60
  %34 = load float, ptr %17, align 4, !dbg !61
  %35 = fpext float %34 to double, !dbg !61
  %36 = fadd double %33, %35, !dbg !62
  %37 = load i8, ptr %18, align 1, !dbg !63
  %38 = sext i8 %37 to i32, !dbg !63
  %39 = sitofp i32 %38 to double, !dbg !63
  %40 = fadd double %36, %39, !dbg !64
  %41 = load double, ptr %19, align 8, !dbg !65
  %42 = fadd double %40, %41, !dbg !66
  %43 = load i32, ptr %20, align 4, !dbg !67
  %44 = sitofp i32 %43 to double, !dbg !67
  %45 = fadd double %42, %44, !dbg !68
  %46 = load float, ptr %21, align 4, !dbg !69
  %47 = fpext float %46 to double, !dbg !69
  %48 = fadd double %45, %47, !dbg !70
  %49 = load double, ptr %22, align 8, !dbg !71
  %50 = fadd double %48, %49, !dbg !72
  %51 = load double, ptr %23, align 8, !dbg !73
  %52 = fadd double %50, %51, !dbg !74
  %53 = load double, ptr %24, align 8, !dbg !75
  %54 = fadd double %52, %53, !dbg !76
  %55 = load double, ptr %25, align 8, !dbg !77
  %56 = fadd double %54, %55, !dbg !78
  %57 = load double, ptr %26, align 8, !dbg !79
  %58 = fadd double %56, %57, !dbg !80
  ret double %58, !dbg !81
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/calls/mixed_int_float_args.c", directory: ".", checksumkind: CSK_MD5, checksum: "a3f418847e17c531b6451d04f9408c5f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !17, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DILocation(line: 6, column: 20, scope: !16)
!21 = !DILocation(line: 6, column: 3, scope: !16)
!22 = !DILocation(line: 7, column: 3, scope: !16)
!23 = distinct !DISubprogram(name: "f", scope: !2, file: !2, line: 2, type: !24, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !29)
!24 = !DISubroutineType(types: !25)
!25 = !{!26, !19, !26, !27, !28, !4, !26, !19, !28, !26, !26, !26, !26, !26}
!26 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!27 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!28 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!29 = !{}
!30 = !DILocalVariable(name: "a", arg: 1, scope: !23, file: !2, line: 2, type: !19)
!31 = !DILocation(line: 2, column: 21, scope: !23)
!32 = !DILocalVariable(name: "b", arg: 2, scope: !23, file: !2, line: 2, type: !26)
!33 = !DILocation(line: 2, column: 31, scope: !23)
!34 = !DILocalVariable(name: "c", arg: 3, scope: !23, file: !2, line: 2, type: !27)
!35 = !DILocation(line: 2, column: 39, scope: !23)
!36 = !DILocalVariable(name: "d", arg: 4, scope: !23, file: !2, line: 2, type: !28)
!37 = !DILocation(line: 2, column: 48, scope: !23)
!38 = !DILocalVariable(name: "e", arg: 5, scope: !23, file: !2, line: 2, type: !4)
!39 = !DILocation(line: 2, column: 56, scope: !23)
!40 = !DILocalVariable(name: "g", arg: 6, scope: !23, file: !2, line: 2, type: !26)
!41 = !DILocation(line: 2, column: 66, scope: !23)
!42 = !DILocalVariable(name: "h", arg: 7, scope: !23, file: !2, line: 2, type: !19)
!43 = !DILocation(line: 2, column: 73, scope: !23)
!44 = !DILocalVariable(name: "i", arg: 8, scope: !23, file: !2, line: 2, type: !28)
!45 = !DILocation(line: 2, column: 82, scope: !23)
!46 = !DILocalVariable(name: "j", arg: 9, scope: !23, file: !2, line: 2, type: !26)
!47 = !DILocation(line: 2, column: 92, scope: !23)
!48 = !DILocalVariable(name: "k", arg: 10, scope: !23, file: !2, line: 2, type: !26)
!49 = !DILocation(line: 2, column: 102, scope: !23)
!50 = !DILocalVariable(name: "l", arg: 11, scope: !23, file: !2, line: 2, type: !26)
!51 = !DILocation(line: 2, column: 112, scope: !23)
!52 = !DILocalVariable(name: "m", arg: 12, scope: !23, file: !2, line: 2, type: !26)
!53 = !DILocation(line: 2, column: 122, scope: !23)
!54 = !DILocalVariable(name: "n", arg: 13, scope: !23, file: !2, line: 2, type: !26)
!55 = !DILocation(line: 2, column: 132, scope: !23)
!56 = !DILocation(line: 3, column: 10, scope: !23)
!57 = !DILocation(line: 3, column: 14, scope: !23)
!58 = !DILocation(line: 3, column: 12, scope: !23)
!59 = !DILocation(line: 3, column: 18, scope: !23)
!60 = !DILocation(line: 3, column: 16, scope: !23)
!61 = !DILocation(line: 3, column: 22, scope: !23)
!62 = !DILocation(line: 3, column: 20, scope: !23)
!63 = !DILocation(line: 3, column: 26, scope: !23)
!64 = !DILocation(line: 3, column: 24, scope: !23)
!65 = !DILocation(line: 3, column: 30, scope: !23)
!66 = !DILocation(line: 3, column: 28, scope: !23)
!67 = !DILocation(line: 3, column: 34, scope: !23)
!68 = !DILocation(line: 3, column: 32, scope: !23)
!69 = !DILocation(line: 3, column: 38, scope: !23)
!70 = !DILocation(line: 3, column: 36, scope: !23)
!71 = !DILocation(line: 3, column: 42, scope: !23)
!72 = !DILocation(line: 3, column: 40, scope: !23)
!73 = !DILocation(line: 3, column: 46, scope: !23)
!74 = !DILocation(line: 3, column: 44, scope: !23)
!75 = !DILocation(line: 3, column: 50, scope: !23)
!76 = !DILocation(line: 3, column: 48, scope: !23)
!77 = !DILocation(line: 3, column: 54, scope: !23)
!78 = !DILocation(line: 3, column: 52, scope: !23)
!79 = !DILocation(line: 3, column: 58, scope: !23)
!80 = !DILocation(line: 3, column: 56, scope: !23)
!81 = !DILocation(line: 3, column: 3, scope: !23)
