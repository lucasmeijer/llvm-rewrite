; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2007-01-04-KNR-Args.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2007-01-04-KNR-Args.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-01-04-KNR-Args.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [25 x i8] c"%c %f %d %f %d %f %d %f\0A\00", align 1, !dbg !0

; Function Attrs: nounwind uwtable
define dso_local i32 @p1(i32 noundef %0, double noundef %1, i32 noundef %2, double noundef %3, i32 noundef %4, double noundef %5, i64 noundef %6, double noundef %7) #0 !dbg !20 {
  %9 = alloca i32, align 4
  %10 = alloca i8, align 1
  %11 = alloca float, align 4
  %12 = alloca i16, align 2
  %13 = alloca double, align 8
  %14 = alloca i32, align 4
  %15 = alloca float, align 4
  %16 = alloca i64, align 8
  %17 = alloca double, align 8
  %18 = trunc i32 %0 to i8
  %19 = fptrunc double %1 to float
  %20 = trunc i32 %2 to i16
  %21 = fptrunc double %5 to float
  store i8 %18, ptr %10, align 1, !tbaa !37
    #dbg_declare(ptr %10, !29, !DIExpression(), !38)
  store float %19, ptr %11, align 4, !tbaa !39
    #dbg_declare(ptr %11, !30, !DIExpression(), !41)
  store i16 %20, ptr %12, align 2, !tbaa !42
    #dbg_declare(ptr %12, !31, !DIExpression(), !44)
  store double %3, ptr %13, align 8, !tbaa !45
    #dbg_declare(ptr %13, !32, !DIExpression(), !47)
  store i32 %4, ptr %14, align 4, !tbaa !48
    #dbg_declare(ptr %14, !33, !DIExpression(), !49)
  store float %21, ptr %15, align 4, !tbaa !39
    #dbg_declare(ptr %15, !34, !DIExpression(), !50)
  store i64 %6, ptr %16, align 8, !tbaa !51
    #dbg_declare(ptr %16, !35, !DIExpression(), !53)
  store double %7, ptr %17, align 8, !tbaa !45
    #dbg_declare(ptr %17, !36, !DIExpression(), !54)
  %22 = load i8, ptr %10, align 1, !dbg !55, !tbaa !37
  %23 = sext i8 %22 to i32, !dbg !55
  %24 = load float, ptr %11, align 4, !dbg !56, !tbaa !39
  %25 = fpext float %24 to double, !dbg !56
  %26 = load i16, ptr %12, align 2, !dbg !57, !tbaa !42
  %27 = sext i16 %26 to i32, !dbg !57
  %28 = load double, ptr %13, align 8, !dbg !58, !tbaa !45
  %29 = load i32, ptr %14, align 4, !dbg !59, !tbaa !48
  %30 = load float, ptr %15, align 4, !dbg !60, !tbaa !39
  %31 = fpext float %30 to double, !dbg !60
  %32 = load i64, ptr %16, align 8, !dbg !61, !tbaa !51
  %33 = load double, ptr %17, align 8, !dbg !62, !tbaa !45
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %23, double noundef %25, i32 noundef %27, double noundef %28, i32 noundef %29, double noundef %31, i64 noundef %32, double noundef %33), !dbg !63
  %35 = load i32, ptr %9, align 4, !dbg !64
  ret i32 %35, !dbg !65
}

declare !dbg !66 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local void @p2(i8 noundef signext %0, float noundef %1, i16 noundef signext %2, double noundef %3, i32 noundef %4, float noundef %5, i64 noundef %6, double noundef %7) #0 !dbg !73 {
  %9 = alloca i8, align 1
  %10 = alloca float, align 4
  %11 = alloca i16, align 2
  %12 = alloca double, align 8
  %13 = alloca i32, align 4
  %14 = alloca float, align 4
  %15 = alloca i64, align 8
  %16 = alloca double, align 8
  store i8 %0, ptr %9, align 1, !tbaa !37
    #dbg_declare(ptr %9, !77, !DIExpression(), !85)
  store float %1, ptr %10, align 4, !tbaa !39
    #dbg_declare(ptr %10, !78, !DIExpression(), !86)
  store i16 %2, ptr %11, align 2, !tbaa !42
    #dbg_declare(ptr %11, !79, !DIExpression(), !87)
  store double %3, ptr %12, align 8, !tbaa !45
    #dbg_declare(ptr %12, !80, !DIExpression(), !88)
  store i32 %4, ptr %13, align 4, !tbaa !48
    #dbg_declare(ptr %13, !81, !DIExpression(), !89)
  store float %5, ptr %14, align 4, !tbaa !39
    #dbg_declare(ptr %14, !82, !DIExpression(), !90)
  store i64 %6, ptr %15, align 8, !tbaa !51
    #dbg_declare(ptr %15, !83, !DIExpression(), !91)
  store double %7, ptr %16, align 8, !tbaa !45
    #dbg_declare(ptr %16, !84, !DIExpression(), !92)
  %17 = load i8, ptr %9, align 1, !dbg !93, !tbaa !37
  %18 = sext i8 %17 to i32, !dbg !93
  %19 = load float, ptr %10, align 4, !dbg !94, !tbaa !39
  %20 = fpext float %19 to double, !dbg !94
  %21 = load i16, ptr %11, align 2, !dbg !95, !tbaa !42
  %22 = sext i16 %21 to i32, !dbg !95
  %23 = load double, ptr %12, align 8, !dbg !96, !tbaa !45
  %24 = load i32, ptr %13, align 4, !dbg !97, !tbaa !48
  %25 = load float, ptr %14, align 4, !dbg !98, !tbaa !39
  %26 = fpext float %25 to double, !dbg !98
  %27 = load i64, ptr %15, align 8, !dbg !99, !tbaa !51
  %28 = load double, ptr %16, align 8, !dbg !100, !tbaa !45
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %18, double noundef %20, i32 noundef %22, double noundef %23, i32 noundef %24, double noundef %26, i64 noundef %27, double noundef %28), !dbg !101
  ret void, !dbg !102
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !103 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !48
    #dbg_declare(ptr %4, !108, !DIExpression(), !110)
  store ptr %1, ptr %5, align 8, !tbaa !111
    #dbg_declare(ptr %5, !109, !DIExpression(), !115)
  %6 = call i32 @p1(i32 noundef 97, double noundef 4.000000e+00, i32 noundef 1, double noundef 5.000000e+00, i32 noundef 2, double noundef 4.000000e+00, i64 noundef 3, double noundef 5.000000e+00), !dbg !116
  call void @p2(i8 noundef signext 97, float noundef 4.000000e+00, i16 noundef signext 1, double noundef 5.000000e+00, i32 noundef 2, float noundef 4.000000e+00, i64 noundef 3, double noundef 5.000000e+00), !dbg !117
  ret i32 0, !dbg !118
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13}
!llvm.ident = !{!14}
!llvm.errno.tbaa = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-01-04-KNR-Args.c", directory: ".", checksumkind: CSK_MD5, checksum: "191d1875a2ce50666e1851cdc4fd96ea")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 200, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 25)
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
!20 = distinct !DISubprogram(name: "p1", scope: !2, file: !2, line: 3, type: !21, scopeLine: 5, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !28, keyInstructions: true)
!21 = !DISubroutineType(types: !22)
!22 = !{!23, !4, !24, !25, !26, !23, !24, !27, !26}
!23 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!24 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!25 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!26 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!27 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!28 = !{!29, !30, !31, !32, !33, !34, !35, !36}
!29 = !DILocalVariable(name: "c", arg: 1, scope: !20, file: !2, line: 4, type: !4)
!30 = !DILocalVariable(name: "f1", arg: 2, scope: !20, file: !2, line: 4, type: !24)
!31 = !DILocalVariable(name: "s", arg: 3, scope: !20, file: !2, line: 4, type: !25)
!32 = !DILocalVariable(name: "d1", arg: 4, scope: !20, file: !2, line: 4, type: !26)
!33 = !DILocalVariable(name: "i", arg: 5, scope: !20, file: !2, line: 4, type: !23)
!34 = !DILocalVariable(name: "f2", arg: 6, scope: !20, file: !2, line: 4, type: !24)
!35 = !DILocalVariable(name: "l", arg: 7, scope: !20, file: !2, line: 4, type: !27)
!36 = !DILocalVariable(name: "d2", arg: 8, scope: !20, file: !2, line: 4, type: !26)
!37 = !{!18, !18, i64 0}
!38 = !DILocation(line: 4, column: 6, scope: !20)
!39 = !{!40, !40, i64 0}
!40 = !{!"float", !18, i64 0}
!41 = !DILocation(line: 4, column: 15, scope: !20)
!42 = !{!43, !43, i64 0}
!43 = !{!"short", !18, i64 0}
!44 = !DILocation(line: 4, column: 25, scope: !20)
!45 = !{!46, !46, i64 0}
!46 = !{!"double", !18, i64 0}
!47 = !DILocation(line: 4, column: 35, scope: !20)
!48 = !{!17, !17, i64 0}
!49 = !DILocation(line: 4, column: 43, scope: !20)
!50 = !DILocation(line: 4, column: 52, scope: !20)
!51 = !{!52, !52, i64 0}
!52 = !{!"long", !18, i64 0}
!53 = !DILocation(line: 4, column: 61, scope: !20)
!54 = !DILocation(line: 4, column: 71, scope: !20)
!55 = !DILocation(line: 6, column: 39, scope: !20)
!56 = !DILocation(line: 6, column: 42, scope: !20)
!57 = !DILocation(line: 6, column: 46, scope: !20)
!58 = !DILocation(line: 6, column: 49, scope: !20)
!59 = !DILocation(line: 6, column: 52, scope: !20)
!60 = !DILocation(line: 6, column: 55, scope: !20)
!61 = !DILocation(line: 6, column: 59, scope: !20)
!62 = !DILocation(line: 6, column: 62, scope: !20)
!63 = !DILocation(line: 6, column: 3, scope: !20)
!64 = !DILocation(line: 7, column: 1, scope: !20, atomGroup: 1, atomRank: 2)
!65 = !DILocation(line: 7, column: 1, scope: !20, atomGroup: 1, atomRank: 1)
!66 = !DISubprogram(name: "printf", scope: !67, file: !67, line: 370, type: !68, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!67 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!68 = !DISubroutineType(types: !69)
!69 = !{!23, !70, null}
!70 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !71)
!71 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !72, size: 64)
!72 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!73 = distinct !DISubprogram(name: "p2", scope: !2, file: !2, line: 9, type: !74, scopeLine: 10, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !76, keyInstructions: true)
!74 = !DISubroutineType(types: !75)
!75 = !{null, !4, !24, !25, !26, !23, !24, !27, !26}
!76 = !{!77, !78, !79, !80, !81, !82, !83, !84}
!77 = !DILocalVariable(name: "c", arg: 1, scope: !73, file: !2, line: 9, type: !4)
!78 = !DILocalVariable(name: "f1", arg: 2, scope: !73, file: !2, line: 9, type: !24)
!79 = !DILocalVariable(name: "s", arg: 3, scope: !73, file: !2, line: 9, type: !25)
!80 = !DILocalVariable(name: "d1", arg: 4, scope: !73, file: !2, line: 9, type: !26)
!81 = !DILocalVariable(name: "i", arg: 5, scope: !73, file: !2, line: 9, type: !23)
!82 = !DILocalVariable(name: "f2", arg: 6, scope: !73, file: !2, line: 9, type: !24)
!83 = !DILocalVariable(name: "l", arg: 7, scope: !73, file: !2, line: 9, type: !27)
!84 = !DILocalVariable(name: "d2", arg: 8, scope: !73, file: !2, line: 9, type: !26)
!85 = !DILocation(line: 9, column: 15, scope: !73)
!86 = !DILocation(line: 9, column: 24, scope: !73)
!87 = !DILocation(line: 9, column: 34, scope: !73)
!88 = !DILocation(line: 9, column: 44, scope: !73)
!89 = !DILocation(line: 9, column: 52, scope: !73)
!90 = !DILocation(line: 9, column: 61, scope: !73)
!91 = !DILocation(line: 9, column: 70, scope: !73)
!92 = !DILocation(line: 9, column: 80, scope: !73)
!93 = !DILocation(line: 11, column: 39, scope: !73)
!94 = !DILocation(line: 11, column: 42, scope: !73)
!95 = !DILocation(line: 11, column: 46, scope: !73)
!96 = !DILocation(line: 11, column: 49, scope: !73)
!97 = !DILocation(line: 11, column: 52, scope: !73)
!98 = !DILocation(line: 11, column: 55, scope: !73)
!99 = !DILocation(line: 11, column: 59, scope: !73)
!100 = !DILocation(line: 11, column: 62, scope: !73)
!101 = !DILocation(line: 11, column: 3, scope: !73)
!102 = !DILocation(line: 12, column: 1, scope: !73, atomGroup: 1, atomRank: 1)
!103 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 14, type: !104, scopeLine: 14, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !7, retainedNodes: !107, keyInstructions: true)
!104 = !DISubroutineType(types: !105)
!105 = !{!23, !23, !106}
!106 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !71, size: 64)
!107 = !{!108, !109}
!108 = !DILocalVariable(name: "argc", arg: 1, scope: !103, file: !2, line: 14, type: !23)
!109 = !DILocalVariable(name: "argv", arg: 2, scope: !103, file: !2, line: 14, type: !106)
!110 = !DILocation(line: 14, column: 14, scope: !103)
!111 = !{!112, !112, i64 0}
!112 = !{!"p2 omnipotent char", !113, i64 0}
!113 = !{!"any p2 pointer", !114, i64 0}
!114 = !{!"any pointer", !18, i64 0}
!115 = !DILocation(line: 14, column: 32, scope: !103)
!116 = !DILocation(line: 15, column: 3, scope: !103)
!117 = !DILocation(line: 16, column: 3, scope: !103)
!118 = !DILocation(line: 17, column: 3, scope: !103, atomGroup: 1, atomRank: 1)
