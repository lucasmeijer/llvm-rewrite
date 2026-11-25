; @source: tests/e2e/src/test-suite/SingleSource/Regression/C/pointer_arithmetic.c
; @opt: -O2
; @llc: -O2
; @generated: clang -O2 -g -fdebug-compilation-dir=. -Xclang -disable-llvm-passes -S -emit-llvm (LLVM 23.1.5) by harness/run from-c
; ModuleID = 'tests/e2e/src/test-suite/SingleSource/Regression/C/pointer_arithmetic.c'
source_filename = "tests/e2e/src/test-suite/SingleSource/Regression/C/pointer_arithmetic.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S2Ty = type { %struct.S1Ty, %struct.S1Ty }
%struct.S1Ty = type { i32 }

; Function Attrs: nounwind uwtable
define dso_local void @takeS1(ptr noundef %0) #0 !dbg !13 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !24
    #dbg_declare(ptr %2, !23, !DIExpression(), !26)
  ret void, !dbg !27
}

; Function Attrs: nounwind uwtable
define dso_local void @takeVoid(ptr noundef %0) #0 !dbg !28 {
  %2 = alloca ptr, align 8
  store ptr %0, ptr %2, align 8, !tbaa !24
    #dbg_declare(ptr %2, !33, !DIExpression(), !34)
  ret void, !dbg !35
}

; Function Attrs: nounwind uwtable
define dso_local i32 @main() #0 !dbg !36 {
  %1 = alloca i32, align 4
  %2 = alloca %struct.S2Ty, align 4
  store i32 0, ptr %1, align 4
  call void @llvm.lifetime.start.p0(ptr %2) #2, !dbg !46
    #dbg_declare(ptr %2, !40, !DIExpression(), !47)
  %3 = getelementptr inbounds nuw %struct.S2Ty, ptr %2, i32 0, i32 1, !dbg !48
  call void @takeS1(ptr noundef %3), !dbg !49
  call void @takeVoid(ptr noundef %2), !dbg !50
  call void @llvm.lifetime.end.p0(ptr %2) #2, !dbg !51
  ret i32 0, !dbg !52
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

attributes #0 = { nounwind uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3, !4, !5, !6}
!llvm.ident = !{!7}
!llvm.errno.tbaa = !{!8}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "tests/e2e/src/test-suite/SingleSource/Regression/C/pointer_arithmetic.c", directory: ".", checksumkind: CSK_MD5, checksum: "5d04df1d59859026302e3bfc3efab5c3")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!4 = !{i32 8, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{!"clang version 23.1.5 (https://github.com/llvm/llvm-project 392dfff97d29b59d77e5cac6d4b6ef2585fe7117)"}
!8 = !{!9, !10, i64 0}
!9 = !{!"__libc_errno", !10, i64 0}
!10 = !{!"int", !11, i64 0}
!11 = !{!"omnipotent char", !12, i64 0}
!12 = !{!"Simple C/C++ TBAA"}
!13 = distinct !DISubprogram(name: "takeS1", scope: !1, file: !1, line: 12, type: !14, scopeLine: 12, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !22, keyInstructions: true)
!14 = !DISubroutineType(types: !15)
!15 = !{null, !16}
!16 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !17, size: 64)
!17 = !DIDerivedType(tag: DW_TAG_typedef, name: "S1Ty", file: !1, line: 6, baseType: !18)
!18 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !1, line: 1, size: 32, elements: !19)
!19 = !{!20}
!20 = !DIDerivedType(tag: DW_TAG_member, name: "w", scope: !18, file: !1, line: 2, baseType: !21, size: 32)
!21 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!22 = !{!23}
!23 = !DILocalVariable(name: "V", arg: 1, scope: !13, file: !1, line: 12, type: !16)
!24 = !{!25, !25, i64 0}
!25 = !{!"any pointer", !11, i64 0}
!26 = !DILocation(line: 12, column: 19, scope: !13)
!27 = !DILocation(line: 12, column: 23, scope: !13, atomGroup: 1, atomRank: 1)
!28 = distinct !DISubprogram(name: "takeVoid", scope: !1, file: !1, line: 13, type: !29, scopeLine: 13, flags: DIFlagPrototyped | DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !32, keyInstructions: true)
!29 = !DISubroutineType(types: !30)
!30 = !{null, !31}
!31 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!32 = !{!33}
!33 = !DILocalVariable(name: "P", arg: 1, scope: !28, file: !1, line: 13, type: !31)
!34 = !DILocation(line: 13, column: 21, scope: !28)
!35 = !DILocation(line: 13, column: 25, scope: !28, atomGroup: 1, atomRank: 1)
!36 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 15, type: !37, scopeLine: 15, flags: DIFlagAllCallsDescribed, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !39, keyInstructions: true)
!37 = !DISubroutineType(types: !38)
!38 = !{!21}
!39 = !{!40}
!40 = !DILocalVariable(name: "E", scope: !36, file: !1, line: 16, type: !41)
!41 = !DIDerivedType(tag: DW_TAG_typedef, name: "S2Ty", file: !1, line: 10, baseType: !42)
!42 = distinct !DICompositeType(tag: DW_TAG_structure_type, file: !1, line: 8, size: 64, elements: !43)
!43 = !{!44, !45}
!44 = !DIDerivedType(tag: DW_TAG_member, name: "A", scope: !42, file: !1, line: 9, baseType: !17, size: 32)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "B", scope: !42, file: !1, line: 9, baseType: !17, size: 32, offset: 32)
!46 = !DILocation(line: 16, column: 3, scope: !36)
!47 = !DILocation(line: 16, column: 8, scope: !36)
!48 = !DILocation(line: 17, column: 13, scope: !36)
!49 = !DILocation(line: 17, column: 3, scope: !36)
!50 = !DILocation(line: 18, column: 3, scope: !36)
!51 = !DILocation(line: 20, column: 1, scope: !36)
!52 = !DILocation(line: 19, column: 3, scope: !36, atomGroup: 2, atomRank: 1)
