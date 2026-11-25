; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/printargs.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/printargs.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/printargs.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [23 x i8] c"#Args = %d. They are:\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !16 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !23, !DIExpression(), !24)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !25, !DIExpression(), !26)
    #dbg_declare(ptr %6, !27, !DIExpression(), !28)
  %7 = load i32, ptr %4, align 4, !dbg !29
  %8 = sub nsw i32 %7, 1, !dbg !30
  %9 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %8), !dbg !31
  store i32 1, ptr %6, align 4, !dbg !32
  br label %10, !dbg !34

10:                                               ; preds = %21, %2
  %11 = load i32, ptr %6, align 4, !dbg !35
  %12 = load i32, ptr %4, align 4, !dbg !37
  %13 = icmp slt i32 %11, %12, !dbg !38
  br i1 %13, label %14, label %24, !dbg !39

14:                                               ; preds = %10
  %15 = load ptr, ptr %5, align 8, !dbg !40
  %16 = load i32, ptr %6, align 4, !dbg !41
  %17 = sext i32 %16 to i64, !dbg !40
  %18 = getelementptr inbounds ptr, ptr %15, i64 %17, !dbg !40
  %19 = load ptr, ptr %18, align 8, !dbg !40
  %20 = call i32 @puts(ptr noundef %19), !dbg !42
  br label %21, !dbg !42

21:                                               ; preds = %14
  %22 = load i32, ptr %6, align 4, !dbg !43
  %23 = add nsw i32 %22, 1, !dbg !43
  store i32 %23, ptr %6, align 4, !dbg !43
  br label %10, !dbg !44, !llvm.loop !45

24:                                               ; preds = %10
  ret i32 0, !dbg !48
}

declare i32 @printf(ptr noundef, ...) #1

declare i32 @puts(ptr noundef) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 7, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/printargs.c", directory: ".", checksumkind: CSK_MD5, checksum: "1b9968a0b5c1700b828e5ea64264632f")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 184, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 23)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !17, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !22)
!17 = !DISubroutineType(types: !18)
!18 = !{!19, !19, !20}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!21 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!22 = !{}
!23 = !DILocalVariable(name: "argc", arg: 1, scope: !16, file: !2, line: 5, type: !19)
!24 = !DILocation(line: 5, column: 14, scope: !16)
!25 = !DILocalVariable(name: "argv", arg: 2, scope: !16, file: !2, line: 5, type: !20)
!26 = !DILocation(line: 5, column: 27, scope: !16)
!27 = !DILocalVariable(name: "i", scope: !16, file: !2, line: 6, type: !19)
!28 = !DILocation(line: 6, column: 6, scope: !16)
!29 = !DILocation(line: 7, column: 36, scope: !16)
!30 = !DILocation(line: 7, column: 40, scope: !16)
!31 = !DILocation(line: 7, column: 2, scope: !16)
!32 = !DILocation(line: 8, column: 9, scope: !33)
!33 = distinct !DILexicalBlock(scope: !16, file: !2, line: 8, column: 2)
!34 = !DILocation(line: 8, column: 7, scope: !33)
!35 = !DILocation(line: 8, column: 14, scope: !36)
!36 = distinct !DILexicalBlock(scope: !33, file: !2, line: 8, column: 2)
!37 = !DILocation(line: 8, column: 18, scope: !36)
!38 = !DILocation(line: 8, column: 16, scope: !36)
!39 = !DILocation(line: 8, column: 2, scope: !33)
!40 = !DILocation(line: 9, column: 8, scope: !36)
!41 = !DILocation(line: 9, column: 13, scope: !36)
!42 = !DILocation(line: 9, column: 3, scope: !36)
!43 = !DILocation(line: 8, column: 24, scope: !36)
!44 = !DILocation(line: 8, column: 2, scope: !36)
!45 = distinct !{!45, !39, !46, !47}
!46 = !DILocation(line: 9, column: 15, scope: !33)
!47 = !{!"llvm.loop.mustprogress"}
!48 = !DILocation(line: 10, column: 9, scope: !16)
