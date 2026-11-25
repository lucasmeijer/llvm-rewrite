; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2004-02-02-NegativeZero.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2004-02-02-NegativeZero.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2004-02-02-NegativeZero.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%f %f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [28 x i8] c"negzero = %f  poszero = %f\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @test(double noundef %0) #0 !dbg !21 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8
    #dbg_declare(ptr %2, !26, !DIExpression(), !27)
  %3 = load double, ptr %2, align 8, !dbg !28
  %4 = fsub double -0.000000e+00, %3, !dbg !29
  %5 = load double, ptr %2, align 8, !dbg !30
  %6 = fneg double %5, !dbg !31
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %4, double noundef %6), !dbg !32
  ret void, !dbg !33
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !34 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @test(double noundef 0.000000e+00), !dbg !38
  call void @test(double noundef -0.000000e+00), !dbg !39
  %2 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef -0.000000e+00, double noundef 0.000000e+00), !dbg !40
  ret i32 0, !dbg !41
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 3, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2004-02-02-NegativeZero.c", directory: ".", checksumkind: CSK_MD5, checksum: "e9c0bdf05f7ead51342bcc4bf2aad3c1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 56, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 7)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 8, type: !9, isLocal: true, isDefinition: true)
!9 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 224, elements: !10)
!10 = !{!11}
!11 = !DISubrange(count: 28)
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 2, type: !22, scopeLine: 2, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !12, retainedNodes: !25)
!22 = !DISubroutineType(types: !23)
!23 = !{null, !24}
!24 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!25 = !{}
!26 = !DILocalVariable(name: "X", arg: 1, scope: !21, file: !2, line: 2, type: !24)
!27 = !DILocation(line: 2, column: 18, scope: !21)
!28 = !DILocation(line: 3, column: 28, scope: !21)
!29 = !DILocation(line: 3, column: 26, scope: !21)
!30 = !DILocation(line: 3, column: 32, scope: !21)
!31 = !DILocation(line: 3, column: 31, scope: !21)
!32 = !DILocation(line: 3, column: 3, scope: !21)
!33 = !DILocation(line: 4, column: 1, scope: !21)
!34 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !35, scopeLine: 5, spFlags: DISPFlagDefinition, unit: !12)
!35 = !DISubroutineType(types: !36)
!36 = !{!37}
!37 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!38 = !DILocation(line: 6, column: 3, scope: !34)
!39 = !DILocation(line: 7, column: 3, scope: !34)
!40 = !DILocation(line: 8, column: 3, scope: !34)
!41 = !DILocation(line: 9, column: 3, scope: !34)
