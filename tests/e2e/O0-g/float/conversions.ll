; @source: tests/e2e/src/float/conversions.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/float/conversions.c'
source_filename = "tests/e2e/src/float/conversions.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [21 x i8] c"%lld %lld %.3f %.3f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [9 x i8] c"%u %llu\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [21 x i8] c"%.1f %.1f %.1f %.1f\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [16 x i8] c"%.1f %.1f %.1f\0A\00", align 1, !dbg !14

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !34 {
  %1 = alloca i32, align 4
  %2 = alloca [7 x double], align 16
  %3 = alloca i32, align 4
  %4 = alloca double, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca i8, align 1
  %9 = alloca i8, align 1
  %10 = alloca i16, align 2
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !39, !DIExpression(), !43)
  call void @llvm.memset.p0.i64(ptr align 16 %2, i8 0, i64 56, i1 false), !dbg !43
  %11 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 1, !dbg !43
  store double -5.000000e-01, ptr %11, align 8, !dbg !43
  %12 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 2, !dbg !43
  store double 1.500000e+00, ptr %12, align 16, !dbg !43
  %13 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 3, !dbg !43
  store double -2.750000e+00, ptr %13, align 8, !dbg !43
  %14 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 4, !dbg !43
  store double f0x40FE240C9FBE76C9, ptr %14, align 16, !dbg !43
  %15 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 5, !dbg !43
  store double f0x41EFFFFFFFE00000, ptr %15, align 8, !dbg !43
  %16 = getelementptr inbounds [7 x double], ptr %2, i32 0, i32 6, !dbg !43
  store double f0xC1E0000000000000, ptr %16, align 16, !dbg !43
    #dbg_declare(ptr %3, !44, !DIExpression(), !46)
  store i32 0, ptr %3, align 4, !dbg !46
  br label %17, !dbg !47

17:                                               ; preds = %45, %0
  %18 = load i32, ptr %3, align 4, !dbg !48
  %19 = icmp slt i32 %18, 7, !dbg !50
  br i1 %19, label %20, label %48, !dbg !51

20:                                               ; preds = %17
    #dbg_declare(ptr %4, !52, !DIExpression(), !54)
  %21 = load i32, ptr %3, align 4, !dbg !55
  %22 = sext i32 %21 to i64, !dbg !56
  %23 = getelementptr inbounds [7 x double], ptr %2, i64 0, i64 %22, !dbg !56
  %24 = load double, ptr %23, align 8, !dbg !56
  store double %24, ptr %4, align 8, !dbg !54
  %25 = load double, ptr %4, align 8, !dbg !57
  %26 = fptosi double %25 to i64, !dbg !58
  %27 = load double, ptr %4, align 8, !dbg !59
  %28 = fptosi double %27 to i64, !dbg !60
  %29 = load double, ptr %4, align 8, !dbg !61
  %30 = fptrunc double %29 to float, !dbg !62
  %31 = fpext float %30 to double, !dbg !62
  %32 = load double, ptr %4, align 8, !dbg !63
  %33 = fptrunc double %32 to float, !dbg !64
  %34 = fpext float %33 to double, !dbg !65
  %35 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %26, i64 noundef %28, double noundef %31, double noundef %34), !dbg !66
  %36 = load double, ptr %4, align 8, !dbg !67
  %37 = fcmp oge double %36, 0.000000e+00, !dbg !69
  br i1 %37, label %38, label %44, !dbg !69

38:                                               ; preds = %20
  %39 = load double, ptr %4, align 8, !dbg !70
  %40 = fptoui double %39 to i32, !dbg !71
  %41 = load double, ptr %4, align 8, !dbg !72
  %42 = fptoui double %41 to i64, !dbg !73
  %43 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %40, i64 noundef %42), !dbg !74
  br label %44, !dbg !74

44:                                               ; preds = %38, %20
  br label %45, !dbg !75

45:                                               ; preds = %44
  %46 = load i32, ptr %3, align 4, !dbg !76
  %47 = add nsw i32 %46, 1, !dbg !76
  store i32 %47, ptr %3, align 4, !dbg !76
  br label %17, !dbg !77, !llvm.loop !78

48:                                               ; preds = %17
    #dbg_declare(ptr %5, !81, !DIExpression(), !82)
  store i64 -1, ptr %5, align 8, !dbg !82
    #dbg_declare(ptr %6, !83, !DIExpression(), !84)
  store i64 -9007199254740993, ptr %6, align 8, !dbg !84
    #dbg_declare(ptr %7, !85, !DIExpression(), !86)
  store i32 -1, ptr %7, align 4, !dbg !86
  %49 = load i64, ptr %5, align 8, !dbg !87
  %50 = uitofp i64 %49 to double, !dbg !88
  %51 = load i64, ptr %6, align 8, !dbg !89
  %52 = sitofp i64 %51 to double, !dbg !90
  %53 = load i32, ptr %7, align 4, !dbg !91
  %54 = uitofp i32 %53 to double, !dbg !92
  %55 = load i64, ptr %5, align 8, !dbg !93
  %56 = uitofp i64 %55 to float, !dbg !94
  %57 = fpext float %56 to double, !dbg !94
  %58 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, double noundef %50, double noundef %52, double noundef %54, double noundef %57), !dbg !95
    #dbg_declare(ptr %8, !96, !DIExpression(), !97)
  store i8 -7, ptr %8, align 1, !dbg !97
    #dbg_declare(ptr %9, !98, !DIExpression(), !100)
  store i8 -6, ptr %9, align 1, !dbg !100
    #dbg_declare(ptr %10, !101, !DIExpression(), !103)
  store i16 -1234, ptr %10, align 2, !dbg !103
  %59 = load i8, ptr %8, align 1, !dbg !104
  %60 = sitofp i8 %59 to double, !dbg !105
  %61 = load i8, ptr %9, align 1, !dbg !106
  %62 = uitofp i8 %61 to float, !dbg !107
  %63 = fpext float %62 to double, !dbg !107
  %64 = load i16, ptr %10, align 2, !dbg !108
  %65 = sitofp i16 %64 to double, !dbg !109
  %66 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, double noundef %60, double noundef %63, double noundef %65), !dbg !110
  ret i32 0, !dbg !111
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #1

declare i32 @printf(ptr noundef, ...) #2

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!19}
!llvm.module.flags = !{!27, !28, !29, !30, !31, !32}
!llvm.ident = !{!33}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/float/conversions.c", directory: ".", checksumkind: CSK_MD5, checksum: "5f36a573fa6db7300d44adc030f65bea")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 21)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 72, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 9)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !3, isLocal: true, isDefinition: true)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(scope: null, file: !2, line: 14, type: !16, isLocal: true, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 16)
!19 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !20, globals: !26, splitDebugInlining: false, nameTableKind: None)
!20 = !{!21, !22, !23, !24, !25}
!21 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!22 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!23 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!24 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!25 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!26 = !{!0, !7, !12, !14}
!27 = !{i32 7, !"Dwarf Version", i32 5}
!28 = !{i32 2, !"Debug Info Version", i32 3}
!29 = !{i32 8, !"PIC Level", i32 2}
!30 = !{i32 7, !"PIE Level", i32 2}
!31 = !{i32 7, !"uwtable", i32 2}
!32 = !{i32 7, !"frame-pointer", i32 2}
!33 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!34 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !35, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !19, retainedNodes: !38)
!35 = !DISubroutineType(types: !36)
!36 = !{!37}
!37 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!38 = !{}
!39 = !DILocalVariable(name: "ds", scope: !34, file: !2, line: 3, type: !40)
!40 = !DICompositeType(tag: DW_TAG_array_type, baseType: !23, size: 448, elements: !41)
!41 = !{!42}
!42 = !DISubrange(count: 7)
!43 = !DILocation(line: 3, column: 10, scope: !34)
!44 = !DILocalVariable(name: "i", scope: !45, file: !2, line: 4, type: !37)
!45 = distinct !DILexicalBlock(scope: !34, file: !2, line: 4, column: 3)
!46 = !DILocation(line: 4, column: 12, scope: !45)
!47 = !DILocation(line: 4, column: 8, scope: !45)
!48 = !DILocation(line: 4, column: 19, scope: !49)
!49 = distinct !DILexicalBlock(scope: !45, file: !2, line: 4, column: 3)
!50 = !DILocation(line: 4, column: 21, scope: !49)
!51 = !DILocation(line: 4, column: 3, scope: !45)
!52 = !DILocalVariable(name: "d", scope: !53, file: !2, line: 5, type: !23)
!53 = distinct !DILexicalBlock(scope: !49, file: !2, line: 4, column: 31)
!54 = !DILocation(line: 5, column: 12, scope: !53)
!55 = !DILocation(line: 5, column: 19, scope: !53)
!56 = !DILocation(line: 5, column: 16, scope: !53)
!57 = !DILocation(line: 6, column: 48, scope: !53)
!58 = !DILocation(line: 6, column: 37, scope: !53)
!59 = !DILocation(line: 6, column: 62, scope: !53)
!60 = !DILocation(line: 6, column: 51, scope: !53)
!61 = !DILocation(line: 6, column: 72, scope: !53)
!62 = !DILocation(line: 6, column: 65, scope: !53)
!63 = !DILocation(line: 6, column: 90, scope: !53)
!64 = !DILocation(line: 6, column: 83, scope: !53)
!65 = !DILocation(line: 6, column: 75, scope: !53)
!66 = !DILocation(line: 6, column: 5, scope: !53)
!67 = !DILocation(line: 7, column: 9, scope: !68)
!68 = distinct !DILexicalBlock(scope: !53, file: !2, line: 7, column: 9)
!69 = !DILocation(line: 7, column: 11, scope: !68)
!70 = !DILocation(line: 7, column: 47, scope: !68)
!71 = !DILocation(line: 7, column: 37, scope: !68)
!72 = !DILocation(line: 7, column: 70, scope: !68)
!73 = !DILocation(line: 7, column: 50, scope: !68)
!74 = !DILocation(line: 7, column: 17, scope: !68)
!75 = !DILocation(line: 8, column: 3, scope: !53)
!76 = !DILocation(line: 4, column: 27, scope: !49)
!77 = !DILocation(line: 4, column: 3, scope: !49)
!78 = distinct !{!78, !51, !79, !80}
!79 = !DILocation(line: 8, column: 3, scope: !45)
!80 = !{!"llvm.loop.mustprogress"}
!81 = !DILocalVariable(name: "big", scope: !34, file: !2, line: 9, type: !25)
!82 = !DILocation(line: 9, column: 22, scope: !34)
!83 = !DILocalVariable(name: "neg", scope: !34, file: !2, line: 10, type: !21)
!84 = !DILocation(line: 10, column: 13, scope: !34)
!85 = !DILocalVariable(name: "u", scope: !34, file: !2, line: 11, type: !24)
!86 = !DILocation(line: 11, column: 12, scope: !34)
!87 = !DILocation(line: 12, column: 43, scope: !34)
!88 = !DILocation(line: 12, column: 35, scope: !34)
!89 = !DILocation(line: 12, column: 56, scope: !34)
!90 = !DILocation(line: 12, column: 48, scope: !34)
!91 = !DILocation(line: 12, column: 69, scope: !34)
!92 = !DILocation(line: 12, column: 61, scope: !34)
!93 = !DILocation(line: 12, column: 79, scope: !34)
!94 = !DILocation(line: 12, column: 72, scope: !34)
!95 = !DILocation(line: 12, column: 3, scope: !34)
!96 = !DILocalVariable(name: "c", scope: !34, file: !2, line: 13, type: !4)
!97 = !DILocation(line: 13, column: 8, scope: !34)
!98 = !DILocalVariable(name: "uc", scope: !34, file: !2, line: 13, type: !99)
!99 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!100 = !DILocation(line: 13, column: 30, scope: !34)
!101 = !DILocalVariable(name: "s", scope: !34, file: !2, line: 13, type: !102)
!102 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!103 = !DILocation(line: 13, column: 46, scope: !34)
!104 = !DILocation(line: 14, column: 38, scope: !34)
!105 = !DILocation(line: 14, column: 30, scope: !34)
!106 = !DILocation(line: 14, column: 48, scope: !34)
!107 = !DILocation(line: 14, column: 41, scope: !34)
!108 = !DILocation(line: 14, column: 60, scope: !34)
!109 = !DILocation(line: 14, column: 52, scope: !34)
!110 = !DILocation(line: 14, column: 3, scope: !34)
!111 = !DILocation(line: 15, column: 3, scope: !34)
