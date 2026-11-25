; @source: tests/e2e/src/arith/int_widths.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/arith/int_widths.c'
source_filename = "tests/e2e/src/arith/int_widths.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [13 x i8] c"%d %d %d %d\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !7
@.str.2 = private unnamed_addr constant [12 x i8] c"%lld %d %u\0A\00", align 1, !dbg !12
@.str.3 = private unnamed_addr constant [11 x i8] c"%lld %llu\0A\00", align 1, !dbg !17

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !40 {
  %1 = alloca i32, align 4
  %2 = alloca i8, align 1
  %3 = alloca i8, align 1
  %4 = alloca i16, align 2
  %5 = alloca i16, align 2
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !44, !DIExpression(), !45)
  store i8 -100, ptr %2, align 1, !dbg !45
    #dbg_declare(ptr %3, !46, !DIExpression(), !47)
  store i8 -56, ptr %3, align 1, !dbg !47
    #dbg_declare(ptr %4, !48, !DIExpression(), !49)
  store i16 -30000, ptr %4, align 2, !dbg !49
    #dbg_declare(ptr %5, !50, !DIExpression(), !51)
  store i16 -5536, ptr %5, align 2, !dbg !51
    #dbg_declare(ptr %6, !52, !DIExpression(), !53)
  store i64 -5000000000, ptr %6, align 8, !dbg !53
  %8 = load i8, ptr %2, align 1, !dbg !54
  %9 = sext i8 %8 to i32, !dbg !54
  %10 = load i8, ptr %3, align 1, !dbg !55
  %11 = zext i8 %10 to i32, !dbg !55
  %12 = load i16, ptr %4, align 2, !dbg !56
  %13 = sext i16 %12 to i32, !dbg !56
  %14 = load i16, ptr %5, align 2, !dbg !57
  %15 = zext i16 %14 to i32, !dbg !57
  %16 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %9, i32 noundef %11, i32 noundef %13, i32 noundef %15), !dbg !58
  %17 = load i8, ptr %2, align 1, !dbg !59
  %18 = sext i8 %17 to i32, !dbg !59
  %19 = sub nsw i32 %18, 100, !dbg !60
  %20 = trunc i32 %19 to i8, !dbg !61
  %21 = sext i8 %20 to i32, !dbg !61
  %22 = load i8, ptr %3, align 1, !dbg !62
  %23 = zext i8 %22 to i32, !dbg !62
  %24 = add nsw i32 %23, 100, !dbg !63
  %25 = trunc i32 %24 to i8, !dbg !64
  %26 = zext i8 %25 to i32, !dbg !64
  %27 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %21, i32 noundef %26), !dbg !65
  %28 = load i16, ptr %4, align 2, !dbg !66
  %29 = sext i16 %28 to i32, !dbg !66
  %30 = mul nsw i32 %29, 2, !dbg !67
  %31 = trunc i32 %30 to i16, !dbg !68
  %32 = sext i16 %31 to i32, !dbg !68
  %33 = load i16, ptr %5, align 2, !dbg !69
  %34 = zext i16 %33 to i32, !dbg !69
  %35 = mul nsw i32 %34, 3, !dbg !70
  %36 = trunc i32 %35 to i16, !dbg !71
  %37 = zext i16 %36 to i32, !dbg !71
  %38 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %32, i32 noundef %37), !dbg !72
  %39 = load i64, ptr %6, align 8, !dbg !73
  %40 = load i64, ptr %6, align 8, !dbg !74
  %41 = trunc i64 %40 to i32, !dbg !75
  %42 = load i64, ptr %6, align 8, !dbg !76
  %43 = trunc i64 %42 to i32, !dbg !77
  %44 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, i64 noundef %39, i32 noundef %41, i32 noundef %43), !dbg !78
  %45 = load i8, ptr %2, align 1, !dbg !79
  %46 = sext i8 %45 to i64, !dbg !80
  %47 = load i8, ptr %3, align 1, !dbg !81
  %48 = zext i8 %47 to i64, !dbg !82
  %49 = call i32 (ptr, ...) @printf(ptr noundef @.str.3, i64 noundef %46, i64 noundef %48), !dbg !83
    #dbg_declare(ptr %7, !84, !DIExpression(), !85)
  %50 = load i8, ptr %2, align 1, !dbg !86
  %51 = sext i8 %50 to i32, !dbg !86
  %52 = load i8, ptr %3, align 1, !dbg !87
  %53 = zext i8 %52 to i32, !dbg !87
  %54 = add nsw i32 %51, %53, !dbg !88
  %55 = load i16, ptr %4, align 2, !dbg !89
  %56 = sext i16 %55 to i32, !dbg !89
  %57 = add nsw i32 %54, %56, !dbg !90
  %58 = load i16, ptr %5, align 2, !dbg !91
  %59 = zext i16 %58 to i32, !dbg !91
  %60 = add nsw i32 %57, %59, !dbg !92
  store i32 %60, ptr %7, align 4, !dbg !85
  %61 = load i32, ptr %7, align 4, !dbg !93
  %62 = and i32 %61, 255, !dbg !94
  ret i32 %62, !dbg !95
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!22}
!llvm.module.flags = !{!33, !34, !35, !36, !37, !38}
!llvm.ident = !{!39}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/arith/int_widths.c", directory: ".", checksumkind: CSK_MD5, checksum: "c8c61a78ec9319063e375f866a5bb3fa")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 104, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 13)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 7)
!12 = !DIGlobalVariableExpression(var: !13, expr: !DIExpression())
!13 = distinct !DIGlobalVariable(scope: null, file: !2, line: 11, type: !14, isLocal: true, isDefinition: true)
!14 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 96, elements: !15)
!15 = !{!16}
!16 = !DISubrange(count: 12)
!17 = !DIGlobalVariableExpression(var: !18, expr: !DIExpression())
!18 = distinct !DIGlobalVariable(scope: null, file: !2, line: 12, type: !19, isLocal: true, isDefinition: true)
!19 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 88, elements: !20)
!20 = !{!21}
!21 = !DISubrange(count: 11)
!22 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !23, globals: !32, splitDebugInlining: false, nameTableKind: None)
!23 = !{!24, !25, !26, !27, !28, !29, !30, !31}
!24 = !DIBasicType(name: "signed char", size: 8, encoding: DW_ATE_signed_char)
!25 = !DIBasicType(name: "unsigned char", size: 8, encoding: DW_ATE_unsigned_char)
!26 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!27 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!28 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!29 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!30 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!31 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!32 = !{!0, !7, !12, !17}
!33 = !{i32 7, !"Dwarf Version", i32 5}
!34 = !{i32 2, !"Debug Info Version", i32 3}
!35 = !{i32 8, !"PIC Level", i32 2}
!36 = !{i32 7, !"PIE Level", i32 2}
!37 = !{i32 7, !"uwtable", i32 2}
!38 = !{i32 7, !"frame-pointer", i32 2}
!39 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!40 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 2, type: !41, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !22, retainedNodes: !43)
!41 = !DISubroutineType(types: !42)
!42 = !{!28}
!43 = !{}
!44 = !DILocalVariable(name: "sc", scope: !40, file: !2, line: 3, type: !24)
!45 = !DILocation(line: 3, column: 15, scope: !40)
!46 = !DILocalVariable(name: "uc", scope: !40, file: !2, line: 4, type: !25)
!47 = !DILocation(line: 4, column: 17, scope: !40)
!48 = !DILocalVariable(name: "ss", scope: !40, file: !2, line: 5, type: !26)
!49 = !DILocation(line: 5, column: 9, scope: !40)
!50 = !DILocalVariable(name: "us", scope: !40, file: !2, line: 6, type: !27)
!51 = !DILocation(line: 6, column: 18, scope: !40)
!52 = !DILocalVariable(name: "ll", scope: !40, file: !2, line: 7, type: !30)
!53 = !DILocation(line: 7, column: 13, scope: !40)
!54 = !DILocation(line: 8, column: 27, scope: !40)
!55 = !DILocation(line: 8, column: 31, scope: !40)
!56 = !DILocation(line: 8, column: 35, scope: !40)
!57 = !DILocation(line: 8, column: 39, scope: !40)
!58 = !DILocation(line: 8, column: 3, scope: !40)
!59 = !DILocation(line: 9, column: 35, scope: !40)
!60 = !DILocation(line: 9, column: 38, scope: !40)
!61 = !DILocation(line: 9, column: 21, scope: !40)
!62 = !DILocation(line: 9, column: 62, scope: !40)
!63 = !DILocation(line: 9, column: 65, scope: !40)
!64 = !DILocation(line: 9, column: 46, scope: !40)
!65 = !DILocation(line: 9, column: 3, scope: !40)
!66 = !DILocation(line: 10, column: 29, scope: !40)
!67 = !DILocation(line: 10, column: 32, scope: !40)
!68 = !DILocation(line: 10, column: 21, scope: !40)
!69 = !DILocation(line: 10, column: 55, scope: !40)
!70 = !DILocation(line: 10, column: 58, scope: !40)
!71 = !DILocation(line: 10, column: 38, scope: !40)
!72 = !DILocation(line: 10, column: 3, scope: !40)
!73 = !DILocation(line: 11, column: 26, scope: !40)
!74 = !DILocation(line: 11, column: 35, scope: !40)
!75 = !DILocation(line: 11, column: 30, scope: !40)
!76 = !DILocation(line: 11, column: 49, scope: !40)
!77 = !DILocation(line: 11, column: 39, scope: !40)
!78 = !DILocation(line: 11, column: 3, scope: !40)
!79 = !DILocation(line: 12, column: 36, scope: !40)
!80 = !DILocation(line: 12, column: 25, scope: !40)
!81 = !DILocation(line: 12, column: 60, scope: !40)
!82 = !DILocation(line: 12, column: 40, scope: !40)
!83 = !DILocation(line: 12, column: 3, scope: !40)
!84 = !DILocalVariable(name: "sum", scope: !40, file: !2, line: 13, type: !28)
!85 = !DILocation(line: 13, column: 7, scope: !40)
!86 = !DILocation(line: 13, column: 13, scope: !40)
!87 = !DILocation(line: 13, column: 18, scope: !40)
!88 = !DILocation(line: 13, column: 16, scope: !40)
!89 = !DILocation(line: 13, column: 23, scope: !40)
!90 = !DILocation(line: 13, column: 21, scope: !40)
!91 = !DILocation(line: 13, column: 28, scope: !40)
!92 = !DILocation(line: 13, column: 26, scope: !40)
!93 = !DILocation(line: 14, column: 10, scope: !40)
!94 = !DILocation(line: 14, column: 14, scope: !40)
!95 = !DILocation(line: 14, column: 3, scope: !40)
