; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-08-BitOpsTest.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-08-BitOpsTest.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-08-BitOpsTest.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [16 x i8] c"%d %d %d %d %d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local void @test(i32 noundef %0, i32 noundef %1, i32 noundef %2, i32 noundef %3) #0 !dbg !16 {
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  store i32 %0, ptr %5, align 4
    #dbg_declare(ptr %5, !21, !DIExpression(), !22)
  store i32 %1, ptr %6, align 4
    #dbg_declare(ptr %6, !23, !DIExpression(), !24)
  store i32 %2, ptr %7, align 4
    #dbg_declare(ptr %7, !25, !DIExpression(), !26)
  store i32 %3, ptr %8, align 4
    #dbg_declare(ptr %8, !27, !DIExpression(), !28)
    #dbg_declare(ptr %9, !29, !DIExpression(), !30)
  %14 = load i32, ptr %5, align 4, !dbg !31
  %15 = load i32, ptr %6, align 4, !dbg !32
  %16 = xor i32 %14, %15, !dbg !33
  %17 = load i32, ptr %7, align 4, !dbg !34
  %18 = xor i32 %16, %17, !dbg !35
  %19 = load i32, ptr %8, align 4, !dbg !36
  %20 = xor i32 %18, %19, !dbg !37
  store i32 %20, ptr %9, align 4, !dbg !30
    #dbg_declare(ptr %10, !38, !DIExpression(), !39)
  %21 = load i32, ptr %5, align 4, !dbg !40
  %22 = load i32, ptr %6, align 4, !dbg !41
  %23 = or i32 %21, %22, !dbg !42
  %24 = load i32, ptr %7, align 4, !dbg !43
  %25 = or i32 %23, %24, !dbg !44
  %26 = load i32, ptr %8, align 4, !dbg !45
  %27 = or i32 %25, %26, !dbg !46
  store i32 %27, ptr %10, align 4, !dbg !39
    #dbg_declare(ptr %11, !47, !DIExpression(), !48)
  %28 = load i32, ptr %5, align 4, !dbg !49
  %29 = load i32, ptr %6, align 4, !dbg !50
  %30 = and i32 %28, %29, !dbg !51
  %31 = load i32, ptr %7, align 4, !dbg !52
  %32 = and i32 %30, %31, !dbg !53
  %33 = load i32, ptr %8, align 4, !dbg !54
  %34 = and i32 %32, %33, !dbg !55
  store i32 %34, ptr %11, align 4, !dbg !48
    #dbg_declare(ptr %12, !56, !DIExpression(), !57)
  %35 = load i32, ptr %5, align 4, !dbg !58
  %36 = load i32, ptr %6, align 4, !dbg !59
  %37 = xor i32 %36, -1, !dbg !60
  %38 = and i32 %35, %37, !dbg !61
  %39 = load i32, ptr %7, align 4, !dbg !62
  %40 = load i32, ptr %8, align 4, !dbg !63
  %41 = xor i32 %40, -1, !dbg !64
  %42 = and i32 %39, %41, !dbg !65
  %43 = xor i32 %38, %42, !dbg !66
  store i32 %43, ptr %12, align 4, !dbg !57
    #dbg_declare(ptr %13, !67, !DIExpression(), !68)
  %44 = load i32, ptr %5, align 4, !dbg !69
  %45 = load i32, ptr %6, align 4, !dbg !70
  %46 = xor i32 %45, -1, !dbg !71
  %47 = or i32 %44, %46, !dbg !72
  %48 = load i32, ptr %7, align 4, !dbg !73
  %49 = load i32, ptr %8, align 4, !dbg !74
  %50 = xor i32 %49, -1, !dbg !75
  %51 = or i32 %48, %50, !dbg !76
  %52 = xor i32 %47, %51, !dbg !77
  store i32 %52, ptr %13, align 4, !dbg !68
  %53 = load i32, ptr %9, align 4, !dbg !78
  %54 = load i32, ptr %10, align 4, !dbg !79
  %55 = load i32, ptr %11, align 4, !dbg !80
  %56 = load i32, ptr %12, align 4, !dbg !81
  %57 = load i32, ptr %13, align 4, !dbg !82
  %58 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %53, i32 noundef %54, i32 noundef %55, i32 noundef %56, i32 noundef %57), !dbg !83
  ret void, !dbg !84
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !85 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @test(i32 noundef 7, i32 noundef 8, i32 noundef -5, i32 noundef 5), !dbg !88
  ret i32 0, !dbg !89
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2003-07-08-BitOpsTest.c", directory: ".", checksumkind: CSK_MD5, checksum: "d2a283a895e72617b455860968e937f1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 128, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 16)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 3, type: !17, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{null, !19, !19, !19, !19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "A", arg: 1, scope: !16, file: !2, line: 3, type: !19)
!22 = !DILocation(line: 3, column: 15, scope: !16)
!23 = !DILocalVariable(name: "B", arg: 2, scope: !16, file: !2, line: 3, type: !19)
!24 = !DILocation(line: 3, column: 22, scope: !16)
!25 = !DILocalVariable(name: "C", arg: 3, scope: !16, file: !2, line: 3, type: !19)
!26 = !DILocation(line: 3, column: 29, scope: !16)
!27 = !DILocalVariable(name: "D", arg: 4, scope: !16, file: !2, line: 3, type: !19)
!28 = !DILocation(line: 3, column: 36, scope: !16)
!29 = !DILocalVariable(name: "bxor", scope: !16, file: !2, line: 4, type: !19)
!30 = !DILocation(line: 4, column: 7, scope: !16)
!31 = !DILocation(line: 4, column: 14, scope: !16)
!32 = !DILocation(line: 4, column: 18, scope: !16)
!33 = !DILocation(line: 4, column: 16, scope: !16)
!34 = !DILocation(line: 4, column: 22, scope: !16)
!35 = !DILocation(line: 4, column: 20, scope: !16)
!36 = !DILocation(line: 4, column: 26, scope: !16)
!37 = !DILocation(line: 4, column: 24, scope: !16)
!38 = !DILocalVariable(name: "bor", scope: !16, file: !2, line: 5, type: !19)
!39 = !DILocation(line: 5, column: 7, scope: !16)
!40 = !DILocation(line: 5, column: 14, scope: !16)
!41 = !DILocation(line: 5, column: 18, scope: !16)
!42 = !DILocation(line: 5, column: 16, scope: !16)
!43 = !DILocation(line: 5, column: 22, scope: !16)
!44 = !DILocation(line: 5, column: 20, scope: !16)
!45 = !DILocation(line: 5, column: 26, scope: !16)
!46 = !DILocation(line: 5, column: 24, scope: !16)
!47 = !DILocalVariable(name: "band", scope: !16, file: !2, line: 6, type: !19)
!48 = !DILocation(line: 6, column: 7, scope: !16)
!49 = !DILocation(line: 6, column: 14, scope: !16)
!50 = !DILocation(line: 6, column: 18, scope: !16)
!51 = !DILocation(line: 6, column: 16, scope: !16)
!52 = !DILocation(line: 6, column: 22, scope: !16)
!53 = !DILocation(line: 6, column: 20, scope: !16)
!54 = !DILocation(line: 6, column: 26, scope: !16)
!55 = !DILocation(line: 6, column: 24, scope: !16)
!56 = !DILocalVariable(name: "bandnot", scope: !16, file: !2, line: 7, type: !19)
!57 = !DILocation(line: 7, column: 7, scope: !16)
!58 = !DILocation(line: 7, column: 18, scope: !16)
!59 = !DILocation(line: 7, column: 23, scope: !16)
!60 = !DILocation(line: 7, column: 22, scope: !16)
!61 = !DILocation(line: 7, column: 20, scope: !16)
!62 = !DILocation(line: 7, column: 29, scope: !16)
!63 = !DILocation(line: 7, column: 34, scope: !16)
!64 = !DILocation(line: 7, column: 33, scope: !16)
!65 = !DILocation(line: 7, column: 31, scope: !16)
!66 = !DILocation(line: 7, column: 26, scope: !16)
!67 = !DILocalVariable(name: "bornot", scope: !16, file: !2, line: 8, type: !19)
!68 = !DILocation(line: 8, column: 7, scope: !16)
!69 = !DILocation(line: 8, column: 18, scope: !16)
!70 = !DILocation(line: 8, column: 23, scope: !16)
!71 = !DILocation(line: 8, column: 22, scope: !16)
!72 = !DILocation(line: 8, column: 20, scope: !16)
!73 = !DILocation(line: 8, column: 29, scope: !16)
!74 = !DILocation(line: 8, column: 34, scope: !16)
!75 = !DILocation(line: 8, column: 33, scope: !16)
!76 = !DILocation(line: 8, column: 31, scope: !16)
!77 = !DILocation(line: 8, column: 26, scope: !16)
!78 = !DILocation(line: 10, column: 30, scope: !16)
!79 = !DILocation(line: 10, column: 36, scope: !16)
!80 = !DILocation(line: 10, column: 41, scope: !16)
!81 = !DILocation(line: 10, column: 47, scope: !16)
!82 = !DILocation(line: 10, column: 56, scope: !16)
!83 = !DILocation(line: 10, column: 3, scope: !16)
!84 = !DILocation(line: 11, column: 1, scope: !16)
!85 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 13, type: !86, scopeLine: 13, spFlags: DISPFlagDefinition, unit: !7)
!86 = !DISubroutineType(types: !87)
!87 = !{!19}
!88 = !DILocation(line: 14, column: 3, scope: !85)
!89 = !DILocation(line: 15, column: 3, scope: !85)
