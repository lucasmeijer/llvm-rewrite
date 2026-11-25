; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-05-CastFPToUint.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-05-CastFPToUint.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-08-05-CastFPToUint.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [30 x i8] c"DC = %lf, DS = %lf, DI = %lf\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [27 x i8] c"uc = %u, us = %u, ui = %u\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !26 {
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
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !33, !DIExpression(), !34)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !35, !DIExpression(), !36)
    #dbg_declare(ptr %6, !37, !DIExpression(), !38)
  %12 = call double @getDC(), !dbg !39
  store double %12, ptr %6, align 8, !dbg !38
    #dbg_declare(ptr %7, !40, !DIExpression(), !41)
  %13 = call double @getDS(), !dbg !42
  store double %13, ptr %7, align 8, !dbg !41
    #dbg_declare(ptr %8, !43, !DIExpression(), !44)
  %14 = call double @getDI(), !dbg !45
  store double %14, ptr %8, align 8, !dbg !44
    #dbg_declare(ptr %9, !46, !DIExpression(), !47)
  %15 = load double, ptr %6, align 8, !dbg !48
  %16 = fptoui double %15 to i8, !dbg !49
  store i8 %16, ptr %9, align 1, !dbg !47
    #dbg_declare(ptr %10, !50, !DIExpression(), !51)
  %17 = load double, ptr %7, align 8, !dbg !52
  %18 = fptoui double %17 to i16, !dbg !53
  store i16 %18, ptr %10, align 2, !dbg !51
    #dbg_declare(ptr %11, !54, !DIExpression(), !55)
  %19 = load double, ptr %8, align 8, !dbg !56
  %20 = fptoui double %19 to i32, !dbg !57
  store i32 %20, ptr %11, align 4, !dbg !55
  %21 = load double, ptr %6, align 8, !dbg !58
  %22 = load double, ptr %7, align 8, !dbg !59
  %23 = load double, ptr %8, align 8, !dbg !60
  %24 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %21, double noundef %22, double noundef %23), !dbg !61
  %25 = load i8, ptr %9, align 1, !dbg !62
  %26 = zext i8 %25 to i32, !dbg !62
  %27 = load i16, ptr %10, align 2, !dbg !63
  %28 = zext i16 %27 to i32, !dbg !63
  %29 = load i32, ptr %11, align 4, !dbg !64
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %26, i32 noundef %28, i32 noundef %29), !dbg !65
  ret i32 0, !dbg !66
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define internal double @getDC() #0 !dbg !67 {
  ret double 2.400000e+02, !dbg !70
}

; Function Attrs: noinline nounwind uwtable
define internal double @getDS() #0 !dbg !71 {
  ret double 6.552000e+04, !dbg !72
}

; Function Attrs: noinline nounwind uwtable
define internal double @getDI() #0 !dbg !73 {
  ret double f0x41EFFFFFFE000000, !dbg !74
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!19, !20, !21, !22, !23, !24}
!llvm.ident = !{!25}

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
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !13, globals: !18, splitDebugInlining: false, nameTableKind: None)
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
!24 = !{i32 7, !"frame-pointer", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !27, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !32)
!27 = !DISubroutineType(types: !28)
!28 = !{!29, !29, !30}
!29 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!30 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !31, size: 64)
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!32 = !{}
!33 = !DILocalVariable(name: "argc", arg: 1, scope: !26, file: !2, line: 13, type: !29)
!34 = !DILocation(line: 13, column: 10, scope: !26)
!35 = !DILocalVariable(name: "argv", arg: 2, scope: !26, file: !2, line: 13, type: !30)
!36 = !DILocation(line: 13, column: 23, scope: !26)
!37 = !DILocalVariable(name: "DC", scope: !26, file: !2, line: 14, type: !17)
!38 = !DILocation(line: 14, column: 10, scope: !26)
!39 = !DILocation(line: 14, column: 15, scope: !26)
!40 = !DILocalVariable(name: "DS", scope: !26, file: !2, line: 15, type: !17)
!41 = !DILocation(line: 15, column: 10, scope: !26)
!42 = !DILocation(line: 15, column: 15, scope: !26)
!43 = !DILocalVariable(name: "DI", scope: !26, file: !2, line: 16, type: !17)
!44 = !DILocation(line: 16, column: 10, scope: !26)
!45 = !DILocation(line: 16, column: 15, scope: !26)
!46 = !DILocalVariable(name: "uc", scope: !26, file: !2, line: 17, type: !14)
!47 = !DILocation(line: 17, column: 18, scope: !26)
!48 = !DILocation(line: 17, column: 40, scope: !26)
!49 = !DILocation(line: 17, column: 23, scope: !26)
!50 = !DILocalVariable(name: "us", scope: !26, file: !2, line: 18, type: !15)
!51 = !DILocation(line: 18, column: 18, scope: !26)
!52 = !DILocation(line: 18, column: 40, scope: !26)
!53 = !DILocation(line: 18, column: 23, scope: !26)
!54 = !DILocalVariable(name: "ui", scope: !26, file: !2, line: 19, type: !16)
!55 = !DILocation(line: 19, column: 18, scope: !26)
!56 = !DILocation(line: 19, column: 40, scope: !26)
!57 = !DILocation(line: 19, column: 23, scope: !26)
!58 = !DILocation(line: 20, column: 44, scope: !26)
!59 = !DILocation(line: 20, column: 48, scope: !26)
!60 = !DILocation(line: 20, column: 52, scope: !26)
!61 = !DILocation(line: 20, column: 3, scope: !26)
!62 = !DILocation(line: 21, column: 41, scope: !26)
!63 = !DILocation(line: 21, column: 45, scope: !26)
!64 = !DILocation(line: 21, column: 49, scope: !26)
!65 = !DILocation(line: 21, column: 3, scope: !26)
!66 = !DILocation(line: 22, column: 3, scope: !26)
!67 = distinct !DISubprogram(name: "getDC", scope: !2, file: !2, line: 25, type: !68, scopeLine: 25, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12)
!68 = !DISubroutineType(types: !69)
!69 = !{!17}
!70 = !DILocation(line: 25, column: 25, scope: !67)
!71 = distinct !DISubprogram(name: "getDS", scope: !2, file: !2, line: 26, type: !68, scopeLine: 26, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12)
!72 = !DILocation(line: 26, column: 25, scope: !71)
!73 = distinct !DISubprogram(name: "getDI", scope: !2, file: !2, line: 27, type: !68, scopeLine: 27, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !12)
!74 = !DILocation(line: 27, column: 25, scope: !73)
