; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/heapsort.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/heapsort.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/heapsort.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@gen_random.last = internal global i64 42, align 8, !dbg !0
@.str = private unnamed_addr constant [4 x i8] c"%f\0A\00", align 1, !dbg !16

; Function Attrs: nounwind uwtable
define dso_local double @gen_random(double noundef %0) #0 !dbg !2 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8, !tbaa !35
    #dbg_declare(ptr %2, !22, !DIExpression(), !37)
  %3 = load double, ptr %2, align 8, !dbg !38, !tbaa !35
  %4 = load i64, ptr @gen_random.last, align 8, !dbg !39, !tbaa !40
  %5 = mul nsw i64 %4, 3877, !dbg !42
  %6 = add nsw i64 %5, 29573, !dbg !43
  %7 = srem i64 %6, 139968, !dbg !44
  store i64 %7, ptr @gen_random.last, align 8, !dbg !45, !tbaa !40
  %8 = sitofp i64 %7 to double, !dbg !46
  %9 = fmul double %3, %8, !dbg !47
  %10 = fdiv double %9, 1.399680e+05, !dbg !48
  ret double %10, !dbg !49
}

; Function Attrs: nounwind uwtable
define dso_local void @benchmark_heapsort(i32 noundef %0, ptr noundef %1) #0 !dbg !50 {
  %3 = alloca i32, align 4
  %4 = alloca ptr, align 8
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca double, align 8
  store i32 %0, ptr %3, align 4, !tbaa !61
    #dbg_declare(ptr %3, !54, !DIExpression(), !62)
  store ptr %1, ptr %4, align 8, !tbaa !63
    #dbg_declare(ptr %4, !55, !DIExpression(), !66)
  call void @llvm.lifetime.start.p0(ptr %5) #6, !dbg !67
    #dbg_declare(ptr %5, !56, !DIExpression(), !68)
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !67
    #dbg_declare(ptr %6, !57, !DIExpression(), !69)
  call void @llvm.lifetime.start.p0(ptr %7) #6, !dbg !70
    #dbg_declare(ptr %7, !58, !DIExpression(), !71)
  %10 = load i32, ptr %3, align 4, !dbg !72, !tbaa !61
  store i32 %10, ptr %7, align 4, !dbg !73, !tbaa !61
  call void @llvm.lifetime.start.p0(ptr %8) #6, !dbg !74
    #dbg_declare(ptr %8, !59, !DIExpression(), !75)
  %11 = load i32, ptr %3, align 4, !dbg !76, !tbaa !61
  %12 = ashr i32 %11, 1, !dbg !77
  %13 = add nsw i32 %12, 1, !dbg !78
  store i32 %13, ptr %8, align 4, !dbg !79, !tbaa !61
  call void @llvm.lifetime.start.p0(ptr %9) #6, !dbg !80
    #dbg_declare(ptr %9, !60, !DIExpression(), !81)
  br label %14, !dbg !82

14:                                               ; preds = %98, %2
  %15 = load i32, ptr %8, align 4, !dbg !83, !tbaa !61
  %16 = icmp sgt i32 %15, 1, !dbg !88
  br i1 %16, label %17, label %24, !dbg !89

17:                                               ; preds = %14
  %18 = load ptr, ptr %4, align 8, !dbg !90, !tbaa !63
  %19 = load i32, ptr %8, align 4, !dbg !92, !tbaa !61
  %20 = add nsw i32 %19, -1, !dbg !93
  store i32 %20, ptr %8, align 4, !dbg !94, !tbaa !61
  %21 = sext i32 %20 to i64, !dbg !90
  %22 = getelementptr inbounds double, ptr %18, i64 %21, !dbg !90
  %23 = load double, ptr %22, align 8, !dbg !95, !tbaa !35
  store double %23, ptr %9, align 8, !dbg !96, !tbaa !35
  br label %45, !dbg !97

24:                                               ; preds = %14
  %25 = load ptr, ptr %4, align 8, !dbg !98, !tbaa !63
  %26 = load i32, ptr %7, align 4, !dbg !100, !tbaa !61
  %27 = sext i32 %26 to i64, !dbg !98
  %28 = getelementptr inbounds double, ptr %25, i64 %27, !dbg !98
  %29 = load double, ptr %28, align 8, !dbg !101, !tbaa !35
  store double %29, ptr %9, align 8, !dbg !102, !tbaa !35
  %30 = load ptr, ptr %4, align 8, !dbg !103, !tbaa !63
  %31 = getelementptr inbounds double, ptr %30, i64 1, !dbg !103
  %32 = load double, ptr %31, align 8, !dbg !104, !tbaa !35
  %33 = load ptr, ptr %4, align 8, !dbg !105, !tbaa !63
  %34 = load i32, ptr %7, align 4, !dbg !106, !tbaa !61
  %35 = sext i32 %34 to i64, !dbg !105
  %36 = getelementptr inbounds double, ptr %33, i64 %35, !dbg !105
  store double %32, ptr %36, align 8, !dbg !107, !tbaa !35
  %37 = load i32, ptr %7, align 4, !dbg !108, !tbaa !61
  %38 = add nsw i32 %37, -1, !dbg !110
  store i32 %38, ptr %7, align 4, !dbg !111, !tbaa !61
  %39 = icmp eq i32 %38, 1, !dbg !112
  br i1 %39, label %40, label %44, !dbg !113

40:                                               ; preds = %24
  %41 = load double, ptr %9, align 8, !dbg !114, !tbaa !35
  %42 = load ptr, ptr %4, align 8, !dbg !116, !tbaa !63
  %43 = getelementptr inbounds double, ptr %42, i64 1, !dbg !116
  store double %41, ptr %43, align 8, !dbg !117, !tbaa !35
  call void @llvm.lifetime.end.p0(ptr %9) #6, !dbg !118
  call void @llvm.lifetime.end.p0(ptr %8) #6, !dbg !118
  call void @llvm.lifetime.end.p0(ptr %7) #6, !dbg !118
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !118
  call void @llvm.lifetime.end.p0(ptr %5) #6, !dbg !118
  ret void, !dbg !119

44:                                               ; preds = %24
  br label %45

45:                                               ; preds = %44, %17
  %46 = load i32, ptr %8, align 4, !dbg !120, !tbaa !61
  store i32 %46, ptr %5, align 4, !dbg !121, !tbaa !61
  %47 = load i32, ptr %8, align 4, !dbg !122, !tbaa !61
  %48 = shl i32 %47, 1, !dbg !123
  store i32 %48, ptr %6, align 4, !dbg !124, !tbaa !61
  br label %49, !dbg !125

49:                                               ; preds = %97, %45
  %50 = load i32, ptr %6, align 4, !dbg !126, !tbaa !61
  %51 = load i32, ptr %7, align 4, !dbg !127, !tbaa !61
  %52 = icmp sle i32 %50, %51, !dbg !128
  br i1 %52, label %53, label %98, !dbg !129

53:                                               ; preds = %49
  %54 = load i32, ptr %6, align 4, !dbg !130, !tbaa !61
  %55 = load i32, ptr %7, align 4, !dbg !133, !tbaa !61
  %56 = icmp slt i32 %54, %55, !dbg !134
  br i1 %56, label %57, label %73, !dbg !135

57:                                               ; preds = %53
  %58 = load ptr, ptr %4, align 8, !dbg !136, !tbaa !63
  %59 = load i32, ptr %6, align 4, !dbg !137, !tbaa !61
  %60 = sext i32 %59 to i64, !dbg !136
  %61 = getelementptr inbounds double, ptr %58, i64 %60, !dbg !136
  %62 = load double, ptr %61, align 8, !dbg !136, !tbaa !35
  %63 = load ptr, ptr %4, align 8, !dbg !138, !tbaa !63
  %64 = load i32, ptr %6, align 4, !dbg !139, !tbaa !61
  %65 = add nsw i32 %64, 1, !dbg !140
  %66 = sext i32 %65 to i64, !dbg !138
  %67 = getelementptr inbounds double, ptr %63, i64 %66, !dbg !138
  %68 = load double, ptr %67, align 8, !dbg !138, !tbaa !35
  %69 = fcmp olt double %62, %68, !dbg !141
  br i1 %69, label %70, label %73, !dbg !142

70:                                               ; preds = %57
  %71 = load i32, ptr %6, align 4, !dbg !143, !tbaa !61
  %72 = add nsw i32 %71, 1, !dbg !145
  store i32 %72, ptr %6, align 4, !dbg !146, !tbaa !61
  br label %73, !dbg !147

73:                                               ; preds = %70, %57, %53
  %74 = load double, ptr %9, align 8, !dbg !148, !tbaa !35
  %75 = load ptr, ptr %4, align 8, !dbg !150, !tbaa !63
  %76 = load i32, ptr %6, align 4, !dbg !151, !tbaa !61
  %77 = sext i32 %76 to i64, !dbg !150
  %78 = getelementptr inbounds double, ptr %75, i64 %77, !dbg !150
  %79 = load double, ptr %78, align 8, !dbg !150, !tbaa !35
  %80 = fcmp olt double %74, %79, !dbg !152
  br i1 %80, label %81, label %94, !dbg !153

81:                                               ; preds = %73
  %82 = load ptr, ptr %4, align 8, !dbg !154, !tbaa !63
  %83 = load i32, ptr %6, align 4, !dbg !156, !tbaa !61
  %84 = sext i32 %83 to i64, !dbg !154
  %85 = getelementptr inbounds double, ptr %82, i64 %84, !dbg !154
  %86 = load double, ptr %85, align 8, !dbg !157, !tbaa !35
  %87 = load ptr, ptr %4, align 8, !dbg !158, !tbaa !63
  %88 = load i32, ptr %5, align 4, !dbg !159, !tbaa !61
  %89 = sext i32 %88 to i64, !dbg !158
  %90 = getelementptr inbounds double, ptr %87, i64 %89, !dbg !158
  store double %86, ptr %90, align 8, !dbg !160, !tbaa !35
  %91 = load i32, ptr %6, align 4, !dbg !161, !tbaa !61
  store i32 %91, ptr %5, align 4, !dbg !162, !tbaa !61
  %92 = load i32, ptr %6, align 4, !dbg !163, !tbaa !61
  %93 = add nsw i32 %92, %91, !dbg !164
  store i32 %93, ptr %6, align 4, !dbg !165, !tbaa !61
  br label %97, !dbg !166

94:                                               ; preds = %73
  %95 = load i32, ptr %7, align 4, !dbg !167, !tbaa !61
  %96 = add nsw i32 %95, 1, !dbg !169
  store i32 %96, ptr %6, align 4, !dbg !170, !tbaa !61
  br label %97

97:                                               ; preds = %94, %81
  br label %49, !dbg !125, !llvm.loop !171

98:                                               ; preds = %49
  %99 = load double, ptr %9, align 8, !dbg !174, !tbaa !35
  %100 = load ptr, ptr %4, align 8, !dbg !175, !tbaa !63
  %101 = load i32, ptr %5, align 4, !dbg !176, !tbaa !61
  %102 = sext i32 %101 to i64, !dbg !175
  %103 = getelementptr inbounds double, ptr %100, i64 %102, !dbg !175
  store double %99, ptr %103, align 8, !dbg !177, !tbaa !35
  br label %14, !dbg !178, !llvm.loop !179
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !182 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca ptr, align 8
  %8 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !61
    #dbg_declare(ptr %4, !186, !DIExpression(), !191)
  store ptr %1, ptr %5, align 8, !tbaa !192
    #dbg_declare(ptr %5, !187, !DIExpression(), !195)
  call void @llvm.lifetime.start.p0(ptr %6) #6, !dbg !196
    #dbg_declare(ptr %6, !188, !DIExpression(), !197)
  %9 = load i32, ptr %4, align 4, !dbg !198, !tbaa !61
  %10 = icmp eq i32 %9, 2, !dbg !199
  br i1 %10, label %11, label %16, !dbg !200

11:                                               ; preds = %2
  %12 = load ptr, ptr %5, align 8, !dbg !201, !tbaa !192
  %13 = getelementptr inbounds ptr, ptr %12, i64 1, !dbg !201
  %14 = load ptr, ptr %13, align 8, !dbg !201, !tbaa !202
  %15 = call i32 @atoi(ptr noundef %14) #7, !dbg !204
  br label %17, !dbg !205

16:                                               ; preds = %2
  br label %17, !dbg !205

17:                                               ; preds = %16, %11
  %18 = phi i32 [ %15, %11 ], [ 8000000, %16 ], !dbg !206
  store i32 %18, ptr %6, align 4, !dbg !207, !tbaa !61
  call void @llvm.lifetime.start.p0(ptr %7) #6, !dbg !208
    #dbg_declare(ptr %7, !189, !DIExpression(), !209)
  call void @llvm.lifetime.start.p0(ptr %8) #6, !dbg !210
    #dbg_declare(ptr %8, !190, !DIExpression(), !211)
  %19 = load i32, ptr %6, align 4, !dbg !212, !tbaa !61
  %20 = add nsw i32 %19, 1, !dbg !213
  %21 = sext i32 %20 to i64, !dbg !214
  %22 = mul i64 %21, 8, !dbg !215
  %23 = call noalias ptr @malloc(i64 noundef %22) #8, !dbg !216
  store ptr %23, ptr %7, align 8, !dbg !217, !tbaa !63
  store i32 1, ptr %8, align 4, !dbg !218, !tbaa !61
  br label %24, !dbg !220

24:                                               ; preds = %34, %17
  %25 = load i32, ptr %8, align 4, !dbg !221, !tbaa !61
  %26 = load i32, ptr %6, align 4, !dbg !223, !tbaa !61
  %27 = icmp sle i32 %25, %26, !dbg !224
  br i1 %27, label %28, label %37, !dbg !225

28:                                               ; preds = %24
  %29 = call double @gen_random(double noundef 1.000000e+00), !dbg !226
  %30 = load ptr, ptr %7, align 8, !dbg !228, !tbaa !63
  %31 = load i32, ptr %8, align 4, !dbg !229, !tbaa !61
  %32 = sext i32 %31 to i64, !dbg !228
  %33 = getelementptr inbounds double, ptr %30, i64 %32, !dbg !228
  store double %29, ptr %33, align 8, !dbg !230, !tbaa !35
  br label %34, !dbg !231

34:                                               ; preds = %28
  %35 = load i32, ptr %8, align 4, !dbg !232, !tbaa !61
  %36 = add nsw i32 %35, 1, !dbg !233
  store i32 %36, ptr %8, align 4, !dbg !234, !tbaa !61
  br label %24, !dbg !235, !llvm.loop !236

37:                                               ; preds = %24
  %38 = load i32, ptr %6, align 4, !dbg !239, !tbaa !61
  %39 = load ptr, ptr %7, align 8, !dbg !240, !tbaa !63
  call void @benchmark_heapsort(i32 noundef %38, ptr noundef %39), !dbg !241
  %40 = load ptr, ptr %7, align 8, !dbg !242, !tbaa !63
  %41 = load i32, ptr %6, align 4, !dbg !243, !tbaa !61
  %42 = sext i32 %41 to i64, !dbg !242
  %43 = getelementptr inbounds double, ptr %40, i64 %42, !dbg !242
  %44 = load double, ptr %43, align 8, !dbg !242, !tbaa !35
  %45 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %44), !dbg !244
  %46 = load ptr, ptr %7, align 8, !dbg !245, !tbaa !63
  call void @free(ptr noundef %46) #6, !dbg !246
  call void @llvm.lifetime.end.p0(ptr %8) #6, !dbg !247
  call void @llvm.lifetime.end.p0(ptr %7) #6, !dbg !247
  call void @llvm.lifetime.end.p0(ptr %6) #6, !dbg !247
  ret i32 0, !dbg !248
}

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #2 !dbg !249 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !202
    #dbg_declare(ptr %2, !256, !DIExpression(), !257)
  %3 = load ptr, ptr %2, align 8, !dbg !258, !tbaa !202
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #6, !dbg !259
  %5 = trunc i64 %4 to i32, !dbg !260
  ret i32 %5, !dbg !261
}

; Function Attrs: nounwind allocsize(0)
declare !dbg !262 noalias ptr @malloc(i64 noundef) #3

declare !dbg !268 i32 @printf(ptr noundef, ...) #4

; Function Attrs: nounwind
declare !dbg !273 void @free(ptr noundef) #5

; Function Attrs: nounwind
declare !dbg !276 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #5

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind allocsize(0) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nounwind }
attributes #7 = { nounwind willreturn memory(read) }
attributes #8 = { nounwind allocsize(0) }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!24, !25, !26, !27, !28}
!llvm.ident = !{!29}
!llvm.errno.tbaa = !{!30}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "last", scope: !2, file: !3, line: 17, type: !23, isLocal: true, isDefinition: true)
!2 = distinct !DISubprogram(name: "gen_random", scope: !3, file: !3, line: 16, type: !4, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !21, keyInstructions: true)
!3 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/heapsort.c", directory: ".", checksumkind: CSK_MD5, checksum: "d7570b867c73f428dc785dc6f023b59a")
!4 = !DISubroutineType(types: !5)
!5 = !{!6, !6}
!6 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !15, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10, !11, !14}
!9 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !6, size: 64)
!10 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!11 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !12, size: 64)
!12 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !13, size: 64)
!13 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!14 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!15 = !{!16}
!16 = !DIGlobalVariableExpression(var: !17, expr: !DIExpression())
!17 = distinct !DIGlobalVariable(scope: null, file: !3, line: 76, type: !18, isLocal: true, isDefinition: true)
!18 = !DICompositeType(tag: DW_TAG_array_type, baseType: !13, size: 32, elements: !19)
!19 = !{!20}
!20 = !DISubrange(count: 4)
!21 = !{!22, !0}
!22 = !DILocalVariable(name: "max", arg: 1, scope: !2, file: !3, line: 16, type: !6)
!23 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!24 = !{i32 7, !"Dwarf Version", i32 5}
!25 = !{i32 2, !"Debug Info Version", i32 3}
!26 = !{i32 8, !"PIC Level", i32 2}
!27 = !{i32 7, !"PIE Level", i32 2}
!28 = !{i32 7, !"uwtable", i32 2}
!29 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!30 = !{!31, !32, i64 0}
!31 = !{!"__libc_errno", !32, i64 0}
!32 = !{!"int", !33, i64 0}
!33 = !{!"omnipotent char", !34, i64 0}
!34 = !{!"Simple C/C++ TBAA"}
!35 = !{!36, !36, i64 0}
!36 = !{!"double", !33, i64 0}
!37 = !DILocation(line: 16, column: 19, scope: !2)
!38 = !DILocation(line: 18, column: 13, scope: !2)
!39 = !DILocation(line: 18, column: 28, scope: !2)
!40 = !{!41, !41, i64 0}
!41 = !{!"long", !33, i64 0}
!42 = !DILocation(line: 18, column: 33, scope: !2)
!43 = !DILocation(line: 18, column: 38, scope: !2)
!44 = !DILocation(line: 18, column: 44, scope: !2, atomGroup: 2, atomRank: 2)
!45 = !DILocation(line: 18, column: 25, scope: !2, atomGroup: 2, atomRank: 1)
!46 = !DILocation(line: 18, column: 19, scope: !2)
!47 = !DILocation(line: 18, column: 17, scope: !2)
!48 = !DILocation(line: 18, column: 50, scope: !2, atomGroup: 1, atomRank: 2)
!49 = !DILocation(line: 18, column: 5, scope: !2, atomGroup: 1, atomRank: 1)
!50 = distinct !DISubprogram(name: "benchmark_heapsort", scope: !3, file: !3, line: 22, type: !51, scopeLine: 22, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !53, keyInstructions: true)
!51 = !DISubroutineType(types: !52)
!52 = !{null, !10, !9}
!53 = !{!54, !55, !56, !57, !58, !59, !60}
!54 = !DILocalVariable(name: "n", arg: 1, scope: !50, file: !3, line: 22, type: !10)
!55 = !DILocalVariable(name: "ra", arg: 2, scope: !50, file: !3, line: 22, type: !9)
!56 = !DILocalVariable(name: "i", scope: !50, file: !3, line: 23, type: !10)
!57 = !DILocalVariable(name: "j", scope: !50, file: !3, line: 23, type: !10)
!58 = !DILocalVariable(name: "ir", scope: !50, file: !3, line: 24, type: !10)
!59 = !DILocalVariable(name: "l", scope: !50, file: !3, line: 25, type: !10)
!60 = !DILocalVariable(name: "rra", scope: !50, file: !3, line: 26, type: !6)
!61 = !{!32, !32, i64 0}
!62 = !DILocation(line: 22, column: 14, scope: !50)
!63 = !{!64, !64, i64 0}
!64 = !{!"p1 double", !65, i64 0}
!65 = !{!"any pointer", !33, i64 0}
!66 = !DILocation(line: 22, column: 25, scope: !50)
!67 = !DILocation(line: 23, column: 5, scope: !50)
!68 = !DILocation(line: 23, column: 9, scope: !50)
!69 = !DILocation(line: 23, column: 12, scope: !50)
!70 = !DILocation(line: 24, column: 5, scope: !50)
!71 = !DILocation(line: 24, column: 9, scope: !50)
!72 = !DILocation(line: 24, column: 14, scope: !50, atomGroup: 1, atomRank: 2)
!73 = !DILocation(line: 24, column: 9, scope: !50, atomGroup: 1, atomRank: 1)
!74 = !DILocation(line: 25, column: 5, scope: !50)
!75 = !DILocation(line: 25, column: 9, scope: !50)
!76 = !DILocation(line: 25, column: 14, scope: !50)
!77 = !DILocation(line: 25, column: 16, scope: !50)
!78 = !DILocation(line: 25, column: 22, scope: !50, atomGroup: 2, atomRank: 2)
!79 = !DILocation(line: 25, column: 9, scope: !50, atomGroup: 2, atomRank: 1)
!80 = !DILocation(line: 26, column: 5, scope: !50)
!81 = !DILocation(line: 26, column: 12, scope: !50)
!82 = !DILocation(line: 28, column: 5, scope: !50)
!83 = !DILocation(line: 29, column: 6, scope: !84)
!84 = distinct !DILexicalBlock(scope: !85, file: !3, line: 29, column: 6)
!85 = distinct !DILexicalBlock(scope: !86, file: !3, line: 28, column: 14)
!86 = distinct !DILexicalBlock(scope: !87, file: !3, line: 28, column: 5)
!87 = distinct !DILexicalBlock(scope: !50, file: !3, line: 28, column: 5)
!88 = !DILocation(line: 29, column: 8, scope: !84, atomGroup: 3, atomRank: 2)
!89 = !DILocation(line: 29, column: 8, scope: !84, atomGroup: 3, atomRank: 1)
!90 = !DILocation(line: 30, column: 12, scope: !91)
!91 = distinct !DILexicalBlock(scope: !84, file: !3, line: 29, column: 13)
!92 = !DILocation(line: 30, column: 15, scope: !91)
!93 = !DILocation(line: 30, column: 15, scope: !91, atomGroup: 5, atomRank: 2)
!94 = !DILocation(line: 30, column: 15, scope: !91, atomGroup: 5, atomRank: 1)
!95 = !DILocation(line: 30, column: 12, scope: !91, atomGroup: 4, atomRank: 2)
!96 = !DILocation(line: 30, column: 10, scope: !91, atomGroup: 4, atomRank: 1)
!97 = !DILocation(line: 31, column: 2, scope: !91)
!98 = !DILocation(line: 32, column: 19, scope: !99)
!99 = distinct !DILexicalBlock(scope: !84, file: !3, line: 31, column: 9)
!100 = !DILocation(line: 32, column: 22, scope: !99)
!101 = !DILocation(line: 32, column: 19, scope: !99, atomGroup: 6, atomRank: 2)
!102 = !DILocation(line: 32, column: 17, scope: !99, atomGroup: 6, atomRank: 1)
!103 = !DILocation(line: 33, column: 15, scope: !99)
!104 = !DILocation(line: 33, column: 15, scope: !99, atomGroup: 7, atomRank: 2)
!105 = !DILocation(line: 33, column: 6, scope: !99)
!106 = !DILocation(line: 33, column: 9, scope: !99)
!107 = !DILocation(line: 33, column: 13, scope: !99, atomGroup: 7, atomRank: 1)
!108 = !DILocation(line: 34, column: 10, scope: !109)
!109 = distinct !DILexicalBlock(scope: !99, file: !3, line: 34, column: 10)
!110 = !DILocation(line: 34, column: 10, scope: !109, atomGroup: 8, atomRank: 2)
!111 = !DILocation(line: 34, column: 10, scope: !109, atomGroup: 8, atomRank: 1)
!112 = !DILocation(line: 34, column: 15, scope: !109, atomGroup: 9, atomRank: 2)
!113 = !DILocation(line: 34, column: 15, scope: !109, atomGroup: 9, atomRank: 1)
!114 = !DILocation(line: 35, column: 11, scope: !115, atomGroup: 10, atomRank: 2)
!115 = distinct !DILexicalBlock(scope: !109, file: !3, line: 34, column: 21)
!116 = !DILocation(line: 35, column: 3, scope: !115)
!117 = !DILocation(line: 35, column: 9, scope: !115, atomGroup: 10, atomRank: 1)
!118 = !DILocation(line: 55, column: 1, scope: !50)
!119 = !DILocation(line: 55, column: 1, scope: !50, atomGroup: 26, atomRank: 1)
!120 = !DILocation(line: 40, column: 6, scope: !85, atomGroup: 12, atomRank: 2)
!121 = !DILocation(line: 40, column: 4, scope: !85, atomGroup: 12, atomRank: 1)
!122 = !DILocation(line: 41, column: 6, scope: !85)
!123 = !DILocation(line: 41, column: 8, scope: !85, atomGroup: 13, atomRank: 2)
!124 = !DILocation(line: 41, column: 4, scope: !85, atomGroup: 13, atomRank: 1)
!125 = !DILocation(line: 42, column: 2, scope: !85)
!126 = !DILocation(line: 42, column: 9, scope: !85)
!127 = !DILocation(line: 42, column: 14, scope: !85)
!128 = !DILocation(line: 42, column: 11, scope: !85, atomGroup: 14, atomRank: 1)
!129 = !DILocation(line: 42, column: 2, scope: !85, atomGroup: 15, atomRank: 1)
!130 = !DILocation(line: 43, column: 10, scope: !131)
!131 = distinct !DILexicalBlock(scope: !132, file: !3, line: 43, column: 10)
!132 = distinct !DILexicalBlock(scope: !85, file: !3, line: 42, column: 18)
!133 = !DILocation(line: 43, column: 14, scope: !131)
!134 = !DILocation(line: 43, column: 12, scope: !131, atomGroup: 16, atomRank: 2)
!135 = !DILocation(line: 43, column: 17, scope: !131, atomGroup: 16, atomRank: 1)
!136 = !DILocation(line: 43, column: 20, scope: !131)
!137 = !DILocation(line: 43, column: 23, scope: !131)
!138 = !DILocation(line: 43, column: 28, scope: !131)
!139 = !DILocation(line: 43, column: 31, scope: !131)
!140 = !DILocation(line: 43, column: 32, scope: !131)
!141 = !DILocation(line: 43, column: 26, scope: !131, atomGroup: 17, atomRank: 2)
!142 = !DILocation(line: 43, column: 17, scope: !131, atomGroup: 17, atomRank: 1)
!143 = !DILocation(line: 44, column: 15, scope: !144)
!144 = distinct !DILexicalBlock(scope: !131, file: !3, line: 43, column: 37)
!145 = !DILocation(line: 44, column: 15, scope: !144, atomGroup: 18, atomRank: 2)
!146 = !DILocation(line: 44, column: 15, scope: !144, atomGroup: 18, atomRank: 1)
!147 = !DILocation(line: 45, column: 13, scope: !144)
!148 = !DILocation(line: 46, column: 10, scope: !149)
!149 = distinct !DILexicalBlock(scope: !132, file: !3, line: 46, column: 10)
!150 = !DILocation(line: 46, column: 16, scope: !149)
!151 = !DILocation(line: 46, column: 19, scope: !149)
!152 = !DILocation(line: 46, column: 14, scope: !149, atomGroup: 19, atomRank: 2)
!153 = !DILocation(line: 46, column: 14, scope: !149, atomGroup: 19, atomRank: 1)
!154 = !DILocation(line: 47, column: 11, scope: !155)
!155 = distinct !DILexicalBlock(scope: !149, file: !3, line: 46, column: 23)
!156 = !DILocation(line: 47, column: 14, scope: !155)
!157 = !DILocation(line: 47, column: 11, scope: !155, atomGroup: 20, atomRank: 2)
!158 = !DILocation(line: 47, column: 3, scope: !155)
!159 = !DILocation(line: 47, column: 6, scope: !155)
!160 = !DILocation(line: 47, column: 9, scope: !155, atomGroup: 20, atomRank: 1)
!161 = !DILocation(line: 48, column: 13, scope: !155, atomGroup: 22, atomRank: 2)
!162 = !DILocation(line: 48, column: 11, scope: !155, atomGroup: 22, atomRank: 1)
!163 = !DILocation(line: 48, column: 5, scope: !155)
!164 = !DILocation(line: 48, column: 5, scope: !155, atomGroup: 21, atomRank: 2)
!165 = !DILocation(line: 48, column: 5, scope: !155, atomGroup: 21, atomRank: 1)
!166 = !DILocation(line: 49, column: 6, scope: !155)
!167 = !DILocation(line: 50, column: 7, scope: !168)
!168 = distinct !DILexicalBlock(scope: !149, file: !3, line: 49, column: 13)
!169 = !DILocation(line: 50, column: 10, scope: !168, atomGroup: 23, atomRank: 2)
!170 = !DILocation(line: 50, column: 5, scope: !168, atomGroup: 23, atomRank: 1)
!171 = distinct !{!171, !125, !172, !173}
!172 = !DILocation(line: 52, column: 2, scope: !85)
!173 = !{!"llvm.loop.mustprogress"}
!174 = !DILocation(line: 53, column: 10, scope: !85, atomGroup: 24, atomRank: 2)
!175 = !DILocation(line: 53, column: 2, scope: !85)
!176 = !DILocation(line: 53, column: 5, scope: !85)
!177 = !DILocation(line: 53, column: 8, scope: !85, atomGroup: 24, atomRank: 1)
!178 = !DILocation(line: 28, column: 5, scope: !86, atomGroup: 25, atomRank: 1)
!179 = distinct !{!179, !180, !181}
!180 = !DILocation(line: 28, column: 5, scope: !87)
!181 = !DILocation(line: 54, column: 5, scope: !87)
!182 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 58, type: !183, scopeLine: 58, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !185, keyInstructions: true)
!183 = !DISubroutineType(types: !184)
!184 = !{!10, !10, !11}
!185 = !{!186, !187, !188, !189, !190}
!186 = !DILocalVariable(name: "argc", arg: 1, scope: !182, file: !3, line: 58, type: !10)
!187 = !DILocalVariable(name: "argv", arg: 2, scope: !182, file: !3, line: 58, type: !11)
!188 = !DILocalVariable(name: "N", scope: !182, file: !3, line: 64, type: !10)
!189 = !DILocalVariable(name: "ary", scope: !182, file: !3, line: 65, type: !9)
!190 = !DILocalVariable(name: "i", scope: !182, file: !3, line: 66, type: !10)
!191 = !DILocation(line: 58, column: 10, scope: !182)
!192 = !{!193, !193, i64 0}
!193 = !{!"p2 omnipotent char", !194, i64 0}
!194 = !{!"any p2 pointer", !65, i64 0}
!195 = !DILocation(line: 58, column: 22, scope: !182)
!196 = !DILocation(line: 64, column: 5, scope: !182)
!197 = !DILocation(line: 64, column: 9, scope: !182)
!198 = !DILocation(line: 64, column: 15, scope: !182)
!199 = !DILocation(line: 64, column: 20, scope: !182, atomGroup: 2, atomRank: 2)
!200 = !DILocation(line: 64, column: 14, scope: !182, atomGroup: 2, atomRank: 1)
!201 = !DILocation(line: 64, column: 33, scope: !182)
!202 = !{!203, !203, i64 0}
!203 = !{!"p1 omnipotent char", !65, i64 0}
!204 = !DILocation(line: 64, column: 28, scope: !182)
!205 = !DILocation(line: 64, column: 14, scope: !182)
!206 = !DILocation(line: 64, column: 14, scope: !182, atomGroup: 1, atomRank: 2)
!207 = !DILocation(line: 64, column: 9, scope: !182, atomGroup: 1, atomRank: 1)
!208 = !DILocation(line: 65, column: 5, scope: !182)
!209 = !DILocation(line: 65, column: 13, scope: !182)
!210 = !DILocation(line: 66, column: 5, scope: !182)
!211 = !DILocation(line: 66, column: 9, scope: !182)
!212 = !DILocation(line: 69, column: 29, scope: !182)
!213 = !DILocation(line: 69, column: 30, scope: !182)
!214 = !DILocation(line: 69, column: 28, scope: !182)
!215 = !DILocation(line: 69, column: 34, scope: !182)
!216 = !DILocation(line: 69, column: 21, scope: !182, atomGroup: 3, atomRank: 2)
!217 = !DILocation(line: 69, column: 9, scope: !182, atomGroup: 3, atomRank: 1)
!218 = !DILocation(line: 70, column: 11, scope: !219, atomGroup: 4, atomRank: 1)
!219 = distinct !DILexicalBlock(scope: !182, file: !3, line: 70, column: 5)
!220 = !DILocation(line: 70, column: 10, scope: !219)
!221 = !DILocation(line: 70, column: 15, scope: !222)
!222 = distinct !DILexicalBlock(scope: !219, file: !3, line: 70, column: 5)
!223 = !DILocation(line: 70, column: 18, scope: !222)
!224 = !DILocation(line: 70, column: 16, scope: !222, atomGroup: 5, atomRank: 1)
!225 = !DILocation(line: 70, column: 5, scope: !219, atomGroup: 6, atomRank: 1)
!226 = !DILocation(line: 71, column: 11, scope: !227, atomGroup: 7, atomRank: 2)
!227 = distinct !DILexicalBlock(scope: !222, file: !3, line: 70, column: 26)
!228 = !DILocation(line: 71, column: 2, scope: !227)
!229 = !DILocation(line: 71, column: 6, scope: !227)
!230 = !DILocation(line: 71, column: 9, scope: !227, atomGroup: 7, atomRank: 1)
!231 = !DILocation(line: 72, column: 5, scope: !227, atomGroup: 9, atomRank: 1)
!232 = !DILocation(line: 70, column: 22, scope: !222)
!233 = !DILocation(line: 70, column: 22, scope: !222, atomGroup: 8, atomRank: 2)
!234 = !DILocation(line: 70, column: 22, scope: !222, atomGroup: 8, atomRank: 1)
!235 = !DILocation(line: 70, column: 5, scope: !222)
!236 = distinct !{!236, !237, !238, !173}
!237 = !DILocation(line: 70, column: 5, scope: !219)
!238 = !DILocation(line: 72, column: 5, scope: !219)
!239 = !DILocation(line: 74, column: 14, scope: !182)
!240 = !DILocation(line: 74, column: 17, scope: !182)
!241 = !DILocation(line: 74, column: 5, scope: !182)
!242 = !DILocation(line: 76, column: 20, scope: !182)
!243 = !DILocation(line: 76, column: 24, scope: !182)
!244 = !DILocation(line: 76, column: 5, scope: !182)
!245 = !DILocation(line: 78, column: 10, scope: !182)
!246 = !DILocation(line: 78, column: 5, scope: !182)
!247 = !DILocation(line: 80, column: 1, scope: !182)
!248 = !DILocation(line: 79, column: 5, scope: !182, atomGroup: 11, atomRank: 1)
!249 = distinct !DISubprogram(name: "atoi", scope: !250, file: !250, line: 485, type: !251, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !255, keyInstructions: true)
!250 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!251 = !DISubroutineType(types: !252)
!252 = !{!10, !253}
!253 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !254, size: 64)
!254 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !13)
!255 = !{!256}
!256 = !DILocalVariable(name: "__nptr", arg: 1, scope: !249, file: !250, line: 485, type: !253)
!257 = !DILocation(line: 485, column: 26, scope: !249)
!258 = !DILocation(line: 487, column: 24, scope: !249)
!259 = !DILocation(line: 487, column: 16, scope: !249, atomGroup: 1, atomRank: 3)
!260 = !DILocation(line: 487, column: 10, scope: !249, atomGroup: 1, atomRank: 2)
!261 = !DILocation(line: 487, column: 3, scope: !249, atomGroup: 1, atomRank: 1)
!262 = !DISubprogram(name: "malloc", scope: !250, file: !250, line: 676, type: !263, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!263 = !DISubroutineType(types: !264)
!264 = !{!14, !265}
!265 = !DIDerivedType(tag: DW_TAG_typedef, name: "size_t", file: !266, line: 18, baseType: !267)
!266 = !DIFile(filename: "/opt/llvm-23.1.5/lib/clang/23/include/__stddef_size_t.h", directory: "", checksumkind: CSK_MD5, checksum: "2c44e821a2b1951cde2eb0fb2e656867")
!267 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!268 = !DISubprogram(name: "printf", scope: !269, file: !269, line: 370, type: !270, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!269 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!270 = !DISubroutineType(types: !271)
!271 = !{!10, !272, null}
!272 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !253)
!273 = !DISubprogram(name: "free", scope: !250, file: !250, line: 691, type: !274, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!274 = !DISubroutineType(types: !275)
!275 = !{null, !14}
!276 = !DISubprogram(name: "strtol", scope: !250, file: !250, line: 181, type: !277, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!277 = !DISubroutineType(types: !278)
!278 = !{!23, !272, !279, !10}
!279 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !11)
