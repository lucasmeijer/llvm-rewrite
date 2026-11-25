; @source: tests/e2e/src/float/long_double.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/long_double.c'
source_filename = "tests/e2e/src/float/long_double.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [18 x i8] c"%.18Lf %d %.18Lf\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [15 x i8] c"%.17g %lld %d\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !29 {
  %1 = alloca i32, align 4
  %2 = alloca x86_fp80, align 16
  %3 = alloca x86_fp80, align 16
  %4 = alloca x86_fp80, align 16
  %5 = alloca i32, align 4
  %6 = alloca double, align 8
  %7 = alloca i64, align 8
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #4, !dbg !41
    #dbg_declare(ptr %2, !34, !DIExpression(), !42)
  store x86_fp80 f0x3FFDAAAAAAAAAAAAAAAB, ptr %2, align 16, !dbg !43, !tbaa !44
  call void @llvm.lifetime.start.p0(ptr %3) #4, !dbg !46
    #dbg_declare(ptr %3, !35, !DIExpression(), !47)
  %8 = load x86_fp80, ptr %2, align 16, !dbg !48, !tbaa !44
  %9 = call x86_fp80 @llvm.fmuladd.f80(x86_fp80 %8, x86_fp80 3.000000e+00, x86_fp80 -1.000000e+00), !dbg !49
  store x86_fp80 %9, ptr %3, align 16, !dbg !50, !tbaa !44
  call void @llvm.lifetime.start.p0(ptr %4) #4, !dbg !51
    #dbg_declare(ptr %4, !36, !DIExpression(), !52)
  store x86_fp80 0.000000e+00, ptr %4, align 16, !dbg !53, !tbaa !44
  call void @llvm.lifetime.start.p0(ptr %5) #4, !dbg !54
    #dbg_declare(ptr %5, !37, !DIExpression(), !55)
  store i32 1, ptr %5, align 4, !dbg !56, !tbaa !57
  br label %10, !dbg !54

10:                                               ; preds = %23, %0
  %11 = load i32, ptr %5, align 4, !dbg !58, !tbaa !57
  %12 = icmp sle i32 %11, 50, !dbg !60
  br i1 %12, label %14, label %13, !dbg !61

13:                                               ; preds = %10
  call void @llvm.lifetime.end.p0(ptr %5) #4, !dbg !62
  br label %26

14:                                               ; preds = %10
  %15 = load i32, ptr %5, align 4, !dbg !63, !tbaa !57
  %16 = sitofp i32 %15 to x86_fp80, !dbg !64
  %17 = load i32, ptr %5, align 4, !dbg !65, !tbaa !57
  %18 = sitofp i32 %17 to x86_fp80, !dbg !65
  %19 = fmul x86_fp80 %16, %18, !dbg !66
  %20 = fdiv x86_fp80 1.000000e+00, %19, !dbg !67
  %21 = load x86_fp80, ptr %4, align 16, !dbg !68, !tbaa !44
  %22 = fadd x86_fp80 %21, %20, !dbg !69
  store x86_fp80 %22, ptr %4, align 16, !dbg !70, !tbaa !44
  br label %23, !dbg !71

23:                                               ; preds = %14
  %24 = load i32, ptr %5, align 4, !dbg !72, !tbaa !57
  %25 = add nsw i32 %24, 1, !dbg !73
  store i32 %25, ptr %5, align 4, !dbg !74, !tbaa !57
  br label %10, !dbg !62, !llvm.loop !75

26:                                               ; preds = %13
  %27 = load x86_fp80, ptr %2, align 16, !dbg !79, !tbaa !44
  %28 = load x86_fp80, ptr %3, align 16, !dbg !80, !tbaa !44
  %29 = fcmp olt x86_fp80 %28, 1.000000e-10, !dbg !81
  br i1 %29, label %30, label %33, !dbg !82

30:                                               ; preds = %26
  %31 = load x86_fp80, ptr %3, align 16, !dbg !83, !tbaa !44
  %32 = fcmp ogt x86_fp80 %31, -1.000000e-10, !dbg !84
  br label %33

33:                                               ; preds = %30, %26
  %34 = phi i1 [ false, %26 ], [ %32, %30 ], !dbg !85
  %35 = zext i1 %34 to i32, !dbg !86
  %36 = load x86_fp80, ptr %4, align 16, !dbg !87, !tbaa !44
  %37 = call i32 (ptr, ...) @printf(ptr noundef @.str, x86_fp80 noundef %27, i32 noundef %35, x86_fp80 noundef %36), !dbg !88
  call void @llvm.lifetime.start.p0(ptr %6) #4, !dbg !89
    #dbg_declare(ptr %6, !39, !DIExpression(), !90)
  %38 = load x86_fp80, ptr %4, align 16, !dbg !91, !tbaa !44
  %39 = fptrunc x86_fp80 %38 to double, !dbg !92
  store double %39, ptr %6, align 8, !dbg !93, !tbaa !94
  call void @llvm.lifetime.start.p0(ptr %7) #4, !dbg !96
    #dbg_declare(ptr %7, !40, !DIExpression(), !97)
  %40 = load x86_fp80, ptr %4, align 16, !dbg !98, !tbaa !44
  %41 = fmul x86_fp80 %40, 1.000000e+15, !dbg !99
  %42 = fptosi x86_fp80 %41 to i64, !dbg !100
  store i64 %42, ptr %7, align 8, !dbg !101, !tbaa !102
  %43 = load double, ptr %6, align 8, !dbg !104, !tbaa !94
  %44 = load i64, ptr %7, align 8, !dbg !105, !tbaa !102
  %45 = load x86_fp80, ptr %2, align 16, !dbg !106, !tbaa !44
  %46 = fcmp olt x86_fp80 %45, 3.400000e-01, !dbg !107
  %47 = zext i1 %46 to i32, !dbg !107
  %48 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef %43, i64 noundef %44, i32 noundef %47), !dbg !108
  call void @llvm.lifetime.end.p0(ptr %7) #4, !dbg !109
  call void @llvm.lifetime.end.p0(ptr %6) #4, !dbg !109
  call void @llvm.lifetime.end.p0(ptr %4) #4, !dbg !109
  call void @llvm.lifetime.end.p0(ptr %3) #4, !dbg !109
  call void @llvm.lifetime.end.p0(ptr %2) #4, !dbg !109
  ret i32 0, !dbg !110
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare x86_fp80 @llvm.fmuladd.f80(x86_fp80, x86_fp80, x86_fp80) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

declare !dbg !111 i32 @printf(ptr noundef, ...) #3

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!18, !19, !20, !21, !22}
!llvm.ident = !{!23}
!llvm.errno.tbaa = !{!24}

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
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !17, splitDebugInlining: false, nameTableKind: None)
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
!23 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!24 = !{!25, !26, i64 0}
!25 = !{!"__libc_errno", !26, i64 0}
!26 = !{!"int", !27, i64 0}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C/C++ TBAA"}
!29 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !30, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !33, keyInstructions: true)
!30 = !DISubroutineType(types: !31)
!31 = !{!32}
!32 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!33 = !{!34, !35, !36, !37, !39, !40}
!34 = !DILocalVariable(name: "a", scope: !29, file: !2, line: 3, type: !14)
!35 = !DILocalVariable(name: "b", scope: !29, file: !2, line: 4, type: !14)
!36 = !DILocalVariable(name: "c", scope: !29, file: !2, line: 5, type: !14)
!37 = !DILocalVariable(name: "i", scope: !38, file: !2, line: 6, type: !32)
!38 = distinct !DILexicalBlock(scope: !29, file: !2, line: 6, column: 3)
!39 = !DILocalVariable(name: "d", scope: !29, file: !2, line: 8, type: !15)
!40 = !DILocalVariable(name: "n", scope: !29, file: !2, line: 9, type: !16)
!41 = !DILocation(line: 3, column: 3, scope: !29)
!42 = !DILocation(line: 3, column: 15, scope: !29)
!43 = !DILocation(line: 3, column: 15, scope: !29, atomGroup: 1, atomRank: 1)
!44 = !{!45, !45, i64 0}
!45 = !{!"long double", !27, i64 0}
!46 = !DILocation(line: 4, column: 3, scope: !29)
!47 = !DILocation(line: 4, column: 15, scope: !29)
!48 = !DILocation(line: 4, column: 19, scope: !29)
!49 = !DILocation(line: 4, column: 28, scope: !29, atomGroup: 2, atomRank: 2)
!50 = !DILocation(line: 4, column: 15, scope: !29, atomGroup: 2, atomRank: 1)
!51 = !DILocation(line: 5, column: 3, scope: !29)
!52 = !DILocation(line: 5, column: 15, scope: !29)
!53 = !DILocation(line: 5, column: 15, scope: !29, atomGroup: 3, atomRank: 1)
!54 = !DILocation(line: 6, column: 8, scope: !38)
!55 = !DILocation(line: 6, column: 12, scope: !38)
!56 = !DILocation(line: 6, column: 12, scope: !38, atomGroup: 4, atomRank: 1)
!57 = !{!26, !26, i64 0}
!58 = !DILocation(line: 6, column: 19, scope: !59)
!59 = distinct !DILexicalBlock(scope: !38, file: !2, line: 6, column: 3)
!60 = !DILocation(line: 6, column: 21, scope: !59, atomGroup: 5, atomRank: 1)
!61 = !DILocation(line: 6, column: 3, scope: !38, atomGroup: 6, atomRank: 1)
!62 = !DILocation(line: 6, column: 3, scope: !59)
!63 = !DILocation(line: 6, column: 59, scope: !59)
!64 = !DILocation(line: 6, column: 46, scope: !59)
!65 = !DILocation(line: 6, column: 63, scope: !59)
!66 = !DILocation(line: 6, column: 61, scope: !59)
!67 = !DILocation(line: 6, column: 43, scope: !59)
!68 = !DILocation(line: 6, column: 35, scope: !59)
!69 = !DILocation(line: 6, column: 35, scope: !59, atomGroup: 7, atomRank: 2)
!70 = !DILocation(line: 6, column: 35, scope: !59, atomGroup: 7, atomRank: 1)
!71 = !DILocation(line: 6, column: 33, scope: !59, atomGroup: 9, atomRank: 1)
!72 = !DILocation(line: 6, column: 29, scope: !59)
!73 = !DILocation(line: 6, column: 29, scope: !59, atomGroup: 8, atomRank: 2)
!74 = !DILocation(line: 6, column: 29, scope: !59, atomGroup: 8, atomRank: 1)
!75 = distinct !{!75, !76, !77, !78}
!76 = !DILocation(line: 6, column: 3, scope: !38)
!77 = !DILocation(line: 6, column: 64, scope: !38)
!78 = !{!"llvm.loop.mustprogress"}
!79 = !DILocation(line: 7, column: 32, scope: !29)
!80 = !DILocation(line: 7, column: 35, scope: !29)
!81 = !DILocation(line: 7, column: 37, scope: !29, atomGroup: 10, atomRank: 2)
!82 = !DILocation(line: 7, column: 46, scope: !29, atomGroup: 10, atomRank: 1)
!83 = !DILocation(line: 7, column: 49, scope: !29)
!84 = !DILocation(line: 7, column: 51, scope: !29)
!85 = !DILocation(line: 0, scope: !29)
!86 = !DILocation(line: 7, column: 46, scope: !29)
!87 = !DILocation(line: 7, column: 62, scope: !29)
!88 = !DILocation(line: 7, column: 3, scope: !29)
!89 = !DILocation(line: 8, column: 3, scope: !29)
!90 = !DILocation(line: 8, column: 10, scope: !29)
!91 = !DILocation(line: 8, column: 22, scope: !29, atomGroup: 11, atomRank: 3)
!92 = !DILocation(line: 8, column: 14, scope: !29, atomGroup: 11, atomRank: 2)
!93 = !DILocation(line: 8, column: 10, scope: !29, atomGroup: 11, atomRank: 1)
!94 = !{!95, !95, i64 0}
!95 = !{!"double", !27, i64 0}
!96 = !DILocation(line: 9, column: 3, scope: !29)
!97 = !DILocation(line: 9, column: 13, scope: !29)
!98 = !DILocation(line: 9, column: 29, scope: !29)
!99 = !DILocation(line: 9, column: 31, scope: !29, atomGroup: 12, atomRank: 3)
!100 = !DILocation(line: 9, column: 17, scope: !29, atomGroup: 12, atomRank: 2)
!101 = !DILocation(line: 9, column: 13, scope: !29, atomGroup: 12, atomRank: 1)
!102 = !{!103, !103, i64 0}
!103 = !{!"long long", !27, i64 0}
!104 = !DILocation(line: 10, column: 29, scope: !29)
!105 = !DILocation(line: 10, column: 32, scope: !29)
!106 = !DILocation(line: 10, column: 35, scope: !29)
!107 = !DILocation(line: 10, column: 37, scope: !29)
!108 = !DILocation(line: 10, column: 3, scope: !29)
!109 = !DILocation(line: 12, column: 1, scope: !29)
!110 = !DILocation(line: 11, column: 3, scope: !29, atomGroup: 14, atomRank: 1)
!111 = !DISubprogram(name: "printf", scope: !112, file: !112, line: 370, type: !113, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!112 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!113 = !DISubroutineType(types: !114)
!114 = !{!32, !115, null}
!115 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !116)
!116 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !117, size: 64)
!117 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
