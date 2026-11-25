; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/pi.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/pi.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/pi.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [16 x i8] c"Starting PI...\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [45 x i8] c" x = %9.6f    y = %12.2f  low = %8d j = %7d\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [37 x i8] c"Pi = %9.6f ztot = %12.2f itot = %8d\0A\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local void @myadd(ptr noundef %0, ptr noundef %1) #0 !dbg !30 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !35, !DIExpression(), !36)
  store ptr %1, ptr %4, align 8
    #dbg_declare(ptr %4, !37, !DIExpression(), !38)
  %5 = load ptr, ptr %3, align 8, !dbg !39
  %6 = load float, ptr %5, align 4, !dbg !40
  %7 = load ptr, ptr %4, align 8, !dbg !41
  %8 = load float, ptr %7, align 4, !dbg !42
  %9 = fadd float %6, %8, !dbg !43
  %10 = load ptr, ptr %3, align 8, !dbg !44
  store float %9, ptr %10, align 4, !dbg !45
  ret void, !dbg !46
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !47 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca float, align 4
  %7 = alloca float, align 4
  %8 = alloca float, align 4
  %9 = alloca float, align 4
  %10 = alloca float, align 4
  %11 = alloca float, align 4
  %12 = alloca float, align 4
  %13 = alloca float, align 4
  %14 = alloca float, align 4
  %15 = alloca i64, align 8
  %16 = alloca i64, align 8
  %17 = alloca i64, align 8
  %18 = alloca i64, align 8
  %19 = alloca i64, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !52, !DIExpression(), !53)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !54, !DIExpression(), !55)
    #dbg_declare(ptr %6, !56, !DIExpression(), !57)
    #dbg_declare(ptr %7, !58, !DIExpression(), !59)
    #dbg_declare(ptr %8, !60, !DIExpression(), !61)
    #dbg_declare(ptr %9, !62, !DIExpression(), !63)
    #dbg_declare(ptr %10, !64, !DIExpression(), !65)
    #dbg_declare(ptr %11, !66, !DIExpression(), !67)
    #dbg_declare(ptr %12, !68, !DIExpression(), !69)
    #dbg_declare(ptr %13, !70, !DIExpression(), !71)
    #dbg_declare(ptr %14, !72, !DIExpression(), !73)
    #dbg_declare(ptr %15, !74, !DIExpression(), !75)
    #dbg_declare(ptr %16, !76, !DIExpression(), !77)
    #dbg_declare(ptr %17, !78, !DIExpression(), !79)
    #dbg_declare(ptr %18, !80, !DIExpression(), !81)
    #dbg_declare(ptr %19, !82, !DIExpression(), !83)
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !84
  store float 0.000000e+00, ptr %6, align 4, !dbg !85
  store i64 1, ptr %15, align 8, !dbg !86
  store i64 1907, ptr %16, align 8, !dbg !87
  store float 5.813000e+03, ptr %7, align 4, !dbg !88
  store float 1.307000e+03, ptr %8, align 4, !dbg !89
  store float 5.471000e+03, ptr %9, align 4, !dbg !90
  store i64 40000000, ptr %17, align 8, !dbg !91
  store i64 1, ptr %18, align 8, !dbg !92
  br label %21, !dbg !94

21:                                               ; preds = %66, %2
  %22 = load i64, ptr %18, align 8, !dbg !95
  %23 = load i64, ptr %17, align 8, !dbg !97
  %24 = icmp sle i64 %22, %23, !dbg !98
  br i1 %24, label %25, label %69, !dbg !99

25:                                               ; preds = %21
  %26 = load i64, ptr %16, align 8, !dbg !100
  %27 = mul nsw i64 27611, %26, !dbg !102
  store i64 %27, ptr %19, align 8, !dbg !103
  %28 = load i64, ptr %19, align 8, !dbg !104
  %29 = load i64, ptr %19, align 8, !dbg !105
  %30 = sdiv i64 %29, 74383, !dbg !106
  %31 = mul nsw i64 74383, %30, !dbg !107
  %32 = sub nsw i64 %28, %31, !dbg !108
  store i64 %32, ptr %16, align 8, !dbg !109
  %33 = load i64, ptr %16, align 8, !dbg !110
  %34 = sitofp i64 %33 to float, !dbg !111
  %35 = fpext float %34 to double, !dbg !111
  %36 = fdiv double %35, 7.438300e+04, !dbg !112
  %37 = fptrunc double %36 to float, !dbg !111
  store float %37, ptr %10, align 4, !dbg !113
  %38 = load float, ptr %8, align 4, !dbg !114
  %39 = load float, ptr %7, align 4, !dbg !115
  %40 = fmul float %38, %39, !dbg !116
  store float %40, ptr %14, align 4, !dbg !117
  %41 = load float, ptr %14, align 4, !dbg !118
  %42 = load float, ptr %9, align 4, !dbg !119
  %43 = load float, ptr %14, align 4, !dbg !120
  %44 = load float, ptr %9, align 4, !dbg !121
  %45 = fdiv float %43, %44, !dbg !122
  %46 = fptosi float %45 to i64, !dbg !123
  %47 = sitofp i64 %46 to float, !dbg !123
  %48 = fneg float %42, !dbg !124
  %49 = call float @llvm.fmuladd.f32(float %48, float %47, float %41), !dbg !124
  store float %49, ptr %7, align 4, !dbg !125
  %50 = load float, ptr %7, align 4, !dbg !126
  %51 = load float, ptr %9, align 4, !dbg !127
  %52 = fdiv float %50, %51, !dbg !128
  store float %52, ptr %11, align 4, !dbg !129
  %53 = load float, ptr %10, align 4, !dbg !130
  %54 = load float, ptr %10, align 4, !dbg !131
  %55 = load float, ptr %11, align 4, !dbg !132
  %56 = load float, ptr %11, align 4, !dbg !133
  %57 = fmul float %55, %56, !dbg !134
  %58 = call float @llvm.fmuladd.f32(float %53, float %54, float %57), !dbg !135
  store float %58, ptr %12, align 4, !dbg !136
  call void @myadd(ptr noundef %6, ptr noundef %12), !dbg !137
  %59 = load float, ptr %12, align 4, !dbg !138
  %60 = fpext float %59 to double, !dbg !138
  %61 = fcmp ole double %60, 1.000000e+00, !dbg !140
  br i1 %61, label %62, label %65, !dbg !140

62:                                               ; preds = %25
  %63 = load i64, ptr %15, align 8, !dbg !141
  %64 = add nsw i64 %63, 1, !dbg !143
  store i64 %64, ptr %15, align 8, !dbg !144
  br label %65, !dbg !145

65:                                               ; preds = %62, %25
  br label %66, !dbg !146

66:                                               ; preds = %65
  %67 = load i64, ptr %18, align 8, !dbg !147
  %68 = add nsw i64 %67, 1, !dbg !147
  store i64 %68, ptr %18, align 8, !dbg !147
  br label %21, !dbg !148, !llvm.loop !149

69:                                               ; preds = %21
  %70 = load float, ptr %10, align 4, !dbg !152
  %71 = fpext float %70 to double, !dbg !152
  %72 = load float, ptr %11, align 4, !dbg !153
  %73 = fpext float %72 to double, !dbg !153
  %74 = load i64, ptr %15, align 8, !dbg !154
  %75 = trunc i64 %74 to i32, !dbg !155
  %76 = load i64, ptr %18, align 8, !dbg !156
  %77 = trunc i64 %76 to i32, !dbg !157
  %78 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %71, double noundef %73, i32 noundef %75, i32 noundef %77), !dbg !158
  %79 = load i64, ptr %15, align 8, !dbg !159
  %80 = sitofp i64 %79 to float, !dbg !160
  %81 = fpext float %80 to double, !dbg !160
  %82 = fmul double 4.000000e+00, %81, !dbg !161
  %83 = load i64, ptr %17, align 8, !dbg !162
  %84 = sitofp i64 %83 to float, !dbg !163
  %85 = fpext float %84 to double, !dbg !163
  %86 = fdiv double %82, %85, !dbg !164
  %87 = fptrunc double %86 to float, !dbg !165
  store float %87, ptr %13, align 4, !dbg !166
  %88 = load float, ptr %13, align 4, !dbg !167
  %89 = fpext float %88 to double, !dbg !167
  %90 = load float, ptr %6, align 4, !dbg !168
  %91 = fpext float %90 to double, !dbg !168
  %92 = fmul double %91, 0.000000e+00, !dbg !169
  %93 = load i64, ptr %17, align 8, !dbg !170
  %94 = trunc i64 %93 to i32, !dbg !171
  %95 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %89, double noundef %92, i32 noundef %94), !dbg !172
  ret i32 0, !dbg !173
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!23, !24, !25, !26, !27, !28}
!llvm.ident = !{!29}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 25, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/pi.c", directory: ".", checksumkind: CSK_MD5, checksum: "7cd55bf5823c463020caad2e14162304")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 16)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 60, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 360, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 45)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 62, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 296, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 37)
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !18, globals: !22, splitDebugInlining: false, nameTableKind: None)
!18 = !{!19, !20, !21}
!19 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!20 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!21 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!22 = !{!0, !7, !12}
!23 = !{i32 7, !"Dwarf Version", i32 5}
!24 = !{i32 2, !"Debug Info Version", i32 3}
!25 = !{i32 8, !"PIC Level", i32 2}
!26 = !{i32 7, !"PIE Level", i32 2}
!27 = !{i32 7, !"uwtable", i32 2}
!28 = !{i32 7, !"frame-pointer", i32 2}
!29 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!30 = distinct !DISubprogram(name: "myadd", scope: !2, file: !2, line: 12, type: !31, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !17, retainedNodes: !34)
!31 = !DISubroutineType(types: !32)
!32 = !{null, !33, !33}
!33 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !20, size: 64)
!34 = !{}
!35 = !DILocalVariable(name: "sum", arg: 1, scope: !30, file: !2, line: 12, type: !33)
!36 = !DILocation(line: 12, column: 19, scope: !30)
!37 = !DILocalVariable(name: "addend", arg: 2, scope: !30, file: !2, line: 12, type: !33)
!38 = !DILocation(line: 12, column: 30, scope: !30)
!39 = !DILocation(line: 17, column: 15, scope: !30)
!40 = !DILocation(line: 17, column: 14, scope: !30)
!41 = !DILocation(line: 17, column: 22, scope: !30)
!42 = !DILocation(line: 17, column: 21, scope: !30)
!43 = !DILocation(line: 17, column: 19, scope: !30)
!44 = !DILocation(line: 17, column: 8, scope: !30)
!45 = !DILocation(line: 17, column: 12, scope: !30)
!46 = !DILocation(line: 18, column: 1, scope: !30)
!47 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 21, type: !48, scopeLine: 21, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !17, retainedNodes: !34)
!48 = !DISubroutineType(types: !49)
!49 = !{!21, !21, !50}
!50 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !51, size: 64)
!51 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!52 = !DILocalVariable(name: "argc", arg: 1, scope: !47, file: !2, line: 21, type: !21)
!53 = !DILocation(line: 21, column: 14, scope: !47)
!54 = !DILocalVariable(name: "argv", arg: 2, scope: !47, file: !2, line: 21, type: !50)
!55 = !DILocation(line: 21, column: 26, scope: !47)
!56 = !DILocalVariable(name: "ztot", scope: !47, file: !2, line: 22, type: !20)
!57 = !DILocation(line: 22, column: 10, scope: !47)
!58 = !DILocalVariable(name: "yran", scope: !47, file: !2, line: 22, type: !20)
!59 = !DILocation(line: 22, column: 16, scope: !47)
!60 = !DILocalVariable(name: "ymult", scope: !47, file: !2, line: 22, type: !20)
!61 = !DILocation(line: 22, column: 22, scope: !47)
!62 = !DILocalVariable(name: "ymod", scope: !47, file: !2, line: 22, type: !20)
!63 = !DILocation(line: 22, column: 29, scope: !47)
!64 = !DILocalVariable(name: "x", scope: !47, file: !2, line: 22, type: !20)
!65 = !DILocation(line: 22, column: 35, scope: !47)
!66 = !DILocalVariable(name: "y", scope: !47, file: !2, line: 22, type: !20)
!67 = !DILocation(line: 22, column: 38, scope: !47)
!68 = !DILocalVariable(name: "z", scope: !47, file: !2, line: 22, type: !20)
!69 = !DILocation(line: 22, column: 41, scope: !47)
!70 = !DILocalVariable(name: "pi", scope: !47, file: !2, line: 22, type: !20)
!71 = !DILocation(line: 22, column: 44, scope: !47)
!72 = !DILocalVariable(name: "prod", scope: !47, file: !2, line: 22, type: !20)
!73 = !DILocation(line: 22, column: 48, scope: !47)
!74 = !DILocalVariable(name: "low", scope: !47, file: !2, line: 23, type: !19)
!75 = !DILocation(line: 23, column: 13, scope: !47)
!76 = !DILocalVariable(name: "ixran", scope: !47, file: !2, line: 23, type: !19)
!77 = !DILocation(line: 23, column: 18, scope: !47)
!78 = !DILocalVariable(name: "itot", scope: !47, file: !2, line: 23, type: !19)
!79 = !DILocation(line: 23, column: 25, scope: !47)
!80 = !DILocalVariable(name: "j", scope: !47, file: !2, line: 23, type: !19)
!81 = !DILocation(line: 23, column: 31, scope: !47)
!82 = !DILocalVariable(name: "iprod", scope: !47, file: !2, line: 23, type: !19)
!83 = !DILocation(line: 23, column: 34, scope: !47)
!84 = !DILocation(line: 25, column: 7, scope: !47)
!85 = !DILocation(line: 26, column: 12, scope: !47)
!86 = !DILocation(line: 27, column: 11, scope: !47)
!87 = !DILocation(line: 28, column: 13, scope: !47)
!88 = !DILocation(line: 29, column: 12, scope: !47)
!89 = !DILocation(line: 30, column: 13, scope: !47)
!90 = !DILocation(line: 31, column: 12, scope: !47)
!91 = !DILocation(line: 35, column: 12, scope: !47)
!92 = !DILocation(line: 38, column: 12, scope: !93)
!93 = distinct !DILexicalBlock(scope: !47, file: !2, line: 38, column: 7)
!94 = !DILocation(line: 38, column: 11, scope: !93)
!95 = !DILocation(line: 38, column: 16, scope: !96)
!96 = distinct !DILexicalBlock(scope: !93, file: !2, line: 38, column: 7)
!97 = !DILocation(line: 38, column: 19, scope: !96)
!98 = !DILocation(line: 38, column: 17, scope: !96)
!99 = !DILocation(line: 38, column: 7, scope: !93)
!100 = !DILocation(line: 48, column: 25, scope: !101)
!101 = distinct !DILexicalBlock(scope: !96, file: !2, line: 38, column: 30)
!102 = !DILocation(line: 48, column: 23, scope: !101)
!103 = !DILocation(line: 48, column: 15, scope: !101)
!104 = !DILocation(line: 49, column: 17, scope: !101)
!105 = !DILocation(line: 49, column: 42, scope: !101)
!106 = !DILocation(line: 49, column: 47, scope: !101)
!107 = !DILocation(line: 49, column: 30, scope: !101)
!108 = !DILocation(line: 49, column: 23, scope: !101)
!109 = !DILocation(line: 49, column: 15, scope: !101)
!110 = !DILocation(line: 50, column: 20, scope: !101)
!111 = !DILocation(line: 50, column: 13, scope: !101)
!112 = !DILocation(line: 50, column: 26, scope: !101)
!113 = !DILocation(line: 50, column: 11, scope: !101)
!114 = !DILocation(line: 51, column: 16, scope: !101)
!115 = !DILocation(line: 51, column: 24, scope: !101)
!116 = !DILocation(line: 51, column: 22, scope: !101)
!117 = !DILocation(line: 51, column: 14, scope: !101)
!118 = !DILocation(line: 52, column: 17, scope: !101)
!119 = !DILocation(line: 52, column: 24, scope: !101)
!120 = !DILocation(line: 52, column: 40, scope: !101)
!121 = !DILocation(line: 52, column: 45, scope: !101)
!122 = !DILocation(line: 52, column: 44, scope: !101)
!123 = !DILocation(line: 52, column: 29, scope: !101)
!124 = !DILocation(line: 52, column: 22, scope: !101)
!125 = !DILocation(line: 52, column: 14, scope: !101)
!126 = !DILocation(line: 53, column: 13, scope: !101)
!127 = !DILocation(line: 53, column: 20, scope: !101)
!128 = !DILocation(line: 53, column: 18, scope: !101)
!129 = !DILocation(line: 53, column: 11, scope: !101)
!130 = !DILocation(line: 54, column: 13, scope: !101)
!131 = !DILocation(line: 54, column: 15, scope: !101)
!132 = !DILocation(line: 54, column: 19, scope: !101)
!133 = !DILocation(line: 54, column: 21, scope: !101)
!134 = !DILocation(line: 54, column: 20, scope: !101)
!135 = !DILocation(line: 54, column: 17, scope: !101)
!136 = !DILocation(line: 54, column: 11, scope: !101)
!137 = !DILocation(line: 55, column: 9, scope: !101)
!138 = !DILocation(line: 56, column: 14, scope: !139)
!139 = distinct !DILexicalBlock(scope: !101, file: !2, line: 56, column: 14)
!140 = !DILocation(line: 56, column: 16, scope: !139)
!141 = !DILocation(line: 57, column: 17, scope: !142)
!142 = distinct !DILexicalBlock(scope: !139, file: !2, line: 56, column: 25)
!143 = !DILocation(line: 57, column: 21, scope: !142)
!144 = !DILocation(line: 57, column: 15, scope: !142)
!145 = !DILocation(line: 58, column: 9, scope: !142)
!146 = !DILocation(line: 59, column: 7, scope: !101)
!147 = !DILocation(line: 38, column: 26, scope: !96)
!148 = !DILocation(line: 38, column: 7, scope: !96)
!149 = distinct !{!149, !99, !150, !151}
!150 = !DILocation(line: 59, column: 7, scope: !93)
!151 = !{!"llvm.loop.mustprogress"}
!152 = !DILocation(line: 60, column: 62, scope: !47)
!153 = !DILocation(line: 60, column: 64, scope: !47)
!154 = !DILocation(line: 60, column: 71, scope: !47)
!155 = !DILocation(line: 60, column: 66, scope: !47)
!156 = !DILocation(line: 60, column: 80, scope: !47)
!157 = !DILocation(line: 60, column: 75, scope: !47)
!158 = !DILocation(line: 60, column: 7, scope: !47)
!159 = !DILocation(line: 61, column: 25, scope: !47)
!160 = !DILocation(line: 61, column: 18, scope: !47)
!161 = !DILocation(line: 61, column: 16, scope: !47)
!162 = !DILocation(line: 61, column: 36, scope: !47)
!163 = !DILocation(line: 61, column: 29, scope: !47)
!164 = !DILocation(line: 61, column: 28, scope: !47)
!165 = !DILocation(line: 61, column: 12, scope: !47)
!166 = !DILocation(line: 61, column: 10, scope: !47)
!167 = !DILocation(line: 62, column: 54, scope: !47)
!168 = !DILocation(line: 62, column: 57, scope: !47)
!169 = !DILocation(line: 62, column: 61, scope: !47)
!170 = !DILocation(line: 62, column: 71, scope: !47)
!171 = !DILocation(line: 62, column: 66, scope: !47)
!172 = !DILocation(line: 62, column: 7, scope: !47)
!173 = !DILocation(line: 63, column: 7, scope: !47)
