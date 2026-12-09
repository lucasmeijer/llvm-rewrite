; @opt: -passes='thinlto-pre-link<O2>' -module-summary
; @opt: -passes='cgscc(inline)'
; @opt: -passes=globaldce
; A function or variable deleted while a DITemplateValueParameter still names it (ValueAsMetadata::handleDeletion):
; the uniqued node gets a null value and becomes distinct (MDNode::handleChangedOperand, "deleted constants").
; @callee is a linkonce_odr function the inliner deletes after inlining its only call (found by a
; `thinlto-pre-link<O2> -module-summary` sweep on ThinLTO/X86/ditemplatevalueparameter-remap.ll).

@dead_var = internal global i32 0

define linkonce_odr void @callee() unnamed_addr !dbg !20 {
  ret void
}

define void @user() unnamed_addr !dbg !10 {
  call void @callee(), !dbg !16
  ret void
}

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3}
!0 = distinct !DICompileUnit(language: DW_LANG_C_plus_plus, file: !1, producer: "x", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug)
!1 = !DIFile(filename: "t.cpp", directory: "/")
!3 = !{i32 2, !"Debug Info Version", i32 3}
!10 = distinct !DISubprogram(name: "user", scope: !1, file: !1, line: 1, type: !11, spFlags: DISPFlagDefinition, unit: !0, templateParams: !13)
!11 = !DISubroutineType(types: !12)
!12 = !{null}
!13 = !{!14, !15}
!14 = !DITemplateValueParameter(name: "F", type: null, value: ptr @callee)
!15 = !DITemplateValueParameter(name: "V", type: null, value: ptr @dead_var)
!16 = !DILocation(line: 2, column: 3, scope: !10)
!20 = distinct !DISubprogram(name: "callee", scope: !1, file: !1, line: 5, type: !11, spFlags: DISPFlagDefinition, unit: !0)
