; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/bigstack.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/bigstack.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/bigstack.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.Mixed_struct = type { i32, [10 x double], [10 x [10 x double]], [10 x %struct.Flat_struct] }
%struct.Flat_struct = type { i8, float }

@.str = private unnamed_addr constant [16 x i8] c"Sum(M)  = %.2f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [20 x i8] c"Sum(MA[%d]) = %.2f\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local double @AddMixed(ptr noundef %0) #0 !dbg !23 {
  %2 = alloca ptr, align 8
  %3 = alloca double, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !48, !DIExpression(), !49)
    #dbg_declare(ptr %3, !50, !DIExpression(), !51)
  store double 0.000000e+00, ptr %3, align 8, !dbg !51
    #dbg_declare(ptr %4, !52, !DIExpression(), !53)
    #dbg_declare(ptr %5, !54, !DIExpression(), !55)
  store i32 0, ptr %4, align 4, !dbg !56
  br label %6, !dbg !58

6:                                                ; preds = %18, %1
  %7 = load i32, ptr %4, align 4, !dbg !59
  %8 = icmp slt i32 %7, 10, !dbg !61
  br i1 %8, label %9, label %21, !dbg !62

9:                                                ; preds = %6
  %10 = load ptr, ptr %2, align 8, !dbg !63
  %11 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %10, i32 0, i32 1, !dbg !64
  %12 = load i32, ptr %4, align 4, !dbg !65
  %13 = sext i32 %12 to i64, !dbg !63
  %14 = getelementptr inbounds [10 x double], ptr %11, i64 0, i64 %13, !dbg !63
  %15 = load double, ptr %14, align 8, !dbg !63
  %16 = load double, ptr %3, align 8, !dbg !66
  %17 = fadd double %16, %15, !dbg !66
  store double %17, ptr %3, align 8, !dbg !66
  br label %18, !dbg !67

18:                                               ; preds = %9
  %19 = load i32, ptr %4, align 4, !dbg !68
  %20 = add nsw i32 %19, 1, !dbg !68
  store i32 %20, ptr %4, align 4, !dbg !68
  br label %6, !dbg !69, !llvm.loop !70

21:                                               ; preds = %6
  store i32 0, ptr %4, align 4, !dbg !73
  br label %22, !dbg !75

22:                                               ; preds = %45, %21
  %23 = load i32, ptr %4, align 4, !dbg !76
  %24 = icmp slt i32 %23, 10, !dbg !78
  br i1 %24, label %25, label %48, !dbg !79

25:                                               ; preds = %22
  store i32 0, ptr %5, align 4, !dbg !80
  br label %26, !dbg !82

26:                                               ; preds = %41, %25
  %27 = load i32, ptr %5, align 4, !dbg !83
  %28 = icmp slt i32 %27, 10, !dbg !85
  br i1 %28, label %29, label %44, !dbg !86

29:                                               ; preds = %26
  %30 = load ptr, ptr %2, align 8, !dbg !87
  %31 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %30, i32 0, i32 2, !dbg !88
  %32 = load i32, ptr %4, align 4, !dbg !89
  %33 = sext i32 %32 to i64, !dbg !87
  %34 = getelementptr inbounds [10 x [10 x double]], ptr %31, i64 0, i64 %33, !dbg !87
  %35 = load i32, ptr %5, align 4, !dbg !90
  %36 = sext i32 %35 to i64, !dbg !87
  %37 = getelementptr inbounds [10 x double], ptr %34, i64 0, i64 %36, !dbg !87
  %38 = load double, ptr %37, align 8, !dbg !87
  %39 = load double, ptr %3, align 8, !dbg !91
  %40 = fadd double %39, %38, !dbg !91
  store double %40, ptr %3, align 8, !dbg !91
  br label %41, !dbg !92

41:                                               ; preds = %29
  %42 = load i32, ptr %5, align 4, !dbg !93
  %43 = add nsw i32 %42, 1, !dbg !93
  store i32 %43, ptr %5, align 4, !dbg !93
  br label %26, !dbg !94, !llvm.loop !95

44:                                               ; preds = %26
  br label %45, !dbg !96

45:                                               ; preds = %44
  %46 = load i32, ptr %4, align 4, !dbg !97
  %47 = add nsw i32 %46, 1, !dbg !97
  store i32 %47, ptr %4, align 4, !dbg !97
  br label %22, !dbg !98, !llvm.loop !99

48:                                               ; preds = %22
  store i32 0, ptr %4, align 4, !dbg !101
  br label %49, !dbg !103

49:                                               ; preds = %73, %48
  %50 = load i32, ptr %4, align 4, !dbg !104
  %51 = icmp slt i32 %50, 10, !dbg !106
  br i1 %51, label %52, label %76, !dbg !107

52:                                               ; preds = %49
  %53 = load ptr, ptr %2, align 8, !dbg !108
  %54 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %53, i32 0, i32 3, !dbg !110
  %55 = load i32, ptr %4, align 4, !dbg !111
  %56 = sext i32 %55 to i64, !dbg !108
  %57 = getelementptr inbounds [10 x %struct.Flat_struct], ptr %54, i64 0, i64 %56, !dbg !108
  %58 = getelementptr inbounds nuw %struct.Flat_struct, ptr %57, i32 0, i32 0, !dbg !112
  %59 = load i8, ptr %58, align 8, !dbg !112
  %60 = sitofp i8 %59 to double, !dbg !113
  %61 = load double, ptr %3, align 8, !dbg !114
  %62 = fadd double %61, %60, !dbg !114
  store double %62, ptr %3, align 8, !dbg !114
  %63 = load ptr, ptr %2, align 8, !dbg !115
  %64 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %63, i32 0, i32 3, !dbg !116
  %65 = load i32, ptr %4, align 4, !dbg !117
  %66 = sext i32 %65 to i64, !dbg !115
  %67 = getelementptr inbounds [10 x %struct.Flat_struct], ptr %64, i64 0, i64 %66, !dbg !115
  %68 = getelementptr inbounds nuw %struct.Flat_struct, ptr %67, i32 0, i32 1, !dbg !118
  %69 = load float, ptr %68, align 4, !dbg !118
  %70 = fpext float %69 to double, !dbg !115
  %71 = load double, ptr %3, align 8, !dbg !119
  %72 = fadd double %71, %70, !dbg !119
  store double %72, ptr %3, align 8, !dbg !119
  br label %73, !dbg !120

73:                                               ; preds = %52
  %74 = load i32, ptr %4, align 4, !dbg !121
  %75 = add nsw i32 %74, 1, !dbg !121
  store i32 %75, ptr %4, align 4, !dbg !121
  br label %49, !dbg !122, !llvm.loop !123

76:                                               ; preds = %49
  %77 = load double, ptr %3, align 8, !dbg !125
  ret double %77, !dbg !126
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @InitializeMixed(ptr noundef %0, i32 noundef %1) #0 !dbg !127 {
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  store ptr %0, ptr %3, align 8
    #dbg_declare(ptr %3, !130, !DIExpression(), !131)
  store i32 %1, ptr %4, align 4
    #dbg_declare(ptr %4, !132, !DIExpression(), !133)
    #dbg_declare(ptr %5, !134, !DIExpression(), !135)
    #dbg_declare(ptr %6, !136, !DIExpression(), !137)
  store i32 0, ptr %5, align 4, !dbg !138
  br label %7, !dbg !140

7:                                                ; preds = %20, %2
  %8 = load i32, ptr %5, align 4, !dbg !141
  %9 = icmp slt i32 %8, 10, !dbg !143
  br i1 %9, label %10, label %23, !dbg !144

10:                                               ; preds = %7
  %11 = load i32, ptr %5, align 4, !dbg !145
  %12 = load i32, ptr %4, align 4, !dbg !146
  %13 = add nsw i32 %11, %12, !dbg !147
  %14 = sitofp i32 %13 to double, !dbg !145
  %15 = load ptr, ptr %3, align 8, !dbg !148
  %16 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %15, i32 0, i32 1, !dbg !149
  %17 = load i32, ptr %5, align 4, !dbg !150
  %18 = sext i32 %17 to i64, !dbg !148
  %19 = getelementptr inbounds [10 x double], ptr %16, i64 0, i64 %18, !dbg !148
  store double %14, ptr %19, align 8, !dbg !151
  br label %20, !dbg !148

20:                                               ; preds = %10
  %21 = load i32, ptr %5, align 4, !dbg !152
  %22 = add nsw i32 %21, 1, !dbg !152
  store i32 %22, ptr %5, align 4, !dbg !152
  br label %7, !dbg !153, !llvm.loop !154

23:                                               ; preds = %7
  store i32 0, ptr %5, align 4, !dbg !156
  br label %24, !dbg !158

24:                                               ; preds = %51, %23
  %25 = load i32, ptr %5, align 4, !dbg !159
  %26 = icmp slt i32 %25, 10, !dbg !161
  br i1 %26, label %27, label %54, !dbg !162

27:                                               ; preds = %24
  store i32 0, ptr %6, align 4, !dbg !163
  br label %28, !dbg !165

28:                                               ; preds = %47, %27
  %29 = load i32, ptr %6, align 4, !dbg !166
  %30 = icmp slt i32 %29, 10, !dbg !168
  br i1 %30, label %31, label %50, !dbg !169

31:                                               ; preds = %28
  %32 = load i32, ptr %5, align 4, !dbg !170
  %33 = mul nsw i32 %32, 10, !dbg !171
  %34 = load i32, ptr %6, align 4, !dbg !172
  %35 = add nsw i32 %33, %34, !dbg !173
  %36 = load i32, ptr %4, align 4, !dbg !174
  %37 = add nsw i32 %35, %36, !dbg !175
  %38 = sitofp i32 %37 to double, !dbg !170
  %39 = load ptr, ptr %3, align 8, !dbg !176
  %40 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %39, i32 0, i32 2, !dbg !177
  %41 = load i32, ptr %5, align 4, !dbg !178
  %42 = sext i32 %41 to i64, !dbg !176
  %43 = getelementptr inbounds [10 x [10 x double]], ptr %40, i64 0, i64 %42, !dbg !176
  %44 = load i32, ptr %6, align 4, !dbg !179
  %45 = sext i32 %44 to i64, !dbg !176
  %46 = getelementptr inbounds [10 x double], ptr %43, i64 0, i64 %45, !dbg !176
  store double %38, ptr %46, align 8, !dbg !180
  br label %47, !dbg !176

47:                                               ; preds = %31
  %48 = load i32, ptr %6, align 4, !dbg !181
  %49 = add nsw i32 %48, 1, !dbg !181
  store i32 %49, ptr %6, align 4, !dbg !181
  br label %28, !dbg !182, !llvm.loop !183

50:                                               ; preds = %28
  br label %51, !dbg !184

51:                                               ; preds = %50
  %52 = load i32, ptr %5, align 4, !dbg !185
  %53 = add nsw i32 %52, 1, !dbg !185
  store i32 %53, ptr %5, align 4, !dbg !185
  br label %24, !dbg !186, !llvm.loop !187

54:                                               ; preds = %24
  store i32 0, ptr %5, align 4, !dbg !189
  br label %55, !dbg !191

55:                                               ; preds = %76, %54
  %56 = load i32, ptr %5, align 4, !dbg !192
  %57 = icmp slt i32 %56, 10, !dbg !194
  br i1 %57, label %58, label %79, !dbg !195

58:                                               ; preds = %55
  %59 = load ptr, ptr %3, align 8, !dbg !196
  %60 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %59, i32 0, i32 3, !dbg !198
  %61 = load i32, ptr %5, align 4, !dbg !199
  %62 = sext i32 %61 to i64, !dbg !196
  %63 = getelementptr inbounds [10 x %struct.Flat_struct], ptr %60, i64 0, i64 %62, !dbg !196
  %64 = getelementptr inbounds nuw %struct.Flat_struct, ptr %63, i32 0, i32 0, !dbg !200
  store i8 81, ptr %64, align 8, !dbg !201
  %65 = load i32, ptr %5, align 4, !dbg !202
  %66 = sdiv i32 %65, 10, !dbg !203
  %67 = load i32, ptr %4, align 4, !dbg !204
  %68 = add nsw i32 %66, %67, !dbg !205
  %69 = sitofp i32 %68 to float, !dbg !202
  %70 = load ptr, ptr %3, align 8, !dbg !206
  %71 = getelementptr inbounds nuw %struct.Mixed_struct, ptr %70, i32 0, i32 3, !dbg !207
  %72 = load i32, ptr %5, align 4, !dbg !208
  %73 = sext i32 %72 to i64, !dbg !206
  %74 = getelementptr inbounds [10 x %struct.Flat_struct], ptr %71, i64 0, i64 %73, !dbg !206
  %75 = getelementptr inbounds nuw %struct.Flat_struct, ptr %74, i32 0, i32 1, !dbg !209
  store float %69, ptr %75, align 4, !dbg !210
  br label %76, !dbg !211

76:                                               ; preds = %58
  %77 = load i32, ptr %5, align 4, !dbg !212
  %78 = add nsw i32 %77, 1, !dbg !212
  store i32 %78, ptr %5, align 4, !dbg !212
  br label %55, !dbg !213, !llvm.loop !214

79:                                               ; preds = %55
  ret void, !dbg !216
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !217 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca %struct.Mixed_struct, align 8
  %7 = alloca [4 x %struct.Mixed_struct], align 16
  %8 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !222, !DIExpression(), !223)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !224, !DIExpression(), !225)
    #dbg_declare(ptr %6, !226, !DIExpression(), !227)
    #dbg_declare(ptr %7, !228, !DIExpression(), !232)
    #dbg_declare(ptr %8, !233, !DIExpression(), !234)
  call void @InitializeMixed(ptr noundef %6, i32 noundef 100), !dbg !235
  %9 = call double @AddMixed(ptr noundef %6), !dbg !236
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %9), !dbg !237
  store i32 0, ptr %8, align 4, !dbg !238
  br label %11, !dbg !240

11:                                               ; preds = %27, %2
  %12 = load i32, ptr %8, align 4, !dbg !241
  %13 = icmp slt i32 %12, 4, !dbg !243
  br i1 %13, label %14, label %30, !dbg !244

14:                                               ; preds = %11
  %15 = load i32, ptr %8, align 4, !dbg !245
  %16 = sext i32 %15 to i64, !dbg !247
  %17 = getelementptr inbounds [4 x %struct.Mixed_struct], ptr %7, i64 0, i64 %16, !dbg !247
  %18 = load i32, ptr %8, align 4, !dbg !248
  %19 = add nsw i32 %18, 2, !dbg !249
  %20 = mul nsw i32 100, %19, !dbg !250
  call void @InitializeMixed(ptr noundef %17, i32 noundef %20), !dbg !251
  %21 = load i32, ptr %8, align 4, !dbg !252
  %22 = load i32, ptr %8, align 4, !dbg !253
  %23 = sext i32 %22 to i64, !dbg !254
  %24 = getelementptr inbounds [4 x %struct.Mixed_struct], ptr %7, i64 0, i64 %23, !dbg !254
  %25 = call double @AddMixed(ptr noundef %24), !dbg !255
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %21, double noundef %25), !dbg !256
  br label %27, !dbg !257

27:                                               ; preds = %14
  %28 = load i32, ptr %8, align 4, !dbg !258
  %29 = add nsw i32 %28, 1, !dbg !258
  store i32 %29, ptr %8, align 4, !dbg !258
  br label %11, !dbg !259, !llvm.loop !260

30:                                               ; preds = %11
  ret i32 0, !dbg !262
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 71, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/bigstack.c", directory: ".", checksumkind: CSK_MD5, checksum: "1d5b7fe31401b3ecc41811fa2cd2b6ff")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 16)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 75, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 160, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 20)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !15, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14}
!14 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!15 = !{!0, !7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "AddMixed", scope: !2, file: !2, line: 25, type: !24, scopeLine: 26, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !47)
!24 = !DISubroutineType(types: !25)
!25 = !{!14, !26}
!26 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !27, size: 64)
!27 = !DIDerivedType(tag: DW_TAG_typedef, name: "Mixed_t", file: !2, line: 21, baseType: !28)
!28 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "Mixed_struct", file: !2, line: 16, size: 7744, elements: !29)
!29 = !{!30, !32, !36, !39}
!30 = !DIDerivedType(tag: DW_TAG_member, name: "N", scope: !28, file: !2, line: 17, baseType: !31, size: 32)
!31 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!32 = !DIDerivedType(tag: DW_TAG_member, name: "A", scope: !28, file: !2, line: 18, baseType: !33, size: 640, offset: 64)
!33 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 640, elements: !34)
!34 = !{!35}
!35 = !DISubrange(count: 10)
!36 = !DIDerivedType(tag: DW_TAG_member, name: "B", scope: !28, file: !2, line: 19, baseType: !37, size: 6400, offset: 704)
!37 = !DICompositeType(tag: DW_TAG_array_type, baseType: !14, size: 6400, elements: !38)
!38 = !{!35, !35}
!39 = !DIDerivedType(tag: DW_TAG_member, name: "F", scope: !28, file: !2, line: 20, baseType: !40, size: 640, offset: 7104)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !41, size: 640, elements: !34)
!41 = !DIDerivedType(tag: DW_TAG_typedef, name: "Flat_t", file: !2, line: 14, baseType: !42)
!42 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "Flat_struct", file: !2, line: 11, size: 64, elements: !43)
!43 = !{!44, !45}
!44 = !DIDerivedType(tag: DW_TAG_member, name: "c", scope: !42, file: !2, line: 12, baseType: !4, size: 8)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !42, file: !2, line: 13, baseType: !46, size: 32, offset: 32)
!46 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!47 = !{}
!48 = !DILocalVariable(name: "M", arg: 1, scope: !23, file: !2, line: 25, type: !26)
!49 = !DILocation(line: 25, column: 19, scope: !23)
!50 = !DILocalVariable(name: "sum", scope: !23, file: !2, line: 27, type: !14)
!51 = !DILocation(line: 27, column: 10, scope: !23)
!52 = !DILocalVariable(name: "i", scope: !23, file: !2, line: 28, type: !31)
!53 = !DILocation(line: 28, column: 7, scope: !23)
!54 = !DILocalVariable(name: "j", scope: !23, file: !2, line: 28, type: !31)
!55 = !DILocation(line: 28, column: 10, scope: !23)
!56 = !DILocation(line: 30, column: 9, scope: !57)
!57 = distinct !DILexicalBlock(scope: !23, file: !2, line: 30, column: 3)
!58 = !DILocation(line: 30, column: 8, scope: !57)
!59 = !DILocation(line: 30, column: 13, scope: !60)
!60 = distinct !DILexicalBlock(scope: !57, file: !2, line: 30, column: 3)
!61 = !DILocation(line: 30, column: 15, scope: !60)
!62 = !DILocation(line: 30, column: 3, scope: !57)
!63 = !DILocation(line: 31, column: 12, scope: !60)
!64 = !DILocation(line: 31, column: 15, scope: !60)
!65 = !DILocation(line: 31, column: 17, scope: !60)
!66 = !DILocation(line: 31, column: 9, scope: !60)
!67 = !DILocation(line: 31, column: 5, scope: !60)
!68 = !DILocation(line: 30, column: 21, scope: !60)
!69 = !DILocation(line: 30, column: 3, scope: !60)
!70 = distinct !{!70, !62, !71, !72}
!71 = !DILocation(line: 31, column: 18, scope: !57)
!72 = !{!"llvm.loop.mustprogress"}
!73 = !DILocation(line: 33, column: 9, scope: !74)
!74 = distinct !DILexicalBlock(scope: !23, file: !2, line: 33, column: 3)
!75 = !DILocation(line: 33, column: 8, scope: !74)
!76 = !DILocation(line: 33, column: 13, scope: !77)
!77 = distinct !DILexicalBlock(scope: !74, file: !2, line: 33, column: 3)
!78 = !DILocation(line: 33, column: 15, scope: !77)
!79 = !DILocation(line: 33, column: 3, scope: !74)
!80 = !DILocation(line: 34, column: 11, scope: !81)
!81 = distinct !DILexicalBlock(scope: !77, file: !2, line: 34, column: 5)
!82 = !DILocation(line: 34, column: 10, scope: !81)
!83 = !DILocation(line: 34, column: 15, scope: !84)
!84 = distinct !DILexicalBlock(scope: !81, file: !2, line: 34, column: 5)
!85 = !DILocation(line: 34, column: 17, scope: !84)
!86 = !DILocation(line: 34, column: 5, scope: !81)
!87 = !DILocation(line: 35, column: 14, scope: !84)
!88 = !DILocation(line: 35, column: 17, scope: !84)
!89 = !DILocation(line: 35, column: 19, scope: !84)
!90 = !DILocation(line: 35, column: 22, scope: !84)
!91 = !DILocation(line: 35, column: 11, scope: !84)
!92 = !DILocation(line: 35, column: 7, scope: !84)
!93 = !DILocation(line: 34, column: 23, scope: !84)
!94 = !DILocation(line: 34, column: 5, scope: !84)
!95 = distinct !{!95, !86, !96, !72}
!96 = !DILocation(line: 35, column: 23, scope: !81)
!97 = !DILocation(line: 33, column: 21, scope: !77)
!98 = !DILocation(line: 33, column: 3, scope: !77)
!99 = distinct !{!99, !79, !100, !72}
!100 = !DILocation(line: 35, column: 23, scope: !74)
!101 = !DILocation(line: 37, column: 9, scope: !102)
!102 = distinct !DILexicalBlock(scope: !23, file: !2, line: 37, column: 3)
!103 = !DILocation(line: 37, column: 8, scope: !102)
!104 = !DILocation(line: 37, column: 13, scope: !105)
!105 = distinct !DILexicalBlock(scope: !102, file: !2, line: 37, column: 3)
!106 = !DILocation(line: 37, column: 15, scope: !105)
!107 = !DILocation(line: 37, column: 3, scope: !102)
!108 = !DILocation(line: 38, column: 21, scope: !109)
!109 = distinct !DILexicalBlock(scope: !105, file: !2, line: 37, column: 26)
!110 = !DILocation(line: 38, column: 24, scope: !109)
!111 = !DILocation(line: 38, column: 26, scope: !109)
!112 = !DILocation(line: 38, column: 29, scope: !109)
!113 = !DILocation(line: 38, column: 12, scope: !109)
!114 = !DILocation(line: 38, column: 9, scope: !109)
!115 = !DILocation(line: 39, column: 12, scope: !109)
!116 = !DILocation(line: 39, column: 15, scope: !109)
!117 = !DILocation(line: 39, column: 17, scope: !109)
!118 = !DILocation(line: 39, column: 20, scope: !109)
!119 = !DILocation(line: 39, column: 9, scope: !109)
!120 = !DILocation(line: 40, column: 3, scope: !109)
!121 = !DILocation(line: 37, column: 21, scope: !105)
!122 = !DILocation(line: 37, column: 3, scope: !105)
!123 = distinct !{!123, !107, !124, !72}
!124 = !DILocation(line: 40, column: 3, scope: !102)
!125 = !DILocation(line: 42, column: 10, scope: !23)
!126 = !DILocation(line: 42, column: 3, scope: !23)
!127 = distinct !DISubprogram(name: "InitializeMixed", scope: !2, file: !2, line: 46, type: !128, scopeLine: 47, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !47)
!128 = !DISubroutineType(types: !129)
!129 = !{null, !26, !31}
!130 = !DILocalVariable(name: "M", arg: 1, scope: !127, file: !2, line: 46, type: !26)
!131 = !DILocation(line: 46, column: 26, scope: !127)
!132 = !DILocalVariable(name: "base", arg: 2, scope: !127, file: !2, line: 46, type: !31)
!133 = !DILocation(line: 46, column: 33, scope: !127)
!134 = !DILocalVariable(name: "i", scope: !127, file: !2, line: 48, type: !31)
!135 = !DILocation(line: 48, column: 7, scope: !127)
!136 = !DILocalVariable(name: "j", scope: !127, file: !2, line: 48, type: !31)
!137 = !DILocation(line: 48, column: 10, scope: !127)
!138 = !DILocation(line: 50, column: 9, scope: !139)
!139 = distinct !DILexicalBlock(scope: !127, file: !2, line: 50, column: 3)
!140 = !DILocation(line: 50, column: 8, scope: !139)
!141 = !DILocation(line: 50, column: 13, scope: !142)
!142 = distinct !DILexicalBlock(scope: !139, file: !2, line: 50, column: 3)
!143 = !DILocation(line: 50, column: 15, scope: !142)
!144 = !DILocation(line: 50, column: 3, scope: !139)
!145 = !DILocation(line: 51, column: 15, scope: !142)
!146 = !DILocation(line: 51, column: 19, scope: !142)
!147 = !DILocation(line: 51, column: 17, scope: !142)
!148 = !DILocation(line: 51, column: 5, scope: !142)
!149 = !DILocation(line: 51, column: 8, scope: !142)
!150 = !DILocation(line: 51, column: 10, scope: !142)
!151 = !DILocation(line: 51, column: 13, scope: !142)
!152 = !DILocation(line: 50, column: 21, scope: !142)
!153 = !DILocation(line: 50, column: 3, scope: !142)
!154 = distinct !{!154, !144, !155, !72}
!155 = !DILocation(line: 51, column: 19, scope: !139)
!156 = !DILocation(line: 53, column: 9, scope: !157)
!157 = distinct !DILexicalBlock(scope: !127, file: !2, line: 53, column: 3)
!158 = !DILocation(line: 53, column: 8, scope: !157)
!159 = !DILocation(line: 53, column: 13, scope: !160)
!160 = distinct !DILexicalBlock(scope: !157, file: !2, line: 53, column: 3)
!161 = !DILocation(line: 53, column: 15, scope: !160)
!162 = !DILocation(line: 53, column: 3, scope: !157)
!163 = !DILocation(line: 54, column: 11, scope: !164)
!164 = distinct !DILexicalBlock(scope: !160, file: !2, line: 54, column: 5)
!165 = !DILocation(line: 54, column: 10, scope: !164)
!166 = !DILocation(line: 54, column: 15, scope: !167)
!167 = distinct !DILexicalBlock(scope: !164, file: !2, line: 54, column: 5)
!168 = !DILocation(line: 54, column: 17, scope: !167)
!169 = !DILocation(line: 54, column: 5, scope: !164)
!170 = !DILocation(line: 55, column: 20, scope: !167)
!171 = !DILocation(line: 55, column: 21, scope: !167)
!172 = !DILocation(line: 55, column: 27, scope: !167)
!173 = !DILocation(line: 55, column: 25, scope: !167)
!174 = !DILocation(line: 55, column: 31, scope: !167)
!175 = !DILocation(line: 55, column: 29, scope: !167)
!176 = !DILocation(line: 55, column: 7, scope: !167)
!177 = !DILocation(line: 55, column: 10, scope: !167)
!178 = !DILocation(line: 55, column: 12, scope: !167)
!179 = !DILocation(line: 55, column: 15, scope: !167)
!180 = !DILocation(line: 55, column: 18, scope: !167)
!181 = !DILocation(line: 54, column: 23, scope: !167)
!182 = !DILocation(line: 54, column: 5, scope: !167)
!183 = distinct !{!183, !169, !184, !72}
!184 = !DILocation(line: 55, column: 31, scope: !164)
!185 = !DILocation(line: 53, column: 21, scope: !160)
!186 = !DILocation(line: 53, column: 3, scope: !160)
!187 = distinct !{!187, !162, !188, !72}
!188 = !DILocation(line: 55, column: 31, scope: !157)
!189 = !DILocation(line: 57, column: 9, scope: !190)
!190 = distinct !DILexicalBlock(scope: !127, file: !2, line: 57, column: 3)
!191 = !DILocation(line: 57, column: 8, scope: !190)
!192 = !DILocation(line: 57, column: 13, scope: !193)
!193 = distinct !DILexicalBlock(scope: !190, file: !2, line: 57, column: 3)
!194 = !DILocation(line: 57, column: 15, scope: !193)
!195 = !DILocation(line: 57, column: 3, scope: !190)
!196 = !DILocation(line: 58, column: 5, scope: !197)
!197 = distinct !DILexicalBlock(scope: !193, file: !2, line: 57, column: 26)
!198 = !DILocation(line: 58, column: 8, scope: !197)
!199 = !DILocation(line: 58, column: 10, scope: !197)
!200 = !DILocation(line: 58, column: 13, scope: !197)
!201 = !DILocation(line: 58, column: 15, scope: !197)
!202 = !DILocation(line: 59, column: 17, scope: !197)
!203 = !DILocation(line: 59, column: 19, scope: !197)
!204 = !DILocation(line: 59, column: 26, scope: !197)
!205 = !DILocation(line: 59, column: 24, scope: !197)
!206 = !DILocation(line: 59, column: 5, scope: !197)
!207 = !DILocation(line: 59, column: 8, scope: !197)
!208 = !DILocation(line: 59, column: 10, scope: !197)
!209 = !DILocation(line: 59, column: 13, scope: !197)
!210 = !DILocation(line: 59, column: 15, scope: !197)
!211 = !DILocation(line: 60, column: 3, scope: !197)
!212 = !DILocation(line: 57, column: 21, scope: !193)
!213 = !DILocation(line: 57, column: 3, scope: !193)
!214 = distinct !{!214, !195, !215, !72}
!215 = !DILocation(line: 60, column: 3, scope: !190)
!216 = !DILocation(line: 61, column: 1, scope: !127)
!217 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 64, type: !218, scopeLine: 65, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !47)
!218 = !DISubroutineType(types: !219)
!219 = !{!31, !31, !220}
!220 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !221, size: 64)
!221 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!222 = !DILocalVariable(name: "argc", arg: 1, scope: !217, file: !2, line: 64, type: !31)
!223 = !DILocation(line: 64, column: 10, scope: !217)
!224 = !DILocalVariable(name: "argv", arg: 2, scope: !217, file: !2, line: 64, type: !220)
!225 = !DILocation(line: 64, column: 23, scope: !217)
!226 = !DILocalVariable(name: "M", scope: !217, file: !2, line: 66, type: !27)
!227 = !DILocation(line: 66, column: 11, scope: !217)
!228 = !DILocalVariable(name: "MA", scope: !217, file: !2, line: 67, type: !229)
!229 = !DICompositeType(tag: DW_TAG_array_type, baseType: !27, size: 30976, elements: !230)
!230 = !{!231}
!231 = !DISubrange(count: 4)
!232 = !DILocation(line: 67, column: 11, scope: !217)
!233 = !DILocalVariable(name: "i", scope: !217, file: !2, line: 68, type: !31)
!234 = !DILocation(line: 68, column: 7, scope: !217)
!235 = !DILocation(line: 70, column: 3, scope: !217)
!236 = !DILocation(line: 71, column: 30, scope: !217)
!237 = !DILocation(line: 71, column: 3, scope: !217)
!238 = !DILocation(line: 73, column: 9, scope: !239)
!239 = distinct !DILexicalBlock(scope: !217, file: !2, line: 73, column: 3)
!240 = !DILocation(line: 73, column: 8, scope: !239)
!241 = !DILocation(line: 73, column: 13, scope: !242)
!242 = distinct !DILexicalBlock(scope: !239, file: !2, line: 73, column: 3)
!243 = !DILocation(line: 73, column: 15, scope: !242)
!244 = !DILocation(line: 73, column: 3, scope: !239)
!245 = !DILocation(line: 74, column: 25, scope: !246)
!246 = distinct !DILexicalBlock(scope: !242, file: !2, line: 73, column: 25)
!247 = !DILocation(line: 74, column: 22, scope: !246)
!248 = !DILocation(line: 74, column: 36, scope: !246)
!249 = !DILocation(line: 74, column: 37, scope: !246)
!250 = !DILocation(line: 74, column: 33, scope: !246)
!251 = !DILocation(line: 74, column: 5, scope: !246)
!252 = !DILocation(line: 75, column: 36, scope: !246)
!253 = !DILocation(line: 75, column: 52, scope: !246)
!254 = !DILocation(line: 75, column: 49, scope: !246)
!255 = !DILocation(line: 75, column: 39, scope: !246)
!256 = !DILocation(line: 75, column: 5, scope: !246)
!257 = !DILocation(line: 76, column: 3, scope: !246)
!258 = !DILocation(line: 73, column: 21, scope: !242)
!259 = !DILocation(line: 73, column: 3, scope: !242)
!260 = distinct !{!260, !244, !261, !72}
!261 = !DILocation(line: 76, column: 3, scope: !239)
!262 = !DILocation(line: 78, column: 3, scope: !217)
