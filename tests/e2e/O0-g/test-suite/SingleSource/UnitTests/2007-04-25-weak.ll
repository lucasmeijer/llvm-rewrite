; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-25-weak.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-25-weak.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-25-weak.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !9 {
  %1 = alloca i32, align 4
  %2 = alloca ptr, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !14, !DIExpression(), !18)
  store ptr @test_weak, ptr %2, align 8, !dbg !18
  %3 = load ptr, ptr %2, align 8, !dbg !19
  %4 = icmp ne ptr %3, null, !dbg !19
  br i1 %4, label %5, label %8, !dbg !19

5:                                                ; preds = %0
  %6 = load ptr, ptr %2, align 8, !dbg !21
  %7 = call i32 (...) %6(), !dbg !21
  store i32 1, ptr %1, align 4, !dbg !23
  br label %9, !dbg !23

8:                                                ; preds = %0
  store i32 0, ptr %1, align 4, !dbg !24
  br label %9, !dbg !24

9:                                                ; preds = %8, %5
  %10 = load i32, ptr %1, align 4, !dbg !25
  ret i32 %10, !dbg !25
}

declare extern_weak i32 @test_weak(...) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2007-04-25-weak.c", directory: ".", checksumkind: CSK_MD5, checksum: "89dec2f86cd1e0447adc876fa6894e9e")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 8, type: !10, scopeLine: 8, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !13)
!10 = !DISubroutineType(types: !11)
!11 = !{!12}
!12 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!13 = !{}
!14 = !DILocalVariable(name: "t", scope: !9, file: !1, line: 9, type: !15)
!15 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !16, size: 64)
!16 = !DISubroutineType(types: !17)
!17 = !{!12, null}
!18 = !DILocation(line: 9, column: 9, scope: !9)
!19 = !DILocation(line: 10, column: 7, scope: !20)
!20 = distinct !DILexicalBlock(scope: !9, file: !1, line: 10, column: 7)
!21 = !DILocation(line: 11, column: 5, scope: !22)
!22 = distinct !DILexicalBlock(scope: !20, file: !1, line: 10, column: 10)
!23 = !DILocation(line: 12, column: 5, scope: !22)
!24 = !DILocation(line: 14, column: 3, scope: !9)
!25 = !DILocation(line: 15, column: 1, scope: !9)
