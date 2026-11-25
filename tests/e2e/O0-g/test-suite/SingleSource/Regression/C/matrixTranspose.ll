; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/matrixTranspose.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/matrixTranspose.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/matrixTranspose.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@A = dso_local global [2048 x float] zeroinitializer, align 16, !dbg !0
@.str = private unnamed_addr constant [23 x i8] c"Checksum before = %lf\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [23 x i8] c"Checksum  after = %lf\0A\00", align 1, !dbg !11

; Function Attrs: noinline nounwind uwtable
define dso_local void @complex_transpose(ptr noundef %0, ptr noundef %1, i32 noundef %2, i32 noundef %3, i32 noundef %4) #0 !dbg !25 {
  %6 = alloca ptr, align 8
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca float, align 4
  %14 = alloca float, align 4
  %15 = alloca float, align 4
  %16 = alloca float, align 4
  store ptr %0, ptr %6, align 8
    #dbg_declare(ptr %6, !31, !DIExpression(), !32)
  store ptr %1, ptr %7, align 8
    #dbg_declare(ptr %7, !33, !DIExpression(), !34)
  store i32 %2, ptr %8, align 4
    #dbg_declare(ptr %8, !35, !DIExpression(), !36)
  store i32 %3, ptr %9, align 4
    #dbg_declare(ptr %9, !37, !DIExpression(), !38)
  store i32 %4, ptr %10, align 4
    #dbg_declare(ptr %10, !39, !DIExpression(), !40)
    #dbg_declare(ptr %11, !41, !DIExpression(), !42)
    #dbg_declare(ptr %12, !43, !DIExpression(), !44)
  store i32 1, ptr %11, align 4, !dbg !45
  br label %17, !dbg !47

17:                                               ; preds = %119, %5
  %18 = load i32, ptr %11, align 4, !dbg !48
  %19 = load i32, ptr %8, align 4, !dbg !50
  %20 = icmp slt i32 %18, %19, !dbg !51
  br i1 %20, label %21, label %122, !dbg !52

21:                                               ; preds = %17
  store i32 0, ptr %12, align 4, !dbg !53
  br label %22, !dbg !56

22:                                               ; preds = %115, %21
  %23 = load i32, ptr %12, align 4, !dbg !57
  %24 = load i32, ptr %11, align 4, !dbg !59
  %25 = icmp slt i32 %23, %24, !dbg !60
  br i1 %25, label %26, label %118, !dbg !61

26:                                               ; preds = %22
    #dbg_declare(ptr %13, !62, !DIExpression(), !64)
    #dbg_declare(ptr %14, !65, !DIExpression(), !66)
    #dbg_declare(ptr %15, !67, !DIExpression(), !68)
    #dbg_declare(ptr %16, !69, !DIExpression(), !70)
  %27 = load ptr, ptr %6, align 8, !dbg !71
  %28 = load i32, ptr %11, align 4, !dbg !72
  %29 = load i32, ptr %9, align 4, !dbg !73
  %30 = mul nsw i32 %28, %29, !dbg !74
  %31 = load i32, ptr %12, align 4, !dbg !75
  %32 = load i32, ptr %10, align 4, !dbg !76
  %33 = mul nsw i32 %31, %32, !dbg !77
  %34 = add nsw i32 %30, %33, !dbg !78
  %35 = sext i32 %34 to i64, !dbg !71
  %36 = getelementptr inbounds float, ptr %27, i64 %35, !dbg !71
  %37 = load float, ptr %36, align 4, !dbg !71
  store float %37, ptr %13, align 4, !dbg !79
  %38 = load ptr, ptr %7, align 8, !dbg !80
  %39 = load i32, ptr %11, align 4, !dbg !81
  %40 = load i32, ptr %9, align 4, !dbg !82
  %41 = mul nsw i32 %39, %40, !dbg !83
  %42 = load i32, ptr %12, align 4, !dbg !84
  %43 = load i32, ptr %10, align 4, !dbg !85
  %44 = mul nsw i32 %42, %43, !dbg !86
  %45 = add nsw i32 %41, %44, !dbg !87
  %46 = sext i32 %45 to i64, !dbg !80
  %47 = getelementptr inbounds float, ptr %38, i64 %46, !dbg !80
  %48 = load float, ptr %47, align 4, !dbg !80
  store float %48, ptr %14, align 4, !dbg !88
  %49 = load ptr, ptr %6, align 8, !dbg !89
  %50 = load i32, ptr %12, align 4, !dbg !90
  %51 = load i32, ptr %9, align 4, !dbg !91
  %52 = mul nsw i32 %50, %51, !dbg !92
  %53 = load i32, ptr %11, align 4, !dbg !93
  %54 = load i32, ptr %10, align 4, !dbg !94
  %55 = mul nsw i32 %53, %54, !dbg !95
  %56 = add nsw i32 %52, %55, !dbg !96
  %57 = sext i32 %56 to i64, !dbg !89
  %58 = getelementptr inbounds float, ptr %49, i64 %57, !dbg !89
  %59 = load float, ptr %58, align 4, !dbg !89
  store float %59, ptr %15, align 4, !dbg !97
  %60 = load ptr, ptr %7, align 8, !dbg !98
  %61 = load i32, ptr %12, align 4, !dbg !99
  %62 = load i32, ptr %9, align 4, !dbg !100
  %63 = mul nsw i32 %61, %62, !dbg !101
  %64 = load i32, ptr %11, align 4, !dbg !102
  %65 = load i32, ptr %10, align 4, !dbg !103
  %66 = mul nsw i32 %64, %65, !dbg !104
  %67 = add nsw i32 %63, %66, !dbg !105
  %68 = sext i32 %67 to i64, !dbg !98
  %69 = getelementptr inbounds float, ptr %60, i64 %68, !dbg !98
  %70 = load float, ptr %69, align 4, !dbg !98
  store float %70, ptr %16, align 4, !dbg !106
  %71 = load float, ptr %13, align 4, !dbg !107
  %72 = load ptr, ptr %6, align 8, !dbg !108
  %73 = load i32, ptr %12, align 4, !dbg !109
  %74 = load i32, ptr %9, align 4, !dbg !110
  %75 = mul nsw i32 %73, %74, !dbg !111
  %76 = load i32, ptr %11, align 4, !dbg !112
  %77 = load i32, ptr %10, align 4, !dbg !113
  %78 = mul nsw i32 %76, %77, !dbg !114
  %79 = add nsw i32 %75, %78, !dbg !115
  %80 = sext i32 %79 to i64, !dbg !108
  %81 = getelementptr inbounds float, ptr %72, i64 %80, !dbg !108
  store float %71, ptr %81, align 4, !dbg !116
  %82 = load float, ptr %14, align 4, !dbg !117
  %83 = load ptr, ptr %7, align 8, !dbg !118
  %84 = load i32, ptr %12, align 4, !dbg !119
  %85 = load i32, ptr %9, align 4, !dbg !120
  %86 = mul nsw i32 %84, %85, !dbg !121
  %87 = load i32, ptr %11, align 4, !dbg !122
  %88 = load i32, ptr %10, align 4, !dbg !123
  %89 = mul nsw i32 %87, %88, !dbg !124
  %90 = add nsw i32 %86, %89, !dbg !125
  %91 = sext i32 %90 to i64, !dbg !118
  %92 = getelementptr inbounds float, ptr %83, i64 %91, !dbg !118
  store float %82, ptr %92, align 4, !dbg !126
  %93 = load float, ptr %15, align 4, !dbg !127
  %94 = load ptr, ptr %6, align 8, !dbg !128
  %95 = load i32, ptr %11, align 4, !dbg !129
  %96 = load i32, ptr %9, align 4, !dbg !130
  %97 = mul nsw i32 %95, %96, !dbg !131
  %98 = load i32, ptr %12, align 4, !dbg !132
  %99 = load i32, ptr %10, align 4, !dbg !133
  %100 = mul nsw i32 %98, %99, !dbg !134
  %101 = add nsw i32 %97, %100, !dbg !135
  %102 = sext i32 %101 to i64, !dbg !128
  %103 = getelementptr inbounds float, ptr %94, i64 %102, !dbg !128
  store float %93, ptr %103, align 4, !dbg !136
  %104 = load float, ptr %16, align 4, !dbg !137
  %105 = load ptr, ptr %7, align 8, !dbg !138
  %106 = load i32, ptr %11, align 4, !dbg !139
  %107 = load i32, ptr %9, align 4, !dbg !140
  %108 = mul nsw i32 %106, %107, !dbg !141
  %109 = load i32, ptr %12, align 4, !dbg !142
  %110 = load i32, ptr %10, align 4, !dbg !143
  %111 = mul nsw i32 %109, %110, !dbg !144
  %112 = add nsw i32 %108, %111, !dbg !145
  %113 = sext i32 %112 to i64, !dbg !138
  %114 = getelementptr inbounds float, ptr %105, i64 %113, !dbg !138
  store float %104, ptr %114, align 4, !dbg !146
  br label %115, !dbg !147

115:                                              ; preds = %26
  %116 = load i32, ptr %12, align 4, !dbg !148
  %117 = add nsw i32 %116, 1, !dbg !148
  store i32 %117, ptr %12, align 4, !dbg !148
  br label %22, !dbg !149, !llvm.loop !150

118:                                              ; preds = %22
  br label %119, !dbg !153

119:                                              ; preds = %118
  %120 = load i32, ptr %11, align 4, !dbg !154
  %121 = add nsw i32 %120, 1, !dbg !154
  store i32 %121, ptr %11, align 4, !dbg !154
  br label %17, !dbg !155, !llvm.loop !156

122:                                              ; preds = %17
  ret void, !dbg !158
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !159 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca float, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !164, !DIExpression(), !165)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !166, !DIExpression(), !167)
    #dbg_declare(ptr %6, !168, !DIExpression(), !169)
    #dbg_declare(ptr %7, !170, !DIExpression(), !171)
  store float 0.000000e+00, ptr %7, align 4, !dbg !171
  store i32 0, ptr %6, align 4, !dbg !172
  br label %8, !dbg !174

8:                                                ; preds = %23, %2
  %9 = load i32, ptr %6, align 4, !dbg !175
  %10 = icmp slt i32 %9, 2048, !dbg !177
  br i1 %10, label %11, label %26, !dbg !178

11:                                               ; preds = %8
  %12 = load i32, ptr %6, align 4, !dbg !179
  %13 = sitofp i32 %12 to float, !dbg !179
  %14 = load i32, ptr %6, align 4, !dbg !181
  %15 = sext i32 %14 to i64, !dbg !182
  %16 = getelementptr inbounds [2048 x float], ptr @A, i64 0, i64 %15, !dbg !182
  store float %13, ptr %16, align 4, !dbg !183
  %17 = load float, ptr %7, align 4, !dbg !184
  %18 = load i32, ptr %6, align 4, !dbg !185
  %19 = sext i32 %18 to i64, !dbg !186
  %20 = getelementptr inbounds [2048 x float], ptr @A, i64 0, i64 %19, !dbg !186
  %21 = load float, ptr %20, align 4, !dbg !186
  %22 = fadd float %17, %21, !dbg !187
  store float %22, ptr %7, align 4, !dbg !188
  br label %23, !dbg !189

23:                                               ; preds = %11
  %24 = load i32, ptr %6, align 4, !dbg !190
  %25 = add nsw i32 %24, 1, !dbg !190
  store i32 %25, ptr %6, align 4, !dbg !190
  br label %8, !dbg !191, !llvm.loop !192

26:                                               ; preds = %8
  %27 = load float, ptr %7, align 4, !dbg !194
  %28 = fpext float %27 to double, !dbg !194
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %28), !dbg !195
  store i32 0, ptr %6, align 4, !dbg !196
  br label %30, !dbg !198

30:                                               ; preds = %34, %26
  %31 = load i32, ptr %6, align 4, !dbg !199
  %32 = icmp slt i32 %31, 10, !dbg !201
  br i1 %32, label %33, label %37, !dbg !202

33:                                               ; preds = %30
  call void @complex_transpose(ptr noundef @A, ptr noundef getelementptr inbounds nuw (i8, ptr @A, i64 4), i32 noundef 32, i32 noundef 2, i32 noundef 64), !dbg !203
  br label %34, !dbg !205

34:                                               ; preds = %33
  %35 = load i32, ptr %6, align 4, !dbg !206
  %36 = add nsw i32 %35, 1, !dbg !206
  store i32 %36, ptr %6, align 4, !dbg !206
  br label %30, !dbg !207, !llvm.loop !208

37:                                               ; preds = %30
  store float 0.000000e+00, ptr %7, align 4, !dbg !210
  store i32 0, ptr %6, align 4, !dbg !211
  br label %38, !dbg !213

38:                                               ; preds = %48, %37
  %39 = load i32, ptr %6, align 4, !dbg !214
  %40 = icmp slt i32 %39, 2048, !dbg !216
  br i1 %40, label %41, label %51, !dbg !217

41:                                               ; preds = %38
  %42 = load float, ptr %7, align 4, !dbg !218
  %43 = load i32, ptr %6, align 4, !dbg !219
  %44 = sext i32 %43 to i64, !dbg !220
  %45 = getelementptr inbounds [2048 x float], ptr @A, i64 0, i64 %44, !dbg !220
  %46 = load float, ptr %45, align 4, !dbg !220
  %47 = fadd float %42, %46, !dbg !221
  store float %47, ptr %7, align 4, !dbg !222
  br label %48, !dbg !223

48:                                               ; preds = %41
  %49 = load i32, ptr %6, align 4, !dbg !224
  %50 = add nsw i32 %49, 1, !dbg !224
  store i32 %50, ptr %6, align 4, !dbg !224
  br label %38, !dbg !225, !llvm.loop !226

51:                                               ; preds = %38
  %52 = load float, ptr %7, align 4, !dbg !228
  %53 = fpext float %52 to double, !dbg !228
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %53), !dbg !229
  ret i32 0, !dbg !230
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!18, !19, !20, !21, !22, !23}
!llvm.ident = !{!24}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "A", scope: !2, file: !3, line: 26, type: !13, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/matrixTranspose.c", directory: ".", checksumkind: CSK_MD5, checksum: "9849e5b78bc783f6a347468f86196bbe")
!4 = !{!5, !11, !0}
!5 = !DIGlobalVariableExpression(var: !6, expr: !DIExpression())
!6 = distinct !DIGlobalVariable(scope: null, file: !3, line: 36, type: !7, isLocal: true, isDefinition: true)
!7 = !DICompositeType(tag: DW_TAG_array_type, baseType: !8, size: 184, elements: !9)
!8 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!9 = !{!10}
!10 = !DISubrange(count: 23)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !3, line: 45, type: !7, isLocal: true, isDefinition: true)
!13 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 65536, elements: !16)
!14 = !DIDerivedType(tag: DW_TAG_typedef, name: "fftw_real", file: !3, line: 1, baseType: !15)
!15 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!16 = !{!17}
!17 = !DISubrange(count: 2048)
!18 = !{i32 7, !"Dwarf Version", i32 5}
!19 = !{i32 2, !"Debug Info Version", i32 3}
!20 = !{i32 8, !"PIC Level", i32 2}
!21 = !{i32 7, !"PIE Level", i32 2}
!22 = !{i32 7, !"uwtable", i32 2}
!23 = !{i32 7, !"frame-pointer", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = distinct !DISubprogram(name: "complex_transpose", scope: !3, file: !3, line: 3, type: !26, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!26 = !DISubroutineType(types: !27)
!27 = !{null, !28, !28, !29, !29, !29}
!28 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!29 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!30 = !{}
!31 = !DILocalVariable(name: "rA", arg: 1, scope: !25, file: !3, line: 3, type: !28)
!32 = !DILocation(line: 3, column: 35, scope: !25)
!33 = !DILocalVariable(name: "iA", arg: 2, scope: !25, file: !3, line: 3, type: !28)
!34 = !DILocation(line: 3, column: 50, scope: !25)
!35 = !DILocalVariable(name: "n", arg: 3, scope: !25, file: !3, line: 3, type: !29)
!36 = !DILocation(line: 3, column: 58, scope: !25)
!37 = !DILocalVariable(name: "is", arg: 4, scope: !25, file: !3, line: 3, type: !29)
!38 = !DILocation(line: 3, column: 65, scope: !25)
!39 = !DILocalVariable(name: "js", arg: 5, scope: !25, file: !3, line: 3, type: !29)
!40 = !DILocation(line: 3, column: 73, scope: !25)
!41 = !DILocalVariable(name: "i", scope: !25, file: !3, line: 5, type: !29)
!42 = !DILocation(line: 5, column: 10, scope: !25)
!43 = !DILocalVariable(name: "j", scope: !25, file: !3, line: 5, type: !29)
!44 = !DILocation(line: 5, column: 13, scope: !25)
!45 = !DILocation(line: 7, column: 13, scope: !46)
!46 = distinct !DILexicalBlock(scope: !25, file: !3, line: 7, column: 6)
!47 = !DILocation(line: 7, column: 11, scope: !46)
!48 = !DILocation(line: 7, column: 18, scope: !49)
!49 = distinct !DILexicalBlock(scope: !46, file: !3, line: 7, column: 6)
!50 = !DILocation(line: 7, column: 22, scope: !49)
!51 = !DILocation(line: 7, column: 20, scope: !49)
!52 = !DILocation(line: 7, column: 6, scope: !46)
!53 = !DILocation(line: 8, column: 15, scope: !54)
!54 = distinct !DILexicalBlock(scope: !55, file: !3, line: 8, column: 8)
!55 = distinct !DILexicalBlock(scope: !49, file: !3, line: 7, column: 30)
!56 = !DILocation(line: 8, column: 13, scope: !54)
!57 = !DILocation(line: 8, column: 20, scope: !58)
!58 = distinct !DILexicalBlock(scope: !54, file: !3, line: 8, column: 8)
!59 = !DILocation(line: 8, column: 24, scope: !58)
!60 = !DILocation(line: 8, column: 22, scope: !58)
!61 = !DILocation(line: 8, column: 8, scope: !54)
!62 = !DILocalVariable(name: "ar", scope: !63, file: !3, line: 9, type: !14)
!63 = distinct !DILexicalBlock(scope: !58, file: !3, line: 8, column: 32)
!64 = !DILocation(line: 9, column: 20, scope: !63)
!65 = !DILocalVariable(name: "ai", scope: !63, file: !3, line: 9, type: !14)
!66 = !DILocation(line: 9, column: 24, scope: !63)
!67 = !DILocalVariable(name: "br", scope: !63, file: !3, line: 9, type: !14)
!68 = !DILocation(line: 9, column: 28, scope: !63)
!69 = !DILocalVariable(name: "bi", scope: !63, file: !3, line: 9, type: !14)
!70 = !DILocation(line: 9, column: 32, scope: !63)
!71 = !DILocation(line: 11, column: 15, scope: !63)
!72 = !DILocation(line: 11, column: 18, scope: !63)
!73 = !DILocation(line: 11, column: 22, scope: !63)
!74 = !DILocation(line: 11, column: 20, scope: !63)
!75 = !DILocation(line: 11, column: 27, scope: !63)
!76 = !DILocation(line: 11, column: 31, scope: !63)
!77 = !DILocation(line: 11, column: 29, scope: !63)
!78 = !DILocation(line: 11, column: 25, scope: !63)
!79 = !DILocation(line: 11, column: 13, scope: !63)
!80 = !DILocation(line: 12, column: 15, scope: !63)
!81 = !DILocation(line: 12, column: 18, scope: !63)
!82 = !DILocation(line: 12, column: 22, scope: !63)
!83 = !DILocation(line: 12, column: 20, scope: !63)
!84 = !DILocation(line: 12, column: 27, scope: !63)
!85 = !DILocation(line: 12, column: 31, scope: !63)
!86 = !DILocation(line: 12, column: 29, scope: !63)
!87 = !DILocation(line: 12, column: 25, scope: !63)
!88 = !DILocation(line: 12, column: 13, scope: !63)
!89 = !DILocation(line: 13, column: 15, scope: !63)
!90 = !DILocation(line: 13, column: 18, scope: !63)
!91 = !DILocation(line: 13, column: 22, scope: !63)
!92 = !DILocation(line: 13, column: 20, scope: !63)
!93 = !DILocation(line: 13, column: 27, scope: !63)
!94 = !DILocation(line: 13, column: 31, scope: !63)
!95 = !DILocation(line: 13, column: 29, scope: !63)
!96 = !DILocation(line: 13, column: 25, scope: !63)
!97 = !DILocation(line: 13, column: 13, scope: !63)
!98 = !DILocation(line: 14, column: 15, scope: !63)
!99 = !DILocation(line: 14, column: 18, scope: !63)
!100 = !DILocation(line: 14, column: 22, scope: !63)
!101 = !DILocation(line: 14, column: 20, scope: !63)
!102 = !DILocation(line: 14, column: 27, scope: !63)
!103 = !DILocation(line: 14, column: 31, scope: !63)
!104 = !DILocation(line: 14, column: 29, scope: !63)
!105 = !DILocation(line: 14, column: 25, scope: !63)
!106 = !DILocation(line: 14, column: 13, scope: !63)
!107 = !DILocation(line: 16, column: 32, scope: !63)
!108 = !DILocation(line: 16, column: 10, scope: !63)
!109 = !DILocation(line: 16, column: 13, scope: !63)
!110 = !DILocation(line: 16, column: 17, scope: !63)
!111 = !DILocation(line: 16, column: 15, scope: !63)
!112 = !DILocation(line: 16, column: 22, scope: !63)
!113 = !DILocation(line: 16, column: 26, scope: !63)
!114 = !DILocation(line: 16, column: 24, scope: !63)
!115 = !DILocation(line: 16, column: 20, scope: !63)
!116 = !DILocation(line: 16, column: 30, scope: !63)
!117 = !DILocation(line: 17, column: 32, scope: !63)
!118 = !DILocation(line: 17, column: 10, scope: !63)
!119 = !DILocation(line: 17, column: 13, scope: !63)
!120 = !DILocation(line: 17, column: 17, scope: !63)
!121 = !DILocation(line: 17, column: 15, scope: !63)
!122 = !DILocation(line: 17, column: 22, scope: !63)
!123 = !DILocation(line: 17, column: 26, scope: !63)
!124 = !DILocation(line: 17, column: 24, scope: !63)
!125 = !DILocation(line: 17, column: 20, scope: !63)
!126 = !DILocation(line: 17, column: 30, scope: !63)
!127 = !DILocation(line: 18, column: 32, scope: !63)
!128 = !DILocation(line: 18, column: 10, scope: !63)
!129 = !DILocation(line: 18, column: 13, scope: !63)
!130 = !DILocation(line: 18, column: 17, scope: !63)
!131 = !DILocation(line: 18, column: 15, scope: !63)
!132 = !DILocation(line: 18, column: 22, scope: !63)
!133 = !DILocation(line: 18, column: 26, scope: !63)
!134 = !DILocation(line: 18, column: 24, scope: !63)
!135 = !DILocation(line: 18, column: 20, scope: !63)
!136 = !DILocation(line: 18, column: 30, scope: !63)
!137 = !DILocation(line: 19, column: 32, scope: !63)
!138 = !DILocation(line: 19, column: 10, scope: !63)
!139 = !DILocation(line: 19, column: 13, scope: !63)
!140 = !DILocation(line: 19, column: 17, scope: !63)
!141 = !DILocation(line: 19, column: 15, scope: !63)
!142 = !DILocation(line: 19, column: 22, scope: !63)
!143 = !DILocation(line: 19, column: 26, scope: !63)
!144 = !DILocation(line: 19, column: 24, scope: !63)
!145 = !DILocation(line: 19, column: 20, scope: !63)
!146 = !DILocation(line: 19, column: 30, scope: !63)
!147 = !DILocation(line: 20, column: 8, scope: !63)
!148 = !DILocation(line: 8, column: 27, scope: !58)
!149 = !DILocation(line: 8, column: 8, scope: !58)
!150 = distinct !{!150, !61, !151, !152}
!151 = !DILocation(line: 20, column: 8, scope: !54)
!152 = !{!"llvm.loop.mustprogress"}
!153 = !DILocation(line: 21, column: 6, scope: !55)
!154 = !DILocation(line: 7, column: 25, scope: !49)
!155 = !DILocation(line: 7, column: 6, scope: !49)
!156 = distinct !{!156, !52, !157, !152}
!157 = !DILocation(line: 21, column: 6, scope: !46)
!158 = !DILocation(line: 22, column: 1, scope: !25)
!159 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 27, type: !160, scopeLine: 28, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !30)
!160 = !DISubroutineType(types: !161)
!161 = !{!29, !29, !162}
!162 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !163, size: 64)
!163 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!164 = !DILocalVariable(name: "argc", arg: 1, scope: !159, file: !3, line: 27, type: !29)
!165 = !DILocation(line: 27, column: 14, scope: !159)
!166 = !DILocalVariable(name: "argv", arg: 2, scope: !159, file: !3, line: 27, type: !162)
!167 = !DILocation(line: 27, column: 27, scope: !159)
!168 = !DILocalVariable(name: "i", scope: !159, file: !3, line: 29, type: !29)
!169 = !DILocation(line: 29, column: 10, scope: !159)
!170 = !DILocalVariable(name: "sum", scope: !159, file: !3, line: 31, type: !14)
!171 = !DILocation(line: 31, column: 16, scope: !159)
!172 = !DILocation(line: 32, column: 13, scope: !173)
!173 = distinct !DILexicalBlock(scope: !159, file: !3, line: 32, column: 6)
!174 = !DILocation(line: 32, column: 11, scope: !173)
!175 = !DILocation(line: 32, column: 18, scope: !176)
!176 = distinct !DILexicalBlock(scope: !173, file: !3, line: 32, column: 6)
!177 = !DILocation(line: 32, column: 20, scope: !176)
!178 = !DILocation(line: 32, column: 6, scope: !173)
!179 = !DILocation(line: 33, column: 15, scope: !180)
!180 = distinct !DILexicalBlock(scope: !176, file: !3, line: 32, column: 33)
!181 = !DILocation(line: 33, column: 10, scope: !180)
!182 = !DILocation(line: 33, column: 8, scope: !180)
!183 = !DILocation(line: 33, column: 13, scope: !180)
!184 = !DILocation(line: 34, column: 14, scope: !180)
!185 = !DILocation(line: 34, column: 22, scope: !180)
!186 = !DILocation(line: 34, column: 20, scope: !180)
!187 = !DILocation(line: 34, column: 18, scope: !180)
!188 = !DILocation(line: 34, column: 12, scope: !180)
!189 = !DILocation(line: 35, column: 6, scope: !180)
!190 = !DILocation(line: 32, column: 28, scope: !176)
!191 = !DILocation(line: 32, column: 6, scope: !176)
!192 = distinct !{!192, !178, !193, !152}
!193 = !DILocation(line: 35, column: 6, scope: !173)
!194 = !DILocation(line: 36, column: 40, scope: !159)
!195 = !DILocation(line: 36, column: 6, scope: !159)
!196 = !DILocation(line: 38, column: 13, scope: !197)
!197 = distinct !DILexicalBlock(scope: !159, file: !3, line: 38, column: 6)
!198 = !DILocation(line: 38, column: 11, scope: !197)
!199 = !DILocation(line: 38, column: 18, scope: !200)
!200 = distinct !DILexicalBlock(scope: !197, file: !3, line: 38, column: 6)
!201 = !DILocation(line: 38, column: 20, scope: !200)
!202 = !DILocation(line: 38, column: 6, scope: !197)
!203 = !DILocation(line: 39, column: 8, scope: !204)
!204 = distinct !DILexicalBlock(scope: !200, file: !3, line: 38, column: 31)
!205 = !DILocation(line: 40, column: 6, scope: !204)
!206 = !DILocation(line: 38, column: 26, scope: !200)
!207 = !DILocation(line: 38, column: 6, scope: !200)
!208 = distinct !{!208, !202, !209, !152}
!209 = !DILocation(line: 40, column: 6, scope: !197)
!210 = !DILocation(line: 42, column: 10, scope: !159)
!211 = !DILocation(line: 43, column: 13, scope: !212)
!212 = distinct !DILexicalBlock(scope: !159, file: !3, line: 43, column: 6)
!213 = !DILocation(line: 43, column: 11, scope: !212)
!214 = !DILocation(line: 43, column: 18, scope: !215)
!215 = distinct !DILexicalBlock(scope: !212, file: !3, line: 43, column: 6)
!216 = !DILocation(line: 43, column: 20, scope: !215)
!217 = !DILocation(line: 43, column: 6, scope: !212)
!218 = !DILocation(line: 44, column: 14, scope: !215)
!219 = !DILocation(line: 44, column: 22, scope: !215)
!220 = !DILocation(line: 44, column: 20, scope: !215)
!221 = !DILocation(line: 44, column: 18, scope: !215)
!222 = !DILocation(line: 44, column: 12, scope: !215)
!223 = !DILocation(line: 44, column: 8, scope: !215)
!224 = !DILocation(line: 43, column: 28, scope: !215)
!225 = !DILocation(line: 43, column: 6, scope: !215)
!226 = distinct !{!226, !217, !227, !152}
!227 = !DILocation(line: 44, column: 23, scope: !212)
!228 = !DILocation(line: 45, column: 40, scope: !159)
!229 = !DILocation(line: 45, column: 6, scope: !159)
!230 = !DILocation(line: 47, column: 6, scope: !159)
