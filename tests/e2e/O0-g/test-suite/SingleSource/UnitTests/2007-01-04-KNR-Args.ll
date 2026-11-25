; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2007-01-04-KNR-Args.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2007-01-04-KNR-Args.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-01-04-KNR-Args.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [25 x i8] c"%c %f %d %f %d %f %d %f\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @p1(i32 noundef %0, double noundef %1, i32 noundef %2, double noundef %3, i32 noundef %4, double noundef %5, i64 noundef %6, double noundef %7) #0 !dbg !16 {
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
  store i8 %18, ptr %10, align 1
    #dbg_declare(ptr %10, !25, !DIExpression(), !26)
  store float %19, ptr %11, align 4
    #dbg_declare(ptr %11, !27, !DIExpression(), !28)
  store i16 %20, ptr %12, align 2
    #dbg_declare(ptr %12, !29, !DIExpression(), !30)
  store double %3, ptr %13, align 8
    #dbg_declare(ptr %13, !31, !DIExpression(), !32)
  store i32 %4, ptr %14, align 4
    #dbg_declare(ptr %14, !33, !DIExpression(), !34)
  store float %21, ptr %15, align 4
    #dbg_declare(ptr %15, !35, !DIExpression(), !36)
  store i64 %6, ptr %16, align 8
    #dbg_declare(ptr %16, !37, !DIExpression(), !38)
  store double %7, ptr %17, align 8
    #dbg_declare(ptr %17, !39, !DIExpression(), !40)
  %22 = load i8, ptr %10, align 1, !dbg !41
  %23 = sext i8 %22 to i32, !dbg !41
  %24 = load float, ptr %11, align 4, !dbg !42
  %25 = fpext float %24 to double, !dbg !42
  %26 = load i16, ptr %12, align 2, !dbg !43
  %27 = sext i16 %26 to i32, !dbg !43
  %28 = load double, ptr %13, align 8, !dbg !44
  %29 = load i32, ptr %14, align 4, !dbg !45
  %30 = load float, ptr %15, align 4, !dbg !46
  %31 = fpext float %30 to double, !dbg !46
  %32 = load i64, ptr %16, align 8, !dbg !47
  %33 = load double, ptr %17, align 8, !dbg !48
  %34 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %23, double noundef %25, i32 noundef %27, double noundef %28, i32 noundef %29, double noundef %31, i64 noundef %32, double noundef %33), !dbg !49
  %35 = load i32, ptr %9, align 4, !dbg !50
  ret i32 %35, !dbg !50
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local void @p2(i8 noundef signext %0, float noundef %1, i16 noundef signext %2, double noundef %3, i32 noundef %4, float noundef %5, i64 noundef %6, double noundef %7) #0 !dbg !51 {
  %9 = alloca i8, align 1
  %10 = alloca float, align 4
  %11 = alloca i16, align 2
  %12 = alloca double, align 8
  %13 = alloca i32, align 4
  %14 = alloca float, align 4
  %15 = alloca i64, align 8
  %16 = alloca double, align 8
  store i8 %0, ptr %9, align 1
    #dbg_declare(ptr %9, !54, !DIExpression(), !55)
  store float %1, ptr %10, align 4
    #dbg_declare(ptr %10, !56, !DIExpression(), !57)
  store i16 %2, ptr %11, align 2
    #dbg_declare(ptr %11, !58, !DIExpression(), !59)
  store double %3, ptr %12, align 8
    #dbg_declare(ptr %12, !60, !DIExpression(), !61)
  store i32 %4, ptr %13, align 4
    #dbg_declare(ptr %13, !62, !DIExpression(), !63)
  store float %5, ptr %14, align 4
    #dbg_declare(ptr %14, !64, !DIExpression(), !65)
  store i64 %6, ptr %15, align 8
    #dbg_declare(ptr %15, !66, !DIExpression(), !67)
  store double %7, ptr %16, align 8
    #dbg_declare(ptr %16, !68, !DIExpression(), !69)
  %17 = load i8, ptr %9, align 1, !dbg !70
  %18 = sext i8 %17 to i32, !dbg !70
  %19 = load float, ptr %10, align 4, !dbg !71
  %20 = fpext float %19 to double, !dbg !71
  %21 = load i16, ptr %11, align 2, !dbg !72
  %22 = sext i16 %21 to i32, !dbg !72
  %23 = load double, ptr %12, align 8, !dbg !73
  %24 = load i32, ptr %13, align 4, !dbg !74
  %25 = load float, ptr %14, align 4, !dbg !75
  %26 = fpext float %25 to double, !dbg !75
  %27 = load i64, ptr %15, align 8, !dbg !76
  %28 = load double, ptr %16, align 8, !dbg !77
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %18, double noundef %20, i32 noundef %22, double noundef %23, i32 noundef %24, double noundef %26, i64 noundef %27, double noundef %28), !dbg !78
  ret void, !dbg !79
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !80 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !86, !DIExpression(), !87)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !88, !DIExpression(), !89)
  %6 = call i32 @p1(i32 noundef 97, double noundef 4.000000e+00, i32 noundef 1, double noundef 5.000000e+00, i32 noundef 2, double noundef 4.000000e+00, i64 noundef 3, double noundef 5.000000e+00), !dbg !90
  call void @p2(i8 noundef signext 97, float noundef 4.000000e+00, i16 noundef signext 1, double noundef 5.000000e+00, i32 noundef 2, float noundef 4.000000e+00, i64 noundef 3, double noundef 5.000000e+00), !dbg !91
  ret i32 0, !dbg !92
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-01-04-KNR-Args.c", directory: ".", checksumkind: CSK_MD5, checksum: "191d1875a2ce50666e1851cdc4fd96ea")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 200, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 25)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "p1", scope: !2, file: !2, line: 3, type: !17, scopeLine: 5, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !4, !20, !21, !22, !19, !20, !23, !22}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!21 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!22 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!23 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!24 = !{}
!25 = !DILocalVariable(name: "c", arg: 1, scope: !16, file: !2, line: 4, type: !4)
!26 = !DILocation(line: 4, column: 6, scope: !16)
!27 = !DILocalVariable(name: "f1", arg: 2, scope: !16, file: !2, line: 4, type: !20)
!28 = !DILocation(line: 4, column: 15, scope: !16)
!29 = !DILocalVariable(name: "s", arg: 3, scope: !16, file: !2, line: 4, type: !21)
!30 = !DILocation(line: 4, column: 25, scope: !16)
!31 = !DILocalVariable(name: "d1", arg: 4, scope: !16, file: !2, line: 4, type: !22)
!32 = !DILocation(line: 4, column: 35, scope: !16)
!33 = !DILocalVariable(name: "i", arg: 5, scope: !16, file: !2, line: 4, type: !19)
!34 = !DILocation(line: 4, column: 43, scope: !16)
!35 = !DILocalVariable(name: "f2", arg: 6, scope: !16, file: !2, line: 4, type: !20)
!36 = !DILocation(line: 4, column: 52, scope: !16)
!37 = !DILocalVariable(name: "l", arg: 7, scope: !16, file: !2, line: 4, type: !23)
!38 = !DILocation(line: 4, column: 61, scope: !16)
!39 = !DILocalVariable(name: "d2", arg: 8, scope: !16, file: !2, line: 4, type: !22)
!40 = !DILocation(line: 4, column: 71, scope: !16)
!41 = !DILocation(line: 6, column: 39, scope: !16)
!42 = !DILocation(line: 6, column: 42, scope: !16)
!43 = !DILocation(line: 6, column: 46, scope: !16)
!44 = !DILocation(line: 6, column: 49, scope: !16)
!45 = !DILocation(line: 6, column: 52, scope: !16)
!46 = !DILocation(line: 6, column: 55, scope: !16)
!47 = !DILocation(line: 6, column: 59, scope: !16)
!48 = !DILocation(line: 6, column: 62, scope: !16)
!49 = !DILocation(line: 6, column: 3, scope: !16)
!50 = !DILocation(line: 7, column: 1, scope: !16)
!51 = distinct !DISubprogram(name: "p2", scope: !2, file: !2, line: 9, type: !52, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!52 = !DISubroutineType(types: !53)
!53 = !{null, !4, !20, !21, !22, !19, !20, !23, !22}
!54 = !DILocalVariable(name: "c", arg: 1, scope: !51, file: !2, line: 9, type: !4)
!55 = !DILocation(line: 9, column: 15, scope: !51)
!56 = !DILocalVariable(name: "f1", arg: 2, scope: !51, file: !2, line: 9, type: !20)
!57 = !DILocation(line: 9, column: 24, scope: !51)
!58 = !DILocalVariable(name: "s", arg: 3, scope: !51, file: !2, line: 9, type: !21)
!59 = !DILocation(line: 9, column: 34, scope: !51)
!60 = !DILocalVariable(name: "d1", arg: 4, scope: !51, file: !2, line: 9, type: !22)
!61 = !DILocation(line: 9, column: 44, scope: !51)
!62 = !DILocalVariable(name: "i", arg: 5, scope: !51, file: !2, line: 9, type: !19)
!63 = !DILocation(line: 9, column: 52, scope: !51)
!64 = !DILocalVariable(name: "f2", arg: 6, scope: !51, file: !2, line: 9, type: !20)
!65 = !DILocation(line: 9, column: 61, scope: !51)
!66 = !DILocalVariable(name: "l", arg: 7, scope: !51, file: !2, line: 9, type: !23)
!67 = !DILocation(line: 9, column: 70, scope: !51)
!68 = !DILocalVariable(name: "d2", arg: 8, scope: !51, file: !2, line: 9, type: !22)
!69 = !DILocation(line: 9, column: 80, scope: !51)
!70 = !DILocation(line: 11, column: 39, scope: !51)
!71 = !DILocation(line: 11, column: 42, scope: !51)
!72 = !DILocation(line: 11, column: 46, scope: !51)
!73 = !DILocation(line: 11, column: 49, scope: !51)
!74 = !DILocation(line: 11, column: 52, scope: !51)
!75 = !DILocation(line: 11, column: 55, scope: !51)
!76 = !DILocation(line: 11, column: 59, scope: !51)
!77 = !DILocation(line: 11, column: 62, scope: !51)
!78 = !DILocation(line: 11, column: 3, scope: !51)
!79 = !DILocation(line: 12, column: 1, scope: !51)
!80 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 14, type: !81, scopeLine: 14, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!81 = !DISubroutineType(types: !82)
!82 = !{!19, !19, !83}
!83 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !84, size: 64)
!84 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !85, size: 64)
!85 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!86 = !DILocalVariable(name: "argc", arg: 1, scope: !80, file: !2, line: 14, type: !19)
!87 = !DILocation(line: 14, column: 14, scope: !80)
!88 = !DILocalVariable(name: "argv", arg: 2, scope: !80, file: !2, line: 14, type: !83)
!89 = !DILocation(line: 14, column: 32, scope: !80)
!90 = !DILocation(line: 15, column: 3, scope: !80)
!91 = !DILocation(line: 16, column: 3, scope: !80)
!92 = !DILocation(line: 17, column: 3, scope: !80)
