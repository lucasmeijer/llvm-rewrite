; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-10-SignConversions.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-10-SignConversions.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-10-SignConversions.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [39 x i8] c"%d %d --> unsigned: us = %d, us2 = %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [39 x i8] c"%d %d -->   signed:  s = %d,  s2 = %d\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [39 x i8] c"%d %d --> unsigned: uc = %d, uc2 = %d\0A\00", align 1, !dbg !9
@.str.3 = private unnamed_addr constant [39 x i8] c"%d %d -->   signed: sc = %d, sc2 = %d\0A\00", align 1, !dbg !11

; Function Attrs: noinline nounwind uwtable
define dso_local zeroext i8 @getUC() #0 !dbg !27 {
  ret i8 -128, !dbg !30
}

; Function Attrs: noinline nounwind uwtable
define dso_local signext i8 @getSC() #0 !dbg !31 {
  ret i8 -128, !dbg !34
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !35 {
  %1 = alloca i32, align 4
  %2 = alloca i8, align 1
  %3 = alloca i8, align 1
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i16, align 2
  %7 = alloca i16, align 2
  %8 = alloca i8, align 1
  %9 = alloca i8, align 1
  %10 = alloca i8, align 1
  %11 = alloca i8, align 1
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !40, !DIExpression(), !41)
  %12 = call signext i8 @getSC(), !dbg !42
  store i8 %12, ptr %2, align 1, !dbg !41
    #dbg_declare(ptr %3, !43, !DIExpression(), !44)
  %13 = call zeroext i8 @getUC(), !dbg !45
  store i8 %13, ptr %3, align 1, !dbg !44
    #dbg_declare(ptr %4, !46, !DIExpression(), !47)
  %14 = load i8, ptr %2, align 1, !dbg !48
  %15 = sext i8 %14 to i16, !dbg !49
  store i16 %15, ptr %4, align 2, !dbg !47
    #dbg_declare(ptr %5, !50, !DIExpression(), !51)
  %16 = load i8, ptr %3, align 1, !dbg !52
  %17 = zext i8 %16 to i16, !dbg !53
  store i16 %17, ptr %5, align 2, !dbg !51
    #dbg_declare(ptr %6, !54, !DIExpression(), !55)
  %18 = load i8, ptr %2, align 1, !dbg !56
  %19 = sext i8 %18 to i16, !dbg !57
  store i16 %19, ptr %6, align 2, !dbg !55
    #dbg_declare(ptr %7, !58, !DIExpression(), !59)
  %20 = load i8, ptr %3, align 1, !dbg !60
  %21 = zext i8 %20 to i16, !dbg !61
  store i16 %21, ptr %7, align 2, !dbg !59
  %22 = load i8, ptr %2, align 1, !dbg !62
  %23 = sext i8 %22 to i32, !dbg !62
  %24 = load i8, ptr %3, align 1, !dbg !63
  %25 = zext i8 %24 to i32, !dbg !63
  %26 = load i16, ptr %4, align 2, !dbg !64
  %27 = zext i16 %26 to i32, !dbg !64
  %28 = load i16, ptr %5, align 2, !dbg !65
  %29 = zext i16 %28 to i32, !dbg !65
  %30 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %23, i32 noundef %25, i32 noundef %27, i32 noundef %29), !dbg !66
  %31 = load i8, ptr %2, align 1, !dbg !67
  %32 = sext i8 %31 to i32, !dbg !67
  %33 = load i8, ptr %3, align 1, !dbg !68
  %34 = zext i8 %33 to i32, !dbg !68
  %35 = load i16, ptr %6, align 2, !dbg !69
  %36 = sext i16 %35 to i32, !dbg !69
  %37 = load i16, ptr %7, align 2, !dbg !70
  %38 = sext i16 %37 to i32, !dbg !70
  %39 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %32, i32 noundef %34, i32 noundef %36, i32 noundef %38), !dbg !71
    #dbg_declare(ptr %8, !72, !DIExpression(), !73)
  %40 = load i8, ptr %2, align 1, !dbg !74
  store i8 %40, ptr %8, align 1, !dbg !73
    #dbg_declare(ptr %9, !75, !DIExpression(), !76)
  %41 = load i8, ptr %3, align 1, !dbg !77
  store i8 %41, ptr %9, align 1, !dbg !76
    #dbg_declare(ptr %10, !78, !DIExpression(), !79)
  %42 = load i8, ptr %2, align 1, !dbg !80
  store i8 %42, ptr %10, align 1, !dbg !79
    #dbg_declare(ptr %11, !81, !DIExpression(), !82)
  %43 = load i8, ptr %3, align 1, !dbg !83
  store i8 %43, ptr %11, align 1, !dbg !82
  %44 = load i8, ptr %2, align 1, !dbg !84
  %45 = sext i8 %44 to i32, !dbg !84
  %46 = load i8, ptr %3, align 1, !dbg !85
  %47 = zext i8 %46 to i32, !dbg !85
  %48 = load i8, ptr %8, align 1, !dbg !86
  %49 = zext i8 %48 to i32, !dbg !86
  %50 = load i8, ptr %9, align 1, !dbg !87
  %51 = zext i8 %50 to i32, !dbg !87
  %52 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %45, i32 noundef %47, i32 noundef %49, i32 noundef %51), !dbg !88
  %53 = load i8, ptr %2, align 1, !dbg !89
  %54 = sext i8 %53 to i32, !dbg !89
  %55 = load i8, ptr %3, align 1, !dbg !90
  %56 = zext i8 %55 to i32, !dbg !90
  %57 = load i8, ptr %10, align 1, !dbg !91
  %58 = sext i8 %57 to i32, !dbg !91
  %59 = load i8, ptr %11, align 1, !dbg !92
  %60 = sext i8 %59 to i32, !dbg !92
  %61 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i32 noundef %54, i32 noundef %56, i32 noundef %58, i32 noundef %60), !dbg !93
  ret i32 0, !dbg !94
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!13}
!llvm.module.flags = !{!20, !21, !22, !23, !24, !25}
!llvm.ident = !{!26}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 21, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-10-SignConversions.c", directory: ".", checksumkind: CSK_MD5, checksum: "17894b4de57a9c6b942ba041485f520f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 312, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 39)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 22, type: !3, isLocal: true, isDefinition: true)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !2, line: 29, type: !3, isLocal: true, isDefinition: true)
!11 = !DIGlobalVariableExpression(var: !12, expr: !DIExpression())
!12 = distinct !DIGlobalVariable(scope: null, file: !2, line: 30, type: !3, isLocal: true, isDefinition: true)
!13 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !14, globals: !19, splitDebugInlining: false, nameTableKind: None)
!14 = !{!15, !16, !17, !18}
!15 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!16 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!17 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!18 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!19 = !{!0, !7, !9, !11}
!20 = !{i32 7, !"Dwarf Version", i32 5}
!21 = !{i32 2, !"Debug Info Version", i32 3}
!22 = !{i32 8, !"PIC Level", i32 2}
!23 = !{i32 7, !"PIE Level", i32 2}
!24 = !{i32 7, !"uwtable", i32 2}
!25 = !{i32 7, !"frame-pointer", i32 2}
!26 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!27 = distinct !DISubprogram(name: "getUC", scope: !2, file: !2, line: 7, type: !28, scopeLine: 7, spFlags: DISPFlagDefinition, unit: !13)
!28 = !DISubroutineType(types: !29)
!29 = !{!17}
!30 = !DILocation(line: 7, column: 25, scope: !27)
!31 = distinct !DISubprogram(name: "getSC", scope: !2, file: !2, line: 9, type: !32, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !13)
!32 = !DISubroutineType(types: !33)
!33 = !{!18}
!34 = !DILocation(line: 9, column: 25, scope: !31)
!35 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 11, type: !36, scopeLine: 12, spFlags: DISPFlagDefinition, unit: !13, retainedNodes: !39)
!36 = !DISubroutineType(types: !37)
!37 = !{!38}
!38 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!39 = !{}
!40 = !DILocalVariable(name: "SC80", scope: !35, file: !2, line: 13, type: !18)
!41 = !DILocation(line: 13, column: 18, scope: !35)
!42 = !DILocation(line: 13, column: 25, scope: !35)
!43 = !DILocalVariable(name: "UC80", scope: !35, file: !2, line: 14, type: !17)
!44 = !DILocation(line: 14, column: 18, scope: !35)
!45 = !DILocation(line: 14, column: 25, scope: !35)
!46 = !DILocalVariable(name: "us", scope: !35, file: !2, line: 17, type: !15)
!47 = !DILocation(line: 17, column: 18, scope: !35)
!48 = !DILocation(line: 17, column: 41, scope: !35)
!49 = !DILocation(line: 17, column: 24, scope: !35)
!50 = !DILocalVariable(name: "us2", scope: !35, file: !2, line: 18, type: !15)
!51 = !DILocation(line: 18, column: 18, scope: !35)
!52 = !DILocation(line: 18, column: 41, scope: !35)
!53 = !DILocation(line: 18, column: 24, scope: !35)
!54 = !DILocalVariable(name: "s", scope: !35, file: !2, line: 19, type: !16)
!55 = !DILocation(line: 19, column: 19, scope: !35)
!56 = !DILocation(line: 19, column: 41, scope: !35)
!57 = !DILocation(line: 19, column: 24, scope: !35)
!58 = !DILocalVariable(name: "s2", scope: !35, file: !2, line: 20, type: !16)
!59 = !DILocation(line: 20, column: 19, scope: !35)
!60 = !DILocation(line: 20, column: 41, scope: !35)
!61 = !DILocation(line: 20, column: 24, scope: !35)
!62 = !DILocation(line: 21, column: 53, scope: !35)
!63 = !DILocation(line: 21, column: 59, scope: !35)
!64 = !DILocation(line: 21, column: 65, scope: !35)
!65 = !DILocation(line: 21, column: 69, scope: !35)
!66 = !DILocation(line: 21, column: 3, scope: !35)
!67 = !DILocation(line: 22, column: 53, scope: !35)
!68 = !DILocation(line: 22, column: 59, scope: !35)
!69 = !DILocation(line: 22, column: 66, scope: !35)
!70 = !DILocation(line: 22, column: 70, scope: !35)
!71 = !DILocation(line: 22, column: 3, scope: !35)
!72 = !DILocalVariable(name: "uc", scope: !35, file: !2, line: 25, type: !17)
!73 = !DILocation(line: 25, column: 18, scope: !35)
!74 = !DILocation(line: 25, column: 41, scope: !35)
!75 = !DILocalVariable(name: "uc2", scope: !35, file: !2, line: 26, type: !17)
!76 = !DILocation(line: 26, column: 18, scope: !35)
!77 = !DILocation(line: 26, column: 41, scope: !35)
!78 = !DILocalVariable(name: "sc", scope: !35, file: !2, line: 27, type: !18)
!79 = !DILocation(line: 27, column: 18, scope: !35)
!80 = !DILocation(line: 27, column: 41, scope: !35)
!81 = !DILocalVariable(name: "sc2", scope: !35, file: !2, line: 28, type: !18)
!82 = !DILocation(line: 28, column: 18, scope: !35)
!83 = !DILocation(line: 28, column: 41, scope: !35)
!84 = !DILocation(line: 29, column: 53, scope: !35)
!85 = !DILocation(line: 29, column: 59, scope: !35)
!86 = !DILocation(line: 29, column: 65, scope: !35)
!87 = !DILocation(line: 29, column: 69, scope: !35)
!88 = !DILocation(line: 29, column: 3, scope: !35)
!89 = !DILocation(line: 30, column: 53, scope: !35)
!90 = !DILocation(line: 30, column: 59, scope: !35)
!91 = !DILocation(line: 30, column: 65, scope: !35)
!92 = !DILocation(line: 30, column: 69, scope: !35)
!93 = !DILocation(line: 30, column: 3, scope: !35)
!94 = !DILocation(line: 31, column: 3, scope: !35)
