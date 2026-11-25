; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/float16-smoke.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/float16-smoke.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/float16-smoke.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [14 x i8] c"printArg: %a\0A\00", align 1, !dbg !0
@g_fp16 = dso_local global half 1.000000e+00, align 2, !dbg !7

; Function Attrs: noinline nounwind uwtable
define dso_local void @printArg(half noundef %0) #0 !dbg !26 {
  %2 = alloca half, align 2
  store half %0, ptr %2, align 2, !tbaa !31
    #dbg_declare(ptr %2, !30, !DIExpression(), !33)
  %3 = load half, ptr %2, align 2, !dbg !34, !tbaa !31
  %4 = fpext half %3 to double, !dbg !35
  %5 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %4), !dbg !36
  ret void, !dbg !37
}

declare !dbg !38 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) #2 !dbg !46 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4, !tbaa !54
    #dbg_declare(ptr %4, !52, !DIExpression(), !55)
  store ptr %1, ptr %5, align 8, !tbaa !56
    #dbg_declare(ptr %5, !53, !DIExpression(), !60)
  call void @printArg(half noundef 0.000000e+00), !dbg !61
  call void @printArg(half noundef 1.000000e+00), !dbg !62
  call void @printArg(half noundef -3.906250e-03), !dbg !63
  %6 = load half, ptr @g_fp16, align 2, !dbg !64, !tbaa !31
  %7 = fpext half %6 to float, !dbg !65
  %8 = fadd float %7, 1.000000e+00, !dbg !65
  %9 = fptrunc float %8 to half, !dbg !65
  call void @printArg(half noundef %9), !dbg !66
  ret i32 0, !dbg !67
}

attributes #0 = { noinline nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!9}
!llvm.module.flags = !{!15, !16, !17, !18, !19}
!llvm.ident = !{!20}
!llvm.errno.tbaa = !{!21}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 13, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/float16-smoke.c", directory: ".", checksumkind: CSK_MD5, checksum: "9487d033aadde2d769185bbe3938a976")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 112, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 14)
!7 = !DIGlobalVariableExpression(var: !8, expr: !DIExpression())
!8 = distinct !DIGlobalVariable(name: "g_fp16", scope: !9, file: !2, line: 16, type: !12, isLocal: false, isDefinition: true)
!9 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !10, globals: !14, splitDebugInlining: false, nameTableKind: None)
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
!20 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!21 = !{!22, !23, i64 0}
!22 = !{!"__libc_errno", !23, i64 0}
!23 = !{!"int", !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C/C++ TBAA"}
!26 = distinct !DISubprogram(name: "printArg", scope: !2, file: !2, line: 12, type: !27, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !29, keyInstructions: true)
!27 = !DISubroutineType(types: !28)
!28 = !{null, !12}
!29 = !{!30}
!30 = !DILocalVariable(name: "a0", arg: 1, scope: !26, file: !2, line: 12, type: !12)
!31 = !{!32, !32, i64 0}
!32 = !{!"_Float16", !24, i64 0}
!33 = !DILocation(line: 12, column: 22, scope: !26)
!34 = !DILocation(line: 13, column: 36, scope: !26)
!35 = !DILocation(line: 13, column: 28, scope: !26)
!36 = !DILocation(line: 13, column: 3, scope: !26)
!37 = !DILocation(line: 14, column: 1, scope: !26, atomGroup: 1, atomRank: 1)
!38 = !DISubprogram(name: "printf", scope: !39, file: !39, line: 370, type: !40, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!39 = !DIFile(filename: "/usr/include/stdio.h", directory: "", checksumkind: CSK_MD5, checksum: "1737dfad03570987edca7e059644f741")
!40 = !DISubroutineType(types: !41)
!41 = !{!42, !43, null}
!42 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!43 = !DIDerivedType(tag: DW_TAG_restrict_type, baseType: !44)
!44 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !45, size: 64)
!45 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!46 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 18, type: !47, scopeLine: 18, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !9, retainedNodes: !51, keyInstructions: true)
!47 = !DISubroutineType(types: !48)
!48 = !{!42, !42, !49}
!49 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !50, size: 64)
!50 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!51 = !{!52, !53}
!52 = !DILocalVariable(name: "argc", arg: 1, scope: !46, file: !2, line: 18, type: !42)
!53 = !DILocalVariable(name: "argv", arg: 2, scope: !46, file: !2, line: 18, type: !49)
!54 = !{!23, !23, i64 0}
!55 = !DILocation(line: 18, column: 14, scope: !46)
!56 = !{!57, !57, i64 0}
!57 = !{!"p2 omnipotent char", !58, i64 0}
!58 = !{!"any p2 pointer", !59, i64 0}
!59 = !{!"any pointer", !24, i64 0}
!60 = !DILocation(line: 18, column: 27, scope: !46)
!61 = !DILocation(line: 19, column: 3, scope: !46)
!62 = !DILocation(line: 20, column: 3, scope: !46)
!63 = !DILocation(line: 21, column: 3, scope: !46)
!64 = !DILocation(line: 22, column: 12, scope: !46)
!65 = !DILocation(line: 22, column: 19, scope: !46)
!66 = !DILocation(line: 22, column: 3, scope: !46)
!67 = !DILocation(line: 24, column: 3, scope: !46, atomGroup: 1, atomRank: 1)
