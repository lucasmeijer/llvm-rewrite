; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/matrixTranspose.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/matrixTranspose.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/matrixTranspose.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@A = dso_local global [2048 x float] zeroinitializer, align 16, !dbg !0
@.str = private unnamed_addr constant [23 x i8] c"Checksum before = %lf\0A\00", align 1, !dbg !5
@.str.1 = private unnamed_addr constant [23 x i8] c"Checksum  after = %lf\0A\00", align 1, !dbg !11

; Function Attrs: nounwind uwtable
define dso_local void @complex_transpose(ptr noundef %0, ptr noundef %1, i32 noundef %2, i32 noundef %3, i32 noundef %4) #0 !dbg !29 {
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
  store ptr %0, ptr %6, align 8, !tbaa !52
    #dbg_declare(ptr %6, !35, !DIExpression(), !55)
  store ptr %1, ptr %7, align 8, !tbaa !52
    #dbg_declare(ptr %7, !36, !DIExpression(), !56)
  store i32 %2, ptr %8, align 4, !tbaa !57
    #dbg_declare(ptr %8, !37, !DIExpression(), !58)
  store i32 %3, ptr %9, align 4, !tbaa !57
    #dbg_declare(ptr %9, !38, !DIExpression(), !59)
  store i32 %4, ptr %10, align 4, !tbaa !57
    #dbg_declare(ptr %10, !39, !DIExpression(), !60)
  call void @llvm.lifetime.start.p0(ptr %11) #3, !dbg !61
    #dbg_declare(ptr %11, !40, !DIExpression(), !62)
  call void @llvm.lifetime.start.p0(ptr %12) #3, !dbg !61
    #dbg_declare(ptr %12, !41, !DIExpression(), !63)
  store i32 1, ptr %11, align 4, !dbg !64, !tbaa !57
  br label %17, !dbg !65

17:                                               ; preds = %119, %5
  %18 = load i32, ptr %11, align 4, !dbg !66, !tbaa !57
  %19 = load i32, ptr %8, align 4, !dbg !67, !tbaa !57
  %20 = icmp slt i32 %18, %19, !dbg !68
  br i1 %20, label %21, label %122, !dbg !69

21:                                               ; preds = %17
  store i32 0, ptr %12, align 4, !dbg !70, !tbaa !57
  br label %22, !dbg !71

22:                                               ; preds = %115, %21
  %23 = load i32, ptr %12, align 4, !dbg !72, !tbaa !57
  %24 = load i32, ptr %11, align 4, !dbg !73, !tbaa !57
  %25 = icmp slt i32 %23, %24, !dbg !74
  br i1 %25, label %26, label %118, !dbg !75

26:                                               ; preds = %22
  call void @llvm.lifetime.start.p0(ptr %13) #3, !dbg !76
    #dbg_declare(ptr %13, !42, !DIExpression(), !77)
  call void @llvm.lifetime.start.p0(ptr %14) #3, !dbg !76
    #dbg_declare(ptr %14, !49, !DIExpression(), !78)
  call void @llvm.lifetime.start.p0(ptr %15) #3, !dbg !76
    #dbg_declare(ptr %15, !50, !DIExpression(), !79)
  call void @llvm.lifetime.start.p0(ptr %16) #3, !dbg !76
    #dbg_declare(ptr %16, !51, !DIExpression(), !80)
  %27 = load ptr, ptr %6, align 8, !dbg !81, !tbaa !52
  %28 = load i32, ptr %11, align 4, !dbg !82, !tbaa !57
  %29 = load i32, ptr %9, align 4, !dbg !83, !tbaa !57
  %30 = mul nsw i32 %28, %29, !dbg !84
  %31 = load i32, ptr %12, align 4, !dbg !85, !tbaa !57
  %32 = load i32, ptr %10, align 4, !dbg !86, !tbaa !57
  %33 = mul nsw i32 %31, %32, !dbg !87
  %34 = add nsw i32 %30, %33, !dbg !88
  %35 = sext i32 %34 to i64, !dbg !81
  %36 = getelementptr inbounds float, ptr %27, i64 %35, !dbg !81
  %37 = load float, ptr %36, align 4, !dbg !89, !tbaa !90
  store float %37, ptr %13, align 4, !dbg !92, !tbaa !90
  %38 = load ptr, ptr %7, align 8, !dbg !93, !tbaa !52
  %39 = load i32, ptr %11, align 4, !dbg !94, !tbaa !57
  %40 = load i32, ptr %9, align 4, !dbg !95, !tbaa !57
  %41 = mul nsw i32 %39, %40, !dbg !96
  %42 = load i32, ptr %12, align 4, !dbg !97, !tbaa !57
  %43 = load i32, ptr %10, align 4, !dbg !98, !tbaa !57
  %44 = mul nsw i32 %42, %43, !dbg !99
  %45 = add nsw i32 %41, %44, !dbg !100
  %46 = sext i32 %45 to i64, !dbg !93
  %47 = getelementptr inbounds float, ptr %38, i64 %46, !dbg !93
  %48 = load float, ptr %47, align 4, !dbg !101, !tbaa !90
  store float %48, ptr %14, align 4, !dbg !102, !tbaa !90
  %49 = load ptr, ptr %6, align 8, !dbg !103, !tbaa !52
  %50 = load i32, ptr %12, align 4, !dbg !104, !tbaa !57
  %51 = load i32, ptr %9, align 4, !dbg !105, !tbaa !57
  %52 = mul nsw i32 %50, %51, !dbg !106
  %53 = load i32, ptr %11, align 4, !dbg !107, !tbaa !57
  %54 = load i32, ptr %10, align 4, !dbg !108, !tbaa !57
  %55 = mul nsw i32 %53, %54, !dbg !109
  %56 = add nsw i32 %52, %55, !dbg !110
  %57 = sext i32 %56 to i64, !dbg !103
  %58 = getelementptr inbounds float, ptr %49, i64 %57, !dbg !103
  %59 = load float, ptr %58, align 4, !dbg !111, !tbaa !90
  store float %59, ptr %15, align 4, !dbg !112, !tbaa !90
  %60 = load ptr, ptr %7, align 8, !dbg !113, !tbaa !52
  %61 = load i32, ptr %12, align 4, !dbg !114, !tbaa !57
  %62 = load i32, ptr %9, align 4, !dbg !115, !tbaa !57
  %63 = mul nsw i32 %61, %62, !dbg !116
  %64 = load i32, ptr %11, align 4, !dbg !117, !tbaa !57
  %65 = load i32, ptr %10, align 4, !dbg !118, !tbaa !57
  %66 = mul nsw i32 %64, %65, !dbg !119
  %67 = add nsw i32 %63, %66, !dbg !120
  %68 = sext i32 %67 to i64, !dbg !113
  %69 = getelementptr inbounds float, ptr %60, i64 %68, !dbg !113
  %70 = load float, ptr %69, align 4, !dbg !121, !tbaa !90
  store float %70, ptr %16, align 4, !dbg !122, !tbaa !90
  %71 = load float, ptr %13, align 4, !dbg !123, !tbaa !90
  %72 = load ptr, ptr %6, align 8, !dbg !124, !tbaa !52
  %73 = load i32, ptr %12, align 4, !dbg !125, !tbaa !57
  %74 = load i32, ptr %9, align 4, !dbg !126, !tbaa !57
  %75 = mul nsw i32 %73, %74, !dbg !127
  %76 = load i32, ptr %11, align 4, !dbg !128, !tbaa !57
  %77 = load i32, ptr %10, align 4, !dbg !129, !tbaa !57
  %78 = mul nsw i32 %76, %77, !dbg !130
  %79 = add nsw i32 %75, %78, !dbg !131
  %80 = sext i32 %79 to i64, !dbg !124
  %81 = getelementptr inbounds float, ptr %72, i64 %80, !dbg !124
  store float %71, ptr %81, align 4, !dbg !132, !tbaa !90
  %82 = load float, ptr %14, align 4, !dbg !133, !tbaa !90
  %83 = load ptr, ptr %7, align 8, !dbg !134, !tbaa !52
  %84 = load i32, ptr %12, align 4, !dbg !135, !tbaa !57
  %85 = load i32, ptr %9, align 4, !dbg !136, !tbaa !57
  %86 = mul nsw i32 %84, %85, !dbg !137
  %87 = load i32, ptr %11, align 4, !dbg !138, !tbaa !57
  %88 = load i32, ptr %10, align 4, !dbg !139, !tbaa !57
  %89 = mul nsw i32 %87, %88, !dbg !140
  %90 = add nsw i32 %86, %89, !dbg !141
  %91 = sext i32 %90 to i64, !dbg !134
  %92 = getelementptr inbounds float, ptr %83, i64 %91, !dbg !134
  store float %82, ptr %92, align 4, !dbg !142, !tbaa !90
  %93 = load float, ptr %15, align 4, !dbg !143, !tbaa !90
  %94 = load ptr, ptr %6, align 8, !dbg !144, !tbaa !52
  %95 = load i32, ptr %11, align 4, !dbg !145, !tbaa !57
  %96 = load i32, ptr %9, align 4, !dbg !146, !tbaa !57
  %97 = mul nsw i32 %95, %96, !dbg !147
  %98 = load i32, ptr %12, align 4, !dbg !148, !tbaa !57
  %99 = load i32, ptr %10, align 4, !dbg !149, !tbaa !57
  %100 = mul nsw i32 %98, %99, !dbg !150
  %101 = add nsw i32 %97, %100, !dbg !151
  %102 = sext i32 %101 to i64, !dbg !144
  %103 = getelementptr inbounds float, ptr %94, i64 %102, !dbg !144
  store float %93, ptr %103, align 4, !dbg !152, !tbaa !90
  %104 = load float, ptr %16, align 4, !dbg !153, !tbaa !90
  %105 = load ptr, ptr %7, align 8, !dbg !154, !tbaa !52
  %106 = load i32, ptr %11, align 4, !dbg !155, !tbaa !57
  %107 = load i32, ptr %9, align 4, !dbg !156, !tbaa !57
  %108 = mul nsw i32 %106, %107, !dbg !157
  %109 = load i32, ptr %12, align 4, !dbg !158, !tbaa !57
  %110 = load i32, ptr %10, align 4, !dbg !159, !tbaa !57
  %111 = mul nsw i32 %109, %110, !dbg !160
  %112 = add nsw i32 %108, %111, !dbg !161
  %113 = sext i32 %112 to i64, !dbg !154
  %114 = getelementptr inbounds float, ptr %105, i64 %113, !dbg !154
  store float %104, ptr %114, align 4, !dbg !162, !tbaa !90
  call void @llvm.lifetime.end.p0(ptr %16) #3, !dbg !163
  call void @llvm.lifetime.end.p0(ptr %15) #3, !dbg !163
  call void @llvm.lifetime.end.p0(ptr %14) #3, !dbg !163
  call void @llvm.lifetime.end.p0(ptr %13) #3, !dbg !163
  br label %115, !dbg !164

115:                                              ; preds = %26
  %116 = load i32, ptr %12, align 4, !dbg !165, !tbaa !57
  %117 = add nsw i32 %116, 1, !dbg !166
  store i32 %117, ptr %12, align 4, !dbg !167, !tbaa !57
  br label %22, !dbg !168, !llvm.loop !169

118:                                              ; preds = %22
  br label %119, !dbg !173

119:                                              ; preds = %118
  %120 = load i32, ptr %11, align 4, !dbg !174, !tbaa !57
  %121 = add nsw i32 %120, 1, !dbg !175
  store i32 %121, ptr %11, align 4, !dbg !176, !tbaa !57
  br label %17, !dbg !177, !llvm.loop !178

122:                                              ; preds = %17
  call void @llvm.lifetime.end.p0(ptr %12) #3, !dbg !181
  call void @llvm.lifetime.end.p0(ptr %11) #3, !dbg !181
  ret void, !dbg !182
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !183 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca float, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !57
    #dbg_declare(ptr %4, !189, !DIExpression(), !193)
  store ptr %1, ptr %5, align 8, !tbaa !194
    #dbg_declare(ptr %5, !190, !DIExpression(), !197)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !198
    #dbg_declare(ptr %6, !191, !DIExpression(), !199)
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !200
    #dbg_declare(ptr %7, !192, !DIExpression(), !201)
  store float 0.000000e+00, ptr %7, align 4, !dbg !202, !tbaa !90
  store i32 0, ptr %6, align 4, !dbg !203, !tbaa !57
  br label %8, !dbg !205

8:                                                ; preds = %23, %2
  %9 = load i32, ptr %6, align 4, !dbg !206, !tbaa !57
  %10 = icmp slt i32 %9, 2048, !dbg !208
  br i1 %10, label %11, label %26, !dbg !209

11:                                               ; preds = %8
  %12 = load i32, ptr %6, align 4, !dbg !210, !tbaa !57
  %13 = sitofp i32 %12 to float, !dbg !212
  %14 = load i32, ptr %6, align 4, !dbg !213, !tbaa !57
  %15 = sext i32 %14 to i64, !dbg !214
  %16 = getelementptr inbounds [2048 x float], ptr @A, i64 0, i64 %15, !dbg !214
  store float %13, ptr %16, align 4, !dbg !215, !tbaa !90
  %17 = load float, ptr %7, align 4, !dbg !216, !tbaa !90
  %18 = load i32, ptr %6, align 4, !dbg !217, !tbaa !57
  %19 = sext i32 %18 to i64, !dbg !218
  %20 = getelementptr inbounds [2048 x float], ptr @A, i64 0, i64 %19, !dbg !218
  %21 = load float, ptr %20, align 4, !dbg !218, !tbaa !90
  %22 = fadd float %17, %21, !dbg !219
  store float %22, ptr %7, align 4, !dbg !220, !tbaa !90
  br label %23, !dbg !221

23:                                               ; preds = %11
  %24 = load i32, ptr %6, align 4, !dbg !222, !tbaa !57
  %25 = add nsw i32 %24, 1, !dbg !223
  store i32 %25, ptr %6, align 4, !dbg !224, !tbaa !57
  br label %8, !dbg !225, !llvm.loop !226

26:                                               ; preds = %8
  %27 = load float, ptr %7, align 4, !dbg !229, !tbaa !90
  %28 = fpext float %27 to double, !dbg !229
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %28), !dbg !230
  store i32 0, ptr %6, align 4, !dbg !231, !tbaa !57
  br label %30, !dbg !233

30:                                               ; preds = %34, %26
  %31 = load i32, ptr %6, align 4, !dbg !234, !tbaa !57
  %32 = icmp slt i32 %31, 10, !dbg !236
  br i1 %32, label %33, label %37, !dbg !237

33:                                               ; preds = %30
  call void @complex_transpose(ptr noundef @A, ptr noundef getelementptr inbounds nuw (i8, ptr @A, i64 4), i32 noundef 32, i32 noundef 2, i32 noundef 64), !dbg !238
  br label %34, !dbg !240

34:                                               ; preds = %33
  %35 = load i32, ptr %6, align 4, !dbg !241, !tbaa !57
  %36 = add nsw i32 %35, 1, !dbg !242
  store i32 %36, ptr %6, align 4, !dbg !243, !tbaa !57
  br label %30, !dbg !244, !llvm.loop !245

37:                                               ; preds = %30
  store float 0.000000e+00, ptr %7, align 4, !dbg !248, !tbaa !90
  store i32 0, ptr %6, align 4, !dbg !249, !tbaa !57
  br label %38, !dbg !251

38:                                               ; preds = %48, %37
  %39 = load i32, ptr %6, align 4, !dbg !252, !tbaa !57
  %40 = icmp slt i32 %39, 2048, !dbg !254
  br i1 %40, label %41, label %51, !dbg !255

41:                                               ; preds = %38
  %42 = load float, ptr %7, align 4, !dbg !256, !tbaa !90
  %43 = load i32, ptr %6, align 4, !dbg !257, !tbaa !57
  %44 = sext i32 %43 to i64, !dbg !258
  %45 = getelementptr inbounds [2048 x float], ptr @A, i64 0, i64 %44, !dbg !258
  %46 = load float, ptr %45, align 4, !dbg !258, !tbaa !90
  %47 = fadd float %42, %46, !dbg !259
  store float %47, ptr %7, align 4, !dbg !260, !tbaa !90
  br label %48, !dbg !261

48:                                               ; preds = %41
  %49 = load i32, ptr %6, align 4, !dbg !262, !tbaa !57
  %50 = add nsw i32 %49, 1, !dbg !263
  store i32 %50, ptr %6, align 4, !dbg !264, !tbaa !57
  br label %38, !dbg !265, !llvm.loop !266

51:                                               ; preds = %38
  %52 = load float, ptr %7, align 4, !dbg !269, !tbaa !90
  %53 = fpext float %52 to double, !dbg !269
  %54 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %53), !dbg !270
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !271
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !271
  ret i32 0, !dbg !272
}

declare !dbg !273 i32 @printf(ptr noundef, ...) #2

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!18, !19, !20, !21, !22}
!llvm.ident = !{!23}
!llvm.errno.tbaa = !{!24}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "A", scope: !2, file: !3, line: 26, type: !13, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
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
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = !{!25, !26, i64 0}
!25 = !{!"__libc_errno", !26, i64 0}
!26 = !{!"int", !27, i64 0}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C/C++ TBAA"}
!29 = distinct !DISubprogram(name: "complex_transpose", scope: !3, file: !3, line: 3, type: !30, scopeLine: 4, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !34, keyInstructions: true)
!30 = !DISubroutineType(types: !31)
!31 = !{null, !32, !32, !33, !33, !33}
!32 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!33 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!34 = !{!35, !36, !37, !38, !39, !40, !41, !42, !49, !50, !51}
!35 = !DILocalVariable(name: "rA", arg: 1, scope: !29, file: !3, line: 3, type: !32)
!36 = !DILocalVariable(name: "iA", arg: 2, scope: !29, file: !3, line: 3, type: !32)
!37 = !DILocalVariable(name: "n", arg: 3, scope: !29, file: !3, line: 3, type: !33)
!38 = !DILocalVariable(name: "is", arg: 4, scope: !29, file: !3, line: 3, type: !33)
!39 = !DILocalVariable(name: "js", arg: 5, scope: !29, file: !3, line: 3, type: !33)
!40 = !DILocalVariable(name: "i", scope: !29, file: !3, line: 5, type: !33)
!41 = !DILocalVariable(name: "j", scope: !29, file: !3, line: 5, type: !33)
!42 = !DILocalVariable(name: "ar", scope: !43, file: !3, line: 9, type: !14)
!43 = distinct !DILexicalBlock(scope: !44, file: !3, line: 8, column: 32)
!44 = distinct !DILexicalBlock(scope: !45, file: !3, line: 8, column: 8)
!45 = distinct !DILexicalBlock(scope: !46, file: !3, line: 8, column: 8)
!46 = distinct !DILexicalBlock(scope: !47, file: !3, line: 7, column: 30)
!47 = distinct !DILexicalBlock(scope: !48, file: !3, line: 7, column: 6)
!48 = distinct !DILexicalBlock(scope: !29, file: !3, line: 7, column: 6)
!49 = !DILocalVariable(name: "ai", scope: !43, file: !3, line: 9, type: !14)
!50 = !DILocalVariable(name: "br", scope: !43, file: !3, line: 9, type: !14)
!51 = !DILocalVariable(name: "bi", scope: !43, file: !3, line: 9, type: !14)
!52 = !{!53, !53, i64 0}
!53 = !{!"p1 float", !54, i64 0}
!54 = !{!"any pointer", !27, i64 0}
!55 = !DILocation(line: 3, column: 35, scope: !29)
!56 = !DILocation(line: 3, column: 50, scope: !29)
!57 = !{!26, !26, i64 0}
!58 = !DILocation(line: 3, column: 58, scope: !29)
!59 = !DILocation(line: 3, column: 65, scope: !29)
!60 = !DILocation(line: 3, column: 73, scope: !29)
!61 = !DILocation(line: 5, column: 6, scope: !29)
!62 = !DILocation(line: 5, column: 10, scope: !29)
!63 = !DILocation(line: 5, column: 13, scope: !29)
!64 = !DILocation(line: 7, column: 13, scope: !48, atomGroup: 1, atomRank: 1)
!65 = !DILocation(line: 7, column: 11, scope: !48)
!66 = !DILocation(line: 7, column: 18, scope: !47)
!67 = !DILocation(line: 7, column: 22, scope: !47)
!68 = !DILocation(line: 7, column: 20, scope: !47, atomGroup: 2, atomRank: 1)
!69 = !DILocation(line: 7, column: 6, scope: !48, atomGroup: 3, atomRank: 1)
!70 = !DILocation(line: 8, column: 15, scope: !45, atomGroup: 4, atomRank: 1)
!71 = !DILocation(line: 8, column: 13, scope: !45)
!72 = !DILocation(line: 8, column: 20, scope: !44)
!73 = !DILocation(line: 8, column: 24, scope: !44)
!74 = !DILocation(line: 8, column: 22, scope: !44, atomGroup: 5, atomRank: 1)
!75 = !DILocation(line: 8, column: 8, scope: !45, atomGroup: 6, atomRank: 1)
!76 = !DILocation(line: 9, column: 10, scope: !43)
!77 = !DILocation(line: 9, column: 20, scope: !43)
!78 = !DILocation(line: 9, column: 24, scope: !43)
!79 = !DILocation(line: 9, column: 28, scope: !43)
!80 = !DILocation(line: 9, column: 32, scope: !43)
!81 = !DILocation(line: 11, column: 15, scope: !43)
!82 = !DILocation(line: 11, column: 18, scope: !43)
!83 = !DILocation(line: 11, column: 22, scope: !43)
!84 = !DILocation(line: 11, column: 20, scope: !43)
!85 = !DILocation(line: 11, column: 27, scope: !43)
!86 = !DILocation(line: 11, column: 31, scope: !43)
!87 = !DILocation(line: 11, column: 29, scope: !43)
!88 = !DILocation(line: 11, column: 25, scope: !43)
!89 = !DILocation(line: 11, column: 15, scope: !43, atomGroup: 7, atomRank: 2)
!90 = !{!91, !91, i64 0}
!91 = !{!"float", !27, i64 0}
!92 = !DILocation(line: 11, column: 13, scope: !43, atomGroup: 7, atomRank: 1)
!93 = !DILocation(line: 12, column: 15, scope: !43)
!94 = !DILocation(line: 12, column: 18, scope: !43)
!95 = !DILocation(line: 12, column: 22, scope: !43)
!96 = !DILocation(line: 12, column: 20, scope: !43)
!97 = !DILocation(line: 12, column: 27, scope: !43)
!98 = !DILocation(line: 12, column: 31, scope: !43)
!99 = !DILocation(line: 12, column: 29, scope: !43)
!100 = !DILocation(line: 12, column: 25, scope: !43)
!101 = !DILocation(line: 12, column: 15, scope: !43, atomGroup: 8, atomRank: 2)
!102 = !DILocation(line: 12, column: 13, scope: !43, atomGroup: 8, atomRank: 1)
!103 = !DILocation(line: 13, column: 15, scope: !43)
!104 = !DILocation(line: 13, column: 18, scope: !43)
!105 = !DILocation(line: 13, column: 22, scope: !43)
!106 = !DILocation(line: 13, column: 20, scope: !43)
!107 = !DILocation(line: 13, column: 27, scope: !43)
!108 = !DILocation(line: 13, column: 31, scope: !43)
!109 = !DILocation(line: 13, column: 29, scope: !43)
!110 = !DILocation(line: 13, column: 25, scope: !43)
!111 = !DILocation(line: 13, column: 15, scope: !43, atomGroup: 9, atomRank: 2)
!112 = !DILocation(line: 13, column: 13, scope: !43, atomGroup: 9, atomRank: 1)
!113 = !DILocation(line: 14, column: 15, scope: !43)
!114 = !DILocation(line: 14, column: 18, scope: !43)
!115 = !DILocation(line: 14, column: 22, scope: !43)
!116 = !DILocation(line: 14, column: 20, scope: !43)
!117 = !DILocation(line: 14, column: 27, scope: !43)
!118 = !DILocation(line: 14, column: 31, scope: !43)
!119 = !DILocation(line: 14, column: 29, scope: !43)
!120 = !DILocation(line: 14, column: 25, scope: !43)
!121 = !DILocation(line: 14, column: 15, scope: !43, atomGroup: 10, atomRank: 2)
!122 = !DILocation(line: 14, column: 13, scope: !43, atomGroup: 10, atomRank: 1)
!123 = !DILocation(line: 16, column: 32, scope: !43, atomGroup: 11, atomRank: 2)
!124 = !DILocation(line: 16, column: 10, scope: !43)
!125 = !DILocation(line: 16, column: 13, scope: !43)
!126 = !DILocation(line: 16, column: 17, scope: !43)
!127 = !DILocation(line: 16, column: 15, scope: !43)
!128 = !DILocation(line: 16, column: 22, scope: !43)
!129 = !DILocation(line: 16, column: 26, scope: !43)
!130 = !DILocation(line: 16, column: 24, scope: !43)
!131 = !DILocation(line: 16, column: 20, scope: !43)
!132 = !DILocation(line: 16, column: 30, scope: !43, atomGroup: 11, atomRank: 1)
!133 = !DILocation(line: 17, column: 32, scope: !43, atomGroup: 12, atomRank: 2)
!134 = !DILocation(line: 17, column: 10, scope: !43)
!135 = !DILocation(line: 17, column: 13, scope: !43)
!136 = !DILocation(line: 17, column: 17, scope: !43)
!137 = !DILocation(line: 17, column: 15, scope: !43)
!138 = !DILocation(line: 17, column: 22, scope: !43)
!139 = !DILocation(line: 17, column: 26, scope: !43)
!140 = !DILocation(line: 17, column: 24, scope: !43)
!141 = !DILocation(line: 17, column: 20, scope: !43)
!142 = !DILocation(line: 17, column: 30, scope: !43, atomGroup: 12, atomRank: 1)
!143 = !DILocation(line: 18, column: 32, scope: !43, atomGroup: 13, atomRank: 2)
!144 = !DILocation(line: 18, column: 10, scope: !43)
!145 = !DILocation(line: 18, column: 13, scope: !43)
!146 = !DILocation(line: 18, column: 17, scope: !43)
!147 = !DILocation(line: 18, column: 15, scope: !43)
!148 = !DILocation(line: 18, column: 22, scope: !43)
!149 = !DILocation(line: 18, column: 26, scope: !43)
!150 = !DILocation(line: 18, column: 24, scope: !43)
!151 = !DILocation(line: 18, column: 20, scope: !43)
!152 = !DILocation(line: 18, column: 30, scope: !43, atomGroup: 13, atomRank: 1)
!153 = !DILocation(line: 19, column: 32, scope: !43, atomGroup: 14, atomRank: 2)
!154 = !DILocation(line: 19, column: 10, scope: !43)
!155 = !DILocation(line: 19, column: 13, scope: !43)
!156 = !DILocation(line: 19, column: 17, scope: !43)
!157 = !DILocation(line: 19, column: 15, scope: !43)
!158 = !DILocation(line: 19, column: 22, scope: !43)
!159 = !DILocation(line: 19, column: 26, scope: !43)
!160 = !DILocation(line: 19, column: 24, scope: !43)
!161 = !DILocation(line: 19, column: 20, scope: !43)
!162 = !DILocation(line: 19, column: 30, scope: !43, atomGroup: 14, atomRank: 1)
!163 = !DILocation(line: 20, column: 8, scope: !44)
!164 = !DILocation(line: 20, column: 8, scope: !43, atomGroup: 16, atomRank: 1)
!165 = !DILocation(line: 8, column: 27, scope: !44)
!166 = !DILocation(line: 8, column: 27, scope: !44, atomGroup: 15, atomRank: 2)
!167 = !DILocation(line: 8, column: 27, scope: !44, atomGroup: 15, atomRank: 1)
!168 = !DILocation(line: 8, column: 8, scope: !44)
!169 = distinct !{!169, !170, !171, !172}
!170 = !DILocation(line: 8, column: 8, scope: !45)
!171 = !DILocation(line: 20, column: 8, scope: !45)
!172 = !{!"llvm.loop.mustprogress"}
!173 = !DILocation(line: 21, column: 6, scope: !46, atomGroup: 18, atomRank: 1)
!174 = !DILocation(line: 7, column: 25, scope: !47)
!175 = !DILocation(line: 7, column: 25, scope: !47, atomGroup: 17, atomRank: 2)
!176 = !DILocation(line: 7, column: 25, scope: !47, atomGroup: 17, atomRank: 1)
!177 = !DILocation(line: 7, column: 6, scope: !47)
!178 = distinct !{!178, !179, !180, !172}
!179 = !DILocation(line: 7, column: 6, scope: !48)
!180 = !DILocation(line: 21, column: 6, scope: !48)
!181 = !DILocation(line: 22, column: 1, scope: !29)
!182 = !DILocation(line: 22, column: 1, scope: !29, atomGroup: 19, atomRank: 1)
!183 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 27, type: !184, scopeLine: 28, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !2, retainedNodes: !188, keyInstructions: true)
!184 = !DISubroutineType(types: !185)
!185 = !{!33, !33, !186}
!186 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !187, size: 64)
!187 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!188 = !{!189, !190, !191, !192}
!189 = !DILocalVariable(name: "argc", arg: 1, scope: !183, file: !3, line: 27, type: !33)
!190 = !DILocalVariable(name: "argv", arg: 2, scope: !183, file: !3, line: 27, type: !186)
!191 = !DILocalVariable(name: "i", scope: !183, file: !3, line: 29, type: !33)
!192 = !DILocalVariable(name: "sum", scope: !183, file: !3, line: 31, type: !14)
!193 = !DILocation(line: 27, column: 14, scope: !183)
!194 = !{!195, !195, i64 0}
!195 = !{!"p2 omnipotent char", !196, i64 0}
!196 = !{!"any p2 pointer", !54, i64 0}
!197 = !DILocation(line: 27, column: 27, scope: !183)
!198 = !DILocation(line: 29, column: 6, scope: !183)
!199 = !DILocation(line: 29, column: 10, scope: !183)
!200 = !DILocation(line: 31, column: 6, scope: !183)
!201 = !DILocation(line: 31, column: 16, scope: !183)
!202 = !DILocation(line: 31, column: 16, scope: !183, atomGroup: 1, atomRank: 1)
!203 = !DILocation(line: 32, column: 13, scope: !204, atomGroup: 2, atomRank: 1)
!204 = distinct !DILexicalBlock(scope: !183, file: !3, line: 32, column: 6)
!205 = !DILocation(line: 32, column: 11, scope: !204)
!206 = !DILocation(line: 32, column: 18, scope: !207)
!207 = distinct !DILexicalBlock(scope: !204, file: !3, line: 32, column: 6)
!208 = !DILocation(line: 32, column: 20, scope: !207, atomGroup: 3, atomRank: 1)
!209 = !DILocation(line: 32, column: 6, scope: !204, atomGroup: 4, atomRank: 1)
!210 = !DILocation(line: 33, column: 15, scope: !211, atomGroup: 5, atomRank: 3)
!211 = distinct !DILexicalBlock(scope: !207, file: !3, line: 32, column: 33)
!212 = !DILocation(line: 33, column: 15, scope: !211, atomGroup: 5, atomRank: 2)
!213 = !DILocation(line: 33, column: 10, scope: !211)
!214 = !DILocation(line: 33, column: 8, scope: !211)
!215 = !DILocation(line: 33, column: 13, scope: !211, atomGroup: 5, atomRank: 1)
!216 = !DILocation(line: 34, column: 14, scope: !211)
!217 = !DILocation(line: 34, column: 22, scope: !211)
!218 = !DILocation(line: 34, column: 20, scope: !211)
!219 = !DILocation(line: 34, column: 18, scope: !211, atomGroup: 6, atomRank: 2)
!220 = !DILocation(line: 34, column: 12, scope: !211, atomGroup: 6, atomRank: 1)
!221 = !DILocation(line: 35, column: 6, scope: !211, atomGroup: 8, atomRank: 1)
!222 = !DILocation(line: 32, column: 28, scope: !207)
!223 = !DILocation(line: 32, column: 28, scope: !207, atomGroup: 7, atomRank: 2)
!224 = !DILocation(line: 32, column: 28, scope: !207, atomGroup: 7, atomRank: 1)
!225 = !DILocation(line: 32, column: 6, scope: !207)
!226 = distinct !{!226, !227, !228, !172}
!227 = !DILocation(line: 32, column: 6, scope: !204)
!228 = !DILocation(line: 35, column: 6, scope: !204)
!229 = !DILocation(line: 36, column: 40, scope: !183)
!230 = !DILocation(line: 36, column: 6, scope: !183)
!231 = !DILocation(line: 38, column: 13, scope: !232, atomGroup: 9, atomRank: 1)
!232 = distinct !DILexicalBlock(scope: !183, file: !3, line: 38, column: 6)
!233 = !DILocation(line: 38, column: 11, scope: !232)
!234 = !DILocation(line: 38, column: 18, scope: !235)
!235 = distinct !DILexicalBlock(scope: !232, file: !3, line: 38, column: 6)
!236 = !DILocation(line: 38, column: 20, scope: !235, atomGroup: 10, atomRank: 1)
!237 = !DILocation(line: 38, column: 6, scope: !232, atomGroup: 11, atomRank: 1)
!238 = !DILocation(line: 39, column: 8, scope: !239)
!239 = distinct !DILexicalBlock(scope: !235, file: !3, line: 38, column: 31)
!240 = !DILocation(line: 40, column: 6, scope: !239, atomGroup: 13, atomRank: 1)
!241 = !DILocation(line: 38, column: 26, scope: !235)
!242 = !DILocation(line: 38, column: 26, scope: !235, atomGroup: 12, atomRank: 2)
!243 = !DILocation(line: 38, column: 26, scope: !235, atomGroup: 12, atomRank: 1)
!244 = !DILocation(line: 38, column: 6, scope: !235)
!245 = distinct !{!245, !246, !247, !172}
!246 = !DILocation(line: 38, column: 6, scope: !232)
!247 = !DILocation(line: 40, column: 6, scope: !232)
!248 = !DILocation(line: 42, column: 10, scope: !183, atomGroup: 14, atomRank: 1)
!249 = !DILocation(line: 43, column: 13, scope: !250, atomGroup: 15, atomRank: 1)
!250 = distinct !DILexicalBlock(scope: !183, file: !3, line: 43, column: 6)
!251 = !DILocation(line: 43, column: 11, scope: !250)
!252 = !DILocation(line: 43, column: 18, scope: !253)
!253 = distinct !DILexicalBlock(scope: !250, file: !3, line: 43, column: 6)
!254 = !DILocation(line: 43, column: 20, scope: !253, atomGroup: 16, atomRank: 1)
!255 = !DILocation(line: 43, column: 6, scope: !250, atomGroup: 17, atomRank: 1)
!256 = !DILocation(line: 44, column: 14, scope: !253)
!257 = !DILocation(line: 44, column: 22, scope: !253)
!258 = !DILocation(line: 44, column: 20, scope: !253)
!259 = !DILocation(line: 44, column: 18, scope: !253, atomGroup: 18, atomRank: 2)
!260 = !DILocation(line: 44, column: 12, scope: !253, atomGroup: 18, atomRank: 1)
!261 = !DILocation(line: 44, column: 8, scope: !253, atomGroup: 20, atomRank: 1)
!262 = !DILocation(line: 43, column: 28, scope: !253)
!263 = !DILocation(line: 43, column: 28, scope: !253, atomGroup: 19, atomRank: 2)
!264 = !DILocation(line: 43, column: 28, scope: !253, atomGroup: 19, atomRank: 1)
!265 = !DILocation(line: 43, column: 6, scope: !253)
!266 = distinct !{!266, !267, !268, !172}
!267 = !DILocation(line: 43, column: 6, scope: !250)
!268 = !DILocation(line: 44, column: 23, scope: !250)
!269 = !DILocation(line: 45, column: 40, scope: !183)
!270 = !DILocation(line: 45, column: 6, scope: !183)
!271 = !DILocation(line: 48, column: 1, scope: !183)
!272 = !DILocation(line: 47, column: 6, scope: !183, atomGroup: 22, atomRank: 1)
!273 = !DISubprogram(name: "printf", scope: !3, file: !3, line: 24, type: !274, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!274 = !DISubroutineType(types: !275)
!275 = !{!33, !276, null}
!276 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !277, size: 64)
!277 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !8)
