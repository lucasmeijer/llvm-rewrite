; @source: tests/function/src/abi/many_args.c
; @llc: -O0
; @driver: tests/function/src/abi/many_args.driver.c
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/function/src/abi/many_args.c'
source_filename = "tests/function/src/abi/many_args.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local double @mixed20(i32 noundef %0, double noundef %1, i8 noundef signext %2, float noundef %3, i64 noundef %4, double noundef %5, i16 noundef signext %6, float noundef %7, i32 noundef %8, double noundef %9, i64 noundef %10, float noundef %11, i32 noundef %12, double noundef %13, i8 noundef signext %14, double noundef %15, i64 noundef %16, float noundef %17, i32 noundef %18, double noundef %19) #0 !dbg !11 {
  %21 = alloca i32, align 4
  %22 = alloca double, align 8
  %23 = alloca i8, align 1
  %24 = alloca float, align 4
  %25 = alloca i64, align 8
  %26 = alloca double, align 8
  %27 = alloca i16, align 2
  %28 = alloca float, align 4
  %29 = alloca i32, align 4
  %30 = alloca double, align 8
  %31 = alloca i64, align 8
  %32 = alloca float, align 4
  %33 = alloca i32, align 4
  %34 = alloca double, align 8
  %35 = alloca i8, align 1
  %36 = alloca double, align 8
  %37 = alloca i64, align 8
  %38 = alloca float, align 4
  %39 = alloca i32, align 4
  %40 = alloca double, align 8
  store i32 %0, ptr %21, align 4
    #dbg_declare(ptr %21, !21, !DIExpression(), !22)
  store double %1, ptr %22, align 8
    #dbg_declare(ptr %22, !23, !DIExpression(), !24)
  store i8 %2, ptr %23, align 1
    #dbg_declare(ptr %23, !25, !DIExpression(), !26)
  store float %3, ptr %24, align 4
    #dbg_declare(ptr %24, !27, !DIExpression(), !28)
  store i64 %4, ptr %25, align 8
    #dbg_declare(ptr %25, !29, !DIExpression(), !30)
  store double %5, ptr %26, align 8
    #dbg_declare(ptr %26, !31, !DIExpression(), !32)
  store i16 %6, ptr %27, align 2
    #dbg_declare(ptr %27, !33, !DIExpression(), !34)
  store float %7, ptr %28, align 4
    #dbg_declare(ptr %28, !35, !DIExpression(), !36)
  store i32 %8, ptr %29, align 4
    #dbg_declare(ptr %29, !37, !DIExpression(), !38)
  store double %9, ptr %30, align 8
    #dbg_declare(ptr %30, !39, !DIExpression(), !40)
  store i64 %10, ptr %31, align 8
    #dbg_declare(ptr %31, !41, !DIExpression(), !42)
  store float %11, ptr %32, align 4
    #dbg_declare(ptr %32, !43, !DIExpression(), !44)
  store i32 %12, ptr %33, align 4
    #dbg_declare(ptr %33, !45, !DIExpression(), !46)
  store double %13, ptr %34, align 8
    #dbg_declare(ptr %34, !47, !DIExpression(), !48)
  store i8 %14, ptr %35, align 1
    #dbg_declare(ptr %35, !49, !DIExpression(), !50)
  store double %15, ptr %36, align 8
    #dbg_declare(ptr %36, !51, !DIExpression(), !52)
  store i64 %16, ptr %37, align 8
    #dbg_declare(ptr %37, !53, !DIExpression(), !54)
  store float %17, ptr %38, align 4
    #dbg_declare(ptr %38, !55, !DIExpression(), !56)
  store i32 %18, ptr %39, align 4
    #dbg_declare(ptr %39, !57, !DIExpression(), !58)
  store double %19, ptr %40, align 8
    #dbg_declare(ptr %40, !59, !DIExpression(), !60)
  %41 = load i32, ptr %21, align 4, !dbg !61
  %42 = sitofp i32 %41 to double, !dbg !61
  %43 = load double, ptr %22, align 8, !dbg !62
  %44 = call double @llvm.fmuladd.f64(double %43, double 2.000000e+00, double %42), !dbg !63
  %45 = load i8, ptr %23, align 1, !dbg !64
  %46 = sext i8 %45 to i32, !dbg !64
  %47 = mul nsw i32 %46, 3, !dbg !65
  %48 = sitofp i32 %47 to double, !dbg !64
  %49 = fadd double %44, %48, !dbg !66
  %50 = load float, ptr %24, align 4, !dbg !67
  %51 = fmul float %50, 4.000000e+00, !dbg !68
  %52 = fpext float %51 to double, !dbg !67
  %53 = fadd double %49, %52, !dbg !69
  %54 = load i64, ptr %25, align 8, !dbg !70
  %55 = mul nsw i64 %54, 5, !dbg !71
  %56 = sitofp i64 %55 to double, !dbg !70
  %57 = fadd double %53, %56, !dbg !72
  %58 = load double, ptr %26, align 8, !dbg !73
  %59 = call double @llvm.fmuladd.f64(double %58, double 6.000000e+00, double %57), !dbg !74
  %60 = load i16, ptr %27, align 2, !dbg !75
  %61 = sext i16 %60 to i32, !dbg !75
  %62 = mul nsw i32 %61, 7, !dbg !76
  %63 = sitofp i32 %62 to double, !dbg !75
  %64 = fadd double %59, %63, !dbg !77
  %65 = load float, ptr %28, align 4, !dbg !78
  %66 = fmul float %65, 8.000000e+00, !dbg !79
  %67 = fpext float %66 to double, !dbg !78
  %68 = fadd double %64, %67, !dbg !80
  %69 = load i32, ptr %29, align 4, !dbg !81
  %70 = mul nsw i32 %69, 9, !dbg !82
  %71 = sitofp i32 %70 to double, !dbg !81
  %72 = fadd double %68, %71, !dbg !83
  %73 = load double, ptr %30, align 8, !dbg !84
  %74 = call double @llvm.fmuladd.f64(double %73, double 1.000000e+01, double %72), !dbg !85
  %75 = load i64, ptr %31, align 8, !dbg !86
  %76 = mul nsw i64 %75, 11, !dbg !87
  %77 = sitofp i64 %76 to double, !dbg !86
  %78 = fadd double %74, %77, !dbg !88
  %79 = load float, ptr %32, align 4, !dbg !89
  %80 = fmul float %79, 1.200000e+01, !dbg !90
  %81 = fpext float %80 to double, !dbg !89
  %82 = fadd double %78, %81, !dbg !91
  %83 = load i32, ptr %33, align 4, !dbg !92
  %84 = mul nsw i32 %83, 13, !dbg !93
  %85 = sitofp i32 %84 to double, !dbg !92
  %86 = fadd double %82, %85, !dbg !94
  %87 = load double, ptr %34, align 8, !dbg !95
  %88 = call double @llvm.fmuladd.f64(double %87, double 1.400000e+01, double %86), !dbg !96
  %89 = load i8, ptr %35, align 1, !dbg !97
  %90 = sext i8 %89 to i32, !dbg !97
  %91 = mul nsw i32 %90, 15, !dbg !98
  %92 = sitofp i32 %91 to double, !dbg !97
  %93 = fadd double %88, %92, !dbg !99
  %94 = load double, ptr %36, align 8, !dbg !100
  %95 = call double @llvm.fmuladd.f64(double %94, double 1.600000e+01, double %93), !dbg !101
  %96 = load i64, ptr %37, align 8, !dbg !102
  %97 = mul nsw i64 %96, 17, !dbg !103
  %98 = sitofp i64 %97 to double, !dbg !102
  %99 = fadd double %95, %98, !dbg !104
  %100 = load float, ptr %38, align 4, !dbg !105
  %101 = fmul float %100, 1.800000e+01, !dbg !106
  %102 = fpext float %101 to double, !dbg !105
  %103 = fadd double %99, %102, !dbg !107
  %104 = load i32, ptr %39, align 4, !dbg !108
  %105 = mul nsw i32 %104, 19, !dbg !109
  %106 = sitofp i32 %105 to double, !dbg !108
  %107 = fadd double %103, %106, !dbg !110
  %108 = load double, ptr %40, align 8, !dbg !111
  %109 = call double @llvm.fmuladd.f64(double %108, double 2.000000e+01, double %107), !dbg !112
  ret double %109, !dbg !113
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @ints12(i64 noundef %0, i64 noundef %1, i64 noundef %2, i64 noundef %3, i64 noundef %4, i64 noundef %5, i64 noundef %6, i64 noundef %7, i64 noundef %8, i64 noundef %9, i64 noundef %10, i64 noundef %11) #0 !dbg !114 {
  %13 = alloca i64, align 8
  %14 = alloca i64, align 8
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca i64, align 8
  %18 = alloca i64, align 8
  %19 = alloca i64, align 8
  %20 = alloca i64, align 8
  %21 = alloca i64, align 8
  %22 = alloca i64, align 8
  %23 = alloca i64, align 8
  %24 = alloca i64, align 8
  store i64 %0, ptr %13, align 8
    #dbg_declare(ptr %13, !117, !DIExpression(), !118)
  store i64 %1, ptr %14, align 8
    #dbg_declare(ptr %14, !119, !DIExpression(), !120)
  store i64 %2, ptr %15, align 8
    #dbg_declare(ptr %15, !121, !DIExpression(), !122)
  store i64 %3, ptr %16, align 8
    #dbg_declare(ptr %16, !123, !DIExpression(), !124)
  store i64 %4, ptr %17, align 8
    #dbg_declare(ptr %17, !125, !DIExpression(), !126)
  store i64 %5, ptr %18, align 8
    #dbg_declare(ptr %18, !127, !DIExpression(), !128)
  store i64 %6, ptr %19, align 8
    #dbg_declare(ptr %19, !129, !DIExpression(), !130)
  store i64 %7, ptr %20, align 8
    #dbg_declare(ptr %20, !131, !DIExpression(), !132)
  store i64 %8, ptr %21, align 8
    #dbg_declare(ptr %21, !133, !DIExpression(), !134)
  store i64 %9, ptr %22, align 8
    #dbg_declare(ptr %22, !135, !DIExpression(), !136)
  store i64 %10, ptr %23, align 8
    #dbg_declare(ptr %23, !137, !DIExpression(), !138)
  store i64 %11, ptr %24, align 8
    #dbg_declare(ptr %24, !139, !DIExpression(), !140)
  %25 = load i64, ptr %13, align 8, !dbg !141
  %26 = load i64, ptr %14, align 8, !dbg !142
  %27 = sub nsw i64 %25, %26, !dbg !143
  %28 = load i64, ptr %15, align 8, !dbg !144
  %29 = add nsw i64 %27, %28, !dbg !145
  %30 = load i64, ptr %16, align 8, !dbg !146
  %31 = sub nsw i64 %29, %30, !dbg !147
  %32 = load i64, ptr %17, align 8, !dbg !148
  %33 = add nsw i64 %31, %32, !dbg !149
  %34 = load i64, ptr %18, align 8, !dbg !150
  %35 = sub nsw i64 %33, %34, !dbg !151
  %36 = load i64, ptr %19, align 8, !dbg !152
  %37 = add nsw i64 %35, %36, !dbg !153
  %38 = load i64, ptr %20, align 8, !dbg !154
  %39 = sub nsw i64 %37, %38, !dbg !155
  %40 = load i64, ptr %21, align 8, !dbg !156
  %41 = add nsw i64 %39, %40, !dbg !157
  %42 = load i64, ptr %22, align 8, !dbg !158
  %43 = sub nsw i64 %41, %42, !dbg !159
  %44 = load i64, ptr %23, align 8, !dbg !160
  %45 = add nsw i64 %43, %44, !dbg !161
  %46 = load i64, ptr %24, align 8, !dbg !162
  %47 = mul nsw i64 %46, 3, !dbg !163
  %48 = sub nsw i64 %45, %47, !dbg !164
  ret i64 %48, !dbg !165
}

; Function Attrs: noinline nounwind uwtable
define dso_local float @floats10(float noundef %0, float noundef %1, float noundef %2, float noundef %3, float noundef %4, float noundef %5, float noundef %6, float noundef %7, float noundef %8, float noundef %9) #0 !dbg !166 {
  %11 = alloca float, align 4
  %12 = alloca float, align 4
  %13 = alloca float, align 4
  %14 = alloca float, align 4
  %15 = alloca float, align 4
  %16 = alloca float, align 4
  %17 = alloca float, align 4
  %18 = alloca float, align 4
  %19 = alloca float, align 4
  %20 = alloca float, align 4
  store float %0, ptr %11, align 4
    #dbg_declare(ptr %11, !169, !DIExpression(), !170)
  store float %1, ptr %12, align 4
    #dbg_declare(ptr %12, !171, !DIExpression(), !172)
  store float %2, ptr %13, align 4
    #dbg_declare(ptr %13, !173, !DIExpression(), !174)
  store float %3, ptr %14, align 4
    #dbg_declare(ptr %14, !175, !DIExpression(), !176)
  store float %4, ptr %15, align 4
    #dbg_declare(ptr %15, !177, !DIExpression(), !178)
  store float %5, ptr %16, align 4
    #dbg_declare(ptr %16, !179, !DIExpression(), !180)
  store float %6, ptr %17, align 4
    #dbg_declare(ptr %17, !181, !DIExpression(), !182)
  store float %7, ptr %18, align 4
    #dbg_declare(ptr %18, !183, !DIExpression(), !184)
  store float %8, ptr %19, align 4
    #dbg_declare(ptr %19, !185, !DIExpression(), !186)
  store float %9, ptr %20, align 4
    #dbg_declare(ptr %20, !187, !DIExpression(), !188)
  %21 = load float, ptr %11, align 4, !dbg !189
  %22 = load float, ptr %12, align 4, !dbg !190
  %23 = fadd float %21, %22, !dbg !191
  %24 = load float, ptr %13, align 4, !dbg !192
  %25 = fsub float %23, %24, !dbg !193
  %26 = load float, ptr %14, align 4, !dbg !194
  %27 = fadd float %25, %26, !dbg !195
  %28 = load float, ptr %15, align 4, !dbg !196
  %29 = fsub float %27, %28, !dbg !197
  %30 = load float, ptr %16, align 4, !dbg !198
  %31 = fadd float %29, %30, !dbg !199
  %32 = load float, ptr %17, align 4, !dbg !200
  %33 = fsub float %31, %32, !dbg !201
  %34 = load float, ptr %18, align 4, !dbg !202
  %35 = fadd float %33, %34, !dbg !203
  %36 = load float, ptr %19, align 4, !dbg !204
  %37 = fsub float %35, %36, !dbg !205
  %38 = load float, ptr %20, align 4, !dbg !206
  %39 = call float @llvm.fmuladd.f32(float %38, float 5.000000e-01, float %37), !dbg !207
  ret float %39, !dbg !208
}

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #1

; Function Attrs: noinline nounwind uwtable
define dso_local zeroext i8 @small_args(i8 noundef zeroext %0, i8 noundef signext %1, i16 noundef zeroext %2, i16 noundef signext %3, i1 noundef zeroext %4) #0 !dbg !209 {
  %6 = alloca i8, align 1
  %7 = alloca i8, align 1
  %8 = alloca i16, align 2
  %9 = alloca i16, align 2
  %10 = alloca i8, align 1
  store i8 %0, ptr %6, align 1
    #dbg_declare(ptr %6, !215, !DIExpression(), !216)
  store i8 %1, ptr %7, align 1
    #dbg_declare(ptr %7, !217, !DIExpression(), !218)
  store i16 %2, ptr %8, align 2
    #dbg_declare(ptr %8, !219, !DIExpression(), !220)
  store i16 %3, ptr %9, align 2
    #dbg_declare(ptr %9, !221, !DIExpression(), !222)
  %11 = zext i1 %4 to i8
  store i8 %11, ptr %10, align 1
    #dbg_declare(ptr %10, !223, !DIExpression(), !224)
  %12 = load i8, ptr %6, align 1, !dbg !225
  %13 = zext i8 %12 to i32, !dbg !225
  %14 = load i8, ptr %7, align 1, !dbg !226
  %15 = sext i8 %14 to i32, !dbg !226
  %16 = add nsw i32 %13, %15, !dbg !227
  %17 = load i16, ptr %8, align 2, !dbg !228
  %18 = zext i16 %17 to i32, !dbg !228
  %19 = add nsw i32 %16, %18, !dbg !229
  %20 = load i16, ptr %9, align 2, !dbg !230
  %21 = sext i16 %20 to i32, !dbg !230
  %22 = add nsw i32 %19, %21, !dbg !231
  %23 = load i8, ptr %10, align 1, !dbg !232
  %24 = icmp ne i8 %23, 0, !dbg !232
  %25 = zext i1 %24 to i32, !dbg !232
  %26 = add nsw i32 %22, %25, !dbg !233
  %27 = trunc i32 %26 to i8, !dbg !234
  ret i8 %27, !dbg !235
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!4, !5, !6, !7, !8, !9}
!llvm.ident = !{!10}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/function/src/abi/many_args.c", directory: ".", checksumkind: CSK_MD5, checksum: "3551495d77f1063c10b66103bab390de")
!2 = !{!3}
!3 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!4 = !{i32 7, !"Dwarf Version", i32 5}
!5 = !{i32 2, !"Debug Info Version", i32 3}
!6 = !{i32 8, !"PIC Level", i32 2}
!7 = !{i32 7, !"PIE Level", i32 2}
!8 = !{i32 7, !"uwtable", i32 2}
!9 = !{i32 7, !"frame-pointer", i32 2}
!10 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!11 = distinct !DISubprogram(name: "mixed20", scope: !1, file: !1, line: 1, type: !12, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !20)
!12 = !DISubroutineType(types: !13)
!13 = !{!14, !15, !14, !16, !17, !18, !14, !19, !17, !15, !14, !18, !17, !15, !14, !16, !14, !18, !17, !15, !14}
!14 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!15 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!16 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!17 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!18 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!19 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "a", arg: 1, scope: !11, file: !1, line: 1, type: !15)
!22 = !DILocation(line: 1, column: 20, scope: !11)
!23 = !DILocalVariable(name: "b", arg: 2, scope: !11, file: !1, line: 1, type: !14)
!24 = !DILocation(line: 1, column: 30, scope: !11)
!25 = !DILocalVariable(name: "c", arg: 3, scope: !11, file: !1, line: 1, type: !16)
!26 = !DILocation(line: 1, column: 38, scope: !11)
!27 = !DILocalVariable(name: "d", arg: 4, scope: !11, file: !1, line: 1, type: !17)
!28 = !DILocation(line: 1, column: 47, scope: !11)
!29 = !DILocalVariable(name: "e", arg: 5, scope: !11, file: !1, line: 1, type: !18)
!30 = !DILocation(line: 1, column: 55, scope: !11)
!31 = !DILocalVariable(name: "f", arg: 6, scope: !11, file: !1, line: 1, type: !14)
!32 = !DILocation(line: 1, column: 65, scope: !11)
!33 = !DILocalVariable(name: "g", arg: 7, scope: !11, file: !1, line: 1, type: !19)
!34 = !DILocation(line: 1, column: 74, scope: !11)
!35 = !DILocalVariable(name: "h", arg: 8, scope: !11, file: !1, line: 1, type: !17)
!36 = !DILocation(line: 1, column: 83, scope: !11)
!37 = !DILocalVariable(name: "i", arg: 9, scope: !11, file: !1, line: 1, type: !15)
!38 = !DILocation(line: 1, column: 90, scope: !11)
!39 = !DILocalVariable(name: "j", arg: 10, scope: !11, file: !1, line: 1, type: !14)
!40 = !DILocation(line: 1, column: 100, scope: !11)
!41 = !DILocalVariable(name: "k", arg: 11, scope: !11, file: !1, line: 2, type: !18)
!42 = !DILocation(line: 2, column: 21, scope: !11)
!43 = !DILocalVariable(name: "l", arg: 12, scope: !11, file: !1, line: 2, type: !17)
!44 = !DILocation(line: 2, column: 30, scope: !11)
!45 = !DILocalVariable(name: "m", arg: 13, scope: !11, file: !1, line: 2, type: !15)
!46 = !DILocation(line: 2, column: 37, scope: !11)
!47 = !DILocalVariable(name: "n", arg: 14, scope: !11, file: !1, line: 2, type: !14)
!48 = !DILocation(line: 2, column: 47, scope: !11)
!49 = !DILocalVariable(name: "o", arg: 15, scope: !11, file: !1, line: 2, type: !16)
!50 = !DILocation(line: 2, column: 55, scope: !11)
!51 = !DILocalVariable(name: "p", arg: 16, scope: !11, file: !1, line: 2, type: !14)
!52 = !DILocation(line: 2, column: 65, scope: !11)
!53 = !DILocalVariable(name: "q", arg: 17, scope: !11, file: !1, line: 2, type: !18)
!54 = !DILocation(line: 2, column: 73, scope: !11)
!55 = !DILocalVariable(name: "r", arg: 18, scope: !11, file: !1, line: 2, type: !17)
!56 = !DILocation(line: 2, column: 82, scope: !11)
!57 = !DILocalVariable(name: "s", arg: 19, scope: !11, file: !1, line: 2, type: !15)
!58 = !DILocation(line: 2, column: 89, scope: !11)
!59 = !DILocalVariable(name: "t", arg: 20, scope: !11, file: !1, line: 2, type: !14)
!60 = !DILocation(line: 2, column: 99, scope: !11)
!61 = !DILocation(line: 3, column: 10, scope: !11)
!62 = !DILocation(line: 3, column: 14, scope: !11)
!63 = !DILocation(line: 3, column: 12, scope: !11)
!64 = !DILocation(line: 3, column: 22, scope: !11)
!65 = !DILocation(line: 3, column: 24, scope: !11)
!66 = !DILocation(line: 3, column: 20, scope: !11)
!67 = !DILocation(line: 3, column: 30, scope: !11)
!68 = !DILocation(line: 3, column: 32, scope: !11)
!69 = !DILocation(line: 3, column: 28, scope: !11)
!70 = !DILocation(line: 3, column: 38, scope: !11)
!71 = !DILocation(line: 3, column: 40, scope: !11)
!72 = !DILocation(line: 3, column: 36, scope: !11)
!73 = !DILocation(line: 3, column: 46, scope: !11)
!74 = !DILocation(line: 3, column: 44, scope: !11)
!75 = !DILocation(line: 3, column: 54, scope: !11)
!76 = !DILocation(line: 3, column: 56, scope: !11)
!77 = !DILocation(line: 3, column: 52, scope: !11)
!78 = !DILocation(line: 3, column: 62, scope: !11)
!79 = !DILocation(line: 3, column: 64, scope: !11)
!80 = !DILocation(line: 3, column: 60, scope: !11)
!81 = !DILocation(line: 3, column: 70, scope: !11)
!82 = !DILocation(line: 3, column: 72, scope: !11)
!83 = !DILocation(line: 3, column: 68, scope: !11)
!84 = !DILocation(line: 3, column: 78, scope: !11)
!85 = !DILocation(line: 3, column: 76, scope: !11)
!86 = !DILocation(line: 3, column: 87, scope: !11)
!87 = !DILocation(line: 3, column: 89, scope: !11)
!88 = !DILocation(line: 3, column: 85, scope: !11)
!89 = !DILocation(line: 3, column: 96, scope: !11)
!90 = !DILocation(line: 3, column: 98, scope: !11)
!91 = !DILocation(line: 3, column: 94, scope: !11)
!92 = !DILocation(line: 3, column: 105, scope: !11)
!93 = !DILocation(line: 3, column: 107, scope: !11)
!94 = !DILocation(line: 3, column: 103, scope: !11)
!95 = !DILocation(line: 4, column: 10, scope: !11)
!96 = !DILocation(line: 3, column: 112, scope: !11)
!97 = !DILocation(line: 4, column: 19, scope: !11)
!98 = !DILocation(line: 4, column: 21, scope: !11)
!99 = !DILocation(line: 4, column: 17, scope: !11)
!100 = !DILocation(line: 4, column: 28, scope: !11)
!101 = !DILocation(line: 4, column: 26, scope: !11)
!102 = !DILocation(line: 4, column: 37, scope: !11)
!103 = !DILocation(line: 4, column: 39, scope: !11)
!104 = !DILocation(line: 4, column: 35, scope: !11)
!105 = !DILocation(line: 4, column: 46, scope: !11)
!106 = !DILocation(line: 4, column: 48, scope: !11)
!107 = !DILocation(line: 4, column: 44, scope: !11)
!108 = !DILocation(line: 4, column: 55, scope: !11)
!109 = !DILocation(line: 4, column: 57, scope: !11)
!110 = !DILocation(line: 4, column: 53, scope: !11)
!111 = !DILocation(line: 4, column: 64, scope: !11)
!112 = !DILocation(line: 4, column: 62, scope: !11)
!113 = !DILocation(line: 3, column: 3, scope: !11)
!114 = distinct !DISubprogram(name: "ints12", scope: !1, file: !1, line: 6, type: !115, scopeLine: 6, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !20)
!115 = !DISubroutineType(types: !116)
!116 = !{!18, !18, !18, !18, !18, !18, !18, !18, !18, !18, !18, !18, !18}
!117 = !DILocalVariable(name: "a", arg: 1, scope: !114, file: !1, line: 6, type: !18)
!118 = !DILocation(line: 6, column: 18, scope: !114)
!119 = !DILocalVariable(name: "b", arg: 2, scope: !114, file: !1, line: 6, type: !18)
!120 = !DILocation(line: 6, column: 26, scope: !114)
!121 = !DILocalVariable(name: "c", arg: 3, scope: !114, file: !1, line: 6, type: !18)
!122 = !DILocation(line: 6, column: 34, scope: !114)
!123 = !DILocalVariable(name: "d", arg: 4, scope: !114, file: !1, line: 6, type: !18)
!124 = !DILocation(line: 6, column: 42, scope: !114)
!125 = !DILocalVariable(name: "e", arg: 5, scope: !114, file: !1, line: 6, type: !18)
!126 = !DILocation(line: 6, column: 50, scope: !114)
!127 = !DILocalVariable(name: "f", arg: 6, scope: !114, file: !1, line: 6, type: !18)
!128 = !DILocation(line: 6, column: 58, scope: !114)
!129 = !DILocalVariable(name: "g", arg: 7, scope: !114, file: !1, line: 6, type: !18)
!130 = !DILocation(line: 6, column: 66, scope: !114)
!131 = !DILocalVariable(name: "h", arg: 8, scope: !114, file: !1, line: 6, type: !18)
!132 = !DILocation(line: 6, column: 74, scope: !114)
!133 = !DILocalVariable(name: "i", arg: 9, scope: !114, file: !1, line: 6, type: !18)
!134 = !DILocation(line: 6, column: 82, scope: !114)
!135 = !DILocalVariable(name: "j", arg: 10, scope: !114, file: !1, line: 6, type: !18)
!136 = !DILocation(line: 6, column: 90, scope: !114)
!137 = !DILocalVariable(name: "k", arg: 11, scope: !114, file: !1, line: 6, type: !18)
!138 = !DILocation(line: 6, column: 98, scope: !114)
!139 = !DILocalVariable(name: "l", arg: 12, scope: !114, file: !1, line: 6, type: !18)
!140 = !DILocation(line: 6, column: 106, scope: !114)
!141 = !DILocation(line: 7, column: 10, scope: !114)
!142 = !DILocation(line: 7, column: 14, scope: !114)
!143 = !DILocation(line: 7, column: 12, scope: !114)
!144 = !DILocation(line: 7, column: 18, scope: !114)
!145 = !DILocation(line: 7, column: 16, scope: !114)
!146 = !DILocation(line: 7, column: 22, scope: !114)
!147 = !DILocation(line: 7, column: 20, scope: !114)
!148 = !DILocation(line: 7, column: 26, scope: !114)
!149 = !DILocation(line: 7, column: 24, scope: !114)
!150 = !DILocation(line: 7, column: 30, scope: !114)
!151 = !DILocation(line: 7, column: 28, scope: !114)
!152 = !DILocation(line: 7, column: 34, scope: !114)
!153 = !DILocation(line: 7, column: 32, scope: !114)
!154 = !DILocation(line: 7, column: 38, scope: !114)
!155 = !DILocation(line: 7, column: 36, scope: !114)
!156 = !DILocation(line: 7, column: 42, scope: !114)
!157 = !DILocation(line: 7, column: 40, scope: !114)
!158 = !DILocation(line: 7, column: 46, scope: !114)
!159 = !DILocation(line: 7, column: 44, scope: !114)
!160 = !DILocation(line: 7, column: 50, scope: !114)
!161 = !DILocation(line: 7, column: 48, scope: !114)
!162 = !DILocation(line: 7, column: 54, scope: !114)
!163 = !DILocation(line: 7, column: 56, scope: !114)
!164 = !DILocation(line: 7, column: 52, scope: !114)
!165 = !DILocation(line: 7, column: 3, scope: !114)
!166 = distinct !DISubprogram(name: "floats10", scope: !1, file: !1, line: 9, type: !167, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !20)
!167 = !DISubroutineType(types: !168)
!168 = !{!17, !17, !17, !17, !17, !17, !17, !17, !17, !17, !17}
!169 = !DILocalVariable(name: "a", arg: 1, scope: !166, file: !1, line: 9, type: !17)
!170 = !DILocation(line: 9, column: 22, scope: !166)
!171 = !DILocalVariable(name: "b", arg: 2, scope: !166, file: !1, line: 9, type: !17)
!172 = !DILocation(line: 9, column: 31, scope: !166)
!173 = !DILocalVariable(name: "c", arg: 3, scope: !166, file: !1, line: 9, type: !17)
!174 = !DILocation(line: 9, column: 40, scope: !166)
!175 = !DILocalVariable(name: "d", arg: 4, scope: !166, file: !1, line: 9, type: !17)
!176 = !DILocation(line: 9, column: 49, scope: !166)
!177 = !DILocalVariable(name: "e", arg: 5, scope: !166, file: !1, line: 9, type: !17)
!178 = !DILocation(line: 9, column: 58, scope: !166)
!179 = !DILocalVariable(name: "f", arg: 6, scope: !166, file: !1, line: 9, type: !17)
!180 = !DILocation(line: 9, column: 67, scope: !166)
!181 = !DILocalVariable(name: "g", arg: 7, scope: !166, file: !1, line: 9, type: !17)
!182 = !DILocation(line: 9, column: 76, scope: !166)
!183 = !DILocalVariable(name: "h", arg: 8, scope: !166, file: !1, line: 9, type: !17)
!184 = !DILocation(line: 9, column: 85, scope: !166)
!185 = !DILocalVariable(name: "i", arg: 9, scope: !166, file: !1, line: 9, type: !17)
!186 = !DILocation(line: 9, column: 94, scope: !166)
!187 = !DILocalVariable(name: "j", arg: 10, scope: !166, file: !1, line: 9, type: !17)
!188 = !DILocation(line: 9, column: 103, scope: !166)
!189 = !DILocation(line: 10, column: 10, scope: !166)
!190 = !DILocation(line: 10, column: 14, scope: !166)
!191 = !DILocation(line: 10, column: 12, scope: !166)
!192 = !DILocation(line: 10, column: 18, scope: !166)
!193 = !DILocation(line: 10, column: 16, scope: !166)
!194 = !DILocation(line: 10, column: 22, scope: !166)
!195 = !DILocation(line: 10, column: 20, scope: !166)
!196 = !DILocation(line: 10, column: 26, scope: !166)
!197 = !DILocation(line: 10, column: 24, scope: !166)
!198 = !DILocation(line: 10, column: 30, scope: !166)
!199 = !DILocation(line: 10, column: 28, scope: !166)
!200 = !DILocation(line: 10, column: 34, scope: !166)
!201 = !DILocation(line: 10, column: 32, scope: !166)
!202 = !DILocation(line: 10, column: 38, scope: !166)
!203 = !DILocation(line: 10, column: 36, scope: !166)
!204 = !DILocation(line: 10, column: 42, scope: !166)
!205 = !DILocation(line: 10, column: 40, scope: !166)
!206 = !DILocation(line: 10, column: 46, scope: !166)
!207 = !DILocation(line: 10, column: 44, scope: !166)
!208 = !DILocation(line: 10, column: 3, scope: !166)
!209 = distinct !DISubprogram(name: "small_args", scope: !1, file: !1, line: 12, type: !210, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !20)
!210 = !DISubroutineType(types: !211)
!211 = !{!3, !3, !212, !213, !19, !214}
!212 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!213 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!214 = !DIBasicType(name: "_Bool", size: 8, encoding: DW_ATE_boolean)
!215 = !DILocalVariable(name: "a", arg: 1, scope: !209, file: !1, line: 12, type: !3)
!216 = !DILocation(line: 12, column: 40, scope: !209)
!217 = !DILocalVariable(name: "b", arg: 2, scope: !209, file: !1, line: 12, type: !212)
!218 = !DILocation(line: 12, column: 55, scope: !209)
!219 = !DILocalVariable(name: "c", arg: 3, scope: !209, file: !1, line: 12, type: !213)
!220 = !DILocation(line: 12, column: 73, scope: !209)
!221 = !DILocalVariable(name: "d", arg: 4, scope: !209, file: !1, line: 12, type: !19)
!222 = !DILocation(line: 12, column: 82, scope: !209)
!223 = !DILocalVariable(name: "e", arg: 5, scope: !209, file: !1, line: 12, type: !214)
!224 = !DILocation(line: 12, column: 91, scope: !209)
!225 = !DILocation(line: 13, column: 26, scope: !209)
!226 = !DILocation(line: 13, column: 30, scope: !209)
!227 = !DILocation(line: 13, column: 28, scope: !209)
!228 = !DILocation(line: 13, column: 34, scope: !209)
!229 = !DILocation(line: 13, column: 32, scope: !209)
!230 = !DILocation(line: 13, column: 38, scope: !209)
!231 = !DILocation(line: 13, column: 36, scope: !209)
!232 = !DILocation(line: 13, column: 42, scope: !209)
!233 = !DILocation(line: 13, column: 40, scope: !209)
!234 = !DILocation(line: 13, column: 10, scope: !209)
!235 = !DILocation(line: 13, column: 3, scope: !209)
