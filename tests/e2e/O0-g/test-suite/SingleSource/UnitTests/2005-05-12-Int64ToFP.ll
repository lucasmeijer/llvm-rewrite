; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-12-Int64ToFP.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-12-Int64ToFP.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-12-Int64ToFP.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [22 x i8] c"%llu = %f  %lld = %f\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !19 {
  %1 = alloca i32, align 4
  %2 = alloca i64, align 8
  %3 = alloca i64, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !24, !DIExpression(), !26)
  store i64 124, ptr %2, align 8, !dbg !26
    #dbg_declare(ptr %3, !27, !DIExpression(), !28)
  br label %4, !dbg !29

4:                                                ; preds = %15, %0
  %5 = load i64, ptr %2, align 8, !dbg !30
  store i64 %5, ptr %3, align 8, !dbg !32
  %6 = load i64, ptr %3, align 8, !dbg !33
  %7 = load i64, ptr %3, align 8, !dbg !34
  %8 = uitofp i64 %7 to double, !dbg !35
  %9 = load i64, ptr %3, align 8, !dbg !36
  %10 = load i64, ptr %3, align 8, !dbg !37
  %11 = sitofp i64 %10 to double, !dbg !38
  %12 = call i32 (ptr, ...) @printf(ptr noundef @.str, i64 noundef %6, double noundef %8, i64 noundef %9, double noundef %11), !dbg !39
  %13 = load i64, ptr %2, align 8, !dbg !40
  %14 = add i64 %13, 1152921504606846976, !dbg !40
  store i64 %14, ptr %2, align 8, !dbg !40
  br label %15, !dbg !41

15:                                               ; preds = %4
  %16 = load i64, ptr %3, align 8, !dbg !42
  %17 = load i64, ptr %2, align 8, !dbg !43
  %18 = icmp ult i64 %16, %17, !dbg !44
  br i1 %18, label %4, label %19, !dbg !41, !llvm.loop !45

19:                                               ; preds = %15
  ret i32 0, !dbg !48
}

declare i32 @printf(ptr noundef, ...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!12, !13, !14, !15, !16, !17}
!llvm.ident = !{!18}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 10, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2005-05-12-Int64ToFP.c", directory: ".", checksumkind: CSK_MD5, checksum: "f37e21491438c43c85dc7b104613a3b6")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 176, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 22)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !8, globals: !11, splitDebugInlining: false, nameTableKind: None)
!8 = !{!9, !10}
!9 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!10 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!11 = !{!0}
!12 = !{i32 7, !"Dwarf Version", i32 5}
!13 = !{i32 2, !"Debug Info Version", i32 3}
!14 = !{i32 8, !"PIC Level", i32 2}
!15 = !{i32 7, !"PIE Level", i32 2}
!16 = !{i32 7, !"uwtable", i32 2}
!17 = !{i32 7, !"frame-pointer", i32 2}
!18 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!19 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !20, scopeLine: 5, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !23)
!20 = !DISubroutineType(types: !21)
!21 = !{!22}
!22 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!23 = !{}
!24 = !DILocalVariable(name: "NX", scope: !19, file: !2, line: 6, type: !25)
!25 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!26 = !DILocation(line: 6, column: 22, scope: !19)
!27 = !DILocalVariable(name: "X", scope: !19, file: !2, line: 6, type: !25)
!28 = !DILocation(line: 6, column: 32, scope: !19)
!29 = !DILocation(line: 8, column: 3, scope: !19)
!30 = !DILocation(line: 9, column: 9, scope: !31)
!31 = distinct !DILexicalBlock(scope: !19, file: !2, line: 8, column: 6)
!32 = !DILocation(line: 9, column: 7, scope: !31)
!33 = !DILocation(line: 10, column: 38, scope: !31)
!34 = !DILocation(line: 10, column: 49, scope: !31)
!35 = !DILocation(line: 10, column: 41, scope: !31)
!36 = !DILocation(line: 10, column: 52, scope: !31)
!37 = !DILocation(line: 10, column: 81, scope: !31)
!38 = !DILocation(line: 10, column: 55, scope: !31)
!39 = !DILocation(line: 10, column: 5, scope: !31)
!40 = !DILocation(line: 11, column: 8, scope: !31)
!41 = !DILocation(line: 12, column: 3, scope: !31)
!42 = !DILocation(line: 12, column: 12, scope: !19)
!43 = !DILocation(line: 12, column: 16, scope: !19)
!44 = !DILocation(line: 12, column: 14, scope: !19)
!45 = distinct !{!45, !29, !46, !47}
!46 = !DILocation(line: 12, column: 18, scope: !19)
!47 = !{!"llvm.loop.mustprogress"}
!48 = !DILocation(line: 14, column: 3, scope: !19)
