; @source: tests/e2e/src/arith/bitwise.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/bitwise.c'
source_filename = "tests/e2e/src/arith/bitwise.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [21 x i8] c"%08x %08x %08x %08x\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [17 x i8] c"%016llx %016llx\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !12

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !26 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i64, align 8
  %5 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !31, !DIExpression(), !33)
  store i32 -252664411, ptr %2, align 4, !dbg !33
    #dbg_declare(ptr %3, !34, !DIExpression(), !35)
  store i32 267391540, ptr %3, align 4, !dbg !35
  %6 = load i32, ptr %2, align 4, !dbg !36
  %7 = load i32, ptr %3, align 4, !dbg !37
  %8 = and i32 %6, %7, !dbg !38
  %9 = load i32, ptr %2, align 4, !dbg !39
  %10 = load i32, ptr %3, align 4, !dbg !40
  %11 = or i32 %9, %10, !dbg !41
  %12 = load i32, ptr %2, align 4, !dbg !42
  %13 = load i32, ptr %3, align 4, !dbg !43
  %14 = xor i32 %12, %13, !dbg !44
  %15 = load i32, ptr %2, align 4, !dbg !45
  %16 = xor i32 %15, -1, !dbg !46
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8, i32 noundef %11, i32 noundef %14, i32 noundef %16), !dbg !47
    #dbg_declare(ptr %4, !48, !DIExpression(), !50)
  store i64 1311768467463790320, ptr %4, align 8, !dbg !50
  %18 = load i64, ptr %4, align 8, !dbg !51
  %19 = and i64 %18, -256, !dbg !52
  %20 = load i64, ptr %4, align 8, !dbg !53
  %21 = load i64, ptr %4, align 8, !dbg !54
  %22 = lshr i64 %21, 17, !dbg !55
  %23 = xor i64 %20, %22, !dbg !56
  %24 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %19, i64 noundef %23), !dbg !57
    #dbg_declare(ptr %5, !58, !DIExpression(), !59)
  store i32 -1, ptr %5, align 4, !dbg !59
  %25 = load i32, ptr %5, align 4, !dbg !60
  %26 = and i32 %25, 127, !dbg !61
  %27 = load i32, ptr %5, align 4, !dbg !62
  %28 = xor i32 %27, 85, !dbg !63
  %29 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %26, i32 noundef %28), !dbg !64
  ret i32 0, !dbg !65
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!17}
!llvm.module.flags = !{!19, !20, !21, !22, !23, !24}
!llvm.ident = !{!25}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/bitwise.c", directory: ".", checksumkind: CSK_MD5, checksum: "6d8cdd36e62a3e340479add6804d9b16")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 168, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 21)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 136, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 17)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 7)
!17 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !18, splitDebugInlining: false, nameTableKind: None)
!18 = !{!0, !7, !12}
!19 = !{i32 7, !"Dwarf Version", i32 5}
!20 = !{i32 2, !"Debug Info Version", i32 3}
!21 = !{i32 8, !"PIC Level", i32 2}
!22 = !{i32 7, !"PIE Level", i32 2}
!23 = !{i32 7, !"uwtable", i32 2}
!24 = !{i32 7, !"frame-pointer", i32 2}
!25 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!26 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !27, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !17, retainedNodes: !30)
!27 = !DISubroutineType(types: !28)
!28 = !{!29}
!29 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!30 = !{}
!31 = !DILocalVariable(name: "a", scope: !26, file: !2, line: 3, type: !32)
!32 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!33 = !DILocation(line: 3, column: 12, scope: !26)
!34 = !DILocalVariable(name: "b", scope: !26, file: !2, line: 3, type: !32)
!35 = !DILocation(line: 3, column: 29, scope: !26)
!36 = !DILocation(line: 4, column: 35, scope: !26)
!37 = !DILocation(line: 4, column: 39, scope: !26)
!38 = !DILocation(line: 4, column: 37, scope: !26)
!39 = !DILocation(line: 4, column: 42, scope: !26)
!40 = !DILocation(line: 4, column: 46, scope: !26)
!41 = !DILocation(line: 4, column: 44, scope: !26)
!42 = !DILocation(line: 4, column: 49, scope: !26)
!43 = !DILocation(line: 4, column: 53, scope: !26)
!44 = !DILocation(line: 4, column: 51, scope: !26)
!45 = !DILocation(line: 4, column: 57, scope: !26)
!46 = !DILocation(line: 4, column: 56, scope: !26)
!47 = !DILocation(line: 4, column: 3, scope: !26)
!48 = !DILocalVariable(name: "x", scope: !26, file: !2, line: 5, type: !49)
!49 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!50 = !DILocation(line: 5, column: 22, scope: !26)
!51 = !DILocation(line: 6, column: 31, scope: !26)
!52 = !DILocation(line: 6, column: 33, scope: !26)
!53 = !DILocation(line: 6, column: 45, scope: !26)
!54 = !DILocation(line: 6, column: 50, scope: !26)
!55 = !DILocation(line: 6, column: 52, scope: !26)
!56 = !DILocation(line: 6, column: 47, scope: !26)
!57 = !DILocation(line: 6, column: 3, scope: !26)
!58 = !DILocalVariable(name: "n", scope: !26, file: !2, line: 7, type: !29)
!59 = !DILocation(line: 7, column: 7, scope: !26)
!60 = !DILocation(line: 8, column: 21, scope: !26)
!61 = !DILocation(line: 8, column: 23, scope: !26)
!62 = !DILocation(line: 8, column: 31, scope: !26)
!63 = !DILocation(line: 8, column: 33, scope: !26)
!64 = !DILocation(line: 8, column: 3, scope: !26)
!65 = !DILocation(line: 9, column: 3, scope: !26)
