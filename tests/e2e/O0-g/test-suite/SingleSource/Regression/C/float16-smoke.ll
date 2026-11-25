; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/float16-smoke.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/float16-smoke.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/float16-smoke.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [14 x i8] c"printArg: %a\0A\00", align 1, !dbg !0
@g_fp16 = dso_local global half 1.000000e+00, align 2, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @printArg(half noundef %0) #0 !dbg !22 {
  %2 = alloca half, align 2
  store half %0, ptr %2, align 2
    #dbg_declare(ptr %2, !26, !DIExpression(), !27)
  %3 = load half, ptr %2, align 2, !dbg !28
  %4 = fpext half %3 to double, !dbg !29
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %4), !dbg !30
  ret void, !dbg !31
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #0 !dbg !32 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
    #dbg_declare(ptr %4, !38, !DIExpression(), !39)
  store ptr %1, ptr %5, align 8
    #dbg_declare(ptr %5, !40, !DIExpression(), !41)
  call void @printArg(half noundef 0.000000e+00), !dbg !42
  call void @printArg(half noundef 1.000000e+00), !dbg !43
  call void @printArg(half noundef -3.906250e-03), !dbg !44
  %6 = load half, ptr @g_fp16, align 2, !dbg !45
  %7 = fpext half %6 to float, !dbg !46
  %8 = fadd float %7, 1.000000e+00, !dbg !46
  %9 = fptrunc float %8 to half, !dbg !46
  call void @printArg(half noundef %9), !dbg !47
  ret i32 0, !dbg !48
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!15, !16, !17, !18, !19, !20}
!llvm.ident = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/float16-smoke.c", directory: ".", checksumkind: CSK_MD5, checksum: "9487d033aadde2d769185bbe3938a976")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 14)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "g_fp16", scope: !9, file: !2, line: 16, type: !12, isLocal: false, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !14, splitDebugInlining: false, nameTableKind: None)
!10 = !{!11, !12}
!11 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!12 = !DIDerivedType(tag: DW_TAG_typedef, name: "fp16_t", file: !2, line: 10, baseType: !13)
!13 = !DIBasicType(name: "_Float16", size: 16, encoding: DW_ATE_float)
!14 = !{!0, !7}
!15 = !{i32 7, !"Dwarf Version", i32 5}
!16 = !{i32 2, !"Debug Info Version", i32 3}
!17 = !{i32 8, !"PIC Level", i32 2}
!18 = !{i32 7, !"PIE Level", i32 2}
!19 = !{i32 7, !"uwtable", i32 2}
!20 = !{i32 7, !"frame-pointer", i32 2}
!21 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!22 = distinct !DISubprogram(name: "printArg", scope: !2, file: !2, line: 12, type: !23, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !25)
!23 = !DISubroutineType(types: !24)
!24 = !{null, !12}
!25 = !{}
!26 = !DILocalVariable(name: "a0", arg: 1, scope: !22, file: !2, line: 12, type: !12)
!27 = !DILocation(line: 12, column: 22, scope: !22)
!28 = !DILocation(line: 13, column: 36, scope: !22)
!29 = !DILocation(line: 13, column: 28, scope: !22)
!30 = !DILocation(line: 13, column: 3, scope: !22)
!31 = !DILocation(line: 14, column: 1, scope: !22)
!32 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 18, type: !33, scopeLine: 18, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !9, retainedNodes: !25)
!33 = !DISubroutineType(types: !34)
!34 = !{!35, !35, !36}
!35 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!36 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !37, size: 64)
!37 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!38 = !DILocalVariable(name: "argc", arg: 1, scope: !32, file: !2, line: 18, type: !35)
!39 = !DILocation(line: 18, column: 14, scope: !32)
!40 = !DILocalVariable(name: "argv", arg: 2, scope: !32, file: !2, line: 18, type: !36)
!41 = !DILocation(line: 18, column: 27, scope: !32)
!42 = !DILocation(line: 19, column: 3, scope: !32)
!43 = !DILocation(line: 20, column: 3, scope: !32)
!44 = !DILocation(line: 21, column: 3, scope: !32)
!45 = !DILocation(line: 22, column: 12, scope: !32)
!46 = !DILocation(line: 22, column: 19, scope: !32)
!47 = !DILocation(line: 22, column: 3, scope: !32)
!48 = !DILocation(line: 24, column: 3, scope: !32)
