; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2004-02-02-NegativeZero.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2004-02-02-NegativeZero.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2004-02-02-NegativeZero.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"%f %f\0A\00", align 1, !dbg !0
@.str.1 = private unnamed_addr constant [28 x i8] c"negzero = %f  poszero = %f\0A\00", align 1, !dbg !7

; Function Attrs: nounwind uwtable
define dso_local void @test(double noundef %0) #0 !dbg !25 {
  %2 = alloca double, align 8
  store double %0, ptr %2, align 8, !tbaa !31
    #dbg_declare(ptr %2, !30, !DIExpression(), !33)
  %3 = load double, ptr %2, align 8, !dbg !34, !tbaa !31
  %4 = fsub double -0.000000e+00, %3, !dbg !35
  %5 = load double, ptr %2, align 8, !dbg !36, !tbaa !31
  %6 = fneg double %5, !dbg !37
  %7 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %4, double noundef %6), !dbg !38
  ret void, !dbg !39
}

declare !dbg !40 i32 @printf(ptr noundef, ...) #1

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !46 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  call void @test(double noundef 0.000000e+00), !dbg !49
  call void @test(double noundef -0.000000e+00), !dbg !50
  %2 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, double noundef -0.000000e+00, double noundef 0.000000e+00), !dbg !51
  ret i32 0, !dbg !52
}

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!12}
!llvm.module.flags = !{!14, !15, !16, !17, !18}
!llvm.ident = !{!19}
!llvm.errno.tbaa = !{!20}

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
!12 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, globals: !13, splitDebugInlining: false, nameTableKind: None)
!13 = !{!0, !7}
!14 = !{i32 7, !"Dwarf Version", i32 5}
!15 = !{i32 2, !"Debug Info Version", i32 3}
!16 = !{i32 8, !"PIC Level", i32 2}
!17 = !{i32 7, !"PIE Level", i32 2}
!18 = !{i32 7, !"uwtable", i32 2}
!19 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!20 = !{!21, !22, i64 0}
!21 = !{!"__libc_errno", !22, i64 0}
!22 = !{!"int", !23, i64 0}
!23 = !{!"omnipotent char", !24, i64 0}
!24 = !{!"Simple C/C++ TBAA"}
!25 = distinct !DISubprogram(name: "test", scope: !2, file: !2, line: 2, type: !26, scopeLine: 2, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, retainedNodes: !29, keyInstructions: true)
!26 = !DISubroutineType(types: !27)
!27 = !{null, !28}
!28 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!29 = !{!30}
!30 = !DILocalVariable(name: "X", arg: 1, scope: !25, file: !2, line: 2, type: !28)
!31 = !{!32, !32, i64 0}
!32 = !{!"double", !23, i64 0}
!33 = !DILocation(line: 2, column: 18, scope: !25)
!34 = !DILocation(line: 3, column: 28, scope: !25)
!35 = !DILocation(line: 3, column: 26, scope: !25)
!36 = !DILocation(line: 3, column: 32, scope: !25)
!37 = !DILocation(line: 3, column: 31, scope: !25)
!38 = !DILocation(line: 3, column: 3, scope: !25)
!39 = !DILocation(line: 4, column: 1, scope: !25, atomGroup: 1, atomRank: 1)
!40 = !DISubprogram(name: "printf", scope: !2, file: !2, line: 1, type: !41, flags: DIFlagPrototyped, spFlags: DISPFlagOptimized)
!41 = !DISubroutineType(types: !42)
!42 = !{!43, !44, null}
!43 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!44 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !45, size: 64)
!45 = !DIDerivedType(tag: DW_TAG_const_type, baseType: !4)
!46 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 5, type: !47, scopeLine: 5, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !12, keyInstructions: true)
!47 = !DISubroutineType(types: !48)
!48 = !{!43}
!49 = !DILocation(line: 6, column: 3, scope: !46)
!50 = !DILocation(line: 7, column: 3, scope: !46)
!51 = !DILocation(line: 8, column: 3, scope: !46)
!52 = !DILocation(line: 9, column: 3, scope: !46, atomGroup: 1, atomRank: 1)
