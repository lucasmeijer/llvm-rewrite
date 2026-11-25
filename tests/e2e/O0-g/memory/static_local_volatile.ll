; @source: tests/e2e/src/memory/static_local_volatile.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/memory/static_local_volatile.c'
source_filename = "tests/e2e/src/memory/static_local_volatile.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%d %d\0A\00", align 1, !dbg !0
@next_id.id = internal global i32 100, align 4, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !23 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !25, !DIExpression(), !27)
  store volatile i32 3, ptr %2, align 4, !dbg !27
    #dbg_declare(ptr %3, !28, !DIExpression(), !29)
  store i32 0, ptr %3, align 4, !dbg !29
    #dbg_declare(ptr %4, !30, !DIExpression(), !32)
  store i32 0, ptr %4, align 4, !dbg !32
  br label %5, !dbg !33

5:                                                ; preds = %16, %0
  %6 = load i32, ptr %4, align 4, !dbg !34
  %7 = icmp slt i32 %6, 5, !dbg !36
  br i1 %7, label %8, label %19, !dbg !37

8:                                                ; preds = %5
  %9 = load volatile i32, ptr %2, align 4, !dbg !38
  %10 = mul nsw i32 %9, 2, !dbg !40
  store volatile i32 %10, ptr %2, align 4, !dbg !41
  %11 = call i32 @next_id(), !dbg !42
  %12 = load volatile i32, ptr %2, align 4, !dbg !43
  %13 = add nsw i32 %11, %12, !dbg !44
  %14 = load i32, ptr %3, align 4, !dbg !45
  %15 = add nsw i32 %14, %13, !dbg !45
  store i32 %15, ptr %3, align 4, !dbg !45
  br label %16, !dbg !46

16:                                               ; preds = %8
  %17 = load i32, ptr %4, align 4, !dbg !47
  %18 = add nsw i32 %17, 1, !dbg !47
  store i32 %18, ptr %4, align 4, !dbg !47
  br label %5, !dbg !48, !llvm.loop !49

19:                                               ; preds = %5
  %20 = load i32, ptr %3, align 4, !dbg !52
  %21 = load volatile i32, ptr %2, align 4, !dbg !53
  %22 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %20, i32 noundef %21), !dbg !54
  ret i32 0, !dbg !55
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @next_id() #0 !dbg !9 {
  %1 = load i32, ptr @next_id.id, align 4, !dbg !56
  %2 = add nsw i32 %1, 1, !dbg !56
  store i32 %2, ptr @next_id.id, align 4, !dbg !56
  ret i32 %1, !dbg !57
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!13}
!llvm.module.flags = !{!16, !17, !18, !19, !20, !21}
!llvm.ident = !{!22}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/memory/static_local_volatile.c", directory: ".", checksumkind: CSK_MD5, checksum: "e80251025af596413b7316ec0cf7eae1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "id", scope: !9, file: !2, line: 2, type: !12, isLocal: true, isDefinition: true)
!9 = distinct !DISubprogram(name: "next_id", scope: !2, file: !2, line: 2, type: !10, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !13, retainedNodes: !15)
!10 = !DISubroutineType(types: !11)
!11 = !{!12}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !14, splitDebugInlining: false, nameTableKind: None)
!14 = !{!0}
!15 = !{!7}
!16 = !{i32 7, !"Dwarf Version", i32 5}
!17 = !{i32 2, !"Debug Info Version", i32 3}
!18 = !{i32 8, !"PIC Level", i32 2}
!19 = !{i32 7, !"PIE Level", i32 2}
!20 = !{i32 7, !"uwtable", i32 2}
!21 = !{i32 7, !"frame-pointer", i32 2}
!22 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!23 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 3, type: !10, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !13, retainedNodes: !24)
!24 = !{}
!25 = !DILocalVariable(name: "v", scope: !23, file: !2, line: 4, type: !26)
!26 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !12)
!27 = !DILocation(line: 4, column: 16, scope: !23)
!28 = !DILocalVariable(name: "s", scope: !23, file: !2, line: 5, type: !12)
!29 = !DILocation(line: 5, column: 7, scope: !23)
!30 = !DILocalVariable(name: "i", scope: !31, file: !2, line: 6, type: !12)
!31 = distinct !DILexicalBlock(scope: !23, file: !2, line: 6, column: 3)
!32 = !DILocation(line: 6, column: 12, scope: !31)
!33 = !DILocation(line: 6, column: 8, scope: !31)
!34 = !DILocation(line: 6, column: 19, scope: !35)
!35 = distinct !DILexicalBlock(scope: !31, file: !2, line: 6, column: 3)
!36 = !DILocation(line: 6, column: 21, scope: !35)
!37 = !DILocation(line: 6, column: 3, scope: !31)
!38 = !DILocation(line: 6, column: 37, scope: !39)
!39 = distinct !DILexicalBlock(scope: !35, file: !2, line: 6, column: 31)
!40 = !DILocation(line: 6, column: 39, scope: !39)
!41 = !DILocation(line: 6, column: 35, scope: !39)
!42 = !DILocation(line: 6, column: 49, scope: !39)
!43 = !DILocation(line: 6, column: 61, scope: !39)
!44 = !DILocation(line: 6, column: 59, scope: !39)
!45 = !DILocation(line: 6, column: 46, scope: !39)
!46 = !DILocation(line: 6, column: 64, scope: !39)
!47 = !DILocation(line: 6, column: 27, scope: !35)
!48 = !DILocation(line: 6, column: 3, scope: !35)
!49 = distinct !{!49, !37, !50, !51}
!50 = !DILocation(line: 6, column: 64, scope: !31)
!51 = !{!"llvm.loop.mustprogress"}
!52 = !DILocation(line: 7, column: 21, scope: !23)
!53 = !DILocation(line: 7, column: 24, scope: !23)
!54 = !DILocation(line: 7, column: 3, scope: !23)
!55 = !DILocation(line: 8, column: 3, scope: !23)
!56 = !DILocation(line: 2, column: 58, scope: !9)
!57 = !DILocation(line: 2, column: 49, scope: !9)
