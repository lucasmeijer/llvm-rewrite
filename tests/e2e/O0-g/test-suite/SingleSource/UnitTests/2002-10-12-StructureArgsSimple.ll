; @source: tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgsSimple.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgsSimple.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgsSimple.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.vec2 = type { double, double }

@.str = private unnamed_addr constant [8 x i8] c"%f, %f\0A\00", align 1, !dbg !0

; Function Attrs: noinline nounwind uwtable
define dso_local void @print(double %0, double %1) #0 !dbg !16 {
  %3 = alloca %struct.vec2, align 8
  %4 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 0
  store double %0, ptr %4, align 8
  %5 = getelementptr inbounds nuw { double, double }, ptr %3, i32 0, i32 1
  store double %1, ptr %5, align 8
    #dbg_declare(ptr %3, !25, !DIExpression(), !26)
  %6 = getelementptr inbounds nuw %struct.vec2, ptr %3, i32 0, i32 0, !dbg !27
  %7 = load double, ptr %6, align 8, !dbg !27
  %8 = getelementptr inbounds nuw %struct.vec2, ptr %3, i32 0, i32 1, !dbg !28
  %9 = load double, ptr %8, align 8, !dbg !28
  %10 = call i32 (ptr, ...) @printf(ptr noundef @.str, double noundef %7, double noundef %9), !dbg !29
  ret void, !dbg !30
}

declare i32 @printf(ptr noundef, ...) #1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !31 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.vec2, align 8
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !35, !DIExpression(), !36)
  %3 = getelementptr inbounds nuw %struct.vec2, ptr %2, i32 0, i32 0, !dbg !37
  store double 5.000000e-01, ptr %3, align 8, !dbg !38
  %4 = getelementptr inbounds nuw %struct.vec2, ptr %2, i32 0, i32 1, !dbg !39
  store double 1.200000e+00, ptr %4, align 8, !dbg !40
  %5 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 0, !dbg !41
  %6 = load double, ptr %5, align 8, !dbg !41
  %7 = getelementptr inbounds nuw { double, double }, ptr %2, i32 0, i32 1, !dbg !41
  %8 = load double, ptr %7, align 8, !dbg !41
  call void @print(double %6, double %8), !dbg !41
  ret i32 0, !dbg !42
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!7}
!llvm.module.flags = !{!9, !10, !11, !12, !13, !14}
!llvm.ident = !{!15}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(scope: null, file: !2, line: 6, type: !3, isLocal: true, isDefinition: true)
!2 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/UnitTests/2002-10-12-StructureArgsSimple.c", directory: ".", checksumkind: CSK_MD5, checksum: "1a66c9158fbc84f6692302d85c6e9fe1")
!3 = !DICompositeType(tag: DW_TAG_array_type, baseType: !4, size: 64, elements: !5)
!4 = !DIBasicType(name: "char", size: 8, encoding: DW_ATE_signed_char)
!5 = !{!6}
!6 = !DISubrange(count: 8)
!7 = distinct !DICompileUnit(language: DW_LANG_C11, file: !2, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !8, splitDebugInlining: false, nameTableKind: None)
!8 = !{!0}
!9 = !{i32 7, !"Dwarf Version", i32 5}
!10 = !{i32 2, !"Debug Info Version", i32 3}
!11 = !{i32 8, !"PIC Level", i32 2}
!12 = !{i32 7, !"PIE Level", i32 2}
!13 = !{i32 7, !"uwtable", i32 2}
!14 = !{i32 7, !"frame-pointer", i32 2}
!15 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!16 = distinct !DISubprogram(name: "print", scope: !2, file: !2, line: 5, type: !17, scopeLine: 5, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!17 = !DISubroutineType(types: !18)
!18 = !{null, !19}
!19 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "vec2", file: !2, line: 3, size: 128, elements: !20)
!20 = !{!21, !23}
!21 = !DIDerivedType(tag: DW_TAG_member, name: "X", scope: !19, file: !2, line: 3, baseType: !22, size: 64)
!22 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!23 = !DIDerivedType(tag: DW_TAG_member, name: "Y", scope: !19, file: !2, line: 3, baseType: !22, size: 64, offset: 64)
!24 = !{}
!25 = !DILocalVariable(name: "S", arg: 1, scope: !16, file: !2, line: 5, type: !19)
!26 = !DILocation(line: 5, column: 24, scope: !16)
!27 = !DILocation(line: 6, column: 23, scope: !16)
!28 = !DILocation(line: 6, column: 28, scope: !16)
!29 = !DILocation(line: 6, column: 2, scope: !16)
!30 = !DILocation(line: 7, column: 1, scope: !16)
!31 = distinct !DISubprogram(name: "main", scope: !2, file: !2, line: 9, type: !32, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !7, retainedNodes: !24)
!32 = !DISubroutineType(types: !33)
!33 = !{!34}
!34 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!35 = !DILocalVariable(name: "U", scope: !31, file: !2, line: 10, type: !19)
!36 = !DILocation(line: 10, column: 14, scope: !31)
!37 = !DILocation(line: 11, column: 4, scope: !31)
!38 = !DILocation(line: 11, column: 6, scope: !31)
!39 = !DILocation(line: 11, column: 14, scope: !31)
!40 = !DILocation(line: 11, column: 16, scope: !31)
!41 = !DILocation(line: 12, column: 2, scope: !31)
!42 = !DILocation(line: 13, column: 2, scope: !31)
