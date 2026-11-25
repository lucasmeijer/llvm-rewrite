; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/pi.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/pi.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Misc/pi.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [16 x i8] c"Starting PI...\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [45 x i8] c" x = %9.6f    y = %12.2f  low = %8d j = %7d\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [37 x i8] c"Pi = %9.6f ztot = %12.2f itot = %8d\0A\00", align 1, !dbg !12

; Function Attrs: nounwind uwtable
define dso_local void @myadd(ptr noundef %0, ptr noundef %1) #0 !dbg !34 {
  %3 = alloca ptr, align 8
  %4 = alloca ptr, align 8
  store ptr %0, ptr %3, align 8, !tbaa !41
    #dbg_declare(ptr %3, !39, !DIExpression(), !44)
  store ptr %1, ptr %4, align 8, !tbaa !41
    #dbg_declare(ptr %4, !40, !DIExpression(), !45)
  %5 = load ptr, ptr %3, align 8, !dbg !46, !tbaa !41
  %6 = load float, ptr %5, align 4, !dbg !47, !tbaa !48
  %7 = load ptr, ptr %4, align 8, !dbg !50, !tbaa !41
  %8 = load float, ptr %7, align 4, !dbg !51, !tbaa !48
  %9 = fadd float %6, %8, !dbg !52
  %10 = load ptr, ptr %3, align 8, !dbg !53, !tbaa !41
  store float %9, ptr %10, align 4, !dbg !54, !tbaa !48
  ret void, !dbg !55
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !56 {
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
  store i32 %0, ptr %4, align 4, !tbaa !78
    #dbg_declare(ptr %4, !62, !DIExpression(), !79)
  store ptr %1, ptr %5, align 8, !tbaa !80
    #dbg_declare(ptr %5, !63, !DIExpression(), !83)
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !84
    #dbg_declare(ptr %6, !64, !DIExpression(), !85)
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !84
    #dbg_declare(ptr %7, !65, !DIExpression(), !86)
  call void @llvm.lifetime.start.p0(ptr %8) #4, !dbg !84
    #dbg_declare(ptr %8, !66, !DIExpression(), !87)
  call void @llvm.lifetime.start.p0(ptr %9) #4, !dbg !84
    #dbg_declare(ptr %9, !67, !DIExpression(), !88)
  call void @llvm.lifetime.start.p0(ptr %10) #4, !dbg !84
    #dbg_declare(ptr %10, !68, !DIExpression(), !89)
  call void @llvm.lifetime.start.p0(ptr %11) #4, !dbg !84
    #dbg_declare(ptr %11, !69, !DIExpression(), !90)
  call void @llvm.lifetime.start.p0(ptr %12) #4, !dbg !84
    #dbg_declare(ptr %12, !70, !DIExpression(), !91)
  call void @llvm.lifetime.start.p0(ptr %13) #4, !dbg !84
    #dbg_declare(ptr %13, !71, !DIExpression(), !92)
  call void @llvm.lifetime.start.p0(ptr %14) #4, !dbg !84
    #dbg_declare(ptr %14, !72, !DIExpression(), !93)
  call void @llvm.lifetime.start.p0(ptr %15) #4, !dbg !94
    #dbg_declare(ptr %15, !73, !DIExpression(), !95)
  call void @llvm.lifetime.start.p0(ptr %16) #4, !dbg !94
    #dbg_declare(ptr %16, !74, !DIExpression(), !96)
  call void @llvm.lifetime.start.p0(ptr %17) #4, !dbg !94
    #dbg_declare(ptr %17, !75, !DIExpression(), !97)
  call void @llvm.lifetime.start.p0(ptr %18) #4, !dbg !94
    #dbg_declare(ptr %18, !76, !DIExpression(), !98)
  call void @llvm.lifetime.start.p0(ptr %19) #4, !dbg !94
    #dbg_declare(ptr %19, !77, !DIExpression(), !99)
  %20 = call i32 (ptr, ...) @printf(ptr noundef @.str), !dbg !100
  store float 0.000000e+00, ptr %6, align 4, !dbg !101, !tbaa !48
  store i64 1, ptr %15, align 8, !dbg !102, !tbaa !103
  store i64 1907, ptr %16, align 8, !dbg !105, !tbaa !103
  store float 5.813000e+03, ptr %7, align 4, !dbg !106, !tbaa !48
  store float 1.307000e+03, ptr %8, align 4, !dbg !107, !tbaa !48
  store float 5.471000e+03, ptr %9, align 4, !dbg !108, !tbaa !48
  store i64 40000000, ptr %17, align 8, !dbg !109, !tbaa !103
  store i64 1, ptr %18, align 8, !dbg !110, !tbaa !103
  br label %21, !dbg !112

21:                                               ; preds = %66, %2
  %22 = load i64, ptr %18, align 8, !dbg !113, !tbaa !103
  %23 = load i64, ptr %17, align 8, !dbg !115, !tbaa !103
  %24 = icmp sle i64 %22, %23, !dbg !116
  br i1 %24, label %25, label %69, !dbg !117

25:                                               ; preds = %21
  %26 = load i64, ptr %16, align 8, !dbg !118, !tbaa !103
  %27 = mul nsw i64 27611, %26, !dbg !120
  store i64 %27, ptr %19, align 8, !dbg !121, !tbaa !103
  %28 = load i64, ptr %19, align 8, !dbg !122, !tbaa !103
  %29 = load i64, ptr %19, align 8, !dbg !123, !tbaa !103
  %30 = sdiv i64 %29, 74383, !dbg !124
  %31 = mul nsw i64 74383, %30, !dbg !125
  %32 = sub nsw i64 %28, %31, !dbg !126
  store i64 %32, ptr %16, align 8, !dbg !127, !tbaa !103
  %33 = load i64, ptr %16, align 8, !dbg !128, !tbaa !103
  %34 = sitofp i64 %33 to float, !dbg !129
  %35 = fpext float %34 to double, !dbg !129
  %36 = fdiv double %35, 7.438300e+04, !dbg !130
  %37 = fptrunc double %36 to float, !dbg !131
  store float %37, ptr %10, align 4, !dbg !132, !tbaa !48
  %38 = load float, ptr %8, align 4, !dbg !133, !tbaa !48
  %39 = load float, ptr %7, align 4, !dbg !134, !tbaa !48
  %40 = fmul float %38, %39, !dbg !135
  store float %40, ptr %14, align 4, !dbg !136, !tbaa !48
  %41 = load float, ptr %14, align 4, !dbg !137, !tbaa !48
  %42 = load float, ptr %9, align 4, !dbg !138, !tbaa !48
  %43 = load float, ptr %14, align 4, !dbg !139, !tbaa !48
  %44 = load float, ptr %9, align 4, !dbg !140, !tbaa !48
  %45 = fdiv float %43, %44, !dbg !141
  %46 = fptosi float %45 to i64, !dbg !142
  %47 = sitofp i64 %46 to float, !dbg !142
  %48 = fneg float %42, !dbg !143
  %49 = call float @llvm.fmuladd.f32(float %48, float %47, float %41), !dbg !144
  store float %49, ptr %7, align 4, !dbg !145, !tbaa !48
  %50 = load float, ptr %7, align 4, !dbg !146, !tbaa !48
  %51 = load float, ptr %9, align 4, !dbg !147, !tbaa !48
  %52 = fdiv float %50, %51, !dbg !148
  store float %52, ptr %11, align 4, !dbg !149, !tbaa !48
  %53 = load float, ptr %10, align 4, !dbg !150, !tbaa !48
  %54 = load float, ptr %10, align 4, !dbg !151, !tbaa !48
  %55 = load float, ptr %11, align 4, !dbg !152, !tbaa !48
  %56 = load float, ptr %11, align 4, !dbg !153, !tbaa !48
  %57 = fmul float %55, %56, !dbg !154
  %58 = call float @llvm.fmuladd.f32(float %53, float %54, float %57), !dbg !155
  store float %58, ptr %12, align 4, !dbg !156, !tbaa !48
  call void @myadd(ptr noundef %6, ptr noundef %12), !dbg !157
  %59 = load float, ptr %12, align 4, !dbg !158, !tbaa !48
  %60 = fpext float %59 to double, !dbg !158
  %61 = fcmp ole double %60, 1.000000e+00, !dbg !160
  br i1 %61, label %62, label %65, !dbg !161

62:                                               ; preds = %25
  %63 = load i64, ptr %15, align 8, !dbg !162, !tbaa !103
  %64 = add nsw i64 %63, 1, !dbg !164
  store i64 %64, ptr %15, align 8, !dbg !165, !tbaa !103
  br label %65, !dbg !166

65:                                               ; preds = %62, %25
  br label %66, !dbg !167

66:                                               ; preds = %65
  %67 = load i64, ptr %18, align 8, !dbg !168, !tbaa !103
  %68 = add nsw i64 %67, 1, !dbg !169
  store i64 %68, ptr %18, align 8, !dbg !170, !tbaa !103
  br label %21, !dbg !171, !llvm.loop !172

69:                                               ; preds = %21
  %70 = load float, ptr %10, align 4, !dbg !176, !tbaa !48
  %71 = fpext float %70 to double, !dbg !176
  %72 = load float, ptr %11, align 4, !dbg !177, !tbaa !48
  %73 = fpext float %72 to double, !dbg !177
  %74 = load i64, ptr %15, align 8, !dbg !178, !tbaa !103
  %75 = trunc i64 %74 to i32, !dbg !179
  %76 = load i64, ptr %18, align 8, !dbg !180, !tbaa !103
  %77 = trunc i64 %76 to i32, !dbg !181
  %78 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %71, double noundef %73, i32 noundef %75, i32 noundef %77), !dbg !182
  %79 = load i64, ptr %15, align 8, !dbg !183, !tbaa !103
  %80 = sitofp i64 %79 to float, !dbg !184
  %81 = fpext float %80 to double, !dbg !184
  %82 = fmul double 4.000000e+00, %81, !dbg !185
  %83 = load i64, ptr %17, align 8, !dbg !186, !tbaa !103
  %84 = sitofp i64 %83 to float, !dbg !187
  %85 = fpext float %84 to double, !dbg !187
  %86 = fdiv double %82, %85, !dbg !188
  %87 = fptrunc double %86 to float, !dbg !189
  store float %87, ptr %13, align 4, !dbg !190, !tbaa !48
  %88 = load float, ptr %13, align 4, !dbg !191, !tbaa !48
  %89 = fpext float %88 to double, !dbg !191
  %90 = load float, ptr %6, align 4, !dbg !192, !tbaa !48
  %91 = fpext float %90 to double, !dbg !192
  %92 = fmul double %91, 0.000000e+00, !dbg !193
  %93 = load i64, ptr %17, align 8, !dbg !194, !tbaa !103
  %94 = trunc i64 %93 to i32, !dbg !195
  %95 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %89, double noundef %92, i32 noundef %94), !dbg !196
  call void @llvm.lifetime.end.p0(ptr %19) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %18) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %17) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %16) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %15) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %14) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %13) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %12) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %11) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %10) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %9) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %8) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !197
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !197
  ret i32 0, !dbg !198
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !199 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare float @llvm.fmuladd.f32(float, float, float) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!23, !24, !25, !26, !27}
!llvm.ident = !{!28}
!llvm.errno.tbaa = !{!29}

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
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !18, globals: !22, splitDebugInlining: false, nameTableKind: None)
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
!28 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"__libc_errno", !31, i64 0}
!31 = !{!"int", !32, i64 0}
!32 = !{!"omnipotent char", !33, i64 0}
!33 = !{!"Simple C/C++ TBAA"}
!34 = distinct !DISubprogram(name: "myadd", scope: !2, file: !2, line: 12, type: !35, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !38, keyInstructions: true)
!35 = !DISubroutineType(types: !36)
!36 = !{null, !37, !37}
!37 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !20, size: 64)
!38 = !{!39, !40}
!39 = !DILocalVariable(name: "sum", arg: 1, scope: !34, file: !2, line: 12, type: !37)
!40 = !DILocalVariable(name: "addend", arg: 2, scope: !34, file: !2, line: 12, type: !37)
!41 = !{!42, !42, i64 0}
!42 = !{!"p1 float", !43, i64 0}
!43 = !{!"any pointer", !32, i64 0}
!44 = !DILocation(line: 12, column: 19, scope: !34)
!45 = !DILocation(line: 12, column: 30, scope: !34)
!46 = !DILocation(line: 17, column: 15, scope: !34)
!47 = !DILocation(line: 17, column: 14, scope: !34)
!48 = !{!49, !49, i64 0}
!49 = !{!"float", !32, i64 0}
!50 = !DILocation(line: 17, column: 22, scope: !34)
!51 = !DILocation(line: 17, column: 21, scope: !34)
!52 = !DILocation(line: 17, column: 19, scope: !34, atomGroup: 1, atomRank: 2)
!53 = !DILocation(line: 17, column: 8, scope: !34)
!54 = !DILocation(line: 17, column: 12, scope: !34, atomGroup: 1, atomRank: 1)
!55 = !DILocation(line: 18, column: 1, scope: !34, atomGroup: 2, atomRank: 1)
!56 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 21, type: !57, scopeLine: 21, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !17, retainedNodes: !61, keyInstructions: true)
!57 = !DISubroutineType(types: !58)
!58 = !{!21, !21, !59}
!59 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !60, size: 64)
!60 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!61 = !{!62, !63, !64, !65, !66, !67, !68, !69, !70, !71, !72, !73, !74, !75, !76, !77}
!62 = !DILocalVariable(name: "argc", arg: 1, scope: !56, file: !2, line: 21, type: !21)
!63 = !DILocalVariable(name: "argv", arg: 2, scope: !56, file: !2, line: 21, type: !59)
!64 = !DILocalVariable(name: "ztot", scope: !56, file: !2, line: 22, type: !20)
!65 = !DILocalVariable(name: "yran", scope: !56, file: !2, line: 22, type: !20)
!66 = !DILocalVariable(name: "ymult", scope: !56, file: !2, line: 22, type: !20)
!67 = !DILocalVariable(name: "ymod", scope: !56, file: !2, line: 22, type: !20)
!68 = !DILocalVariable(name: "x", scope: !56, file: !2, line: 22, type: !20)
!69 = !DILocalVariable(name: "y", scope: !56, file: !2, line: 22, type: !20)
!70 = !DILocalVariable(name: "z", scope: !56, file: !2, line: 22, type: !20)
!71 = !DILocalVariable(name: "pi", scope: !56, file: !2, line: 22, type: !20)
!72 = !DILocalVariable(name: "prod", scope: !56, file: !2, line: 22, type: !20)
!73 = !DILocalVariable(name: "low", scope: !56, file: !2, line: 23, type: !19)
!74 = !DILocalVariable(name: "ixran", scope: !56, file: !2, line: 23, type: !19)
!75 = !DILocalVariable(name: "itot", scope: !56, file: !2, line: 23, type: !19)
!76 = !DILocalVariable(name: "j", scope: !56, file: !2, line: 23, type: !19)
!77 = !DILocalVariable(name: "iprod", scope: !56, file: !2, line: 23, type: !19)
!78 = !{!31, !31, i64 0}
!79 = !DILocation(line: 21, column: 14, scope: !56)
!80 = !{!81, !81, i64 0}
!81 = !{!"p2 omnipotent char", !82, i64 0}
!82 = !{!"any p2 pointer", !43, i64 0}
!83 = !DILocation(line: 21, column: 26, scope: !56)
!84 = !DILocation(line: 22, column: 4, scope: !56)
!85 = !DILocation(line: 22, column: 10, scope: !56)
!86 = !DILocation(line: 22, column: 16, scope: !56)
!87 = !DILocation(line: 22, column: 22, scope: !56)
!88 = !DILocation(line: 22, column: 29, scope: !56)
!89 = !DILocation(line: 22, column: 35, scope: !56)
!90 = !DILocation(line: 22, column: 38, scope: !56)
!91 = !DILocation(line: 22, column: 41, scope: !56)
!92 = !DILocation(line: 22, column: 44, scope: !56)
!93 = !DILocation(line: 22, column: 48, scope: !56)
!94 = !DILocation(line: 23, column: 4, scope: !56)
!95 = !DILocation(line: 23, column: 13, scope: !56)
!96 = !DILocation(line: 23, column: 18, scope: !56)
!97 = !DILocation(line: 23, column: 25, scope: !56)
!98 = !DILocation(line: 23, column: 31, scope: !56)
!99 = !DILocation(line: 23, column: 34, scope: !56)
!100 = !DILocation(line: 25, column: 7, scope: !56)
!101 = !DILocation(line: 26, column: 12, scope: !56, atomGroup: 1, atomRank: 1)
!102 = !DILocation(line: 27, column: 11, scope: !56, atomGroup: 2, atomRank: 1)
!103 = !{!104, !104, i64 0}
!104 = !{!"long", !32, i64 0}
!105 = !DILocation(line: 28, column: 13, scope: !56, atomGroup: 3, atomRank: 1)
!106 = !DILocation(line: 29, column: 12, scope: !56, atomGroup: 4, atomRank: 1)
!107 = !DILocation(line: 30, column: 13, scope: !56, atomGroup: 5, atomRank: 1)
!108 = !DILocation(line: 31, column: 12, scope: !56, atomGroup: 6, atomRank: 1)
!109 = !DILocation(line: 35, column: 12, scope: !56, atomGroup: 7, atomRank: 1)
!110 = !DILocation(line: 38, column: 12, scope: !111, atomGroup: 8, atomRank: 1)
!111 = distinct !DILexicalBlock(scope: !56, file: !2, line: 38, column: 7)
!112 = !DILocation(line: 38, column: 11, scope: !111)
!113 = !DILocation(line: 38, column: 16, scope: !114)
!114 = distinct !DILexicalBlock(scope: !111, file: !2, line: 38, column: 7)
!115 = !DILocation(line: 38, column: 19, scope: !114)
!116 = !DILocation(line: 38, column: 17, scope: !114, atomGroup: 9, atomRank: 1)
!117 = !DILocation(line: 38, column: 7, scope: !111, atomGroup: 10, atomRank: 1)
!118 = !DILocation(line: 48, column: 25, scope: !119)
!119 = distinct !DILexicalBlock(scope: !114, file: !2, line: 38, column: 30)
!120 = !DILocation(line: 48, column: 23, scope: !119, atomGroup: 11, atomRank: 2)
!121 = !DILocation(line: 48, column: 15, scope: !119, atomGroup: 11, atomRank: 1)
!122 = !DILocation(line: 49, column: 17, scope: !119)
!123 = !DILocation(line: 49, column: 42, scope: !119)
!124 = !DILocation(line: 49, column: 47, scope: !119)
!125 = !DILocation(line: 49, column: 30, scope: !119)
!126 = !DILocation(line: 49, column: 23, scope: !119, atomGroup: 12, atomRank: 2)
!127 = !DILocation(line: 49, column: 15, scope: !119, atomGroup: 12, atomRank: 1)
!128 = !DILocation(line: 50, column: 20, scope: !119)
!129 = !DILocation(line: 50, column: 13, scope: !119)
!130 = !DILocation(line: 50, column: 26, scope: !119, atomGroup: 13, atomRank: 3)
!131 = !DILocation(line: 50, column: 13, scope: !119, atomGroup: 13, atomRank: 2)
!132 = !DILocation(line: 50, column: 11, scope: !119, atomGroup: 13, atomRank: 1)
!133 = !DILocation(line: 51, column: 16, scope: !119)
!134 = !DILocation(line: 51, column: 24, scope: !119)
!135 = !DILocation(line: 51, column: 22, scope: !119, atomGroup: 14, atomRank: 2)
!136 = !DILocation(line: 51, column: 14, scope: !119, atomGroup: 14, atomRank: 1)
!137 = !DILocation(line: 52, column: 17, scope: !119)
!138 = !DILocation(line: 52, column: 24, scope: !119)
!139 = !DILocation(line: 52, column: 40, scope: !119)
!140 = !DILocation(line: 52, column: 45, scope: !119)
!141 = !DILocation(line: 52, column: 44, scope: !119)
!142 = !DILocation(line: 52, column: 29, scope: !119)
!143 = !DILocation(line: 52, column: 22, scope: !119)
!144 = !DILocation(line: 52, column: 22, scope: !119, atomGroup: 15, atomRank: 2)
!145 = !DILocation(line: 52, column: 14, scope: !119, atomGroup: 15, atomRank: 1)
!146 = !DILocation(line: 53, column: 13, scope: !119)
!147 = !DILocation(line: 53, column: 20, scope: !119)
!148 = !DILocation(line: 53, column: 18, scope: !119, atomGroup: 16, atomRank: 2)
!149 = !DILocation(line: 53, column: 11, scope: !119, atomGroup: 16, atomRank: 1)
!150 = !DILocation(line: 54, column: 13, scope: !119)
!151 = !DILocation(line: 54, column: 15, scope: !119)
!152 = !DILocation(line: 54, column: 19, scope: !119)
!153 = !DILocation(line: 54, column: 21, scope: !119)
!154 = !DILocation(line: 54, column: 20, scope: !119)
!155 = !DILocation(line: 54, column: 17, scope: !119, atomGroup: 17, atomRank: 2)
!156 = !DILocation(line: 54, column: 11, scope: !119, atomGroup: 17, atomRank: 1)
!157 = !DILocation(line: 55, column: 9, scope: !119)
!158 = !DILocation(line: 56, column: 14, scope: !159)
!159 = distinct !DILexicalBlock(scope: !119, file: !2, line: 56, column: 14)
!160 = !DILocation(line: 56, column: 16, scope: !159, atomGroup: 18, atomRank: 2)
!161 = !DILocation(line: 56, column: 16, scope: !159, atomGroup: 18, atomRank: 1)
!162 = !DILocation(line: 57, column: 17, scope: !163)
!163 = distinct !DILexicalBlock(scope: !159, file: !2, line: 56, column: 25)
!164 = !DILocation(line: 57, column: 21, scope: !163, atomGroup: 19, atomRank: 2)
!165 = !DILocation(line: 57, column: 15, scope: !163, atomGroup: 19, atomRank: 1)
!166 = !DILocation(line: 58, column: 9, scope: !163)
!167 = !DILocation(line: 59, column: 7, scope: !119, atomGroup: 21, atomRank: 1)
!168 = !DILocation(line: 38, column: 26, scope: !114)
!169 = !DILocation(line: 38, column: 26, scope: !114, atomGroup: 20, atomRank: 2)
!170 = !DILocation(line: 38, column: 26, scope: !114, atomGroup: 20, atomRank: 1)
!171 = !DILocation(line: 38, column: 7, scope: !114)
!172 = distinct !{!172, !173, !174, !175}
!173 = !DILocation(line: 38, column: 7, scope: !111)
!174 = !DILocation(line: 59, column: 7, scope: !111)
!175 = !{!"llvm.loop.mustprogress"}
!176 = !DILocation(line: 60, column: 62, scope: !56)
!177 = !DILocation(line: 60, column: 64, scope: !56)
!178 = !DILocation(line: 60, column: 71, scope: !56)
!179 = !DILocation(line: 60, column: 66, scope: !56)
!180 = !DILocation(line: 60, column: 80, scope: !56)
!181 = !DILocation(line: 60, column: 75, scope: !56)
!182 = !DILocation(line: 60, column: 7, scope: !56)
!183 = !DILocation(line: 61, column: 25, scope: !56)
!184 = !DILocation(line: 61, column: 18, scope: !56)
!185 = !DILocation(line: 61, column: 16, scope: !56)
!186 = !DILocation(line: 61, column: 36, scope: !56)
!187 = !DILocation(line: 61, column: 29, scope: !56)
!188 = !DILocation(line: 61, column: 28, scope: !56, atomGroup: 22, atomRank: 3)
!189 = !DILocation(line: 61, column: 12, scope: !56, atomGroup: 22, atomRank: 2)
!190 = !DILocation(line: 61, column: 10, scope: !56, atomGroup: 22, atomRank: 1)
!191 = !DILocation(line: 62, column: 54, scope: !56)
!192 = !DILocation(line: 62, column: 57, scope: !56)
!193 = !DILocation(line: 62, column: 61, scope: !56)
!194 = !DILocation(line: 62, column: 71, scope: !56)
!195 = !DILocation(line: 62, column: 66, scope: !56)
!196 = !DILocation(line: 62, column: 7, scope: !56)
!197 = !DILocation(line: 64, column: 1, scope: !56)
!198 = !DILocation(line: 63, column: 7, scope: !56, atomGroup: 24, atomRank: 1)
!199 = !DISubprogram(name: "printf", scope: !200, file: !200, line: 370, type: !201, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!200 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!201 = !DISubroutineType(types: !202)
!202 = !{!21, !203, null}
!203 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !204)
!204 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !205, size: 64)
!205 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
