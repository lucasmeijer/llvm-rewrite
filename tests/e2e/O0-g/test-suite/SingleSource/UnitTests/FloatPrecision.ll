; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/FloatPrecision.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/FloatPrecision.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/FloatPrecision.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [4 x i8] c"%f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [4 x i8] c"%x\0A\00", align 1, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @print(float noundef %0) #0 !dbg !21 {
  %2 = alloca float, align 4
  store float %0, ptr %2, align 4
    #dbg_declare(ptr %2, !26, !DIExpression(), !27)
  %3 = load float, ptr %2, align 4, !dbg !28
  %4 = fmul float %3, f0x4F000000, !dbg !29
  %5 = fpext float %4 to double, !dbg !28
  %6 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %5), !dbg !30
  %7 = load float, ptr %2, align 4, !dbg !31
  %8 = fmul float %7, f0x4F000000, !dbg !32
  %9 = fptoui float %8 to i64, !dbg !33
  %10 = trunc i64 %9 to i32, !dbg !34
  %11 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %10), !dbg !35
  ret void, !dbg !36
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !37 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @print(float noundef 1.000000e+03), !dbg !40
  ret i32 0, !dbg !41
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!14, !15, !16, !17, !18, !19}
!llvm.ident = !{!20}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 4, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/FloatPrecision.c", directory: ".", checksumkind: CSK_MD5, checksum: "0e16bc825d426170f187f57aa88185a9")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 32, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 4)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(scope: null, file: !2, line: 5, type: !3, isLocal: true, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !13, splitDebugInlining: false, nameTableKind: None)
!10 = !{!11, !12}
!11 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!12 = !DIBasicType(name: "unsigned long long", size: 64, encoding: DW_ATE_unsigned)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{i32 7, !"frame-pointer", i32 2}
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = distinct !DISubprogram(name: "print", scope: !2, file: !2, line: 3, type: !22, scopeLine: 3, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !25)
!22 = !DISubroutineType(types: !23)
!23 = !{null, !24}
!24 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!25 = !{}
!26 = !DILocalVariable(name: "X", arg: 1, scope: !21, file: !2, line: 3, type: !24)
!27 = !DILocation(line: 3, column: 18, scope: !21)
!28 = !DILocation(line: 4, column: 18, scope: !21)
!29 = !DILocation(line: 4, column: 19, scope: !21)
!30 = !DILocation(line: 4, column: 3, scope: !21)
!31 = !DILocation(line: 5, column: 44, scope: !21)
!32 = !DILocation(line: 5, column: 45, scope: !21)
!33 = !DILocation(line: 5, column: 23, scope: !21)
!34 = !DILocation(line: 5, column: 18, scope: !21)
!35 = !DILocation(line: 5, column: 3, scope: !21)
!36 = !DILocation(line: 6, column: 1, scope: !21)
!37 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 8, type: !38, scopeLine: 8, spFlags: DISPFlagDefinition, unit: !9)
!38 = !DISubroutineType(types: !39)
!39 = !{!11}
!40 = !DILocation(line: 9, column: 3, scope: !37)
!41 = !DILocation(line: 11, column: 3, scope: !37)
