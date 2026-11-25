; @source: tests/e2e/src/calls/many_args.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/calls/many_args.c'
source_filename = "tests/e2e/src/calls/many_args.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [5 x i8] c"%ld\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i64 @f(i32 noundef %0, i64 noundef %1, i16 noundef signext %2, i8 noundef signext %3, i32 noundef %4, i64 noundef %5, i32 noundef %6, i64 noundef %7, i32 noundef %8, i8 noundef signext %9, i64 noundef %10) #0 !dbg !16 {
  %12 = alloca i32, align 4
  %13 = alloca i64, align 8
  %14 = alloca i16, align 2
  %15 = alloca i8, align 1
  %16 = alloca i32, align 4
  %17 = alloca i64, align 8
  %18 = alloca i32, align 4
  %19 = alloca i64, align 8
  %20 = alloca i32, align 4
  %21 = alloca i8, align 1
  %22 = alloca i64, align 8
  store i32 %0, ptr %12, align 4
    #dbg_declare(ptr %12, !23, !DIExpression(), !24)
  store i64 %1, ptr %13, align 8
    #dbg_declare(ptr %13, !25, !DIExpression(), !26)
  store i16 %2, ptr %14, align 2
    #dbg_declare(ptr %14, !27, !DIExpression(), !28)
  store i8 %3, ptr %15, align 1
    #dbg_declare(ptr %15, !29, !DIExpression(), !30)
  store i32 %4, ptr %16, align 4
    #dbg_declare(ptr %16, !31, !DIExpression(), !32)
  store i64 %5, ptr %17, align 8
    #dbg_declare(ptr %17, !33, !DIExpression(), !34)
  store i32 %6, ptr %18, align 4
    #dbg_declare(ptr %18, !35, !DIExpression(), !36)
  store i64 %7, ptr %19, align 8
    #dbg_declare(ptr %19, !37, !DIExpression(), !38)
  store i32 %8, ptr %20, align 4
    #dbg_declare(ptr %20, !39, !DIExpression(), !40)
  store i8 %9, ptr %21, align 1
    #dbg_declare(ptr %21, !41, !DIExpression(), !42)
  store i64 %10, ptr %22, align 8
    #dbg_declare(ptr %22, !43, !DIExpression(), !44)
  %23 = load i32, ptr %12, align 4, !dbg !45
  %24 = sext i32 %23 to i64, !dbg !45
  %25 = load i64, ptr %13, align 8, !dbg !46
  %26 = mul nsw i64 %25, 2, !dbg !47
  %27 = add nsw i64 %24, %26, !dbg !48
  %28 = load i16, ptr %14, align 2, !dbg !49
  %29 = sext i16 %28 to i32, !dbg !49
  %30 = mul nsw i32 %29, 3, !dbg !50
  %31 = sext i32 %30 to i64, !dbg !49
  %32 = add nsw i64 %27, %31, !dbg !51
  %33 = load i8, ptr %15, align 1, !dbg !52
  %34 = sext i8 %33 to i32, !dbg !52
  %35 = mul nsw i32 %34, 4, !dbg !53
  %36 = sext i32 %35 to i64, !dbg !52
  %37 = add nsw i64 %32, %36, !dbg !54
  %38 = load i32, ptr %16, align 4, !dbg !55
  %39 = mul nsw i32 %38, 5, !dbg !56
  %40 = sext i32 %39 to i64, !dbg !55
  %41 = add nsw i64 %37, %40, !dbg !57
  %42 = load i64, ptr %17, align 8, !dbg !58
  %43 = mul nsw i64 %42, 6, !dbg !59
  %44 = add nsw i64 %41, %43, !dbg !60
  %45 = load i32, ptr %18, align 4, !dbg !61
  %46 = mul nsw i32 %45, 7, !dbg !62
  %47 = sext i32 %46 to i64, !dbg !61
  %48 = add nsw i64 %44, %47, !dbg !63
  %49 = load i64, ptr %19, align 8, !dbg !64
  %50 = mul nsw i64 %49, 8, !dbg !65
  %51 = add nsw i64 %48, %50, !dbg !66
  %52 = load i32, ptr %20, align 4, !dbg !67
  %53 = mul nsw i32 %52, 9, !dbg !68
  %54 = sext i32 %53 to i64, !dbg !67
  %55 = add nsw i64 %51, %54, !dbg !69
  %56 = load i8, ptr %21, align 1, !dbg !70
  %57 = sext i8 %56 to i32, !dbg !70
  %58 = mul nsw i32 %57, 10, !dbg !71
  %59 = sext i32 %58 to i64, !dbg !70
  %60 = add nsw i64 %55, %59, !dbg !72
  %61 = load i64, ptr %22, align 8, !dbg !73
  %62 = mul nsw i64 %61, 11, !dbg !74
  %63 = add nsw i64 %60, %62, !dbg !75
  ret i64 %63, !dbg !76
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !77 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = call i64 @f(i32 noundef 1, i64 noundef 2, i16 noundef signext 3, i8 noundef signext 4, i32 noundef 5, i64 noundef 6, i32 noundef 7, i64 noundef 8, i32 noundef 9, i8 noundef signext 10, i64 noundef 11), !dbg !80
  %3 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %2), !dbg !81
  %4 = call i64 @f(i32 noundef -1, i64 noundef -2000000000000, i16 noundef signext -3, i8 noundef signext -4, i32 noundef -5, i64 noundef 6, i32 noundef -7, i64 noundef 8, i32 noundef -9, i8 noundef signext 120, i64 noundef 123456789012), !dbg !82
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %4), !dbg !83
  ret i32 0, !dbg !84
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/calls/many_args.c", directory: ".", checksumkind: CSK_MD5, checksum: "96b9f3f03825249a598f0be3db8c8fcd")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 40, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 5)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "f", scope: !2, file: !2, line: 2, type: !17, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !20, !19, !21, !4, !20, !19, !20, !19, !20, !4, !19}
!19 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!20 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!21 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!22 = !{}
!23 = !DILocalVariable(name: "a", arg: 1, scope: !16, file: !2, line: 2, type: !20)
!24 = !DILocation(line: 2, column: 12, scope: !16)
!25 = !DILocalVariable(name: "b", arg: 2, scope: !16, file: !2, line: 2, type: !19)
!26 = !DILocation(line: 2, column: 20, scope: !16)
!27 = !DILocalVariable(name: "c", arg: 3, scope: !16, file: !2, line: 2, type: !21)
!28 = !DILocation(line: 2, column: 29, scope: !16)
!29 = !DILocalVariable(name: "d", arg: 4, scope: !16, file: !2, line: 2, type: !4)
!30 = !DILocation(line: 2, column: 37, scope: !16)
!31 = !DILocalVariable(name: "e", arg: 5, scope: !16, file: !2, line: 2, type: !20)
!32 = !DILocation(line: 2, column: 44, scope: !16)
!33 = !DILocalVariable(name: "f", arg: 6, scope: !16, file: !2, line: 2, type: !19)
!34 = !DILocation(line: 2, column: 52, scope: !16)
!35 = !DILocalVariable(name: "g", arg: 7, scope: !16, file: !2, line: 2, type: !20)
!36 = !DILocation(line: 2, column: 59, scope: !16)
!37 = !DILocalVariable(name: "h", arg: 8, scope: !16, file: !2, line: 2, type: !19)
!38 = !DILocation(line: 2, column: 67, scope: !16)
!39 = !DILocalVariable(name: "i", arg: 9, scope: !16, file: !2, line: 2, type: !20)
!40 = !DILocation(line: 2, column: 74, scope: !16)
!41 = !DILocalVariable(name: "j", arg: 10, scope: !16, file: !2, line: 2, type: !4)
!42 = !DILocation(line: 2, column: 82, scope: !16)
!43 = !DILocalVariable(name: "k", arg: 11, scope: !16, file: !2, line: 2, type: !19)
!44 = !DILocation(line: 2, column: 90, scope: !16)
!45 = !DILocation(line: 3, column: 10, scope: !16)
!46 = !DILocation(line: 3, column: 14, scope: !16)
!47 = !DILocation(line: 3, column: 16, scope: !16)
!48 = !DILocation(line: 3, column: 12, scope: !16)
!49 = !DILocation(line: 3, column: 22, scope: !16)
!50 = !DILocation(line: 3, column: 24, scope: !16)
!51 = !DILocation(line: 3, column: 20, scope: !16)
!52 = !DILocation(line: 3, column: 30, scope: !16)
!53 = !DILocation(line: 3, column: 32, scope: !16)
!54 = !DILocation(line: 3, column: 28, scope: !16)
!55 = !DILocation(line: 3, column: 38, scope: !16)
!56 = !DILocation(line: 3, column: 40, scope: !16)
!57 = !DILocation(line: 3, column: 36, scope: !16)
!58 = !DILocation(line: 3, column: 46, scope: !16)
!59 = !DILocation(line: 3, column: 48, scope: !16)
!60 = !DILocation(line: 3, column: 44, scope: !16)
!61 = !DILocation(line: 3, column: 54, scope: !16)
!62 = !DILocation(line: 3, column: 56, scope: !16)
!63 = !DILocation(line: 3, column: 52, scope: !16)
!64 = !DILocation(line: 3, column: 62, scope: !16)
!65 = !DILocation(line: 3, column: 64, scope: !16)
!66 = !DILocation(line: 3, column: 60, scope: !16)
!67 = !DILocation(line: 3, column: 70, scope: !16)
!68 = !DILocation(line: 3, column: 72, scope: !16)
!69 = !DILocation(line: 3, column: 68, scope: !16)
!70 = !DILocation(line: 3, column: 78, scope: !16)
!71 = !DILocation(line: 3, column: 80, scope: !16)
!72 = !DILocation(line: 3, column: 76, scope: !16)
!73 = !DILocation(line: 3, column: 87, scope: !16)
!74 = !DILocation(line: 3, column: 89, scope: !16)
!75 = !DILocation(line: 3, column: 85, scope: !16)
!76 = !DILocation(line: 3, column: 3, scope: !16)
!77 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !78, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7)
!78 = !DISubroutineType(types: !79)
!79 = !{!20}
!80 = !DILocation(line: 6, column: 19, scope: !77)
!81 = !DILocation(line: 6, column: 3, scope: !77)
!82 = !DILocation(line: 7, column: 19, scope: !77)
!83 = !DILocation(line: 7, column: 3, scope: !77)
!84 = !DILocation(line: 8, column: 3, scope: !77)
