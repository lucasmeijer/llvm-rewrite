; @source: tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/random.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/random.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/random.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"%.9f\0A\00", align 1, !dbg !0
@gen_random.last = internal global i64 42, align 8, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !34 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !41
    #dbg_declare(ptr %4, !38, !DIExpression(), !42)
  store ptr %1, ptr %5, align 8, !tbaa !43
    #dbg_declare(ptr %5, !39, !DIExpression(), !47)
  call void @llvm.lifetime.start.p0(ptr %6) #5, !dbg !48
    #dbg_declare(ptr %6, !40, !DIExpression(), !49)
  %7 = load i32, ptr %4, align 4, !dbg !50, !tbaa !41
  %8 = icmp eq i32 %7, 2, !dbg !51
  br i1 %8, label %9, label %14, !dbg !52

9:                                                ; preds = %2
  %10 = load ptr, ptr %5, align 8, !dbg !53, !tbaa !43
  %11 = getelementptr inbounds ptr, ptr %10, i64 1, !dbg !53
  %12 = load ptr, ptr %11, align 8, !dbg !53, !tbaa !54
  %13 = call i32 @atoi(ptr noundef %12) #6, !dbg !56
  br label %15, !dbg !57

14:                                               ; preds = %2
  br label %15, !dbg !57

15:                                               ; preds = %14, %9
  %16 = phi i32 [ %13, %9 ], [ 400000000, %14 ], !dbg !57
  %17 = sub nsw i32 %16, 1, !dbg !58
  store i32 %17, ptr %6, align 4, !dbg !59, !tbaa !41
  br label %18, !dbg !60

18:                                               ; preds = %22, %15
  %19 = load i32, ptr %6, align 4, !dbg !61, !tbaa !41
  %20 = add nsw i32 %19, -1, !dbg !62
  store i32 %20, ptr %6, align 4, !dbg !63, !tbaa !41
  %21 = icmp ne i32 %19, 0, !dbg !64
  br i1 %21, label %22, label %24, !dbg !65

22:                                               ; preds = %18
  %23 = call double @gen_random(double noundef 1.000000e+02), !dbg !66
  br label %18, !dbg !60, !llvm.loop !68

24:                                               ; preds = %18
  %25 = call double @gen_random(double noundef 1.000000e+02), !dbg !71
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %25), !dbg !72
  call void @llvm.lifetime.end.p0(ptr %6) #5, !dbg !73
  ret i32 0, !dbg !74
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: inlinehint nounwind willreturn memory(read) uwtable
define available_externally i32 @atoi(ptr noundef nonnull %0) #2 !dbg !75 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !54
    #dbg_declare(ptr %2, !82, !DIExpression(), !83)
  %3 = load ptr, ptr %2, align 8, !dbg !84, !tbaa !54
  %4 = call i64 @strtol(ptr noundef %3, ptr noundef null, i32 noundef 10) #5, !dbg !85
  %5 = trunc i64 %4 to i32, !dbg !86
  ret i32 %5, !dbg !87
}

; Function Attrs: nounwind uwtable
define internal double @gen_random(double noundef %0) #0 !dbg !9 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8, !tbaa !88
    #dbg_declare(ptr %2, !21, !DIExpression(), !90)
  %3 = load i64, ptr @gen_random.last, align 8, !dbg !91, !tbaa !92
  %4 = mul nsw i64 %3, 3877, !dbg !94
  %5 = add nsw i64 %4, 29573, !dbg !95
  %6 = srem i64 %5, 139968, !dbg !96
  store i64 %6, ptr @gen_random.last, align 8, !dbg !97, !tbaa !92
  %7 = load double, ptr %2, align 8, !dbg !98, !tbaa !88
  %8 = load i64, ptr @gen_random.last, align 8, !dbg !99, !tbaa !92
  %9 = sitofp i64 %8 to double, !dbg !99
  %10 = fmul double %7, %9, !dbg !100
  %11 = fdiv double %10, 1.399680e+05, !dbg !101
  ret double %11, !dbg !102
}

declare !dbg !103 i32 @printf(ptr noundef, ...) #3

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare !dbg !108 i64 @strtol(ptr noundef, ptr noundef, i32 noundef) #4

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { inlinehint nounwind willreturn memory(read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nounwind }
attributes #6 = { nounwind willreturn memory(read) }

!llvm.dbg.cu = !{!13}
!llvm.module.flags = !{!23, !24, !25, !26, !27}
!llvm.ident = !{!28}
!llvm.errno.tbaa = !{!29}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 34, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Benchmarks/Shootout/random.c", directory: ".", checksumkind: CSK_MD5, checksum: "edd1ab6a0ccc1163b0397a7c87ef504d")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 48, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 6)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "last", scope: !9, file: !2, line: 17, type: !22, isLocal: true, isDefinition: true)
!9 = distinct !DISubprogram(name: "gen_random", scope: !2, file: !2, line: 16, type: !10, scopeLine: 16, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !13, retainedNodes: !20, keyInstructions: true)
!10 = !DISubroutineType(types: !11)
!11 = !{!12, !12}
!12 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!13 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !14, globals: !19, splitDebugInlining: false, nameTableKind: None)
!14 = !{!15, !16, !18}
!15 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!16 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !17, size: 64)
!17 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!18 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!19 = !{!0}
!20 = !{!21, !7}
!21 = !DILocalVariable(name: "max", arg: 1, scope: !9, file: !2, line: 16, type: !12)
!22 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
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
!34 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 23, type: !35, scopeLine: 23, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !13, retainedNodes: !37, keyInstructions: true)
!35 = !DISubroutineType(types: !36)
!36 = !{!15, !15, !16}
!37 = !{!38, !39, !40}
!38 = !DILocalVariable(name: "argc", arg: 1, scope: !34, file: !2, line: 23, type: !15)
!39 = !DILocalVariable(name: "argv", arg: 2, scope: !34, file: !2, line: 23, type: !16)
!40 = !DILocalVariable(name: "N", scope: !34, file: !2, line: 29, type: !15)
!41 = !{!31, !31, i64 0}
!42 = !DILocation(line: 23, column: 14, scope: !34)
!43 = !{!44, !44, i64 0}
!44 = !{!"p2 omnipotent char", !45, i64 0}
!45 = !{!"any p2 pointer", !46, i64 0}
!46 = !{!"any pointer", !32, i64 0}
!47 = !DILocation(line: 23, column: 26, scope: !34)
!48 = !DILocation(line: 29, column: 3, scope: !34)
!49 = !DILocation(line: 29, column: 7, scope: !34)
!50 = !DILocation(line: 29, column: 13, scope: !34)
!51 = !DILocation(line: 29, column: 18, scope: !34, atomGroup: 2, atomRank: 2)
!52 = !DILocation(line: 29, column: 12, scope: !34, atomGroup: 2, atomRank: 1)
!53 = !DILocation(line: 29, column: 31, scope: !34)
!54 = !{!55, !55, i64 0}
!55 = !{!"p1 omnipotent char", !46, i64 0}
!56 = !DILocation(line: 29, column: 26, scope: !34)
!57 = !DILocation(line: 29, column: 12, scope: !34)
!58 = !DILocation(line: 29, column: 50, scope: !34, atomGroup: 1, atomRank: 2)
!59 = !DILocation(line: 29, column: 7, scope: !34, atomGroup: 1, atomRank: 1)
!60 = !DILocation(line: 31, column: 3, scope: !34)
!61 = !DILocation(line: 31, column: 11, scope: !34)
!62 = !DILocation(line: 31, column: 11, scope: !34, atomGroup: 3, atomRank: 2)
!63 = !DILocation(line: 31, column: 11, scope: !34, atomGroup: 3, atomRank: 1)
!64 = !DILocation(line: 31, column: 3, scope: !34, atomGroup: 4, atomRank: 1)
!65 = !DILocation(line: 31, column: 3, scope: !34, atomGroup: 5, atomRank: 1)
!66 = !DILocation(line: 32, column: 5, scope: !67)
!67 = distinct !DILexicalBlock(scope: !34, file: !2, line: 31, column: 15)
!68 = distinct !{!68, !60, !69, !70}
!69 = !DILocation(line: 33, column: 3, scope: !34)
!70 = !{!"llvm.loop.mustprogress"}
!71 = !DILocation(line: 34, column: 20, scope: !34)
!72 = !DILocation(line: 34, column: 3, scope: !34)
!73 = !DILocation(line: 36, column: 1, scope: !34)
!74 = !DILocation(line: 35, column: 3, scope: !34, atomGroup: 7, atomRank: 1)
!75 = distinct !DISubprogram(name: "atoi", scope: !76, file: !76, line: 485, type: !77, scopeLine: 486, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !13, retainedNodes: !81, keyInstructions: true)
!76 = !DIFile(filename: "/usr/include/stdlib.h", directory: "", checksumkind: CSK_MD5, checksum: "70a7e0604cc4c4a352d0e5389fa91c9d")
!77 = !DISubroutineType(types: !78)
!78 = !{!15, !79}
!79 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !80, size: 64)
!80 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!81 = !{!82}
!82 = !DILocalVariable(name: "__nptr", arg: 1, scope: !75, file: !76, line: 485, type: !79)
!83 = !DILocation(line: 485, column: 26, scope: !75)
!84 = !DILocation(line: 487, column: 24, scope: !75)
!85 = !DILocation(line: 487, column: 16, scope: !75, atomGroup: 1, atomRank: 3)
!86 = !DILocation(line: 487, column: 10, scope: !75, atomGroup: 1, atomRank: 2)
!87 = !DILocation(line: 487, column: 3, scope: !75, atomGroup: 1, atomRank: 1)
!88 = !{!89, !89, i64 0}
!89 = !{!"double", !32, i64 0}
!90 = !DILocation(line: 16, column: 33, scope: !9)
!91 = !DILocation(line: 19, column: 11, scope: !9)
!92 = !{!93, !93, i64 0}
!93 = !{!"long", !32, i64 0}
!94 = !DILocation(line: 19, column: 16, scope: !9)
!95 = !DILocation(line: 19, column: 21, scope: !9)
!96 = !DILocation(line: 19, column: 27, scope: !9, atomGroup: 1, atomRank: 2)
!97 = !DILocation(line: 19, column: 8, scope: !9, atomGroup: 1, atomRank: 1)
!98 = !DILocation(line: 20, column: 11, scope: !9)
!99 = !DILocation(line: 20, column: 17, scope: !9)
!100 = !DILocation(line: 20, column: 15, scope: !9)
!101 = !DILocation(line: 20, column: 22, scope: !9, atomGroup: 2, atomRank: 2)
!102 = !DILocation(line: 20, column: 3, scope: !9, atomGroup: 2, atomRank: 1)
!103 = !DISubprogram(name: "printf", scope: !104, file: !104, line: 370, type: !105, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!104 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!105 = !DISubroutineType(types: !106)
!106 = !{!15, !107, null}
!107 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !79)
!108 = !DISubprogram(name: "strtol", scope: !76, file: !76, line: 181, type: !109, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!109 = !DISubroutineType(types: !110)
!110 = !{!22, !107, !111, !15}
!111 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !16)
