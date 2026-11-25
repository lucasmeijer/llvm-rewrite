; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/pointer_arithmetic.c
; @llc: -O0
; @generated: clang -O0 -g -fdebug-compilation-dir=. -Xclang -disable-O0-optnone -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/pointer_arithmetic.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/pointer_arithmetic.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S2Ty = type { %struct.S1Ty, %struct.S1Ty }
%struct.S1Ty = type { i32 }

; Function Attrs: noinline nounwind uwtable
define dso_local void @takeS1(ptr noundef %0) #0 !dbg !9 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !19, !DIExpression(), !20)
  ret void, !dbg !21
}

; Function Attrs: noinline nounwind uwtable
define dso_local void @takeVoid(ptr noundef %0) #0 !dbg !22 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8
    #dbg_declare(ptr %2, !26, !DIExpression(), !27)
  ret void, !dbg !28
}

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !29 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.S2Ty, align 4
  store i32 0, ptr %1, align 4
    #dbg_declare(ptr %2, !32, !DIExpression(), !38)
  %3 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !39
  call void @takeS1(ptr noundef %3), !dbg !40
  call void @takeVoid(ptr noundef %2), !dbg !41
  ret i32 0, !dbg !42
}

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/pointer_arithmetic.c", directory: ".", checksumkind: CSK_MD5, checksum: "5d04df1d59859026302e3bfc3efab5c3")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!9 = distinct !DISubprogram(name: "takeS1", scope: !1, file: !1, line: 12, type: !10, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!10 = !DISubroutineType(types: !11)
!11 = !{null, !12}
!12 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !13, size: 64)
!13 = !DIDerivedType(tag: DW_TAG_typedef, name: "S1Ty", file: !1, line: 6, baseType: !14)
!14 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !1, line: 1, size: 32, elements: !15)
!15 = !{!16}
!16 = !DIDerivedType(tag: DW_TAG_member, name: "w", scope: !14, file: !1, line: 2, baseType: !17, size: 32)
!17 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!18 = !{}
!19 = !DILocalVariable(name: "V", arg: 1, scope: !9, file: !1, line: 12, type: !12)
!20 = !DILocation(line: 12, column: 19, scope: !9)
!21 = !DILocation(line: 12, column: 23, scope: !9)
!22 = distinct !DISubprogram(name: "takeVoid", scope: !1, file: !1, line: 13, type: !23, scopeLine: 13, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!23 = !DISubroutineType(types: !24)
!24 = !{null, !25}
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!26 = !DILocalVariable(name: "P", arg: 1, scope: !22, file: !1, line: 13, type: !25)
!27 = !DILocation(line: 13, column: 21, scope: !22)
!28 = !DILocation(line: 13, column: 25, scope: !22)
!29 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 15, type: !30, scopeLine: 15, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !18)
!30 = !DISubroutineType(types: !31)
!31 = !{!17}
!32 = !DILocalVariable(name: "E", scope: !29, file: !1, line: 16, type: !33)
!33 = !DIDerivedType(tag: DW_TAG_typedef, name: "S2Ty", file: !1, line: 10, baseType: !34)
!34 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !1, line: 8, size: 64, elements: !35)
!35 = !{!36, !37}
!36 = !DIDerivedType(tag: DW_TAG_member, name: "A", scope: !34, file: !1, line: 9, baseType: !13, size: 32)
!37 = !DIDerivedType(tag: DW_TAG_member, name: "B", scope: !34, file: !1, line: 9, baseType: !13, size: 32, offset: 32)
!38 = !DILocation(line: 16, column: 8, scope: !29)
!39 = !DILocation(line: 17, column: 13, scope: !29)
!40 = !DILocation(line: 17, column: 3, scope: !29)
!41 = !DILocation(line: 18, column: 3, scope: !29)
!42 = !DILocation(line: 19, column: 3, scope: !29)
