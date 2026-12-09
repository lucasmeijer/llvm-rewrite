; The inliner deletes the dead linkonce_odr callee after inlining it. ValueAsMetadata::handleDeletion RAUWs the
; function's ConstantAsMetadata with null: MDNode::handleChangedOperand makes a uniqued DI node that used it distinct
; ("deleted constants"), so the template parameter prints `distinct !DITemplateValueParameter(..., value: null)`.
; A tuple (!{ptr @callee}) goes the same way.
; @opt: -passes=inline
define linkonce_odr void @callee() !dbg !10 {
  ret void
}

define void @caller() !dbg !6 {
  call void @callee(), !dbg !17
  ret void
}

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!2, !3}
!named = !{!20}

!0 = distinct !DICompileUnit(language: DW_LANG_C_plus_plus_14, file: !1, producer: "clang", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug)
!1 = !DIFile(filename: "a.cpp", directory: "/tmp")
!2 = !{i32 7, !"Dwarf Version", i32 5}
!3 = !{i32 2, !"Debug Info Version", i32 3}
!6 = distinct !DISubprogram(name: "caller", scope: !1, file: !1, line: 5, type: !8, scopeLine: 5, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !9, templateParams: !14)
!8 = !DISubroutineType(types: !9)
!9 = !{}
!10 = distinct !DISubprogram(name: "callee", scope: !1, file: !1, line: 1, type: !8, scopeLine: 1, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0, retainedNodes: !9)
!14 = !{!15}
!15 = !DITemplateValueParameter(name: "Func", type: !16, value: ptr @callee)
!16 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !8, size: 64)
!17 = !DILocation(line: 6, column: 3, scope: !6)
!20 = !{ptr @callee, i32 1}
