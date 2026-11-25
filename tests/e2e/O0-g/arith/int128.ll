; @source: tests/e2e/src/arith/int128.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/int128.c'
source_filename = "tests/e2e/src/arith/int128.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"%llu %llu\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [11 x i8] c"%lld %lld\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !9

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !28 {
  %1 = alloca i32, align 4
  %2 = alloca i128, align 16
  %3 = alloca i128, align 16
  %4 = alloca i128, align 16
  %5 = alloca i128, align 16
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !33, !DIExpression(), !34)
  store i128 1234567890123456789000, ptr %2, align 16, !dbg !34
    #dbg_declare(ptr %3, !35, !DIExpression(), !36)
  store i128 79228162495817593515539431425, ptr %3, align 16, !dbg !36
    #dbg_declare(ptr %4, !37, !DIExpression(), !38)
  %6 = load i128, ptr %2, align 16, !dbg !39
  %7 = sdiv i128 %6, 77, !dbg !40
  store i128 %7, ptr %4, align 16, !dbg !38
    #dbg_declare(ptr %5, !41, !DIExpression(), !42)
  %8 = load i128, ptr %2, align 16, !dbg !43
  %9 = srem i128 %8, 77, !dbg !44
  store i128 %9, ptr %5, align 16, !dbg !42
  %10 = load i128, ptr %2, align 16, !dbg !45
  %11 = ashr i128 %10, 64, !dbg !46
  %12 = trunc i128 %11 to i64, !dbg !47
  %13 = load i128, ptr %2, align 16, !dbg !48
  %14 = trunc i128 %13 to i64, !dbg !49
  %15 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %12, i64 noundef %14), !dbg !50
  %16 = load i128, ptr %3, align 16, !dbg !51
  %17 = lshr i128 %16, 64, !dbg !52
  %18 = trunc i128 %17 to i64, !dbg !53
  %19 = load i128, ptr %3, align 16, !dbg !54
  %20 = trunc i128 %19 to i64, !dbg !55
  %21 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %18, i64 noundef %20), !dbg !56
  %22 = load i128, ptr %4, align 16, !dbg !57
  %23 = trunc i128 %22 to i64, !dbg !58
  %24 = load i128, ptr %5, align 16, !dbg !59
  %25 = trunc i128 %24 to i64, !dbg !60
  %26 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i64 noundef %23, i64 noundef %25), !dbg !61
  %27 = load i128, ptr %2, align 16, !dbg !62
  %28 = load i128, ptr %3, align 16, !dbg !63
  %29 = icmp sgt i128 %27, %28, !dbg !64
  %30 = zext i1 %29 to i32, !dbg !64
  %31 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i32 noundef %30), !dbg !65
  ret i32 0, !dbg !66
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!14}
!llvm.module.flags = !{!21, !22, !23, !24, !25, !26}
!llvm.ident = !{!27}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/int128.c", directory: ".", checksumkind: CSK_MD5, checksum: "0dcff6fabb76cde3bd71ef180fdb5c2e")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 11)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!9 = !DIGlobalVariableExpression(var: !10, expr: !DIExpression())
!10 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !11, isLocal: true, isDefinition: true)
!11 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !12)
!12 = !{!13}
!13 = !DISubrange(count: 4)
!14 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !15, globals: !20, splitDebugInlining: false, nameTableKind: None)
!15 = !{!16, !17, !18, !19}
!16 = !DIBasicType(name: "__int128", size: 128, encoding: DW_ATE_signed)
!17 = !DIBasicType(name: "unsigned __int128", size: 128, encoding: DW_ATE_unsigned)
!18 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!19 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!20 = !{!0, !7, !9}
!21 = !{i32 7, !"Dwarf Version", i32 5}
!22 = !{i32 2, !"Debug Info Version", i32 3}
!23 = !{i32 8, !"PIC Level", i32 2}
!24 = !{i32 7, !"PIE Level", i32 2}
!25 = !{i32 7, !"uwtable", i32 2}
!26 = !{i32 7, !"frame-pointer", i32 2}
!27 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!28 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !29, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !14, retainedNodes: !32)
!29 = !DISubroutineType(types: !30)
!30 = !{!31}
!31 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!32 = !{}
!33 = !DILocalVariable(name: "a", scope: !28, file: !2, line: 3, type: !16)
!34 = !DILocation(line: 3, column: 12, scope: !28)
!35 = !DILocalVariable(name: "b", scope: !28, file: !2, line: 4, type: !17)
!36 = !DILocation(line: 4, column: 21, scope: !28)
!37 = !DILocalVariable(name: "q", scope: !28, file: !2, line: 5, type: !16)
!38 = !DILocation(line: 5, column: 12, scope: !28)
!39 = !DILocation(line: 5, column: 16, scope: !28)
!40 = !DILocation(line: 5, column: 18, scope: !28)
!41 = !DILocalVariable(name: "r", scope: !28, file: !2, line: 5, type: !16)
!42 = !DILocation(line: 5, column: 24, scope: !28)
!43 = !DILocation(line: 5, column: 28, scope: !28)
!44 = !DILocation(line: 5, column: 30, scope: !28)
!45 = !DILocation(line: 6, column: 46, scope: !28)
!46 = !DILocation(line: 6, column: 48, scope: !28)
!47 = !DILocation(line: 6, column: 25, scope: !28)
!48 = !DILocation(line: 6, column: 76, scope: !28)
!49 = !DILocation(line: 6, column: 56, scope: !28)
!50 = !DILocation(line: 6, column: 3, scope: !28)
!51 = !DILocation(line: 7, column: 46, scope: !28)
!52 = !DILocation(line: 7, column: 48, scope: !28)
!53 = !DILocation(line: 7, column: 25, scope: !28)
!54 = !DILocation(line: 7, column: 76, scope: !28)
!55 = !DILocation(line: 7, column: 56, scope: !28)
!56 = !DILocation(line: 7, column: 3, scope: !28)
!57 = !DILocation(line: 8, column: 36, scope: !28)
!58 = !DILocation(line: 8, column: 25, scope: !28)
!59 = !DILocation(line: 8, column: 50, scope: !28)
!60 = !DILocation(line: 8, column: 39, scope: !28)
!61 = !DILocation(line: 8, column: 3, scope: !28)
!62 = !DILocation(line: 9, column: 18, scope: !28)
!63 = !DILocation(line: 9, column: 32, scope: !28)
!64 = !DILocation(line: 9, column: 20, scope: !28)
!65 = !DILocation(line: 9, column: 3, scope: !28)
!66 = !DILocation(line: 10, column: 3, scope: !28)
