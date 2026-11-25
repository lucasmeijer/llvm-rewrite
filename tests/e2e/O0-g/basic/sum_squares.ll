; @source: tests/e2e/src/basic/sum_squares.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/basic/sum_squares.c'
source_filename = "tests/e2e/src/basic/sum_squares.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%d\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !16 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  %3 = alloca i32, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !21, !DIExpression(), !22)
  store i32 0, ptr %2, align 4, !dbg !22
    #dbg_declare(ptr %3, !23, !DIExpression(), !25)
  store i32 0, ptr %3, align 4, !dbg !25
  br label %4, !dbg !26

4:                                                ; preds = %12, %0
  %5 = load i32, ptr %3, align 4, !dbg !27
  %6 = icmp slt i32 %5, 10, !dbg !29
  br i1 %6, label %7, label %15, !dbg !30

7:                                                ; preds = %4
  %8 = load i32, ptr %3, align 4, !dbg !31
  %9 = call i32 @square(i32 noundef %8), !dbg !32
  %10 = load i32, ptr %2, align 4, !dbg !33
  %11 = add nsw i32 %10, %9, !dbg !33
  store i32 %11, ptr %2, align 4, !dbg !33
  br label %12, !dbg !34

12:                                               ; preds = %7
  %13 = load i32, ptr %3, align 4, !dbg !35
  %14 = add nsw i32 %13, 1, !dbg !35
  store i32 %14, ptr %3, align 4, !dbg !35
  br label %4, !dbg !36, !llvm.loop !37

15:                                               ; preds = %4
  %16 = load i32, ptr %2, align 4, !dbg !40
  %17 = call i32 (ptr, ...) @printf(ptr noundef @.str, i32 noundef %16), !dbg !41
  ret i32 0, !dbg !42
}

; Function Attrs: noinline nounwind uwtable
define internal i32 @square(i32 noundef %0) #0 !dbg !43 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
    #dbg_declare(ptr %2, !46, !DIExpression(), !47)
  %3 = load i32, ptr %2, align 4, !dbg !48
  %4 = load i32, ptr %2, align 4, !dbg !49
  %5 = mul nsw i32 %3, %4, !dbg !50
  ret i32 %5, !dbg !51
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 9, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/basic/sum_squares.c", directory: ".", checksumkind: CSK_MD5, checksum: "5e615d27bbca50851143c0f4668424ca")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !17, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !20)
!17 = !DISubroutineType(types: !18)
!18 = !{!19}
!19 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!20 = !{}
!21 = !DILocalVariable(name: "sum", scope: !16, file: !2, line: 6, type: !19)
!22 = !DILocation(line: 6, column: 7, scope: !16)
!23 = !DILocalVariable(name: "i", scope: !24, file: !2, line: 7, type: !19)
!24 = distinct !DILexicalBlock(scope: !16, file: !2, line: 7, column: 3)
!25 = !DILocation(line: 7, column: 12, scope: !24)
!26 = !DILocation(line: 7, column: 8, scope: !24)
!27 = !DILocation(line: 7, column: 19, scope: !28)
!28 = distinct !DILexicalBlock(scope: !24, file: !2, line: 7, column: 3)
!29 = !DILocation(line: 7, column: 21, scope: !28)
!30 = !DILocation(line: 7, column: 3, scope: !24)
!31 = !DILocation(line: 8, column: 19, scope: !28)
!32 = !DILocation(line: 8, column: 12, scope: !28)
!33 = !DILocation(line: 8, column: 9, scope: !28)
!34 = !DILocation(line: 8, column: 5, scope: !28)
!35 = !DILocation(line: 7, column: 28, scope: !28)
!36 = !DILocation(line: 7, column: 3, scope: !28)
!37 = distinct !{!37, !30, !38, !39}
!38 = !DILocation(line: 8, column: 20, scope: !24)
!39 = !{!"llvm.loop.mustprogress"}
!40 = !DILocation(line: 9, column: 18, scope: !16)
!41 = !DILocation(line: 9, column: 3, scope: !16)
!42 = !DILocation(line: 10, column: 3, scope: !16)
!43 = distinct !DISubprogram(name: "square", scope: !2, file: !2, line: 3, type: !44, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagLocalToUnit | DISPFlagDefinition, unit: !7, retainedNodes: !20)
!44 = !DISubroutineType(types: !45)
!45 = !{!19, !19}
!46 = !DILocalVariable(name: "x", arg: 1, scope: !43, file: !2, line: 3, type: !19)
!47 = !DILocation(line: 3, column: 23, scope: !43)
!48 = !DILocation(line: 3, column: 35, scope: !43)
!49 = !DILocation(line: 3, column: 39, scope: !43)
!50 = !DILocation(line: 3, column: 37, scope: !43)
!51 = !DILocation(line: 3, column: 28, scope: !43)
