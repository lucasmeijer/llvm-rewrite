; @source: tests/e2e/src/calls/mixed_int_float_args.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/mixed_int_float_args.c'
source_filename = "tests/e2e/src/calls/mixed_int_float_args.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"%.4f\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !20 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call double @f(i32 noundef 1, double noundef 2.500000e+00, i64 noundef 3, float noundef 4.250000e+00, i8 noundef signext 5, double noundef 6.125000e+00, i32 noundef 7, float noundef 8.500000e+00, double noundef 9.000000e+00, double noundef 1.000000e+01, double noundef 1.100000e+01, double noundef 1.200000e+01, double noundef 1.306250e+01), !dbg !24
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %2), !dbg !25
  ret i32 0, !dbg !26
}

declare !dbg !27 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define internal double @f(i32 noundef %0, double noundef %1, i64 noundef %2, float noundef %3, i8 noundef signext %4, double noundef %5, i32 noundef %6, float noundef %7, double noundef %8, double noundef %9, double noundef %10, double noundef %11, double noundef %12) #0 !dbg !34 {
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
  store i32 %0, ptr %14, align 4, !tbaa !54
    #dbg_declare(ptr %14, !41, !DIExpression(), !55)
  store double %1, ptr %15, align 8, !tbaa !56
    #dbg_declare(ptr %15, !42, !DIExpression(), !58)
  store i64 %2, ptr %16, align 8, !tbaa !59
    #dbg_declare(ptr %16, !43, !DIExpression(), !61)
  store float %3, ptr %17, align 4, !tbaa !62
    #dbg_declare(ptr %17, !44, !DIExpression(), !64)
  store i8 %4, ptr %18, align 1, !tbaa !65
    #dbg_declare(ptr %18, !45, !DIExpression(), !66)
  store double %5, ptr %19, align 8, !tbaa !56
    #dbg_declare(ptr %19, !46, !DIExpression(), !67)
  store i32 %6, ptr %20, align 4, !tbaa !54
    #dbg_declare(ptr %20, !47, !DIExpression(), !68)
  store float %7, ptr %21, align 4, !tbaa !62
    #dbg_declare(ptr %21, !48, !DIExpression(), !69)
  store double %8, ptr %22, align 8, !tbaa !56
    #dbg_declare(ptr %22, !49, !DIExpression(), !70)
  store double %9, ptr %23, align 8, !tbaa !56
    #dbg_declare(ptr %23, !50, !DIExpression(), !71)
  store double %10, ptr %24, align 8, !tbaa !56
    #dbg_declare(ptr %24, !51, !DIExpression(), !72)
  store double %11, ptr %25, align 8, !tbaa !56
    #dbg_declare(ptr %25, !52, !DIExpression(), !73)
  store double %12, ptr %26, align 8, !tbaa !56
    #dbg_declare(ptr %26, !53, !DIExpression(), !74)
  %27 = load i32, ptr %14, align 4, !dbg !75, !tbaa !54
  %28 = sitofp i32 %27 to double, !dbg !75
  %29 = load double, ptr %15, align 8, !dbg !76, !tbaa !56
  %30 = fadd double %28, %29, !dbg !77
  %31 = load i64, ptr %16, align 8, !dbg !78, !tbaa !59
  %32 = sitofp i64 %31 to double, !dbg !78
  %33 = fadd double %30, %32, !dbg !79
  %34 = load float, ptr %17, align 4, !dbg !80, !tbaa !62
  %35 = fpext float %34 to double, !dbg !80
  %36 = fadd double %33, %35, !dbg !81
  %37 = load i8, ptr %18, align 1, !dbg !82, !tbaa !65
  %38 = sext i8 %37 to i32, !dbg !82
  %39 = sitofp i32 %38 to double, !dbg !82
  %40 = fadd double %36, %39, !dbg !83
  %41 = load double, ptr %19, align 8, !dbg !84, !tbaa !56
  %42 = fadd double %40, %41, !dbg !85
  %43 = load i32, ptr %20, align 4, !dbg !86, !tbaa !54
  %44 = sitofp i32 %43 to double, !dbg !86
  %45 = fadd double %42, %44, !dbg !87
  %46 = load float, ptr %21, align 4, !dbg !88, !tbaa !62
  %47 = fpext float %46 to double, !dbg !88
  %48 = fadd double %45, %47, !dbg !89
  %49 = load double, ptr %22, align 8, !dbg !90, !tbaa !56
  %50 = fadd double %48, %49, !dbg !91
  %51 = load double, ptr %23, align 8, !dbg !92, !tbaa !56
  %52 = fadd double %50, %51, !dbg !93
  %53 = load double, ptr %24, align 8, !dbg !94, !tbaa !56
  %54 = fadd double %52, %53, !dbg !95
  %55 = load double, ptr %25, align 8, !dbg !96, !tbaa !56
  %56 = fadd double %54, %55, !dbg !97
  %57 = load double, ptr %26, align 8, !dbg !98, !tbaa !56
  %58 = fadd double %56, %57, !dbg !99
  ret double %58, !dbg !100
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/calls/mixed_int_float_args.c", directory: ".", checksumkind: CSK_MD5, checksum: "a3f418847e17c531b6451d04f9408c5f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!15 = !{!16, !17, i64 0}
!16 = !{!"__libc_errno", !17, i64 0}
!17 = !{!"int", !18, i64 0}
!18 = !{!"omnipotent char", !19, i64 0}
!19 = !{!"Simple C/C++ TBAA"}
!20 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !21, scopeLine: 5, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DILocation(line: 6, column: 20, scope: !20)
!25 = !DILocation(line: 6, column: 3, scope: !20)
!26 = !DILocation(line: 7, column: 3, scope: !20, atomGroup: 1, atomRank: 1)
!27 = !DISubprogram(name: "printf", scope: !28, file: !28, line: 370, type: !29, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!28 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!29 = !DISubroutineType(types: !30)
!30 = !{!23, !31, null}
!31 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !32)
!32 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !33, size: 64)
!33 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!34 = distinct !DISubprogram(name: "f", scope: !2, file: !2, line: 2, type: !35, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !40, keyInstructions: true)
!35 = !DISubroutineType(types: !36)
!36 = !{!37, !23, !37, !38, !39, !4, !37, !23, !39, !37, !37, !37, !37, !37}
!37 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!38 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!39 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!40 = !{!41, !42, !43, !44, !45, !46, !47, !48, !49, !50, !51, !52, !53}
!41 = !DILocalVariable(name: "a", arg: 1, scope: !34, file: !2, line: 2, type: !23)
!42 = !DILocalVariable(name: "b", arg: 2, scope: !34, file: !2, line: 2, type: !37)
!43 = !DILocalVariable(name: "c", arg: 3, scope: !34, file: !2, line: 2, type: !38)
!44 = !DILocalVariable(name: "d", arg: 4, scope: !34, file: !2, line: 2, type: !39)
!45 = !DILocalVariable(name: "e", arg: 5, scope: !34, file: !2, line: 2, type: !4)
!46 = !DILocalVariable(name: "g", arg: 6, scope: !34, file: !2, line: 2, type: !37)
!47 = !DILocalVariable(name: "h", arg: 7, scope: !34, file: !2, line: 2, type: !23)
!48 = !DILocalVariable(name: "i", arg: 8, scope: !34, file: !2, line: 2, type: !39)
!49 = !DILocalVariable(name: "j", arg: 9, scope: !34, file: !2, line: 2, type: !37)
!50 = !DILocalVariable(name: "k", arg: 10, scope: !34, file: !2, line: 2, type: !37)
!51 = !DILocalVariable(name: "l", arg: 11, scope: !34, file: !2, line: 2, type: !37)
!52 = !DILocalVariable(name: "m", arg: 12, scope: !34, file: !2, line: 2, type: !37)
!53 = !DILocalVariable(name: "n", arg: 13, scope: !34, file: !2, line: 2, type: !37)
!54 = !{!17, !17, i64 0}
!55 = !DILocation(line: 2, column: 21, scope: !34)
!56 = !{!57, !57, i64 0}
!57 = !{!"double", !18, i64 0}
!58 = !DILocation(line: 2, column: 31, scope: !34)
!59 = !{!60, !60, i64 0}
!60 = !{!"long", !18, i64 0}
!61 = !DILocation(line: 2, column: 39, scope: !34)
!62 = !{!63, !63, i64 0}
!63 = !{!"float", !18, i64 0}
!64 = !DILocation(line: 2, column: 48, scope: !34)
!65 = !{!18, !18, i64 0}
!66 = !DILocation(line: 2, column: 56, scope: !34)
!67 = !DILocation(line: 2, column: 66, scope: !34)
!68 = !DILocation(line: 2, column: 73, scope: !34)
!69 = !DILocation(line: 2, column: 82, scope: !34)
!70 = !DILocation(line: 2, column: 92, scope: !34)
!71 = !DILocation(line: 2, column: 102, scope: !34)
!72 = !DILocation(line: 2, column: 112, scope: !34)
!73 = !DILocation(line: 2, column: 122, scope: !34)
!74 = !DILocation(line: 2, column: 132, scope: !34)
!75 = !DILocation(line: 3, column: 10, scope: !34)
!76 = !DILocation(line: 3, column: 14, scope: !34)
!77 = !DILocation(line: 3, column: 12, scope: !34)
!78 = !DILocation(line: 3, column: 18, scope: !34)
!79 = !DILocation(line: 3, column: 16, scope: !34)
!80 = !DILocation(line: 3, column: 22, scope: !34)
!81 = !DILocation(line: 3, column: 20, scope: !34)
!82 = !DILocation(line: 3, column: 26, scope: !34)
!83 = !DILocation(line: 3, column: 24, scope: !34)
!84 = !DILocation(line: 3, column: 30, scope: !34)
!85 = !DILocation(line: 3, column: 28, scope: !34)
!86 = !DILocation(line: 3, column: 34, scope: !34)
!87 = !DILocation(line: 3, column: 32, scope: !34)
!88 = !DILocation(line: 3, column: 38, scope: !34)
!89 = !DILocation(line: 3, column: 36, scope: !34)
!90 = !DILocation(line: 3, column: 42, scope: !34)
!91 = !DILocation(line: 3, column: 40, scope: !34)
!92 = !DILocation(line: 3, column: 46, scope: !34)
!93 = !DILocation(line: 3, column: 44, scope: !34)
!94 = !DILocation(line: 3, column: 50, scope: !34)
!95 = !DILocation(line: 3, column: 48, scope: !34)
!96 = !DILocation(line: 3, column: 54, scope: !34)
!97 = !DILocation(line: 3, column: 52, scope: !34)
!98 = !DILocation(line: 3, column: 58, scope: !34)
!99 = !DILocation(line: 3, column: 56, scope: !34, atomGroup: 1, atomRank: 2)
!100 = !DILocation(line: 3, column: 3, scope: !34, atomGroup: 1, atomRank: 1)
