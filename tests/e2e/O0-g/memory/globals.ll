; @source: tests/e2e/src/memory/globals.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/globals.c'
source_filename = "tests/e2e/src/memory/globals.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@counter = dso_local global i32 5, align 4, !dbg !0
@greeting = dso_local constant [6 x i8] c"hello\00", align 1, !dbg !7
@table = dso_local global [5 x i32] [i32 10, i32 20, i32 30, i32 0, i32 0], align 16, !dbg !14
@big = internal global i64 1234567890123, align 8, !dbg !24
@ptr = internal global ptr getelementptr (i8, ptr @table, i64 8), align 8, !dbg !27
@.str = private unnamed_addr constant [20 x i8] c"%d %ld %s %d %d %d\0A\00", align 1, !dbg !19

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !37 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  %2 = load i32, ptr @counter, align 4, !dbg !39
  %3 = add nsw i32 %2, 10, !dbg !39
  store i32 %3, ptr @counter, align 4, !dbg !39
  %4 = load i64, ptr @big, align 8, !dbg !40
  %5 = sdiv i64 %4, 3, !dbg !40
  store i64 %5, ptr @big, align 8, !dbg !40
  %6 = load ptr, ptr @ptr, align 8, !dbg !41
  %7 = load i32, ptr %6, align 4, !dbg !42
  %8 = add nsw i32 %7, 1, !dbg !42
  store i32 %8, ptr %6, align 4, !dbg !42
  %9 = load i32, ptr @counter, align 4, !dbg !43
  %10 = load i64, ptr @big, align 8, !dbg !44
  %11 = load i32, ptr getelementptr inbounds nuw (i8, ptr @table, i64 8), align 8, !dbg !45
  %12 = load i32, ptr getelementptr inbounds nuw (i8, ptr @table, i64 16), align 16, !dbg !46
  %13 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %9, i64 noundef %10, ptr noundef @greeting, i32 noundef %11, i32 noundef %12, i32 noundef 6), !dbg !47
  ret i32 0, !dbg !48
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!30, !31, !32, !33, !34, !35}
!llvm.ident = !{!36}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "counter", scope: !2, file: !3, line: 2, type: !5, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C11, file: !3, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !6, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "tests/e2e/src/memory/globals.c", directory: ".", checksumkind: CSK_MD5, checksum: "cd41961a714d213e7409b39df8a7a943")
!4 = !{!5}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{!0, !7, !14, !19, !24, !27}
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "greeting", scope: !2, file: !3, line: 4, type: !9, isLocal: false, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !10, size: 48, elements: !12)
!10 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !11)
!11 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!12 = !{!13}
!13 = !DISubrange(count: 6)
!14 = !DIGlobalVariableExpression(var: !15, expr: !DIExpression())
!15 = distinct !DIGlobalVariable(name: "table", scope: !2, file: !3, line: 5, type: !16, isLocal: false, isDefinition: true)
!16 = !DICompositeType(tag: DW_TAG_array_type, baseType: !5, size: 160, elements: !17)
!17 = !{!18}
!18 = !DISubrange(count: 5)
!19 = !DIGlobalVariableExpression(var: !20, expr: !DIExpression())
!20 = distinct !DIGlobalVariable(scope: null, file: !3, line: 11, type: !21, isLocal: true, isDefinition: true)
!21 = !DICompositeType(tag: DW_TAG_array_type, baseType: !11, size: 160, elements: !22)
!22 = !{!23}
!23 = !DISubrange(count: 20)
!24 = !DIGlobalVariableExpression(var: !25, expr: !DIExpression())
!25 = distinct !DIGlobalVariable(name: "big", scope: !2, file: !3, line: 3, type: !26, isLocal: true, isDefinition: true)
!26 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!27 = !DIGlobalVariableExpression(var: !28, expr: !DIExpression())
!28 = distinct !DIGlobalVariable(name: "ptr", scope: !2, file: !3, line: 6, type: !29, isLocal: true, isDefinition: true)
!29 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !5, size: 64)
!30 = !{i32 7, !"Dwarf Version", i32 5}
!31 = !{i32 2, !"Debug Info Version", i32 3}
!32 = !{i32 8, !"PIC Level", i32 2}
!33 = !{i32 7, !"PIE Level", i32 2}
!34 = !{i32 7, !"uwtable", i32 2}
!35 = !{i32 7, !"frame-pointer", i32 2}
!36 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!37 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 7, type: !38, scopeLine: 7, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2)
!38 = !DISubroutineType(types: !4)
!39 = !DILocation(line: 8, column: 11, scope: !37)
!40 = !DILocation(line: 9, column: 7, scope: !37)
!41 = !DILocation(line: 10, column: 4, scope: !37)
!42 = !DILocation(line: 10, column: 8, scope: !37)
!43 = !DILocation(line: 11, column: 34, scope: !37)
!44 = !DILocation(line: 11, column: 43, scope: !37)
!45 = !DILocation(line: 11, column: 58, scope: !37)
!46 = !DILocation(line: 11, column: 68, scope: !37)
!47 = !DILocation(line: 11, column: 3, scope: !37)
!48 = !DILocation(line: 12, column: 3, scope: !37)
