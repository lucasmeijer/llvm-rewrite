; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-05-CastFPToUint.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-05-CastFPToUint.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-05-CastFPToUint.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [30 x i8] c"DC = %lf, DS = %lf, DI = %lf\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [27 x i8] c"uc = %u, us = %u, ui = %u\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !30 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca double, align 8
  %7 = alloca double, align 8
  %8 = alloca double, align 8
  %9 = alloca i8, align 1
  %10 = alloca i16, align 2
  %11 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !45
    #dbg_declare(ptr %4, !37, !DIExpression(), !46)
  store ptr %1, ptr %5, align 8, !tbaa !47
    #dbg_declare(ptr %5, !38, !DIExpression(), !51)
  call void @llvm.lifetime.start.p0(ptr %6) #3, !dbg !52
    #dbg_declare(ptr %6, !39, !DIExpression(), !53)
  %12 = call double @getDC(), !dbg !54
  store double %12, ptr %6, align 8, !dbg !55, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %7) #3, !dbg !58
    #dbg_declare(ptr %7, !40, !DIExpression(), !59)
  %13 = call double @getDS(), !dbg !60
  store double %13, ptr %7, align 8, !dbg !61, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %8) #3, !dbg !62
    #dbg_declare(ptr %8, !41, !DIExpression(), !63)
  %14 = call double @getDI(), !dbg !64
  store double %14, ptr %8, align 8, !dbg !65, !tbaa !56
  call void @llvm.lifetime.start.p0(ptr %9) #3, !dbg !66
    #dbg_declare(ptr %9, !42, !DIExpression(), !67)
  %15 = load double, ptr %6, align 8, !dbg !68, !tbaa !56
  %16 = fptoui double %15 to i8, !dbg !69
  store i8 %16, ptr %9, align 1, !dbg !70, !tbaa !71
  call void @llvm.lifetime.start.p0(ptr %10) #3, !dbg !72
    #dbg_declare(ptr %10, !43, !DIExpression(), !73)
  %17 = load double, ptr %7, align 8, !dbg !74, !tbaa !56
  %18 = fptoui double %17 to i16, !dbg !75
  store i16 %18, ptr %10, align 2, !dbg !76, !tbaa !77
  call void @llvm.lifetime.start.p0(ptr %11) #3, !dbg !79
    #dbg_declare(ptr %11, !44, !DIExpression(), !80)
  %19 = load double, ptr %8, align 8, !dbg !81, !tbaa !56
  %20 = fptoui double %19 to i32, !dbg !82
  store i32 %20, ptr %11, align 4, !dbg !83, !tbaa !45
  %21 = load double, ptr %6, align 8, !dbg !84, !tbaa !56
  %22 = load double, ptr %7, align 8, !dbg !85, !tbaa !56
  %23 = load double, ptr %8, align 8, !dbg !86, !tbaa !56
  %24 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %21, double noundef %22, double noundef %23), !dbg !87
  %25 = load i8, ptr %9, align 1, !dbg !88, !tbaa !71
  %26 = zext i8 %25 to i32, !dbg !88
  %27 = load i16, ptr %10, align 2, !dbg !89, !tbaa !77
  %28 = zext i16 %27 to i32, !dbg !89
  %29 = load i32, ptr %11, align 4, !dbg !90, !tbaa !45
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %26, i32 noundef %28, i32 noundef %29), !dbg !91
  call void @llvm.lifetime.end.p0(ptr %11) #3, !dbg !92
  call void @llvm.lifetime.end.p0(ptr %10) #3, !dbg !92
  call void @llvm.lifetime.end.p0(ptr %9) #3, !dbg !92
  call void @llvm.lifetime.end.p0(ptr %8) #3, !dbg !92
  call void @llvm.lifetime.end.p0(ptr %7) #3, !dbg !92
  call void @llvm.lifetime.end.p0(ptr %6) #3, !dbg !92
  ret i32 0, !dbg !93
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

declare !dbg !94 i32 @printf(ptr noundef, ...) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind uwtable
define internal double @getDC() #0 !dbg !101 {
  ret double 2.400000e+02, !dbg !104
}

; Function Attrs: nounwind uwtable
define internal double @getDS() #0 !dbg !105 {
  ret double 6.552000e+04, !dbg !106
}

; Function Attrs: nounwind uwtable
define internal double @getDI() #0 !dbg !107 {
  ret double f0x41EFFFFFFE000000, !dbg !108
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!19, !20, !21, !22, !23}
!llvm.ident = !{!24}
!llvm.errno.tbaa = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 20, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-05-CastFPToUint.c", directory: ".", checksumkind: CSK_MD5, checksum: "4b1f5537056be78ce60b23b464019dc8")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 240, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 30)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 21, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 216, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 27)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !18, splitDebugInlining: false, nameTableKind: None)
!13 = !{!14, !15, !16, !17}
!14 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!15 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!16 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!17 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!18 = !{!0, !7}
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!25 = !{!26, !27, i64 0}
!26 = !{!"__libc_errno", !27, i64 0}
!27 = !{!"int", !28, i64 0}
!28 = !{!"omnipotent char", !29, i64 0}
!29 = !{!"Simple C/C++ TBAA"}
!30 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !31, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !36, keyInstructions: true)
!31 = !DISubroutineType(types: !32)
!32 = !{!33, !33, !34}
!33 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!34 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !35, size: 64)
!35 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!36 = !{!37, !38, !39, !40, !41, !42, !43, !44}
!37 = !DILocalVariable(name: "argc", arg: 1, scope: !30, file: !2, line: 13, type: !33)
!38 = !DILocalVariable(name: "argv", arg: 2, scope: !30, file: !2, line: 13, type: !34)
!39 = !DILocalVariable(name: "DC", scope: !30, file: !2, line: 14, type: !17)
!40 = !DILocalVariable(name: "DS", scope: !30, file: !2, line: 15, type: !17)
!41 = !DILocalVariable(name: "DI", scope: !30, file: !2, line: 16, type: !17)
!42 = !DILocalVariable(name: "uc", scope: !30, file: !2, line: 17, type: !14)
!43 = !DILocalVariable(name: "us", scope: !30, file: !2, line: 18, type: !15)
!44 = !DILocalVariable(name: "ui", scope: !30, file: !2, line: 19, type: !16)
!45 = !{!27, !27, i64 0}
!46 = !DILocation(line: 13, column: 10, scope: !30)
!47 = !{!48, !48, i64 0}
!48 = !{!"p2 omnipotent char", !49, i64 0}
!49 = !{!"any p2 pointer", !50, i64 0}
!50 = !{!"any pointer", !28, i64 0}
!51 = !DILocation(line: 13, column: 23, scope: !30)
!52 = !DILocation(line: 14, column: 3, scope: !30)
!53 = !DILocation(line: 14, column: 10, scope: !30)
!54 = !DILocation(line: 14, column: 15, scope: !30, atomGroup: 1, atomRank: 2)
!55 = !DILocation(line: 14, column: 10, scope: !30, atomGroup: 1, atomRank: 1)
!56 = !{!57, !57, i64 0}
!57 = !{!"double", !28, i64 0}
!58 = !DILocation(line: 15, column: 3, scope: !30)
!59 = !DILocation(line: 15, column: 10, scope: !30)
!60 = !DILocation(line: 15, column: 15, scope: !30, atomGroup: 2, atomRank: 2)
!61 = !DILocation(line: 15, column: 10, scope: !30, atomGroup: 2, atomRank: 1)
!62 = !DILocation(line: 16, column: 3, scope: !30)
!63 = !DILocation(line: 16, column: 10, scope: !30)
!64 = !DILocation(line: 16, column: 15, scope: !30, atomGroup: 3, atomRank: 2)
!65 = !DILocation(line: 16, column: 10, scope: !30, atomGroup: 3, atomRank: 1)
!66 = !DILocation(line: 17, column: 3, scope: !30)
!67 = !DILocation(line: 17, column: 18, scope: !30)
!68 = !DILocation(line: 17, column: 40, scope: !30, atomGroup: 4, atomRank: 3)
!69 = !DILocation(line: 17, column: 23, scope: !30, atomGroup: 4, atomRank: 2)
!70 = !DILocation(line: 17, column: 18, scope: !30, atomGroup: 4, atomRank: 1)
!71 = !{!28, !28, i64 0}
!72 = !DILocation(line: 18, column: 3, scope: !30)
!73 = !DILocation(line: 18, column: 18, scope: !30)
!74 = !DILocation(line: 18, column: 40, scope: !30, atomGroup: 5, atomRank: 3)
!75 = !DILocation(line: 18, column: 23, scope: !30, atomGroup: 5, atomRank: 2)
!76 = !DILocation(line: 18, column: 18, scope: !30, atomGroup: 5, atomRank: 1)
!77 = !{!78, !78, i64 0}
!78 = !{!"short", !28, i64 0}
!79 = !DILocation(line: 19, column: 3, scope: !30)
!80 = !DILocation(line: 19, column: 18, scope: !30)
!81 = !DILocation(line: 19, column: 40, scope: !30, atomGroup: 6, atomRank: 3)
!82 = !DILocation(line: 19, column: 23, scope: !30, atomGroup: 6, atomRank: 2)
!83 = !DILocation(line: 19, column: 18, scope: !30, atomGroup: 6, atomRank: 1)
!84 = !DILocation(line: 20, column: 44, scope: !30)
!85 = !DILocation(line: 20, column: 48, scope: !30)
!86 = !DILocation(line: 20, column: 52, scope: !30)
!87 = !DILocation(line: 20, column: 3, scope: !30)
!88 = !DILocation(line: 21, column: 41, scope: !30)
!89 = !DILocation(line: 21, column: 45, scope: !30)
!90 = !DILocation(line: 21, column: 49, scope: !30)
!91 = !DILocation(line: 21, column: 3, scope: !30)
!92 = !DILocation(line: 23, column: 1, scope: !30)
!93 = !DILocation(line: 22, column: 3, scope: !30, atomGroup: 8, atomRank: 1)
!94 = !DISubprogram(name: "printf", scope: !95, file: !95, line: 370, type: !96, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!95 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!96 = !DISubroutineType(types: !97)
!97 = !{!33, !98, null}
!98 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !99)
!99 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !100, size: 64)
!100 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!101 = distinct !DISubprogram(name: "getDC", scope: !2, file: !2, line: 25, type: !102, scopeLine: 25, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, keyInstructions: true)
!102 = !DISubroutineType(types: !103)
!103 = !{!17}
!104 = !DILocation(line: 25, column: 25, scope: !101, atomGroup: 1, atomRank: 1)
!105 = distinct !DISubprogram(name: "getDS", scope: !2, file: !2, line: 26, type: !102, scopeLine: 26, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, keyInstructions: true)
!106 = !DILocation(line: 26, column: 25, scope: !105, atomGroup: 1, atomRank: 1)
!107 = distinct !DISubprogram(name: "getDI", scope: !2, file: !2, line: 27, type: !102, scopeLine: 27, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition | DISPFlagOptimized, unit: !12, keyInstructions: true)
!108 = !DILocation(line: 27, column: 25, scope: !107, atomGroup: 1, atomRank: 1)
